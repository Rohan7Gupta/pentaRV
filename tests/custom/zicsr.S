# Zicsr read/modify/write semantics on mscratch (machine-mode version of the
# supervisor-mode rv32mi/csr test that PentaRV skips), plus read-only and
# unimplemented CSR traps.
#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV32M
RVTEST_CODE_BEGIN

  TEST_CASE( 2, a0,         0, csrw mscratch, zero; csrr a0, mscratch);
  TEST_CASE( 3, a0,         0, csrrwi a0, mscratch, 0; csrrwi a0, mscratch, 0xF);
  TEST_CASE( 4, a0,      0x1f, csrrsi x0, mscratch, 0x10; csrr a0, mscratch);
  csrwi mscratch, 3
  TEST_CASE( 5, a0,         3, csrr a0, mscratch);
  TEST_CASE( 6, a1,         3, csrrci a1, mscratch, 1);
  TEST_CASE( 7, a2,         2, csrrsi a2, mscratch, 4);
  TEST_CASE( 8, a3,         6, csrrwi a3, mscratch, 2);
  TEST_CASE( 9, a1,         2, li a0, 0xbad1dea; csrrw a1, mscratch, a0);
  TEST_CASE(10, a1, 0xbad1dea, li a0, 0x0001dea; csrrc a1, mscratch, a0);
  TEST_CASE(11, a1, 0xbad0000, li a0, 0x000beef; csrrs a1, mscratch, a0);
  TEST_CASE(12, a0, 0xbadbeef, li a0, 0xbad1dea; csrrw a0, mscratch, a0);
  TEST_CASE(13, a0, 0xbad1dea, li a0, 0x0001dea; csrrc a0, mscratch, a0);
  TEST_CASE(14, a0, 0xbad0000, li a0, 0x000beef; csrrs a0, mscratch, a0);
  TEST_CASE(15, a0, 0xbadbeef, csrr a0, mscratch);

  # mstatus: MPP reads as M (3); only MIE/MPIE are writable
  TEST_CASE(16, a0, 0x1800, csrwi mstatus, 0; csrr a0, mstatus);
  TEST_CASE(17, a0, 0x1888, li a1, -1; csrw mstatus, a1; csrr a0, mstatus; csrwi mstatus, 0);
  # mtvec keeps MODE bit 0 (vectored), drops bit 1
  TEST_CASE(18, a0, 0x101, li a1, 0x103; csrw mtvec, a1; csrr a0, mtvec; la a1, trap_vector; csrw mtvec, a1);
  # mepc ignores the low two bits
  TEST_CASE(19, a0, 0x1234, li a1, 0x1237; csrw mepc, a1; csrr a0, mepc);

  # Writing a read-only CSR (mvendorid) must trap; the handler skips the insn
  li TESTNUM, 20
  li s1, 0
  csrw mvendorid, a0
  li t0, 1
  bne s1, t0, fail
  # Unimplemented CSR (satp) must trap
  li TESTNUM, 21
  li s1, 0
  csrr a0, satp
  li t0, 1
  bne s1, t0, fail
  # csrrs with rs1 = x0 on a read-only CSR must NOT trap
  li TESTNUM, 22
  li s1, 0
  csrrs a0, mvendorid, x0
  bnez s1, fail

  # CSRs that exist but read as zero (and ignore writes)
  TEST_CASE(23, a0, 0, csrr a0, 0x310);                     # mstatush
  TEST_CASE(24, a0, 0, csrr a0, 0xF15);                     # mconfigptr
  TEST_CASE(25, a0, 0, li a1, -1; csrw 0xB03, a1; csrr a0, 0xB03);   # mhpmcounter3
  TEST_CASE(26, a0, 0, li a1, -1; csrw 0x33F, a1; csrr a0, 0x33F);   # mhpmevent31
  TEST_CASE(27, a0, 0, csrr a0, 0xC9F);                     # hpmcounter31h
  li TESTNUM, 28
  li s1, 0
  csrw 0xC03, a0                                            # read-only: traps
  li t0, 1
  bne s1, t0, fail

  TEST_PASSFAIL

  .align 2
  .weak mtvec_handler
mtvec_handler:
  # expect illegal instruction; count it and skip the faulting instruction
  csrr t0, mcause
  li t1, CAUSE_ILLEGAL_INSTRUCTION
  bne t0, t1, fail
  addi s1, s1, 1
  csrr t0, mepc
  addi t0, t0, 4
  csrw mepc, t0
  mret

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN
  TEST_DATA
RVTEST_DATA_END
