# RV32M in the pipeline: results used right after a multiply or divide,
# divide operands that come from a load (load-use stall, then the divider's
# own stall), back-to-back divides, a trap on an older instruction while a
# divide is starting (the divide must be cancelled and re-run), and an
# interrupt that becomes pending during a divide (taken when the divide
# reaches MEM; the divide re-runs after mret).
#include "riscv_test.h"
#include "test_macros.h"

#define CLINT_MSIP 0x02000000

RVTEST_RV32M
RVTEST_CODE_BEGIN

  la s0, tdata
  li s11, 0                     # value the exception handler puts in t0
  li s9, 0                      # exceptions handled
  li s10, 0                     # interrupts handled

  # 2: results forwarded right after mul / div / rem
  li TESTNUM, 2
  li t0, 100
  li t1, 7
  div t2, t0, t1
  addi t3, t2, 1                # 15
  li t4, 15
  bne t3, t4, fail
  rem t2, t0, t1
  add t3, t2, t2                # 4
  li t4, 4
  bne t3, t4, fail
  mul t2, t0, t1
  sub t3, t2, t0                # 600
  li t4, 600
  bne t3, t4, fail

  # 3: divide operands straight from loads
  li TESTNUM, 3
  lw t0, 0(s0)                  # 1000
  lw t1, 4(s0)                  # -9
  div t2, t0, t1                # -111
  rem t3, t0, t1                # 1
  li t4, -111
  bne t2, t4, fail
  li t4, 1
  bne t3, t4, fail

  # 4: back-to-back divides and multiplies, each using the previous result
  li TESTNUM, 4
  li t0, 1000000
  li t1, 10
  divu t2, t0, t1               # 100000
  divu t2, t2, t1               # 10000
  mul  t2, t2, t1               # 100000
  remu t3, t2, t1               # 0
  divu t2, t2, t1               # 10000
  li t4, 10000
  bne t2, t4, fail
  bnez t3, fail

  # 5: a misaligned load traps while the divide behind it is starting;
  #    the handler skips the load and changes the dividend (t0 = s11), so a
  #    divide that was not really cancelled would give the old answer (7)
  li TESTNUM, 5
  li t0, 77
  li t1, 11
  li s11, 990
  lw t5, 1(s0)                  # misaligned -> trap
  div t2, t0, t1                # 990 / 11 = 90
  li t4, 90
  bne t2, t4, fail
  li t4, 1
  bne s9, t4, fail

  # 6: interrupt pending while a divide is in progress
  li TESTNUM, 6
  li t0, CLINT_MSIP
  li t1, 1
  sw t1, 0(t0)                  # msip = 1 (MIE still 0)
  csrsi mie, 8                  # MSIE
  li t0, 999
  li t1, 3
  csrsi mstatus, 8              # MIE = 1: interrupt is taken on the next instruction
  divu t2, t0, t1               # 333, completed after mret
  li t4, 333
  bne t2, t4, fail
  li t4, 1
  bne s10, t4, fail
  csrci mstatus, 8
  csrw mie, zero

  # 7: mulh / mulhsu / mulhu right after each other
  li TESTNUM, 7
  li t0, -2
  li t1, 3
  mulh   t2, t0, t1             # -6 >> 32 = -1
  mulhsu t3, t0, t1             # -1
  mulhu  t4, t0, t1             # 2
  li t5, -1
  bne t2, t5, fail
  bne t3, t5, fail
  li t5, 2
  bne t4, t5, fail

  TEST_PASSFAIL

  .align 2
  .weak mtvec_handler
mtvec_handler:
  csrr t6, mcause
  bltz t6, 1f
  addi s9, s9, 1                # exception: skip the faulting instruction
  csrr t6, mepc
  addi t6, t6, 4
  csrw mepc, t6
  mv t0, s11                    # and replace the dividend
  mret
1:
  addi s10, s10, 1              # software interrupt: clear it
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
