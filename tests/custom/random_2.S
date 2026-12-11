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
  add t2, a2, t2
  slt a2, a5, t4
  lb a3, 188(s0)
  lui a2, 741945
  xori t2, a3, 1731
  lh a4, 70(s0)
  jal a5, L1
  lb a4, 89(s0)
  lbu a4, 124(s0)
L1:
  lhu t2, 224(s0)
  jal a1, L2
  sltiu a5, a5, 1283
  andi a4, a5, 955
L2:
  csrrw t3, mscratch, t1
  sh t0, 232(s0)
  sb t1, 15(s0)
  lw a1, 116(s0)
  lw a5, 68(s0)
  bne a0, t0, L3
  csrrw t0, mscratch, t0
  andi a0, t4, -1856
L3:
  sub t0, t0, t0
  andi t2, t2, -2033
  addi a0, t2, -1751
  sltu t4, t1, a1
  addi a1, a4, -1674
  jal a3, L4
  slli t1, t4, 20
L4:
  beq a4, t2, L5
  lb a4, 131(s0)
  ori a1, a1, 1390
  lbu t2, 171(s0)
L5:
  add t2, t2, t2
  or a5, t0, a0
  sra t1, a1, t1
  lbu t3, 181(s0)
  sltiu a3, a1, -2009
  srl a3, t2, t1
  slli a0, t1, 6
  or t1, a0, t0
  lui a4, 951808
  sltiu a3, a0, -327
  sh a3, 130(s0)
  sltu t0, a3, a5
  lw t4, 244(s0)
  slti t1, t3, 954
  sll a1, t0, t4
  addi a1, a0, -1920
  sw a3, 248(s0)
  srai t3, t1, 0
  sll a1, t1, a0
  sw t1, 188(s0)
  xori t2, a2, 1188
  blt t1, t1, L6
  lhu t4, 100(s0)
L6:
  csrrw t1, mscratch, t0
  lb t0, 185(s0)
  sh a2, 244(s0)
  srli a1, a4, 30
  sb a3, 238(s0)
  srai a1, a3, 14
  sltu a1, a5, a3
  lw t3, 48(s0)
  and a5, t2, a3
  beq t4, t4, L7
  xor a3, a0, t4
L7:
  blt a4, t2, L8
  and a5, a3, t1
  andi a5, a1, -659
  csrrw a4, mscratch, a0
L8:
  ori t3, t2, 1774
  addi t3, a3, -570
  addi a4, a1, 1269
  srl t4, a4, a2
  csrrw a2, mscratch, t4
  or a5, t3, a0
  sltiu a3, t4, -1953
  slti a4, t4, -595
  sw a3, 108(s0)
  sb a3, 231(s0)
  sub a3, a5, a0
  sltu t3, a0, a4
  sw t0, 220(s0)
  srai t3, t2, 29
  sw a2, 0(s0)
  jal a5, L9
  sh t4, 236(s0)
L9:
  ori a5, a4, -1823
  csrr t3, mscratch
  sw a3, 128(s0)
  lh t0, 40(s0)
  srli t4, a1, 9
  slt a4, t0, a2
  srl t3, a4, a0
  blt a4, t4, L10
  srai a1, t1, 16
L10:
  blt a2, t4, L11
  lb a5, 215(s0)
  csrrw a5, mscratch, t4
L11:
  sltu a5, t2, a5
  lhu t0, 58(s0)
  csrrw a5, mscratch, a0
  lui t0, 234698
  srl a2, a0, a2
  ori a4, a2, -685
  srli a4, t2, 28
  csrr a0, mscratch
  jal a2, L12
  or a4, a0, t4
L12:
  bne a2, t2, L13
  slt t4, a3, a3
L13:
  sb a2, 71(s0)
  bltu a5, t3, L14
  sh a3, 192(s0)
  sb t4, 192(s0)
  csrr a1, mscratch
