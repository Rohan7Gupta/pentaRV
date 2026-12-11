#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV32M
RVTEST_CODE_BEGIN
  la s0, scratch
  li t0, -1904597345
  li t1, -1782961187
  li t2, 1440956708
  li a0, -824047624
  li a1, 455026734
  li a2, 458709969
  li a3, 1930138874
  li a4, -2029608891
  li a5, -515331985
  li t3, 110607312
  li t4, 259890040
  divu t2, t2, a5
  srai a5, t2, 28
  sh t3, 90(s0)
  xori t2, a3, 1731
  lhu a4, 128(s0)
  srai a4, a4, 22
  lb a4, 168(s0)
  and t3, a1, a4
  sltiu a5, a5, 1283
  slti a2, t4, -1431
  sw a0, 52(s0)
  xor t3, a0, t4
  mulhsu a1, a0, a0
  mul t0, a2, a2
  sub t1, t1, t0
  sll a1, t2, t2
  sw a3, 20(s0)
  sw t0, 176(s0)
  csrrw t1, mscratch, a1
  remu a5, t3, t0
  jal t3, L1
  srai t4, a2, 6
L1:
  and a5, t3, a3
  srli a1, a1, 26
  lh t4, 14(s0)
  mulhsu t1, a4, t4
  add a0, a0, a4
  mulhu t3, t3, a2
  slt t0, t2, t0
  slti t1, a0, -1214
  or t1, a0, t0
  lui a1, 796923
  or a3, a3, a5
  srl a5, t3, t2
  jal a4, L2
  sub t3, a2, a1
  lhu t0, 222(s0)
L2:
  div a0, t4, t0
  remu a4, a0, t3
  mul a2, a1, t1
  sub t3, a2, a3
  divu a3, t1, a1
  divu t4, a3, a0
  remu t0, a4, a1
  ori a1, a4, 1864
  sh a4, 214(s0)
  lh a4, 152(s0)
  sub t3, t3, t1
  slt t2, a3, t1
  sb t4, 9(s0)
  or t4, t4, a2
  addi t2, a5, 1423
  slt a1, t2, t2
  srli a2, t3, 9
  srai a3, t2, 25
  srli a1, a3, 30
  sltiu t4, t1, -205
  lui t4, 802277
  csrr t0, mscratch
  xori t4, t2, -1275
  sltu t3, a3, a0
  mulhu a1, t3, t3
  and t0, t3, t4
  slti t2, a4, -369
  csrr a2, mscratch
  sub t3, a4, t4
  jal a5, L3
  divu t2, a3, a1
  lh t0, 40(s0)
L3:
  srai a1, t2, 0
  add a2, t0, a5
  bne t4, a1, L4
  lbu a1, 19(s0)
  sll t4, a1, t4
L4:
  lw a5, 104(s0)
  andi a5, t4, -1318
  xori a5, a0, 225
  rem a2, a0, a2
  ori t2, a4, 1572
  bne a4, t4, L5
  csrrw t1, mscratch, a0
L5:
  srli t2, a2, 8
  sb t4, 96(s0)
  ori a1, t3, 577
  sb t4, 192(s0)
  csrr a5, mscratch
  lhu a1, 100(s0)
  srli a4, a4, 5
  bge t2, t0, L6
  sltiu t4, a3, -1980
L6:
  lui t3, 817702
  lui t2, 754600
  addi t2, a0, 666
  xor t1, a2, a0
  sltu t0, a2, a2
  lh t2, 216(s0)
  xor t2, a2, a5
  rem a0, t0, a3
  sh a5, 214(s0)
  remu a3, a4, t2
  addi t1, a4, -998
  slt t2, t1, a3
  addi a1, t1, 824
  rem t4, t1, a2
  csrr t0, mscratch
  beq a4, t2, L7
  slt t0, t0, a0
  divu t4, a5, a0
  and a5, t1, a0
