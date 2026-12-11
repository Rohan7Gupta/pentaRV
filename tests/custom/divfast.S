# Divider fast paths and early termination (DIV_FAST = 1), checked for
# div / divu / rem / remu on every case. Expected results come from the
# RISC-V spec; the cycle counts in the comments are the time each divide
# spends in EX with DIV_FAST = 1 (1 = fast path, otherwise k + 2).
# The second part feeds fast and slow divides from, and into, neighbouring
# instructions at distances 0-2 (forwarding from MEM and WB, and a
# result used right after a 1-cycle divide). Further hand-written cases
# follow: back-to-back fast/slow divides, chained divides, load-use.
#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV32M
RVTEST_CODE_BEGIN
  # divide by zero: 0x00003039, 0x00000000
  TEST_RR_OP( 2, div , 0xffffffff, 0x00003039, 0x00000000 )   # 1 cycles
  TEST_RR_OP( 3, divu, 0xffffffff, 0x00003039, 0x00000000 )   # 1 cycles
  TEST_RR_OP( 4, rem , 0x00003039, 0x00003039, 0x00000000 )   # 1 cycles
  TEST_RR_OP( 5, remu, 0x00003039, 0x00003039, 0x00000000 )   # 1 cycles
  # divide by zero, most negative: 0x80000000, 0x00000000
  TEST_RR_OP( 6, div , 0xffffffff, 0x80000000, 0x00000000 )   # 1 cycles
  TEST_RR_OP( 7, divu, 0xffffffff, 0x80000000, 0x00000000 )   # 1 cycles
  TEST_RR_OP( 8, rem , 0x80000000, 0x80000000, 0x00000000 )   # 1 cycles
  TEST_RR_OP( 9, remu, 0x80000000, 0x80000000, 0x00000000 )   # 1 cycles
  # 0 / 0: 0x00000000, 0x00000000
  TEST_RR_OP( 10, div , 0xffffffff, 0x00000000, 0x00000000 )   # 1 cycles
  TEST_RR_OP( 11, divu, 0xffffffff, 0x00000000, 0x00000000 )   # 1 cycles
  TEST_RR_OP( 12, rem , 0x00000000, 0x00000000, 0x00000000 )   # 1 cycles
  TEST_RR_OP( 13, remu, 0x00000000, 0x00000000, 0x00000000 )   # 1 cycles
  # zero dividend: 0x00000000, 0x00000007
  TEST_RR_OP( 14, div , 0x00000000, 0x00000000, 0x00000007 )   # 1 cycles
  TEST_RR_OP( 15, divu, 0x00000000, 0x00000000, 0x00000007 )   # 1 cycles
  TEST_RR_OP( 16, rem , 0x00000000, 0x00000000, 0x00000007 )   # 1 cycles
  TEST_RR_OP( 17, remu, 0x00000000, 0x00000000, 0x00000007 )   # 1 cycles
  # zero dividend, -1: 0x00000000, 0xffffffff
  TEST_RR_OP( 18, div , 0x00000000, 0x00000000, 0xffffffff )   # 1 cycles
  TEST_RR_OP( 19, divu, 0x00000000, 0x00000000, 0xffffffff )   # 1 cycles
  TEST_RR_OP( 20, rem , 0x00000000, 0x00000000, 0xffffffff )   # 1 cycles
  TEST_RR_OP( 21, remu, 0x00000000, 0x00000000, 0xffffffff )   # 1 cycles
  # |a| < |b|: 0x00000003, 0x00000064
  TEST_RR_OP( 22, div , 0x00000000, 0x00000003, 0x00000064 )   # 1 cycles
  TEST_RR_OP( 23, divu, 0x00000000, 0x00000003, 0x00000064 )   # 1 cycles
  TEST_RR_OP( 24, rem , 0x00000003, 0x00000003, 0x00000064 )   # 1 cycles
  TEST_RR_OP( 25, remu, 0x00000003, 0x00000003, 0x00000064 )   # 1 cycles
  # -3 vs 100: 0xfffffffd, 0x00000064
  TEST_RR_OP( 26, div , 0x00000000, 0xfffffffd, 0x00000064 )   # 1 cycles
  TEST_RR_OP( 27, divu, 0x028f5c28, 0xfffffffd, 0x00000064 )   # 28 cycles
  TEST_RR_OP( 28, rem , 0xfffffffd, 0xfffffffd, 0x00000064 )   # 1 cycles
  TEST_RR_OP( 29, remu, 0x0000005d, 0xfffffffd, 0x00000064 )   # 28 cycles
  # 3 vs -100: 0x00000003, 0xffffff9c
  TEST_RR_OP( 30, div , 0x00000000, 0x00000003, 0xffffff9c )   # 1 cycles
  TEST_RR_OP( 31, divu, 0x00000000, 0x00000003, 0xffffff9c )   # 1 cycles
  TEST_RR_OP( 32, rem , 0x00000003, 0x00000003, 0xffffff9c )   # 1 cycles
  TEST_RR_OP( 33, remu, 0x00000003, 0x00000003, 0xffffff9c )   # 1 cycles
  # just below: 0x7ffffffe, 0x7fffffff
  TEST_RR_OP( 34, div , 0x00000000, 0x7ffffffe, 0x7fffffff )   # 1 cycles
  TEST_RR_OP( 35, divu, 0x00000000, 0x7ffffffe, 0x7fffffff )   # 1 cycles
  TEST_RR_OP( 36, rem , 0x7ffffffe, 0x7ffffffe, 0x7fffffff )   # 1 cycles
  TEST_RR_OP( 37, remu, 0x7ffffffe, 0x7ffffffe, 0x7fffffff )   # 1 cycles
  # unsigned just below / signed -2 / -1: 0xfffffffe, 0xffffffff
  TEST_RR_OP( 38, div , 0x00000002, 0xfffffffe, 0xffffffff )   # 1 cycles
  TEST_RR_OP( 39, divu, 0x00000000, 0xfffffffe, 0xffffffff )   # 1 cycles
  TEST_RR_OP( 40, rem , 0x00000000, 0xfffffffe, 0xffffffff )   # 1 cycles
  TEST_RR_OP( 41, remu, 0xfffffffe, 0xfffffffe, 0xffffffff )   # 1 cycles
  # divide by 1: 0x00003039, 0x00000001
  TEST_RR_OP( 42, div , 0x00003039, 0x00003039, 0x00000001 )   # 1 cycles
  TEST_RR_OP( 43, divu, 0x00003039, 0x00003039, 0x00000001 )   # 1 cycles
  TEST_RR_OP( 44, rem , 0x00000000, 0x00003039, 0x00000001 )   # 1 cycles
  TEST_RR_OP( 45, remu, 0x00000000, 0x00003039, 0x00000001 )   # 1 cycles
  # divide by -1: 0x00003039, 0xffffffff
  TEST_RR_OP( 46, div , 0xffffcfc7, 0x00003039, 0xffffffff )   # 1 cycles
  TEST_RR_OP( 47, divu, 0x00000000, 0x00003039, 0xffffffff )   # 1 cycles
  TEST_RR_OP( 48, rem , 0x00000000, 0x00003039, 0xffffffff )   # 1 cycles
  TEST_RR_OP( 49, remu, 0x00003039, 0x00003039, 0xffffffff )   # 1 cycles
  # -2^31 / -1 overflow: 0x80000000, 0xffffffff
  TEST_RR_OP( 50, div , 0x80000000, 0x80000000, 0xffffffff )   # 1 cycles
  TEST_RR_OP( 51, divu, 0x00000000, 0x80000000, 0xffffffff )   # 1 cycles
  TEST_RR_OP( 52, rem , 0x00000000, 0x80000000, 0xffffffff )   # 1 cycles
  TEST_RR_OP( 53, remu, 0x80000000, 0x80000000, 0xffffffff )   # 1 cycles
  # -2^31 / 1: 0x80000000, 0x00000001
  TEST_RR_OP( 54, div , 0x80000000, 0x80000000, 0x00000001 )   # 1 cycles
  TEST_RR_OP( 55, divu, 0x80000000, 0x80000000, 0x00000001 )   # 1 cycles
  TEST_RR_OP( 56, rem , 0x00000000, 0x80000000, 0x00000001 )   # 1 cycles
  TEST_RR_OP( 57, remu, 0x00000000, 0x80000000, 0x00000001 )   # 1 cycles
  # all ones / 1: 0xffffffff, 0x00000001
  TEST_RR_OP( 58, div , 0xffffffff, 0xffffffff, 0x00000001 )   # 1 cycles
  TEST_RR_OP( 59, divu, 0xffffffff, 0xffffffff, 0x00000001 )   # 1 cycles
  TEST_RR_OP( 60, rem , 0x00000000, 0xffffffff, 0x00000001 )   # 1 cycles
  TEST_RR_OP( 61, remu, 0x00000000, 0xffffffff, 0x00000001 )   # 1 cycles
  # equal (k=1): 0x00003039, 0x00003039
  TEST_RR_OP( 62, div , 0x00000001, 0x00003039, 0x00003039 )   # 3 cycles
  TEST_RR_OP( 63, divu, 0x00000001, 0x00003039, 0x00003039 )   # 3 cycles
  TEST_RR_OP( 64, rem , 0x00000000, 0x00003039, 0x00003039 )   # 3 cycles
  TEST_RR_OP( 65, remu, 0x00000000, 0x00003039, 0x00003039 )   # 3 cycles
  # -7 / 7 (k=1): 0xfffffff9, 0x00000007
  TEST_RR_OP( 66, div , 0xffffffff, 0xfffffff9, 0x00000007 )   # 3 cycles
  TEST_RR_OP( 67, divu, 0x24924923, 0xfffffff9, 0x00000007 )   # 32 cycles
  TEST_RR_OP( 68, rem , 0x00000000, 0xfffffff9, 0x00000007 )   # 3 cycles
  TEST_RR_OP( 69, remu, 0x00000004, 0xfffffff9, 0x00000007 )   # 32 cycles
  # k=1, remainder: 0x0000000d, 0x0000000c
  TEST_RR_OP( 70, div , 0x00000001, 0x0000000d, 0x0000000c )   # 3 cycles
  TEST_RR_OP( 71, divu, 0x00000001, 0x0000000d, 0x0000000c )   # 3 cycles
  TEST_RR_OP( 72, rem , 0x00000001, 0x0000000d, 0x0000000c )   # 3 cycles
  TEST_RR_OP( 73, remu, 0x00000001, 0x0000000d, 0x0000000c )   # 3 cycles
  # k=4: 0x00000064, 0x0000000a
  TEST_RR_OP( 74, div , 0x0000000a, 0x00000064, 0x0000000a )   # 6 cycles
  TEST_RR_OP( 75, divu, 0x0000000a, 0x00000064, 0x0000000a )   # 6 cycles
  TEST_RR_OP( 76, rem , 0x00000000, 0x00000064, 0x0000000a )   # 6 cycles
  TEST_RR_OP( 77, remu, 0x00000000, 0x00000064, 0x0000000a )   # 6 cycles
  # k=18: 0x000f4240, 0x00000007
  TEST_RR_OP( 78, div , 0x00022e09, 0x000f4240, 0x00000007 )   # 20 cycles
  TEST_RR_OP( 79, divu, 0x00022e09, 0x000f4240, 0x00000007 )   # 20 cycles
  TEST_RR_OP( 80, rem , 0x00000001, 0x000f4240, 0x00000007 )   # 20 cycles
  TEST_RR_OP( 81, remu, 0x00000001, 0x000f4240, 0x00000007 )   # 20 cycles
  # k=31: 0xffffffff, 0x00000002
  TEST_RR_OP( 82, div , 0x00000000, 0xffffffff, 0x00000002 )   # 1 cycles
  TEST_RR_OP( 83, divu, 0x7fffffff, 0xffffffff, 0x00000002 )   # 33 cycles
  TEST_RR_OP( 84, rem , 0xffffffff, 0xffffffff, 0x00000002 )   # 1 cycles
  TEST_RR_OP( 85, remu, 0x00000001, 0xffffffff, 0x00000002 )   # 33 cycles
  # k=31 unsigned / fast signed: 0xffffffff, 0x00000003
  TEST_RR_OP( 86, div , 0x00000000, 0xffffffff, 0x00000003 )   # 1 cycles
  TEST_RR_OP( 87, divu, 0x55555555, 0xffffffff, 0x00000003 )   # 33 cycles
  TEST_RR_OP( 88, rem , 0xffffffff, 0xffffffff, 0x00000003 )   # 1 cycles
  TEST_RR_OP( 89, remu, 0x00000000, 0xffffffff, 0x00000003 )   # 33 cycles
  # k=30: 0x7fffffff, 0x00000002
  TEST_RR_OP( 90, div , 0x3fffffff, 0x7fffffff, 0x00000002 )   # 32 cycles
  TEST_RR_OP( 91, divu, 0x3fffffff, 0x7fffffff, 0x00000002 )   # 32 cycles
  TEST_RR_OP( 92, rem , 0x00000001, 0x7fffffff, 0x00000002 )   # 32 cycles
  TEST_RR_OP( 93, remu, 0x00000001, 0x7fffffff, 0x00000002 )   # 32 cycles
  # most negative / 2: 0x80000000, 0x00000002
  TEST_RR_OP( 94, div , 0xc0000000, 0x80000000, 0x00000002 )   # 33 cycles
  TEST_RR_OP( 95, divu, 0x40000000, 0x80000000, 0x00000002 )   # 33 cycles
  TEST_RR_OP( 96, rem , 0x00000000, 0x80000000, 0x00000002 )   # 33 cycles
  TEST_RR_OP( 97, remu, 0x00000000, 0x80000000, 0x00000002 )   # 33 cycles
  # k=30 signed: 0x80000001, 0xfffffffe
  TEST_RR_OP( 98, div , 0x3fffffff, 0x80000001, 0xfffffffe )   # 32 cycles
  TEST_RR_OP( 99, divu, 0x00000000, 0x80000001, 0xfffffffe )   # 1 cycles
  TEST_RR_OP( 100, rem , 0xffffffff, 0x80000001, 0xfffffffe )   # 32 cycles
  TEST_RR_OP( 101, remu, 0x80000001, 0x80000001, 0xfffffffe )   # 1 cycles
  # -123 / -10: 0xffffff85, 0xfffffff6
  TEST_RR_OP( 102, div , 0x0000000c, 0xffffff85, 0xfffffff6 )   # 6 cycles
  TEST_RR_OP( 103, divu, 0x00000000, 0xffffff85, 0xfffffff6 )   # 1 cycles
  TEST_RR_OP( 104, rem , 0xfffffffd, 0xffffff85, 0xfffffff6 )   # 6 cycles
  TEST_RR_OP( 105, remu, 0xffffff85, 0xffffff85, 0xfffffff6 )   # 1 cycles
  # 123 / -10: 0x0000007b, 0xfffffff6
  TEST_RR_OP( 106, div , 0xfffffff4, 0x0000007b, 0xfffffff6 )   # 6 cycles
  TEST_RR_OP( 107, divu, 0x00000000, 0x0000007b, 0xfffffff6 )   # 1 cycles
  TEST_RR_OP( 108, rem , 0x00000003, 0x0000007b, 0xfffffff6 )   # 6 cycles
  TEST_RR_OP( 109, remu, 0x0000007b, 0x0000007b, 0xfffffff6 )   # 1 cycles
  # -123 / 10: 0xffffff85, 0x0000000a
  TEST_RR_OP( 110, div , 0xfffffff4, 0xffffff85, 0x0000000a )   # 6 cycles
  TEST_RR_OP( 111, divu, 0x1999998d, 0xffffff85, 0x0000000a )   # 31 cycles
  TEST_RR_OP( 112, rem , 0xfffffffd, 0xffffff85, 0x0000000a )   # 6 cycles
  TEST_RR_OP( 113, remu, 0x00000003, 0xffffff85, 0x0000000a )   # 31 cycles
  # powers of two: 0x40000000, 0x00008000
  TEST_RR_OP( 114, div , 0x00008000, 0x40000000, 0x00008000 )   # 18 cycles
  TEST_RR_OP( 115, divu, 0x00008000, 0x40000000, 0x00008000 )   # 18 cycles
  TEST_RR_OP( 116, rem , 0x00000000, 0x40000000, 0x00008000 )   # 18 cycles
  TEST_RR_OP( 117, remu, 0x00000000, 0x40000000, 0x00008000 )   # 18 cycles
  # mixed: 0xdeadbeef, 0x00001234
  TEST_RR_OP( 118, div , 0xfffe2b63, 0xdeadbeef, 0x00001234 )   # 20 cycles
  TEST_RR_OP( 119, divu, 0x000c3ba5, 0xdeadbeef, 0x00001234 )   # 22 cycles
  TEST_RR_OP( 120, rem , 0xfffff8d3, 0xdeadbeef, 0x00001234 )   # 20 cycles
  TEST_RR_OP( 121, remu, 0x0000076b, 0xdeadbeef, 0x00001234 )   # 22 cycles
  # k=1 large: 0xdeadbeef, 0xdeadbeee
  TEST_RR_OP( 122, div , 0x00000000, 0xdeadbeef, 0xdeadbeee )   # 1 cycles
  TEST_RR_OP( 123, divu, 0x00000001, 0xdeadbeef, 0xdeadbeee )   # 3 cycles
  TEST_RR_OP( 124, rem , 0xdeadbeef, 0xdeadbeef, 0xdeadbeee )   # 1 cycles
  TEST_RR_OP( 125, remu, 0x00000001, 0xdeadbeef, 0xdeadbeee )   # 3 cycles

  TEST_RR_DEST_BYPASS( 126, 0, div, 0x00003039, 0x00003039, 0x00000001 )
  TEST_RR_DEST_BYPASS( 127, 1, div, 0x00003039, 0x00003039, 0x00000001 )
  TEST_RR_DEST_BYPASS( 128, 2, div, 0x00003039, 0x00003039, 0x00000001 )
  TEST_RR_SRC12_BYPASS( 129, 0, 0, div, 0x00003039, 0x00003039, 0x00000001 )
  TEST_RR_SRC21_BYPASS( 130, 0, 0, div, 0x00003039, 0x00003039, 0x00000001 )
  TEST_RR_SRC12_BYPASS( 131, 0, 1, div, 0x00003039, 0x00003039, 0x00000001 )
  TEST_RR_SRC21_BYPASS( 132, 0, 1, div, 0x00003039, 0x00003039, 0x00000001 )
  TEST_RR_SRC12_BYPASS( 133, 1, 0, div, 0x00003039, 0x00003039, 0x00000001 )
  TEST_RR_SRC21_BYPASS( 134, 1, 0, div, 0x00003039, 0x00003039, 0x00000001 )
  TEST_RR_SRC12_BYPASS( 135, 0, 2, div, 0x00003039, 0x00003039, 0x00000001 )
  TEST_RR_SRC21_BYPASS( 136, 0, 2, div, 0x00003039, 0x00003039, 0x00000001 )
  TEST_RR_SRC12_BYPASS( 137, 2, 0, div, 0x00003039, 0x00003039, 0x00000001 )
  TEST_RR_SRC21_BYPASS( 138, 2, 0, div, 0x00003039, 0x00003039, 0x00000001 )
  TEST_RR_SRC12_BYPASS( 139, 1, 1, div, 0x00003039, 0x00003039, 0x00000001 )
  TEST_RR_SRC21_BYPASS( 140, 1, 1, div, 0x00003039, 0x00003039, 0x00000001 )
  TEST_RR_DEST_BYPASS( 141, 0, rem, 0x00000003, 0x00000003, 0x00000064 )
  TEST_RR_DEST_BYPASS( 142, 1, rem, 0x00000003, 0x00000003, 0x00000064 )
  TEST_RR_DEST_BYPASS( 143, 2, rem, 0x00000003, 0x00000003, 0x00000064 )
  TEST_RR_SRC12_BYPASS( 144, 0, 0, rem, 0x00000003, 0x00000003, 0x00000064 )
  TEST_RR_SRC21_BYPASS( 145, 0, 0, rem, 0x00000003, 0x00000003, 0x00000064 )
  TEST_RR_SRC12_BYPASS( 146, 0, 1, rem, 0x00000003, 0x00000003, 0x00000064 )
  TEST_RR_SRC21_BYPASS( 147, 0, 1, rem, 0x00000003, 0x00000003, 0x00000064 )
  TEST_RR_SRC12_BYPASS( 148, 1, 0, rem, 0x00000003, 0x00000003, 0x00000064 )
  TEST_RR_SRC21_BYPASS( 149, 1, 0, rem, 0x00000003, 0x00000003, 0x00000064 )
  TEST_RR_SRC12_BYPASS( 150, 0, 2, rem, 0x00000003, 0x00000003, 0x00000064 )
  TEST_RR_SRC21_BYPASS( 151, 0, 2, rem, 0x00000003, 0x00000003, 0x00000064 )
  TEST_RR_SRC12_BYPASS( 152, 2, 0, rem, 0x00000003, 0x00000003, 0x00000064 )
  TEST_RR_SRC21_BYPASS( 153, 2, 0, rem, 0x00000003, 0x00000003, 0x00000064 )
  TEST_RR_SRC12_BYPASS( 154, 1, 1, rem, 0x00000003, 0x00000003, 0x00000064 )
  TEST_RR_SRC21_BYPASS( 155, 1, 1, rem, 0x00000003, 0x00000003, 0x00000064 )
  TEST_RR_DEST_BYPASS( 156, 0, divu, 0xffffffff, 0x00000007, 0x00000000 )
  TEST_RR_DEST_BYPASS( 157, 1, divu, 0xffffffff, 0x00000007, 0x00000000 )
  TEST_RR_DEST_BYPASS( 158, 2, divu, 0xffffffff, 0x00000007, 0x00000000 )
  TEST_RR_SRC12_BYPASS( 159, 0, 0, divu, 0xffffffff, 0x00000007, 0x00000000 )
  TEST_RR_SRC21_BYPASS( 160, 0, 0, divu, 0xffffffff, 0x00000007, 0x00000000 )
  TEST_RR_SRC12_BYPASS( 161, 0, 1, divu, 0xffffffff, 0x00000007, 0x00000000 )
  TEST_RR_SRC21_BYPASS( 162, 0, 1, divu, 0xffffffff, 0x00000007, 0x00000000 )
  TEST_RR_SRC12_BYPASS( 163, 1, 0, divu, 0xffffffff, 0x00000007, 0x00000000 )
  TEST_RR_SRC21_BYPASS( 164, 1, 0, divu, 0xffffffff, 0x00000007, 0x00000000 )
  TEST_RR_SRC12_BYPASS( 165, 0, 2, divu, 0xffffffff, 0x00000007, 0x00000000 )
  TEST_RR_SRC21_BYPASS( 166, 0, 2, divu, 0xffffffff, 0x00000007, 0x00000000 )
  TEST_RR_SRC12_BYPASS( 167, 2, 0, divu, 0xffffffff, 0x00000007, 0x00000000 )
  TEST_RR_SRC21_BYPASS( 168, 2, 0, divu, 0xffffffff, 0x00000007, 0x00000000 )
  TEST_RR_SRC12_BYPASS( 169, 1, 1, divu, 0xffffffff, 0x00000007, 0x00000000 )
  TEST_RR_SRC21_BYPASS( 170, 1, 1, divu, 0xffffffff, 0x00000007, 0x00000000 )
  TEST_RR_DEST_BYPASS( 171, 0, div, 0x0000000a, 0x00000064, 0x0000000a )
  TEST_RR_DEST_BYPASS( 172, 1, div, 0x0000000a, 0x00000064, 0x0000000a )
  TEST_RR_DEST_BYPASS( 173, 2, div, 0x0000000a, 0x00000064, 0x0000000a )
  TEST_RR_SRC12_BYPASS( 174, 0, 0, div, 0x0000000a, 0x00000064, 0x0000000a )
  TEST_RR_SRC21_BYPASS( 175, 0, 0, div, 0x0000000a, 0x00000064, 0x0000000a )
  TEST_RR_SRC12_BYPASS( 176, 0, 1, div, 0x0000000a, 0x00000064, 0x0000000a )
  TEST_RR_SRC21_BYPASS( 177, 0, 1, div, 0x0000000a, 0x00000064, 0x0000000a )
  TEST_RR_SRC12_BYPASS( 178, 1, 0, div, 0x0000000a, 0x00000064, 0x0000000a )
  TEST_RR_SRC21_BYPASS( 179, 1, 0, div, 0x0000000a, 0x00000064, 0x0000000a )
  TEST_RR_SRC12_BYPASS( 180, 0, 2, div, 0x0000000a, 0x00000064, 0x0000000a )
  TEST_RR_SRC21_BYPASS( 181, 0, 2, div, 0x0000000a, 0x00000064, 0x0000000a )
  TEST_RR_SRC12_BYPASS( 182, 2, 0, div, 0x0000000a, 0x00000064, 0x0000000a )
  TEST_RR_SRC21_BYPASS( 183, 2, 0, div, 0x0000000a, 0x00000064, 0x0000000a )
  TEST_RR_SRC12_BYPASS( 184, 1, 1, div, 0x0000000a, 0x00000064, 0x0000000a )
  TEST_RR_SRC21_BYPASS( 185, 1, 1, div, 0x0000000a, 0x00000064, 0x0000000a )
  TEST_RR_DEST_BYPASS( 186, 0, remu, 0x00000000, 0xffffffff, 0x00000003 )
  TEST_RR_DEST_BYPASS( 187, 1, remu, 0x00000000, 0xffffffff, 0x00000003 )
  TEST_RR_DEST_BYPASS( 188, 2, remu, 0x00000000, 0xffffffff, 0x00000003 )
  TEST_RR_SRC12_BYPASS( 189, 0, 0, remu, 0x00000000, 0xffffffff, 0x00000003 )
  TEST_RR_SRC21_BYPASS( 190, 0, 0, remu, 0x00000000, 0xffffffff, 0x00000003 )
  TEST_RR_SRC12_BYPASS( 191, 0, 1, remu, 0x00000000, 0xffffffff, 0x00000003 )
  TEST_RR_SRC21_BYPASS( 192, 0, 1, remu, 0x00000000, 0xffffffff, 0x00000003 )
  TEST_RR_SRC12_BYPASS( 193, 1, 0, remu, 0x00000000, 0xffffffff, 0x00000003 )
  TEST_RR_SRC21_BYPASS( 194, 1, 0, remu, 0x00000000, 0xffffffff, 0x00000003 )
  TEST_RR_SRC12_BYPASS( 195, 0, 2, remu, 0x00000000, 0xffffffff, 0x00000003 )
  TEST_RR_SRC21_BYPASS( 196, 0, 2, remu, 0x00000000, 0xffffffff, 0x00000003 )
  TEST_RR_SRC12_BYPASS( 197, 2, 0, remu, 0x00000000, 0xffffffff, 0x00000003 )
  TEST_RR_SRC21_BYPASS( 198, 2, 0, remu, 0x00000000, 0xffffffff, 0x00000003 )
  TEST_RR_SRC12_BYPASS( 199, 1, 1, remu, 0x00000000, 0xffffffff, 0x00000003 )
  TEST_RR_SRC21_BYPASS( 200, 1, 1, remu, 0x00000000, 0xffffffff, 0x00000003 )

  # fast divide straight after a slow one, using its result
  li TESTNUM, 201
  li t0, 1000
  li t1, 9
  divu t2, t0, t1       # 111, slow (k = 7)
  divu t3, t2, t0       # 111 / 1000 = 0, fast
  remu t4, t2, t0       # 111, fast
  div  t5, t4, t1       # 12, slow
  rem  t6, t5, x0       # 12 rem 0 = 12, fast
  bne t3, x0, fail
  li a0, 111
  bne t4, a0, fail
  li a0, 12
  bne t6, a0, fail

  # chain of fast divides feeding each other
  li TESTNUM, 202
  li t0, -77
  li t1, 1
  div t2, t0, t1        # -77
  div t2, t2, t1        # -77
  divu t3, t1, t2       # 1 / 0xffffffb3 = 0
  rem t4, t2, t1        # 0
  div t5, t2, x0        # -1
  add t6, t3, t4
  add t6, t6, t5        # -1
  li a0, -1
  bne t6, a0, fail
  li a0, -77
  bne t2, a0, fail

  # fast and slow divides whose operands come from loads (load-use stall)
  li TESTNUM, 203
  la s0, tdata
  lw t0, 0(s0)          # 1000
  div t2, t0, t0        # 1, slow (k = 1)
  lw t1, 4(s0)          # -9
  div t3, t1, t0        # 0, fast
  rem t4, t1, t0        # -9, fast
  lw t5, 8(s0)          # 0
  rem t6, t0, t5        # 1000 rem 0 = 1000, fast
  li a0, 1
  bne t2, a0, fail
  bne t3, x0, fail
  li a0, -9
  bne t4, a0, fail
  li a0, 1000
  bne t6, a0, fail

  # a fast divide whose result is the target of a jalr, and as a store value
  li TESTNUM, 204
  la t0, 1f
  li t1, 1
  divu t2, t0, t1
  jalr x0, 0(t2)
  j fail
1:
  li t0, 0x5a5a
  li t1, 0x10000
  remu t2, t0, t1      # fast (a < b)
  sw t2, 12(s0)
  lw t3, 12(s0)
  bne t3, t0, fail

  TEST_PASSFAIL

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN
  TEST_DATA
tdata:
  .word 1000, -9, 0, 0
RVTEST_DATA_END