L14:
  lui t4, 152398
  xori a4, t2, 64
  csrrw a2, mscratch, a4
  slli a2, a3, 8
  csrr t1, mscratch
  ori t1, t4, 1527
  sll a0, t3, a3
  lui a4, 315786
  andi a4, t1, -884
  sh a1, 36(s0)
  ori t1, a2, -512
  or t3, t0, a2
  csrrw t4, mscratch, t3
  and t2, t1, a3
  ori t2, a2, -1095
  sltiu t3, a3, -183
  csrr a3, mscratch
  sh t3, 222(s0)
  slti t3, t1, 2012
  csrr a4, mscratch
  srl a5, a4, t0
  bge t3, t2, L15
  csrrw t4, mscratch, a5
L15:
  jal t1, L16
  sltiu t0, a1, -1180
  lh t2, 6(s0)
L16:
  sub a2, t4, a4
  sra a0, t1, a4
  add t2, a5, a5
  or a5, t0, a5
  slti a0, t2, 995
  slli a5, t1, 15
  or t0, t3, a0
  lhu t3, 164(s0)
  bgeu a5, a5, L17
  sub t2, t4, a0
  or a1, a2, a3
  and a3, a2, a1
L17:
  sb t1, 121(s0)
  slt a4, a1, a0
  andi a5, t4, -1197
  slt a0, a0, a0
  addi t4, t2, -1856
  sb a4, 138(s0)
  or t2, t3, a2
  or t1, t2, t4
  lh t1, 250(s0)
  lb t4, 74(s0)
  csrrw t2, mscratch, a2
  sh a5, 144(s0)
  srl t4, t0, a4
  sub t4, a1, t0
  sll a1, a5, a3
  lh a3, 196(s0)
  and a4, a4, a2
  slti a1, t3, -485
  lb a0, 193(s0)
  srai a2, a1, 4
  sltu t4, a4, a0
  sb t4, 147(s0)
  bgeu a1, a0, L18
  csrrw a1, mscratch, t1
  add a0, a2, t0
  ori t4, a2, 1561
L18:
  sra t0, a1, t3
  lh t2, 40(s0)
  lb t1, 162(s0)
  lhu t4, 20(s0)
  slli t2, t3, 19
  bne a0, t3, L19
  csrrw a2, mscratch, t3
  lb a5, 104(s0)
  or a5, t0, a1
L19:
  lh t3, 186(s0)
  xori t1, a4, 1161
  xori a1, a0, -77
  slt a5, t1, t3
  csrrw t4, mscratch, t0
  srl a3, a0, a5
  sll a5, a2, a5
  csrrw a4, mscratch, t3
  sra a0, a1, t0
  add t2, t4, t2
  or a5, t0, t3
  xor t1, t4, a5
  lui t4, 286031
  andi t0, a1, 149
  srai a2, a2, 6
  lw t3, 176(s0)
  sltiu a1, a4, 270
  slli t0, t0, 21
  sltiu t0, a2, -1633
  beq a5, a5, L20
  sh a3, 60(s0)
  sw t3, 20(s0)
  sll t4, t2, a1
L20:
  add a0, t3, a0
  ori t1, t3, -1495
  slt a0, t1, t0
  lw a5, 140(s0)
  lh t0, 134(s0)
  srai a3, a3, 8
  and a4, a2, t0
  csrr t3, mscratch
  sra a3, t3, t4
  xori t3, t2, 827
  xor t2, t2, t4
  sltiu a1, a4, 1802
  srli a3, a1, 14
  sltiu t0, a3, -1820
  addi a5, a4, 95
  lh a4, 182(s0)
  srai t3, a4, 15
  lbu t2, 117(s0)
  sll a3, t1, a5
  lh t4, 168(s0)
  csrrw t1, mscratch, a3
  lbu a5, 116(s0)
  srl a4, t3, a2
  jal a5, L21
  or t4, t4, t2
  xori t2, a3, 114
L21:
  jal t3, L22
  xor t4, a2, t4
  sltu t0, a0, a4