L7:
  add t3, a0, t4
  xori a5, a5, -713
  slli t4, a0, 11
  xori t2, a3, -980
  addi a5, t1, 1825
  sra a1, a0, a3
  sb t1, 7(s0)
  lh a0, 100(s0)
  lw a1, 240(s0)
  lui a0, 302968
  mulhu t1, t2, t4
  lw t4, 236(s0)
  lh a2, 178(s0)
  bltu t3, t1, L8
  csrrw t0, mscratch, a4
  xor t0, a0, a3
L8:
  xori t3, a5, -401
  mulhsu a4, a4, a2
  slti a0, t3, 1852
  slti a2, a1, -1469
  sra a0, t3, t4
  lhu a0, 136(s0)
  beq t0, a0, L9
  sll a4, t1, a3
  srli t3, t3, 8
L9:
  srl t1, t4, t3
  addi a4, a4, -102
  or a0, t3, a2
  lbu a3, 60(s0)
  lhu t4, 62(s0)
  srl a3, t1, a4
  xori a1, a0, -77
  sub t3, a5, t4
  srl a3, a0, a5
  sll a5, a4, t3
  or a1, t0, t0
  mulhsu a0, a2, a0
  lui t4, 619314
  mulh t4, t4, t2
  div a5, t4, a1
  srli a2, t4, 6
  divu a2, t4, a1
  sb t3, 247(s0)
  rem t4, t0, a2
  lw t4, 36(s0)
  lb a3, 107(s0)
  sltu t0, t0, t3
  sh t4, 46(s0)
  add a0, t3, a0
  addi t3, t1, -61
  add a3, t1, a5
  bne t0, a5, L10
  csrr a3, mscratch
  rem t2, a4, a2
  and a5, a4, a3
L10:
  lb t2, 126(s0)
  divu t2, t0, a1
  sb a3, 145(s0)
  lb a4, 48(s0)
  andi a2, t4, -1791
  beq a3, a1, L11
  csrr t3, mscratch
L11:
  sra a4, a2, a5
  bgeu a0, a5, L12
  sll a3, t1, a5
  lb t1, 110(s0)
  lb t1, 246(s0)
L12:
  sh t3, 240(s0)
  sh a5, 88(s0)
  and a3, a4, a4
  sw a3, 132(s0)
  jal a3, L13
  lhu t4, 80(s0)
  lw a0, 232(s0)
L13:
  divu a2, t3, a2
  sh t1, 134(s0)
  lh a4, 226(s0)
  mul a1, a4, t2
  divu a3, a4, t4
  bge t4, t3, L14
  and a2, a1, a3
L14:
  lb a1, 21(s0)
  slli a2, a2, 11
  bgeu t3, a0, L15
  lhu t3, 52(s0)
L15:
  srli a4, a2, 11
  lbu t2, 216(s0)
  mulhsu a0, a0, t0
  lh t2, 68(s0)
  addi a2, t1, 449
  srl t1, t1, a4
  sra t4, t1, a1
  sub a5, a1, a1
  jal a5, L16
  and t3, a1, a4
L16:
  jal a2, L17
  sw t3, 176(s0)
  lw a0, 76(s0)
L17:
  sh t1, 68(s0)
  slt t3, t2, a2
  or a1, a5, t0
  sw t1, 24(s0)
  srl t4, a2, a4
  lh t1, 0(s0)
  blt t2, a1, L18
  lh t1, 252(s0)
  csrrw a0, mscratch, a2
  csrr t4, mscratch
L18:
  sltiu t0, a2, 1467
  jal a2, L19
  mul t2, t4, a3
L19:
  or t4, a1, t3
  lui t1, 371828
  sub a5, a2, t2
  srli t4, a3, 29
  sll t1, a3, t0
  lhu a2, 140(s0)
  add t2, t2, t2
  csrrw t2, mscratch, a3
  div a3, a4, t0
  mulh t0, a0, a3
  srl a2, t2, t2
  xor t3, a0, a5
  csrrw t3, mscratch, a3
  srli a1, a3, 11
  lbu a4, 134(s0)
  slti t1, t3, -1984
  sltu a4, t1, a5
  lui a1, 330536
  csrr t1, mscratch
  sh t2, 248(s0)
  srli t2, t1, 19
  mulh a2, t4, t2
  add a3, a5, t0
  blt a0, t2, L20
  andi t3, a0, 41
  lh t0, 164(s0)
  lw t0, 248(s0)
