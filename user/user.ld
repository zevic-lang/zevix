/* The link of a program for Zevix: loaded at 0x400000, started at _start (see crt.S). */
ENTRY(_start)

SECTIONS
{
    . = 0x400000;
    .text : { *(.text .text.*) }
    . = ALIGN(4096);
    .rodata : { *(.rodata .rodata.*) }
    . = ALIGN(4096);
    .data : { *(.data .data.*) }
    .bss : { *(.bss .bss.*) *(COMMON) }

    /DISCARD/ : { *(.note*) *(.eh_frame*) *(.comment) }
}
