#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV32M
RVTEST_CODE_BEGIN
  la s0, scratch
  li t0, 1132903364
  li t1, -1051970500
  li t2, -216934237
  li a0, 651086875
  li a1, 1240057366
  li a2, -1744359796
  li a3, 1442100146
  li a4, -234560211
  li a5, 1912423074
  li t3, 1724117817
  li t4, -2016100644
  srl t4, a0, a3
  sh a4, 140(s0)
  or a4, a1, t0
  sltiu t1, t2, 380
  slt a3, a5, t4
  sra a5, a3, t3
  bgeu a3, a3, L1
  sll t1, a4, t4
  srai a3, a2, 31
  sh t3, 150(s0)
L1:
  lh a5, 58(s0)
  csrr a5, mscratch
  jal a3, L2
  csrrw a4, mscratch, a1
  lw a3, 64(s0)
L2:
  srli t0, a4, 23
  lbu a3, 124(s0)
  sw a5, 168(s0)
  mulhu t4, t2, a5
  lbu a1, 8(s0)
  beq t0, a4, L3
  sh t1, 204(s0)
L3:
  lw t2, 80(s0)
  xor t4, a1, a4
  sw t0, 156(s0)
  andi a1, t1, 28
  bne t3, a3, L4
  add t2, a4, a5
L4:
  lh t4, 204(s0)
  lbu t4, 7(s0)
  ori t4, t4, 1444
  or t0, a1, t1
  blt t2, a3, L5
  mul t3, a0, t3
  srai t3, a5, 2
  andi t3, t4, 1498
L5:
  lb a1, 129(s0)
  srli a1, t0, 10
  sltu t2, a2, a3
  srl a5, a2, t4
  lui a5, 492076
  mulhsu t2, t2, a5
  sltu a5, a1, a2
  mulhu t3, a4, t2
  lhu t0, 104(s0)
  and t2, a2, t1
  lb t1, 146(s0)
  lhu a2, 228(s0)
  sub a4, a1, t1
  sw t3, 4(s0)
  mul a0, a0, t3
  mulhsu t4, a0, t2
  rem a5, a1, a5
  sub a0, t4, a2
  div t3, a2, a4
  addi a2, t3, 1686
  sltu a5, a4, t4
  andi a1, a0, -30
  addi a4, t1, 728
  csrrw a1, mscratch, t0
  slti a1, a0, 690
  sltu t1, a0, a0
  sub a1, a5, t1
  mul a1, a2, a4
  slli a5, a2, 4
  slli t2, t2, 20
  slti a1, t2, -355
  add a2, t3, t4
  jal a0, L6
  add t4, a0, a1
L6:
  sh a3, 140(s0)
  slt a4, t0, a3
  bge t0, t4, L7
  divu t3, t2, t3
  xor a3, t3, a3
L7:
  remu t0, t2, a5
  xori t4, t4, -199
  sra a0, a3, a2
  lhu t4, 56(s0)
  divu t2, a5, a0
  slti a2, t2, 1759
  lbu a5, 146(s0)
  xori a0, t3, -1621
  srai a2, a3, 10
  lui a5, 189586
  sh t1, 244(s0)
  csrr t3, mscratch
  bgeu t1, a4, L8
  csrr a3, mscratch
L8:
  xori t2, t3, 1949
  rem t1, t4, a1
  slt t0, a0, a5
  mulhu a1, a0, t2
  xor a1, t3, a1
  bne a5, a2, L9
  mulhu t3, a3, a0
  mul t1, t3, t0
L9:
  lui t4, 286458
  xor a3, a5, t4
  addi t1, a4, 1634
  ori t4, t3, 1984
  srl a0, a5, t0
  csrr a5, mscratch
  sltu a5, a3, a1
  sb a5, 50(s0)
  rem t3, a3, a3
  sltiu t1, a4, -20
  lw a3, 76(s0)
  lhu t2, 196(s0)
  add a2, a1, a3
  bne a4, a1, L10
  xor a5, t1, t3
  sltiu a4, t0, -704
