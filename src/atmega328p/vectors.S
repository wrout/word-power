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
  ldi r16, 0
  ldi r26, lo8(__bss_start)
  ldi r27, hi8(__bss_start)
  ldi r30, lo8(__bss_end)
  ldi r31, hi8(__bss_end)
1:
  cp r26, r30
  cpc r27, r31
  breq 2f
  st X+, r16
  rjmp 1b
2:
  call main
3:
  rjmp 3b

dummy:
  rjmp dummy