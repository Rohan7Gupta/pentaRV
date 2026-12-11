# Targeted RV32M pipeline cases (written during independent review).
# Traps on an older instruction while a divide is starting, where the trap
# handler changes a divide operand (s11 -> t0) so that a divide that was not
# really cancelled produces a wrong result; load-use and CSR-read-use around
# divides; divides behind taken branches and jumps; jalr to a divide result;
# divides after fence.i and mret; back-to-back dependent divides; rd = x0;
# division by x0; the -2^31 / -1 overflow; an msip store right before a divide.
#include "riscv_test.h"
#include "test_macros.h"
#define CLINT_MSIP 0x02000000
RVTEST_RV32M
RVTEST_CODE_BEGIN
  la s0, tdata
  li s9, 0
  li s10, 0
  li s11, 0            # handler: if nonzero, value loaded into t0 on exception

  # 2: misaligned load in MEM while div starts; handler changes t0
  li TESTNUM, 2
  li t0, 77
  li t1, 11
  li s11, 1000
  lw t5, 1(s0)
  div t2, t0, t1        # 1000/11 = 90
  li t4, 90
  bne t2, t4, fail

  # 3: illegal CSR (detected in MEM) before rem, operands changed
  li TESTNUM, 3
  li t0, 77
  li t1, 10
  li s11, -1003
  csrr t5, 0x7c0        # illegal csr
  rem t2, t0, t1        # -1003 rem 10 = -3
  li t4, -3
  bne t2, t4, fail

  # 4: illegal instruction (ID) before divu
  li TESTNUM, 4
  li t0, 77
  li t1, 7
  li s11, 700
  .word 0x00000000
  divu t2, t0, t1      # 100
  li t4, 100
  bne t2, t4, fail

  # 5: misaligned store before remu, then a different divide soon after
  li TESTNUM, 5
  li t0, 77
  li t1, 7
  li s11, 701
  sw t5, 2(s0)
  remu t2, t0, t1      # 1
  div t3, t0, t1       # 100
  li t4, 1
  bne t2, t4, fail
  li t4, 100
  bne t3, t4, fail
  li s11, 0

  # 6: load-use into divides, divide followed by load-use
  li TESTNUM, 6
  lw t0, 0(s0)          # 1000
  div t2, t0, t0        # 1
  lw t1, 4(s0)          # -9
  rem t3, t0, t1        # 1
  lw t4, 0(s0)
  add t4, t4, t2        # 1001
  div t5, t4, t1        # -111
  sw t5, 8(s0)
  lw a0, 8(s0)
  addi a0, a0, 111
  bnez a0, fail
  csrr a1, mscratch
  divu a2, a1, t0
  csrw mscratch, t1
  csrr a1, mscratch
  divu a2, a1, t0       # 0xfffffff7/1000
  lw a3, 0(s0)
  nop
  div a4, a3, t2        # WB forward of load
  sub a4, a4, a3
  bnez a4, fail

  # 7: divides in the shadow of taken branches / jumps
  li TESTNUM, 7
  li t0, 100
  li t1, 7
  li t2, 0
  beq x0, x0, 1f
  div t2, t0, t1
  div t2, t0, t1
1:
  bnez t2, fail
  jal 1f
  rem t2, t0, t1
1:
  bnez t2, fail
  la t3, 1f
  jalr t3
  divu t2, t0, t1
  divu t2, t0, t1
1:
  bnez t2, fail
  div t2, t0, t1        # 14
  li t4, 14
  bne t2, t4, fail      # branch on div result (fwd MEM)
  div t2, t0, t1
  beq t2, t4, 2f
  j fail
2:
  la t3, 3f
  li t1, 4
  mul t3, t3, t1
  divu t3, t3, t1
  jalr t3                # target from divide
  j fail
3:

  # 8: divide then fence.i, mret, and wrong-path divides after them
  li TESTNUM, 8
  li t0, 100
  li t1, 7
  div t2, t0, t1
  fence.i
  div t3, t2, t1         # 2
  fence.i
  li t4, 2
  bne t3, t4, fail
  la t3, 4f
  csrw mepc, t3
  div t2, t0, t1
  mret
  div t2, t0, t0
  div t2, t0, t0
4:
  li t4, 14
  bne t2, t4, fail

  # 9: back-to-back dependent divides, rd = x0, rs1=rs2
  li TESTNUM, 9
  li t0, -2147483648
  li t1, -1
  div t2, t0, t1
  rem t3, t0, t1
  div x0, t0, t1
  div t4, t2, t2
  divu t5, t4, x0
  rem t6, t0, x0
  remu a0, t0, x0
  div a1, t0, x0
  mulh a2, t0, t0
  mulhsu a3, t1, t0
  mulhu a4, t1, t1
  li a5, 1
  bne t4, a5, fail
  bne t2, t0, fail
  bnez t3, fail
  bne t6, t0, fail

  # 10: interrupt pending from a store right before a divide
  li TESTNUM, 10
  li t0, CLINT_MSIP
  li t1, 1
  csrsi mie, 8
  csrsi mstatus, 8
  li t2, 999
  li t3, 3
  sw t1, 0(t0)
  divu t4, t2, t3
  addi t4, t4, 1
  li t5, 334
  bne t4, t5, fail
  li t5, 1
  bne s10, t5, fail
  sw t1, 0(t0)
  addi t2, t2, 3
  divu t4, t2, t3
  div t4, t4, t3
  li t5, 111
  bne t4, t5, fail
  csrci mstatus, 8

  TEST_PASSFAIL

  .align 2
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
