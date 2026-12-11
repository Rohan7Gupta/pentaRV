# Divider fast-path cases written during independent review: fast/slow
# classification decided by a forwarded operand that differs from the stale
# register-file value; traps cancelling fast and slow divides where the
# handler flips fast<->slow; interrupt on a fast divide.
#include "riscv_test.h"
#include "test_macros.h"
#define CLINT_MSIP 0x02000000
RVTEST_RV32M
RVTEST_CODE_BEGIN
  la s0, tdata
  li s9, 0
  li s10, 0
  li s11, 0
  # 2: stale rf says fast (t0=1), MEM-forward says slow
  li TESTNUM, 2
  li t1, 7
  li t0, 1
  nop
  nop
  nop
  li t0, 1000
  div t2, t0, t1         # 142 (slow)
  li a0, 142
  bne t2, a0, fail
  # 3: stale says slow, MEM-forward says fast
  li TESTNUM, 3
  li t0, 1000
  nop
  nop
  nop
  li t0, 3
  rem t2, t0, t1         # 3 (fast)
  li a0, 3
  bne t2, a0, fail
  # 4: WB has fast value, MEM has slow value (MEM must win)
  li TESTNUM, 4
  li t0, 1
  li t0, 1000
  divu t2, t0, t1        # 142
  li a0, 142
  bne t2, a0, fail
  # 5: WB has slow, MEM has fast (divisor via rs2)
  li TESTNUM, 5
  li t3, 1000
  li t1, 7
  li t1, 0
  divu t2, t3, t1        # -1 (fast /0)
  li a0, -1
  bne t2, a0, fail
  # 6: divisor from load (load-use, WB forward): rf 7 -> loaded 0
  li TESTNUM, 6
  li t1, 7
  lw t1, 8(s0)           # 0
  rem t2, t3, t1         # 1000
  li a0, 1000
  bne t2, a0, fail
  # 7: trap in MEM while a FAST divide is in EX; handler makes t0 slow
  li TESTNUM, 7
  li t0, 3
  li t1, 7
  li s11, 1000
  lw t5, 1(s0)           # misaligned -> trap, t0 := 1000
  div t2, t0, t1         # must be 142 after re-execution
  li a0, 142
  bne t2, a0, fail
  # 8: trap while a SLOW divide is in EX; handler makes it fast
  li TESTNUM, 8
  li t0, 1000
  li s11, 5
  lw t5, 1(s0)
  div t2, t0, t1         # 0
  bne t2, x0, fail
  li s11, 0
  # 9: back-to-back fast divides, each operand forwarded from previous
  li TESTNUM, 9
  li t0, 100
  li t1, 1
  div t0, t0, t1
  div t0, t0, t1
  rem t2, t0, t0         # 100 rem 100 (slow k=1) = 0
  div t0, t0, t2         # /0 -> -1 fast
  li a0, -1
  bne t0, a0, fail
  # 10: msip set right before a fast divide (interrupt on the divide)
  li TESTNUM, 10
  li t0, 8
  csrs mie, t0
  csrsi mstatus, 8
  li t4, CLINT_MSIP
  li t0, 1234
  li t1, 1
  li t5, 1
  sw t5, 0(t4)
  divu t2, t0, t1
  divu t3, t2, t1
  csrci mstatus, 8
  li a0, 1234
  bne t3, a0, fail
  beqz s10, fail
  li a0, 2
  bne s9, a0, fail
  TEST_PASSFAIL
  .weak mtvec_handler
mtvec_handler:
  csrr t6, mcause
  bltz t6, 1f
  addi s9, s9, 1
  csrr t6, mepc
  addi t6, t6, 4
  csrw mepc, t6
  beqz s11, 2f
  mv t0, s11
2:
  mret
1:
  addi s10, s10, 1
  li t6, CLINT_MSIP
  sw zero, 0(t6)
  mret
RVTEST_CODE_END
  .data
RVTEST_DATA_BEGIN
  TEST_DATA
tdata:
  .word 1000, -9, 0, 0
RVTEST_DATA_END
