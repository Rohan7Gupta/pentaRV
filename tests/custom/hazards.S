# Pipeline hazards the riscv-tests bypass cases don't cover: results that are
# only ready in MEM (loads and CSR reads) feeding branches, jalr, store data and
# store addresses; back-to-back dependent chains; and a store followed by a
# load of the same address.
#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV32M
RVTEST_CODE_BEGIN

  la s0, tdata

  # load -> branch (taken and not taken)
  li TESTNUM, 2
  lw t0, 0(s0)                 # 5
  li t1, 5
  bne t0, t1, fail
  lw t0, 0(s0)
  beq t0, x0, fail

  # load -> jalr
  li TESTNUM, 3
  la t1, jtarget
  sw t1, 4(s0)
  lw t2, 4(s0)
  jalr ra, 0(t2)
  j fail
jtarget:

  # load -> store data, load -> store address
  li TESTNUM, 4
  lw t0, 0(s0)
  sw t0, 8(s0)
  lw t1, 8(s0)
  li t2, 5
  bne t1, t2, fail
  addi t3, s0, 12
  sw t3, 4(s0)
  lw t4, 4(s0)
  sw t2, 0(t4)                 # address from the load
  lw t5, 12(s0)
  bne t5, t2, fail

  # CSR read -> immediate use (CSR results are ready in MEM, like loads)
  li TESTNUM, 5
  li t0, 77
  csrw mscratch, t0
  csrr t1, mscratch
  addi t1, t1, 1
  li t2, 78
  bne t1, t2, fail
  csrr t1, mscratch
  bne t1, t0, fail

  # long dependent chain through EX/MEM and MEM/WB forwarding
  li TESTNUM, 6
  li t0, 1
  add t0, t0, t0
  add t0, t0, t0
  add t0, t0, t0
  add t0, t0, t0
  slli t0, t0, 1
  li t1, 32
  bne t0, t1, fail

  # store byte then load word of the same address
  li TESTNUM, 7
  sw zero, 16(s0)
  li t0, 0xab
  sb t0, 17(s0)
  lw t1, 16(s0)
  li t2, 0xab00
  bne t1, t2, fail

  # load-use where the consumer is two instructions later (no stall needed)
  li TESTNUM, 8
  lw t0, 0(s0)
  nop
  addi t0, t0, 1
  li t1, 6
  bne t0, t1, fail

  # write x0 is ignored even with forwarding
  li TESTNUM, 9
  lw x0, 0(s0)
  add t0, x0, x0
  bnez t0, fail
  addi x0, x0, 5
  bnez x0, fail

  # minstret counts retired instructions exactly
  li TESTNUM, 10
  csrr t0, minstret
  nop
  nop
  nop
  csrr t1, minstret
  sub t1, t1, t0
  li t2, 4
  bne t1, t2, fail

  # mcountinhibit.IR stops minstret
  li TESTNUM, 11
  csrsi mcountinhibit, 4
  csrr t0, minstret
  nop
  nop
  csrr t1, minstret
  csrci mcountinhibit, 4
  bne t0, t1, fail

  TEST_PASSFAIL

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN
  TEST_DATA
tdata:
  .word 5, 0, 0, 0, 0, 0, 0, 0
RVTEST_DATA_END
