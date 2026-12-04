# egos-2000 labs: start here (BACSE106)

**egos-2000** is a complete teaching operating system in **2000 lines of C** for RISC-V, by Yunhao Zhang (Cornell). In these labs you rebuild its key parts: `printf`, threads, the scheduler, system calls, virtual memory and the file system. It runs in the **QEMU** emulator. You build it, debug it with **GDB** in **VS Code**, keep it in **GitHub**, and submit a link on **Moodle**.

Read: the [EGOS book](https://egos.fun/book/overview.html) (one chapter per lab), [LABS.md](LABS.md) (what each lab expects), and the original [README.md](README.md).

## 1. One-time setup (Ubuntu 22.04/24.04, lab PC, or WSL2 on Windows)
```sh
sudo apt install qemu-system-misc build-essential git curl
```
On Windows, install WSL2 with Ubuntu 24.04, and VS Code's **WSL** extension. Install **VS Code** with the **C/C++** extension.

## 2. Your repository (one per team)
1. Open the course starter repository, **<https://github.com/innovativeclass-lab/egos-2000-starter>**, and press **Use this template → Create a new repository**. **Tick "Include all branches"** — you need `hello`, `thread` and `main`, and without it you get only `main`. Name it `egos-<teamname>` and make it **Private**.
2. **Settings → Collaborators:** add your teammates and your teacher.
3. Every member:
   ```sh
   git clone https://github.com/<owner>/egos-<teamname>.git && cd egos-<teamname>   # <owner> = whoever created the repo in step 1
   sh setup.sh        # installs the RISC-V compiler in ~/.local (no sudo), builds and boots
   source ~/.bashrc   # IMPORTANT, once: lets this terminal find the new compiler (or open a new terminal)
   code .
   ```
4. Fill in [TEAM.md](TEAM.md) and commit it.

## 3. Working on a lab
```sh
git checkout hello        # Lab 1 (thread for Lab 2, main for Labs 3-6)
make qemu                 # build and run; quit QEMU with Ctrl+a then x
```
On `main`, egos asks *"Enter 0: page tables / Enter 1: software TLB"*: press `1` (Labs 3–4) or `0` (Lab 5).

| In VS Code | Do this |
|---|---|
| Build | **Ctrl+Shift+B** |
| Run | **Terminal → Run Task → egos: run in QEMU** |
| Debug | Set a breakpoint, then **F5** and pick the configuration for your branch. VS Code starts QEMU paused, attaches GDB, and stops at your breakpoint. (On `main`, type `1` or `0` in the QEMU terminal when asked.) |
| Commit and push | **Source Control** panel |

## 4. Rules (they affect your marks)
- **Every member commits their own code**, early and often, with clear messages. The teacher sees who wrote each line.
- Write `reports/labN.md` for every lab (see [LABS.md](LABS.md)).
- Don't commit build output (`build/`, `*.elf`, `*.bin`, `*.img`; the `.gitignore` handles it).
- Don't change the code the grader relies on: the `printf` test lines in Lab 1, `main()` in Lab 2, the user apps `crash1`/`crash2`/`loop`.

## 5. Submitting a lab (Moodle, link only)
Push, then paste into the lab's Moodle assignment:
```
Repo: https://github.com/<owner>/egos-<teamname>
Commit: <git log -1 --format=%h>
```
Only that commit is graded. In the lab viva, any member can be asked about any line the team wrote, and asked to show it running.

---
egos-2000 is © Yunhao Zhang and contributors, MIT licence (see [LICENSE](LICENSE)). The labs follow the EGOS book.
