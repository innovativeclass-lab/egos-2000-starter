# egos-2000 labs (BACSE106)

Each lab follows one project of the **EGOS book** (<https://egos.fun/book/overview.html>). Read the chapter first: reading is part of the lab.
For every lab, push your work, then submit **your repo link and the commit ID** on Moodle (see [START-HERE.md](START-HERE.md)).

| Lab | Topic | Book | Branch | Files you change |
|---|---|---|---|---|
| 1 | Hello, World! and `printf` | P0 | `hello` | `hello.c` |
| 2 | Cooperative threads | P1 | `thread` | `thread.c`, `thread.h` |
| 3 | Preemptive scheduling and MLFQ | P2 | `main` | `grass/process.h`, `grass/process.c`, `grass/kernel.c` |
| 4 | System calls and memory protection | P3 | `main` | `library/syscall/*`, `apps/system/sys_proc.c`, `grass/*`, `earth/cpu_mmu.c`, `library/egos.h` |
| 5 | Virtual memory (page tables) | P4 | `main` | `earth/cpu_mmu.c`, `grass/kernel.c` |
| 6 | File system | P6 | `main` | `library/file/file0.c`, `Makefile` (`FILESYS = 0`) |
| (bonus) | I/O device driver | P5 | `main` | `earth/dev_disk.c` |

Labs 3–6 build on each other in the `main` branch: keep your earlier work.

Every lab also needs a short **report**, `reports/labN.md` in your repo (half a page to a page): what you changed and why, plus answers to the lab's *explain* questions below. Viva questions come from your report and your code.

---

## Lab 1: Hello, World! (P0), branch `hello`
**Learn:** the 3 kinds of CPU instruction (integer, control transfer, memory access) and the 4 memory regions (code, data, heap, stack), read from `hello.lst`.
**Do:** extend `format_to_str()` for `%c %x %u %p %llu` (write your own `ulltoa`), then `format_to_str_len()` so `printf` uses `malloc` instead of a fixed 512-byte buffer.
**The grader runs** `make qemu` with these lines in `main()` (keep them):
```c
printf("%c is character $\n\r", '$');
printf("%c is character 0\n\r", (char)48);
printf("%x is integer 1234 in hexadecimal\n\r", 1234);
printf("%u is the maximum of unsigned int\n\r", (unsigned int)0xFFFFFFFF);
printf("%p is the hexadecimal address of the hello-world string\n\r", msg);
printf("%llu is the maximum of unsigned long long\n\r", 0xFFFFFFFFFFFFFFFFULL);
```
and expects `$ is character $`, `0 is character 0`, `4d2 is integer 1234…`, `4294967295 is the maximum…`, `0x… is the hexadecimal address…`, `18446744073709551615 is the maximum…`.
**Explain:** (1) Why is `main()`'s stack frame 32 bytes, and where is `ra` saved? (2) Why did the hello-world string's address change from `0x800000b8` after you added `printf`? (3) Where are the heap's start and end defined, and what stops the heap from running into the stack?

## Lab 2: Cooperative threads (P1), branch `thread`
**Learn:** context, thread control block, `ctx_start`/`ctx_switch`, yield, condition variables.
**Do:** implement `thread_init`, `ctx_entry`, `thread_create`, `thread_yield`, `thread_exit`, `cv_init`, `cv_wait`, `cv_signal` in `thread.c`; print the producer/consumer ID where the code says so. Free each finished thread's stack (but never the running one's).
**The grader runs** the provided `main()` (500 producers and 500 consumers) for 10 s and expects: `main thread exits`, producer **and** consumer lines from many different IDs, and no crash.
**Explain:** (1) What exactly does `ctx_start` save, and where? (2) Why can't `thread_exit` free the stack of the thread that's calling it? (3) Why is `cv_wait` called in a `while` loop, not an `if`?

