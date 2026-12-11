# Minimal bare-metal startup for PentaRV: set up the stack, run main(),
# then report the result through tohost (1 = pass, (n << 1) | 1 = fail n).
  .section .text.init
  .globl _start
_start:
  li   sp, 0x0003F000          # stack grows down from just below tohost
  call main
  beqz a0, 1f
  slli a0, a0, 1
  ori  a0, a0, 1
  j    2f
1:
  li   a0, 1
2:
  la   t0, tohost
  sw   a0, 0(t0)
3:
  j    3b

  .section .tohost, "aw"
  .globl tohost
tohost:
  .word 0