L10:
  srai t1, a3, 17
  lh a0, 226(s0)
  divu a4, a5, a5
  sb a5, 69(s0)
  xori a5, a3, -637
  srai a2, a0, 16
  csrrw t4, mscratch, t0
  bge a2, a3, L11
  sb t2, 222(s0)
L11:
  csrr t2, mscratch
  lbu t2, 35(s0)
  sh a2, 78(s0)
  sb a0, 183(s0)
  mulhu a3, a2, a4
  jal t0, L12
  mulhu t4, t0, a4
L12:
  sb a4, 87(s0)
  lbu t2, 24(s0)
  sra a3, t2, a0
  slt t3, a3, a0
  srli t3, t1, 13
  mul a4, a2, a3
  bne a3, t2, L13
  add a3, t2, t4
  lui a1, 272585
  xor t0, t0, a5
L13:
  add a1, t1, a3
  mulhsu a1, t4, a0
  lhu a1, 164(s0)
  lbu t3, 44(s0)
  slti t4, a5, -1550
  jal a5, L14
  sb t1, 182(s0)
L14:
  sub a1, t2, t1
  srl t0, t0, t4
  sra a5, a2, t1
  mul a4, t4, t2
  bge t0, a5, L15
  sub a1, t0, a3
  and a1, a3, t1
L15:
  bge a0, a5, L16
  slt a3, t3, a4
  sra a5, a5, t3
  sh t2, 50(s0)
L16:
  addi a3, a2, -1013
  divu a3, a1, a2
  sltiu a5, a5, -1978
  divu a2, t3, t1
  srli a2, a3, 5
  jal t2, L17
  lui a1, 514567
L17:
  sh t4, 94(s0)
  ori a5, a5, -674
  or t3, t2, t1
  sltu t0, t1, a5
  lh a1, 16(s0)
  lw t1, 108(s0)
  lb t0, 151(s0)
  sltiu a1, a0, -407
  lh a3, 114(s0)
  lh a4, 184(s0)
  xor a3, a0, t0
  sb a4, 19(s0)
  slti t3, a3, -1720
  addi a0, a1, -2003
  lui a5, 661760
  csrr t3, mscratch
  csrr a3, mscratch
  lui a5, 856268
  lb a1, 33(s0)
  srai t2, a1, 0
  csrr t3, mscratch
  xor t4, t4, t0
  beq a3, a1, L18
  sra a2, a3, a4
  sw a3, 72(s0)
L18:
  xor a2, t2, t3
  sh a1, 240(s0)
  srai a1, a3, 21
  sb a4, 243(s0)
  csrr t1, mscratch
  and a0, t0, t1
  sub a3, t4, t2
  mul a5, a0, a5
  mulh a5, t4, a3
  blt t4, a1, L19
  slli a0, t4, 5
L19:
  remu a1, t4, a5
  srai a4, t1, 9
  andi t2, a5, 62
  slti a1, a4, -290
  sh t1, 2(s0)
  sh a1, 14(s0)
  lui t1, 479325
  slli a3, t2, 8
  sltu t0, a5, t3
  srli a1, a4, 19
  sll t3, a4, a0
  andi t3, a4, -824
  and t4, a0, a2
  lw t2, 68(s0)
  lbu t0, 144(s0)
  mulhu a5, t3, t4
  beq t0, a1, L20
  xor t4, t4, a2
  srl t0, t1, a2
  mulhsu t4, t3, t0
L20:
  mulh a1, a2, a0
  mul t1, t2, a3
  sltiu a0, t1, 645
  sll t1, a2, t4
  div a3, t1, t4
  lb t3, 107(s0)
  lui a0, 634748
  mulh t2, a0, a0
  beq a1, a5, L21
  csrrw t2, mscratch, a3
  sw t4, 184(s0)
L21:
  lui a5, 63782
  lh t2, 18(s0)
  mulhu a4, a2, a2
  bge a4, a3, L22
  div t4, t4, t4