L22:
  add a2, a2, t3
  xori t2, a2, -1389
  lui a4, 843772
  lh a4, 226(s0)
  add a2, t0, a1
  srai t0, t0, 21
  sltiu t3, t0, 1901
  lbu a0, 57(s0)
  sh t2, 84(s0)
  xori t3, t3, 1931
  srli t1, a5, 13
  lh a2, 216(s0)
  andi a0, a5, -206
  sra a0, a3, a1
  lbu t2, 0(s0)
  xori a2, t4, -575
  lbu t2, 216(s0)
  slli t2, a0, 13
  sub a4, t4, a0
  sh a3, 156(s0)
  beq a2, t1, L23
  sll a4, a3, t1
  sra t2, t2, a4
L23:
  jal t4, L24
  sra a5, t1, a5
L24:
  sh a1, 234(s0)
  slt a0, t1, a3
  jal t2, L25
  slli t0, a2, 29
  sw a0, 176(s0)
L25:
  lw a0, 76(s0)
  sw t0, 164(s0)
  sub a2, t1, a5
  sb t3, 34(s0)
  xori a0, a1, -1882
  sh t4, 38(s0)
  sb t0, 35(s0)
  csrr a4, mscratch
  csrr t4, mscratch
  sltiu a1, a1, -1527
  bne t1, t0, L26
  csrrw a2, mscratch, t2
L26:
  csrrw t3, mscratch, t4
  bltu t2, t1, L27
  lh a2, 252(s0)
L27:
  and t4, a3, a0
  sltiu t0, a2, 1467
  jal t4, L28
  csrrw a5, mscratch, t1
  lw t2, 192(s0)
L28:
  or t4, a1, t3
  lui t1, 180579
  srai t3, t2, 12
  lbu t4, 181(s0)
  sll t2, a5, a0
  sra t4, a3, a4
  or t0, a2, t1
  slti t1, a1, 845
  lhu a3, 58(s0)
  RVTEST_PASS
  TEST_PASSFAIL
RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN
  TEST_DATA
  .align 4
scratch:
  .word 0x0b20853c
  .word 0x23cb6d83
  .word 0x2ad792c4
  .word 0xf5b665c7
  .word 0x217a0e9c
  .word 0xeeac1c4f
  .word 0xba6f87d7
  .word 0xd4b26c71
  .word 0xf0af5381
  .word 0x2bea7a08
  .word 0x64510387
  .word 0x26a86f4f
  .word 0xfe3ab67b
  .word 0x1ab59e90
  .word 0xa5185dff
  .word 0x4ceb1d22
  .word 0xc38dca49
  .word 0x6d1e5805
  .word 0x76a9abc7
  .word 0x01e4cd9d
  .word 0x1c48486f
  .word 0x6c10554e
  .word 0x00605189
  .word 0xb071be2d
  .word 0x18926fdd
  .word 0xd57efb05
  .word 0x08686952
  .word 0x309b4772
  .word 0x6f132ba0
  .word 0x00768445
  .word 0x315441d7
  .word 0xcb81daee
  .word 0xdb66d4ae
  .word 0x6153559e
  .word 0xd18ea87f
  .word 0x504eca84
  .word 0xd8f5d0cb
  .word 0x27964ddf
  .word 0x2ca48722
  .word 0x44b42865
  .word 0xda6a0f02
  .word 0x4429a40d
  .word 0xcf50d3d8
  .word 0x41c51766
  .word 0x91cfb242
  .word 0x3b99d60c
  .word 0xf70c55df
  .word 0x8478838b
  .word 0xf2560d0a
  .word 0xd0306503
  .word 0x4f35de4f
  .word 0x4f19272b
  .word 0x9020139d
  .word 0x6a94b339
  .word 0x7f9a303b
  .word 0x7bcaf976
  .word 0xdd346e90
  .word 0xd7a00eda
  .word 0x62e61ad4
  .word 0xc4386dfc
  .word 0x4b6862b9
  .word 0xfc430932
  .word 0x64be9726
  .word 0x2c56a0ee
RVTEST_DATA_END

