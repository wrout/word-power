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

  /* we need copy from flash with .data (ld is sram, lpm is flash) */
  .data : {
    __data_start = .;
    *(.rodata*)
    *(.data*)
    __data_end = .;
  } > SRAM AT > FLASH
  __data_load_start = LOADADDR(.data);

  .bss : {
    __bss_start = .;
    *(.bss*)
    __bss_end = .;
  } > SRAM

  /DISCARD/ : { *(.eh_frame*) *(.note.gnu*) *(.debug*) }
}