L20:
  xor t4, t0, a4
  andi a2, a1, 1592
  xor t0, a2, t0
  xori t4, a4, -945
  addi t4, t2, -1602
  slti t3, t2, -1874
  sltu a5, a4, a3
  csrrw t3, mscratch, t3
  addi a0, t0, -1799
  sub t0, t4, t3
  xor t1, a3, t4
  jal t2, L21
  and t3, a3, a5
  csrrw t1, mscratch, a0
L21:
  mulhu t4, t2, t3
  mulh t3, a0, t4
  sub t4, a0, t4
  or t1, a2, a4
  lb a1, 0(s0)
  sltu a1, t4, a2
  xor t4, t0, a1
  csrr a5, mscratch
  lhu a1, 246(s0)
  jal t3, L22
  csrrw a5, mscratch, t2
  lbu t4, 33(s0)
L22:
  mulhsu a4, t0, t2
  slti t4, t2, 1499
  divu a1, a3, t2
  sll t0, t0, t0
  sra a5, a0, a0
  mul t1, a3, t1
  xori t4, a5, -1849
  sw t1, 100(s0)
  div a5, a5, a1
  and t3, a1, a0
  mul t0, t4, t1
  jal a4, L23
  add a0, a2, t4
  xor t1, t2, a0
L23:
  xor a4, t1, a1
  divu a3, a0, t3
  csrr a4, mscratch
  sltiu a2, t0, 1714
  or a5, a3, a5
  lw t4, 204(s0)
  xor a3, a0, t4
  bne a0, t1, L24
  srl a3, t3, t0
L24:
  mul t0, a0, t0
  blt a5, t2, L25
  slli a3, a5, 10
L25:
  add t4, a0, a1
  RVTEST_PASS
  TEST_PASSFAIL
RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN
  TEST_DATA
  .align 4
scratch:
  .word 0x0ed8a9e8
  .word 0xd1ee93e2
  .word 0x39a0b87f
  .word 0xf04e9ad0
  .word 0xd039d05c
  .word 0x370b74ba
  .word 0xaf5ed249
  .word 0x7b793115
  .word 0xe1a997fb
  .word 0x8613b181
  .word 0xbff703ce
  .word 0x7da56266
  .word 0x73a695f2
  .word 0xf5910f6d
  .word 0xc29a34d7
  .word 0xf338cd8a
  .word 0x042643b8
  .word 0x09dc829d
  .word 0x4f4d2954
  .word 0x6877cb54
  .word 0xd8662b24
  .word 0x87354472
  .word 0x9f9ee3d5
  .word 0xa6664e20
  .word 0xf1f283f7
  .word 0x87c3356d
  .word 0x3773189e
  .word 0xd1f68dbe
  .word 0x6ca8e3b9
  .word 0x193c0361
  .word 0x745b9fc4
  .word 0x76102737
  .word 0x86e7b795
  .word 0xd49445be
  .word 0xa890d1ee
  .word 0x2bb27a0c
  .word 0x8ec3ac3e
  .word 0x2c7527b2
  .word 0x4ca93884
  .word 0x9dd28504
  .word 0xf198bb24
  .word 0x2522b3a3
  .word 0xb76802c0
  .word 0x8b99b815
  .word 0xd9ff5778
  .word 0x1fd6becd
  .word 0x8431c2c3
  .word 0x2fd580b8
  .word 0x070c7afc
  .word 0x559259b4
  .word 0xb9e9da5f
  .word 0xc87998ca
  .word 0x0dfbb782
  .word 0x9c751cfa
  .word 0xbe74c74f
  .word 0x9bbb017e
  .word 0x45faf1e7
  .word 0xa0b4dfe0
  .word 0xceae962f
  .word 0x6591725a
  .word 0x52ea242f
  .word 0xf9e7462c
  .word 0x9977ff1c
  .word 0x98618870
RVTEST_DATA_END

