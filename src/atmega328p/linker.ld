MEMORY {
  FLASH (rx)  : ORIGIN = 0x0000, LENGTH = 32K
  SRAM  (rw!x): ORIGIN = 0x800100, LENGTH = 0x7FF
}

_stack_top = ORIGIN(SRAM) + LENGTH(SRAM);
ENTRY(_start);

SECTIONS {
  .vectors : {
    KEEP(*(.vectors))
  } > FLASH

  .text : {
    KEEP(*(.text*))
  } > FLASH

  .rodata : {
    *(.rodata*)
  } > FLASH

  .data : {
    __data_start = .;
    *(.data*)
    __data_end = .;
  } > SRAM AT > FLASH

  .bss : {
    __bss_start = .;
    *(.bss*)
    __bss_end = .;
  } > SRAM

  /DISCARD/ : { *(.eh_frame*) *(.note.gnu*) *(.debug*) }
}