## Lab 3: Preemptive scheduling and MLFQ (P2), branch `main`
**Learn:** timer interrupts (`mtvec`, `mtime`/`mtimecmp`, `mie.MTIE`, `mstatus.MIE`, `mepc`, `mret`), the process control block and life cycle, MLFQ.
**Do:** (a) record per-process statistics and print them when a process ends:
`[INFO] process 6 terminated after 0 timer interrupts, turnaround time: 17ms, response time: 13ms, CPU time: 1ms`
(b) implement the 5-level MLFQ (`mlfq_update_level`, `mlfq_reset_level`, and the loop in `proc_yield`).
**The grader runs** (choosing `1`, software TLB): `echo Hello`, `ls`, `loop 300 silent`, `loop 300`, and expects one statistics line per command; then `loop &`, `loop &`, `ls`, and expects `ls` to answer within a few seconds while two loops run, then `killall`. (Round-robin also passes this; your MLFQ code is checked in the review and the viva.)
**Explain:** (1) Why does `loop 500` get almost no timer interrupts while `loop 500 silent` gets many, at a similar CPU time? (2) Which MLFQ rule keeps the shell responsive, and which rule prevents starvation? (3) What does `trap_entry` do with `mscratch`, and why?

## Lab 4: System calls and protection (P3), branch `main`
**Learn:** `mcause`, `ecall`, the kernel sketch, blocking IPC (`SYS_SEND`/`SYS_RECV`), PMP, `mstatus.MPP`, user versus machine mode.
**Do:** (a) add `PROC_SLEEP` and `grass->proc_sleep` so a new user command `apps/user/sleep.c` sleeps 5 s (book steps 1–7), and handle "no process can run" in `proc_yield`; (b) set up the two PMP regions in `mmu_init`, run user processes in user mode, and kill a process that faults in `excp_entry`.
**The grader runs** (software TLB): `sleep` and expects `Woke up…` at least 4.5 s after `Start to sleep…`; `crash1` and `crash2` and expects `process N terminated with exception …` (no `[FATAL]`); then `ls` still works.
**Explain:** (1) Why does the kernel add 4 to `mepc` after an `ecall`? (2) What do the two PMP regions protect, and why is the second one not executable? (3) Why must `mstatus.MPP` be set before `mret`, not after?

## Lab 5: Virtual memory (P4), branch `main`
**Learn:** software TLB versus Sv32 page tables, `satp`, root and leaf page tables, VPN[1]/VPN[0], PTE flags, per-process address spaces.
**Do:** one set of page tables per process in `page_table_map`, switch `satp` in `page_table_switch`, implement `page_table_translate`, kill faulting processes, and print the overhead in `mmu_free()`:
`[INFO] mmu_free() released 11 pages (2 are page tables) for process 6`
**The grader runs** (choosing `0`, page tables): `echo Hello, World!`, `cat README`, `ls`, `crash1`, `crash2`, `ls`, and expects the outputs, an `mmu_free()` line per process, the crashes killed (exception 15) and no `[FATAL]`.
**Explain:** (1) Translate `0x803FE123` by hand: which root entry, which leaf entry, which offset? (2) Explain your `mmu_free()` numbers. (3) In your design, what makes two processes "threads" of one process?

## Lab 6: File system (P6), branch `main`
**Learn:** inodes, the inode-store interface (`getsize`, `setsize`, `read`, `write`), directories as files, `mkfs`, a FAT-like linked-list layout.
**Do:** implement the linked-list file system in `library/file/file0.c` and set `FILESYS = 0` in the `Makefile`. Test it with **tiny-test** (<https://github.com/yhzhang0128/tiny-test>) and your own trace files in `tests/`.
**The grader runs** `make qemu` with your file system: `ls`, `cat README`, `echo Hello`, `cd ..`, `cd ..`, `cd bin`, `ls`, and expects the normal outputs (the last `ls` lists the commands in `/bin`); it also builds your `file0.c` in tiny-test and runs your `tests/*.txt` traces.
**Explain:** (1) Draw your on-disk layout: where are the inode table, the free list and the data blocks? (2) What happens to the free list when a file shrinks (`setsize`)? (3) Which of your trace tests covers a corner case, and which corner case?

## Bonus: I/O device driver (P5)
Read P5 and implement multi-block SD-card reads/writes. Reviewed by hand; no automatic check.
