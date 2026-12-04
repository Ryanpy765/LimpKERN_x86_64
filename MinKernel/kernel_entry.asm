BITS 64

global kernel_entry
extern kernel_main

kernel_entry:
    cld

    mov rsp, 0x91000
    and rsp, -16

    call kernel_main

.hang:
    cli
    hlt
    jmp .hang