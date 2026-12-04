ENTRY(_start)

SECTIONS {
    . = 0x00000000;
    .text : { *(.text.init) *(.text*) }
    .rodata : { *(.rodata*) *(.srodata*) }
    .data : { *(.data*) *(.sdata*) }
    .bss : {
        __bss_start = .;
        *(.bss*)
        *(.sbss*)
        *(COMMON)
        . = ALIGN(4);
        __bss_end = .;
    }
    _end = .;
    . = ALIGN(16);
    _stack_top = . + 0x400;
}
