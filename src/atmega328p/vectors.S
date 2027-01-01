.section .vectors, "ax"
.global _vectors
.global _start

_vectors:
  jmp reset
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy
  jmp dummy

_start:
reset:
  clr r1
  ldi r16, lo8(_stack_top)
  out 0x3d, r16
  ldi r16, hi8(_stack_top)
  out 0x3e, r16
  ldi r26, lo8(__data_start)
  ldi r27, hi8(__data_start)
  ldi r24, lo8(__data_end)
  ldi r25, hi8(__data_end)
  ldi r30, lo8(__data_load_start)
  ldi r31, hi8(__data_load_start)
0:
  ; data copy loop
  cp r26, r24
  cpc r27, r25
  breq 1f
  lpm r0, Z+
  st X+, r0
  rjmp 0b
1:
  ldi r16, 0
  ldi r26, lo8(__bss_start)
  ldi r27, hi8(__bss_start)
  ldi r30, lo8(__bss_end)
  ldi r31, hi8(__bss_end)
4:
  ; bss zero loop
  cp r26, r30
  cpc r27, r31
  breq 2f
  st X+, r16
  rjmp 4b
2:
  call main
3:
  rjmp 3b

dummy:
  rjmp dummy
