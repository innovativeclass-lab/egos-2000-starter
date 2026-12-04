#!/bin/sh
# egos-2000 lab setup (Ubuntu 22.04/24.04 or WSL2): run once after cloning.
# Installs the xPack RISC-V compiler in ~/.local/xpack (no sudo), checks QEMU,
# then builds and boots this branch once.
set -u
cd "$(dirname "$0")" || exit 1
VER=14.2.0-3
DIR="$HOME/.local/xpack/xpack-riscv-none-elf-gcc-$VER"
SHA_X64=f574415b63f12b09bdd3475223ab492a465d23810646c90c13a4c3b676c83503
ok() { echo "  ok   $1"; }
bad() { echo "  MISSING $1"; echo "        $2"; exit 1; }
# Did the terminal that ran this script already have the compiler on its PATH?
# If not, that terminal must reload ~/.bashrc before make can find it.
RELOAD=0; command -v riscv-none-elf-gcc >/dev/null || RELOAD=1
ready() {
  if [ $RELOAD = 1 ]; then
    printf '\n\033[1;33m>>> ONE MORE STEP: this terminal cannot see the compiler yet. Run:\033[0m\n'
    printf '\033[1;33m>>>     source ~/.bashrc\033[0m\n'
    printf '\033[1;33m>>> (or open a new terminal). Otherwise make says "riscv-none-elf-gcc: not found".\033[0m\n\n'
    echo "Then: run 'make qemu' (quit QEMU with Ctrl+a then x)."
  else
    echo "Ready: run 'make qemu' (quit QEMU with Ctrl+a then x)."
  fi
}

echo "1. QEMU and tools"
command -v qemu-system-riscv32 >/dev/null || bad qemu-system-riscv32 "sudo apt install qemu-system-misc"
ok "qemu-system-riscv32 ($(qemu-system-riscv32 --version | head -1 | awk '{print $4}'))"
for t in make git curl gcc; do command -v $t >/dev/null || bad $t "sudo apt install build-essential git curl"; done
ok "make git curl gcc"

echo "2. RISC-V compiler (xPack riscv-none-elf-gcc $VER)"
if [ ! -x "$DIR/bin/riscv-none-elf-gcc" ]; then
  arch=$(uname -m); case $arch in x86_64) a=x64;; aarch64|arm64) a=arm64;; *) bad "a supported CPU" "$arch is not x86_64/arm64";; esac
  f="xpack-riscv-none-elf-gcc-$VER-linux-$a.tar.gz"
  url="https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack/releases/download/v$VER/$f"
  mkdir -p "$HOME/.local/xpack" && cd "$HOME/.local/xpack" || exit 1
  echo "  downloading $f (about 300 MB)…"
  curl -fsSL -o "$f" "$url" || bad "the download" "check your network, or download $url by hand into ~/.local/xpack"
  if [ $a = x64 ]; then want=$SHA_X64; else want=$(curl -fsSL "$url.sha" | awk '{print $1}'); fi
  echo "$want  $f" | sha256sum -c --quiet || bad "a valid download (checksum mismatch)" "delete ~/.local/xpack/$f and retry"
  tar -xzf "$f" && rm -f "$f"
  cd - >/dev/null || exit 1
fi
export PATH="$DIR/bin:$PATH"
ok "$(riscv-none-elf-gcc --version | head -1)"
grep -q "xpack-riscv-none-elf-gcc-$VER/bin" "$HOME/.bashrc" 2>/dev/null || {
  echo "export PATH=\"$DIR/bin:\$PATH\"" >> "$HOME/.bashrc"; echo "  added the compiler to PATH in ~/.bashrc"; }

echo "3. Build and boot this branch ($(git rev-parse --abbrev-ref HEAD 2>/dev/null))"
if [ -f hello.c ] || [ -f thread.c ]; then
  make >/dev/null 2>&1 || bad "a successful build" "run make to see the error"
  if [ -f thread.c ]; then ok "built thread.bin"; else ok "built hello.bin"; fi
  ready
else
  make install >/dev/null 2>&1 || bad "a successful build" "run make install to see the error"
  ok "built tools/egos.bin and tools/disk.img"
  if printf '1' | timeout 20 make qemu 2>/dev/null | grep -q "Welcome to the egos-2000 shell"; then
    ok "egos-2000 booted to its shell in QEMU"
  else
    echo "  NOTE: could not confirm the boot automatically; run 'make qemu' and press 1"
  fi
  ready
fi
