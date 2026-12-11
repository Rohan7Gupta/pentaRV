# Machine software and timer interrupts through the CLINT, direct and vectored
# mtvec, MIE gating, and mret restoring MIE from MPIE.
# Every interrupt here is made pending before MIE is set, so the point where it
# is taken (right after the csrs that sets MIE) does not depend on timing.
#include "riscv_test.h"
#include "test_macros.h"

#define CLINT_MSIP      0x02000000
#define CLINT_MTIMECMP  0x02004000

RVTEST_RV32M
RVTEST_CODE_BEGIN

  la t0, irq_direct
  csrw mtvec, t0
  li s0, CLINT_MSIP
  li s1, CLINT_MTIMECMP

  # --- 2: pending but MIE = 0: nothing happens --------------------------
  li TESTNUM, 2
  li s2, 0                     # interrupt counter
  li t0, 1
  sw t0, 0(s0)                 # msip = 1
  csrsi mie, 8                 # MSIE
  nop
  wfi                          # no-op on PentaRV
  nop
  bnez s2, fail
  csrr t0, mip
  andi t0, t0, 8
  beqz t0, fail                # MSIP visible in mip

  # --- 3: software interrupt taken right after MIE is set ---------------
  li TESTNUM, 3
  csrsi mstatus, 8             # MIE = 1 -> interrupt
sw_ret:
  li t0, 1
  bne s2, t0, fail
  li t0, 0x80000003
  bne s3, t0, fail             # mcause
  la t0, sw_ret
  bne s4, t0, fail             # mepc = first instruction not executed
  csrr t0, mstatus
  andi t0, t0, 8
  beqz t0, fail                # mret restored MIE

  # --- 4: timer interrupt -----------------------------------------------
  li TESTNUM, 4
  csrci mstatus, 8
  csrci mie, 8
  li t0, 0x80                  # MTIE
  csrs mie, t0
  sw zero, 0(s1)               # mtimecmp lo = 0
  sw zero, 4(s1)               # mtimecmp hi = 0 -> MTIP pending
  csrsi mstatus, 8
tm_ret:
  li t0, 2
  bne s2, t0, fail
  li t0, 0x80000007
  bne s3, t0, fail
  la t0, tm_ret
  bne s4, t0, fail

  # --- 5: vectored mode jumps to base + 4*cause --------------------------
  li TESTNUM, 5
  csrci mstatus, 8
  la t0, vec_table
  ori t0, t0, 1
  csrw mtvec, t0
  sw zero, 4(s1)               # timer pending again
  csrsi mstatus, 8
vec_ret:
  li t0, 3
  bne s2, t0, fail
  li t0, 7
  bne s5, t0, fail             # entered through vector slot 7

  # --- 6: interrupts disabled inside the handler (MIE = 0, MPIE = 1) ----
  li TESTNUM, 6
  li t0, 0x80
  bne s6, t0, fail             # mstatus & (MPIE|MIE) seen in handler

  csrci mstatus, 8
  csrw mie, zero
  la t0, trap_vector           # hand ecall-based pass/fail back to the env
  csrw mtvec, t0
  TEST_PASSFAIL

# ------------------------------------------------------------- handlers
  .align 2
irq_direct:
  csrr t1, mcause
  bgez t1, trap_vector         # exceptions (incl. pass/fail ecall) go to the env
  addi s2, s2, 1
  csrr s3, mcause
  csrr s4, mepc
  csrr s6, mstatus
  andi s6, s6, 0x88
  li t1, 0x80000003
  beq s3, t1, 1f
  li t1, -1
  sw t1, 4(s1)                 # timer: mtimecmp hi = max -> clear MTIP
  mret
1:
  sw zero, 0(s0)               # software: msip = 0
  mret

  .align 6
vec_table:
  j trap_vector                # 0: exceptions go to the env handler
  j fail
  j fail
  j fail                       # 3
  j fail
  j fail
  j fail
  li s5, 7                     # 7: machine timer
  addi s2, s2, 1
  li t1, -1
  sw t1, 4(s1)
  mret

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN
  TEST_DATA
RVTEST_DATA_END
