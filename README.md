# Zevix

A small UNIX-like operating system for x86_64, written in [Zevic](https://github.com/zevic-lang/zevic), in the
style of Linux and [Vinix](https://github.com/vlang/vinix): a monolithic kernel, Linux system call numbers, a
tree of files, processes with `fork` and `execve`, pipes, and a shell. Started by Limine.

## What works

- Boot with Limine (BIOS and UEFI), higher-half kernel, memory map, physical and virtual memory, a kernel heap.
- GDT, IDT, the timer (100 Hz), a single CPU, round-robin scheduling of processes in ring 3.
- System calls (Linux numbers): read, write, open, close, stat, fstat, lseek, ioctl, pipe, dup, dup2, nanosleep,
  getpid, getppid, fork, execve, exit, wait4, kill, uname, getcwd, chdir, mkdir, rmdir, unlink, getdents64,
  clock_gettime, sched_yield, brk, mmap (anonymous) and munmap.
- A file system in memory, filled from a tar archive (the initrd); `/dev/console`, `/dev/null`, `/dev/zero`.
- The terminal on the screen (the framebuffer of Limine, 8x8 font at double size), the serial port (COM1) and the PS/2 keyboard, with line editing, Ctrl-C and Ctrl-D.
- Programs written in Zevic and loaded as ELF files: `init`, `sh` (pipes, `<`, `>`, `>>`, `cd`), `ls`, `cat`,
  `echo`, `wc`, `mkdir`, `rm`, `touch`, `pwd`, `uname`, `kill`, `sleep`, `true`, `false`.

## What does not exist yet

A disk driver or a real file system, file-backed `mmap`, signals (only `kill` that ends a
process), more than one CPU, networking, users and permissions.

## Build and run

You need Zevic 0.11 (`zevpm`, `zevicc`), `xorriso`, QEMU, and Limine (`zevimg setup`, or `LIMINE=/path`).

    make            # build/Zevix.iso
    make run        # boots it in QEMU; the terminal is the serial port of your console
    tests/drive.sh "ls /bin" "echo hi | wc"   # boots, types the lines, prints what the system said

## Layout

- `src/` the kernel, `native/boot.S` the entry code, interrupt stubs and the system call entry.
- `user/` the library (`user/lib/Sys.zev`), the start code and linker script, and the programs in `user/bin/`.
- `tools/` the ISO and the initrd are made here.

## Direction

Zevix is built with Zevic, which uses LLVM today. In the future the main backend of Zevic will be
[Raicho](https://github.com/raicho-ir/raicho) (`raicho-ir`/`raicho`) instead of LLVM, and Zevix will follow
(it is the first freestanding target to try on it).
