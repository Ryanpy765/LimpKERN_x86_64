LimpKERN

LimpKERN is a small experimental project developed by a single person with basic programming and computer science knowledge.

This project is primarily a learning experience, focused on understanding low-level programming, x86_64 architecture, bootstrapping and the early stages of kernel development.

## Screenshot

### Kernel boot in QEMU and GDB debugging

![LimpKERN running](screenshots/scrL.png)

![LimpKERN GDB debugging](screenshots/GDB_debugging.png)

### About

LimpKERN currently consists of:

* A small custom bootloader.
* A minimal kernel written in C.
* Assembly code responsible for the bootstrapping process.
* A transition from Real Mode to Protected Mode and finally to x86_64 Long Mode.

The main goal is to boot the machine in Real Mode, perform the necessary processor initialization and eventually transfer execution to a minimal C kernel running in 64-bit mode.

### Current Limitations

LimpKERN is still extremely minimal and does not currently implement:

* IDT (Interrupt Descriptor Table).
* ISR (Interrupt Service Routines).
* Memory management.
* A graphical user interface.
* A complete interrupt handling system.
* Advanced kernel features.

### Technologies

* NASM
* C
* x86 Assembly (16-bit, 32-bit and 64-bit)
* x86_64 architecture
* GCC Cross-Compiler

### Purpose

This is not a production-ready operating system. It is a personal learning project created to explore how a computer starts executing code and how a minimal kernel can be initialized.

I have basic knowledge of programming and computer architecture, and this project represents my attempt to learn by building something from the ground up.

The goal is not to create a complete operating system, but to understand how one begins.

Author

Ryan