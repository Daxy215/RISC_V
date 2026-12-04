ENTRY(_start)
SECTIONS {
  . = 0x00000000;
  .text   : { *(.text.init) *(.text*) }
  .rodata : { *(.rodata*) *(.srodata*) }
  .data   : { *(.data*)   *(.sdata*) }
  .bss    : { *(.bss*)    *(.sbss*)  *(COMMON) }
  _end = .;
  . = ALIGN(16);
  _stack_top = . + 0x400;
}
