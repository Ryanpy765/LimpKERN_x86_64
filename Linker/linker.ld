ENTRY(start)

SECTIONS
{
    . = 0x8000;

    .text :
    {
        kernel.o(.text .text.*)
        entry.o(.text .text.*)
        kernel_c.o(.text .text.*)
        *(.text .text.*)
    }

    .rodata :
    {
        *(.rodata*)
        *(.rdata*)
    }

    .data :
    {
        *(.data*)
    }

    .bss :
    {
        *(COMMON)
        *(.bss*)
    }
}