L22:
  mul t4, t2, a3
  sw a4, 12(s0)
  sh a1, 238(s0)
  xori t0, t1, 1808
  sb t0, 207(s0)
  mulhsu a5, a5, a2
  lbu t4, 91(s0)
  sw t3, 120(s0)
  and t1, t0, a2
  ori t4, t4, -1592
  lhu a1, 192(s0)
  sb a0, 162(s0)
  divu t4, t1, a5
  sra a2, t1, t3
  srl t4, t2, a3
  divu a2, t4, a0
  sh a2, 126(s0)
  lh a3, 112(s0)
  remu a1, t2, t2
  add t4, t1, t2
  srai a1, t2, 9
  csrr a1, mscratch
  or a5, a3, t0
  lui a3, 333247
  lh t1, 198(s0)
  lui t2, 368275
  mulhu a3, a0, t0
  csrrw a5, mscratch, t3
  lh a3, 198(s0)
  slli a3, t1, 6
  lbu a0, 199(s0)
  xor a4, a1, a3
  divu a5, t4, a4
  csrr a5, mscratch
  srl a0, a4, a1
  slti a1, t2, -1363
  sw a1, 128(s0)
  sltu a4, t0, t2
  csrrw a0, mscratch, a0
  sltu a0, a5, a3
  sw a5, 232(s0)
  sltiu t1, t2, -1577
  srl t4, t2, t3
  lbu t1, 237(s0)
  xor a0, t4, a3
  andi a1, t2, 800
  srai a1, a0, 29
  sltu t3, t1, t3
  slti t0, t0, 537
  mulh t1, a3, t4
  lbu a5, 101(s0)
  or a3, t4, a5
  xor t0, t1, a0
  csrr t4, mscratch
  srli t0, t4, 10
  lbu a0, 218(s0)
  sltiu a3, a3, 180
  slli t2, a5, 1
  mulhu a3, a5, a2
  mul a3, a4, a0
  csrrw a0, mscratch, a5
  andi a2, t4, -1520
  mul t3, t2, t2
  bge t0, t3, L23
L23:
  RVTEST_PASS
  TEST_PASSFAIL
RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN
  TEST_DATA
  .align 4
scratch:
  .word 0x109bad30
  .word 0xfd95e4f1
  .word 0xddb001b7
  .word 0xd5e3337c
  .word 0x90c05631
  .word 0x6573e4bf
  .word 0x178c5396
  .word 0xfe3a0f38
  .word 0x6662bec8
  .word 0xcbf293e6
  .word 0x8300089a
  .word 0xd791a0fe
  .word 0x928b7f14
  .word 0xa56743ec
  .word 0x4d21e937
  .word 0x64f62cde
  .word 0x44963ff3
  .word 0xe7dc97f6
  .word 0x5a29396e
  .word 0x787b281c
  .word 0xf605a1c1
  .word 0xef44b596
  .word 0x0c90c7bc
  .word 0x8d5c64d7
  .word 0xf299414d
  .word 0xe8ec6b3c
  .word 0xdf2c10d0
  .word 0x7a26ec1f
  .word 0x047601e4
  .word 0x6d44209d
  .word 0x4dfaa797
  .word 0x96b3e241
  .word 0xbfbaf77d
  .word 0x513b4224
  .word 0xcb938ebf
  .word 0x263eec0b
  .word 0x989bd675
  .word 0x96de7db5
  .word 0x8e456612
  .word 0xd9d8b4ba
  .word 0xff33a69b
  .word 0x471c583a
  .word 0x10dca628
  .word 0xdd720b14
  .word 0x9b6e4823
  .word 0xc9814899
  .word 0xca769e0a
  .word 0xc692b163
  .word 0x5c69467e
  .word 0x6a45f8d3
  .word 0x64199742
  .word 0xffae81dc
  .word 0x8513e54e
  .word 0xca76ff1d
  .word 0x060ca48c
  .word 0x935db824
  .word 0x94ec71a6
  .word 0x1d0efd5f
  .word 0x0974ba91
  .word 0x92e59274
  .word 0x87908ba1
  .word 0x03ae7c81
  .word 0x19d60f42
  .word 0xe6f7261b
RVTEST_DATA_END

