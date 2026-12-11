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
  slt t0, a3, t4
  srl t0, a5, a0
  sh a5, 58(s0)
  sltiu a0, a4, 325
  jal a3, L1
  xor t1, a2, a5
L1:
  csrrw a3, mscratch, a5
  bgeu a0, a1, L2
  lb a5, 100(s0)
  lw a4, 124(s0)
L2:
  sh a3, 170(s0)
  slt t4, a2, t1
  slti t1, t2, 1173
  sltiu t0, a4, -1692
  slti t3, t3, 1176
  lh a5, 58(s0)
  csrr a0, mscratch
  lui a5, 486908
  ori t3, a2, 1713
  jal t4, L3
  sltiu a5, t2, -365
L3:
  addi a4, a2, -411
  csrrw a3, mscratch, a4
  sh a2, 0(s0)
  lui t3, 694445
  slli a0, t4, 11
  lh t1, 204(s0)
  lhu t0, 214(s0)
  csrrw t1, mscratch, t1
  bge t0, a1, L4
  sltu t2, a2, a1
L4:
  and a1, a5, t2
  lhu a4, 178(s0)
  xori t1, t0, 507
  xori a0, a1, -1158
  slt a0, t3, a3
  sw a0, 8(s0)
  addi t2, a4, 1447
  lui a0, 945490
  add a3, t4, t3
  sb t4, 109(s0)
  xor t2, a0, t0
  addi a1, a1, -752
  ori t2, t0, -1738
  lh t3, 116(s0)
  sltu a5, t0, a3
  sub a0, t3, t4
  bltu a0, a4, L5
  csrrw a3, mscratch, a1
L5:
  slli a2, t3, 25
  beq t2, a0, L6
  sb t2, 86(s0)
  ori t4, t1, 1058
L6:
  csrrw a2, mscratch, t4
  lui a5, 492076
  add t1, t2, t2
  slt a0, a1, a2
  lhu a2, 86(s0)
  ori a0, t3, 1956
  slt t1, a2, t0
  xori t2, t2, 744
  sltu a3, t1, t3
  lbu t1, 243(s0)
  xor t3, a5, t1
  srli t1, t0, 18
  add t1, a3, t1
  beq a0, a0, L7
  addi a4, t2, -71
  sub a3, a3, a5
  csrrw a1, mscratch, a5
L7:
  sra a2, t1, a0
  lw t0, 4(s0)
  sh t3, 80(s0)
  ori a3, t1, -1523
  jal t3, L8
  or t3, a5, a4
  lhu t2, 138(s0)
L8:
  or a0, a2, t1
  sw a4, 44(s0)
  lhu a0, 98(s0)
  csrr t0, mscratch
  ori t3, a1, -35
  slti t3, t3, -1294
  add a0, a3, t1
  sub t1, t0, t4
  sll a4, a4, t2
  sll t1, a5, t4
  and t2, a2, a1
  slt t3, a1, t2
  bne a5, t0, L9
  csrrw t3, mscratch, t4
  csrrw a0, mscratch, t2
L9:
  slt t2, t0, t4
  sub t4, a4, a3
  lui a5, 921486
  bge t0, a3, L10
  sra t0, t4, a3
  csrr t0, mscratch
L10:
  sll t3, t2, t3
  xor a1, a3, t3
  slti t1, a0, 1933
  slt a2, a5, t4
  jal t4, L11
  sra t4, a4, a0
L11:
  sh a5, 156(s0)
  jal t4, L12
  csrr a0, mscratch
  sub a5, t4, a2
L12:
  or a1, a1, a1
  blt t2, a4, L13
  sub t3, a5, t3
  andi a1, a3, -266
  csrrw t0, mscratch, a4
L13:
  lhu a3, 130(s0)
  bltu t0, a5, L14
  sb t1, 68(s0)
L14:
  sw t2, 40(s0)
  andi a3, a3, 1206
  sll a4, t2, t3
  jal a0, L15
  slti a3, t1, 372
L15:
  srl a5, t0, a0
  lui t3, 44112
  sltu a0, a1, a0
  and a5, a0, a1
  ori t4, a4, -672
  lui a4, 880733
  bne t3, a3, L16
  sub t0, t1, t3
L16:
  sb a1, 247(s0)
  lh t1, 128(s0)
  ori a3, a5, 875
  sh t0, 30(s0)
  xori a2, a1, 1223
  sltiu t4, t3, 1984
  srl a3, a0, a5
  xor t4, t3, a5
  sra t3, a5, a3
  csrrw a1, mscratch, t2
  sltiu a5, a0, 896
  lui t4, 816133
  lb a2, 220(s0)
  lw a4, 124(s0)
  lhu t4, 4(s0)
  sltiu t2, t4, 1206
  sw t1, 4(s0)
  ori a3, t4, 439
  xor a4, t2, a4
  srli a5, t1, 27
  sub t4, a4, t0
  and t1, a3, t4
  lbu a1, 53(s0)
  lui a0, 700334
  sub a5, t4, a2
  srai t0, t2, 19
  lbu a1, 91(s0)
  lh a3, 142(s0)
  xori a1, t3, 652
  sh t3, 180(s0)
  add t3, a3, a2
  jal a0, L17
  and t3, a4, t3
  csrrw t2, mscratch, t3
L17:
  csrrw a4, mscratch, a5
  and a4, a2, a1
  sw t1, 104(s0)
  sh t1, 26(s0)
  sll a4, t1, t2
  sltu t0, a0, t4
  slt t3, a4, a2
  lhu t1, 156(s0)
  lw a0, 204(s0)
  sra a3, t2, a0
  xor a4, a5, t3
  xori a1, a2, 2017
  lh t1, 10(s0)
  add a4, a2, a3
  blt a0, a3, L18
  csrrw t4, mscratch, t2
L18:
  sw t0, 196(s0)
  slt t0, t3, a3
  sub a4, t4, a1
  jal t0, L19
  lui t2, 89789
L19:
  csrrw t1, mscratch, a3
  add a4, t4, t2
  sb a0, 169(s0)
  ori t4, a1, 80
  lh a0, 14(s0)
  lbu t2, 89(s0)
  sltiu a5, t4, -1550
  jal a5, L20
  lui a5, 889443
  csrrw t1, mscratch, a1
L20:
  sb t1, 64(s0)
  sub t2, t0, a0
  beq t0, t4, L21
  csrrw a5, mscratch, a4
L21:
  slli a2, t0, 8
  lui a4, 268861
  bgeu a4, t0, L22
  lui t1, 524305
  sw a1, 16(s0)
  csrrw t0, mscratch, a1
L22:
  andi a1, a3, -1089
  blt t1, a3, L23
  slli a2, a2, 25
L23:
  csrrw t3, mscratch, a4
  sra a5, a5, t3
  sb t0, 229(s0)
  csrr a1, mscratch
  sw a2, 196(s0)
  lui t1, 858789
  slti t1, t0, 413
  sb a5, 80(s0)
  ori a2, a1, 616
  sb a5, 2(s0)
  lui t2, 665029
  jal a2, L24
  lb a1, 122(s0)
  srli a3, t1, 3
L24:
  slt a4, t3, a1
  sb t3, 191(s0)
  sltiu a2, a3, 470
  srli a5, a5, 10
  xor t4, a0, t3
  sub t2, a3, t3
  sub a5, t4, a1
  sw a1, 32(s0)
  lbu t4, 20(s0)
  bne t4, t2, L25
  csrrw t0, mscratch, t3
  xori a1, a0, -407
  lh a3, 114(s0)
L25:
  lbu a0, 204(s0)
  slli a1, a3, 12
  slt a3, a5, a4
  sltu a5, t3, t3
  ori a4, t0, -494
  csrrw t4, mscratch, t0
  lui a1, 661760
  csrr a5, mscratch
  lbu a1, 134(s0)
  slti a3, t3, 473
  slli a5, a4, 8
  lui t2, 530042
  lb t4, 144(s0)
  srl a3, a1, t4
  bgeu t0, t1, L26
  csrrw a3, mscratch, a1
L26:
  srli t4, a4, 21
  addi a4, a2, -863
  addi t2, a1, 964
  bltu a1, a3, L27
  csrrw a1, mscratch, a3
  lb a2, 198(s0)
L27:
  jal a0, L28
  csrrw a3, mscratch, a3
  and a0, t2, a0
L28:
  sw a1, 76(s0)
  slli a3, t4, 11
  beq a3, t3, L29
  lui a5, 884744
L29:
  sltiu t1, a5, 1389
  bgeu t1, a1, L30
  sra t0, a0, t4
  lb t1, 171(s0)
  sltiu a5, a4, 1172
L30:
  sra t1, t2, a3
  lh t2, 132(s0)
  slt a1, a4, t4
  bltu a0, t3, L31
  csrrw t1, mscratch, t0
  sb t4, 88(s0)
L31:
  jal a1, L32
  lui a4, 628860
L32:
  sw a0, 140(s0)
  or a3, t2, t2
  srl a5, t4, t3
  jal t0, L33
  csrrw a1, mscratch, a1
L33:
  srli a1, a4, 13
  srai a4, a0, 21
  and t3, a4, a5
  slt a2, a5, t2
  lh a2, 158(s0)
  srli t1, t2, 8
  lh t1, 162(s0)
  lui t0, 360885
  lh t3, 50(s0)
  srai a1, a3, 20
  add a1, t3, a0
  or a1, t4, t4
  csrr a2, mscratch
  slt a3, t0, t1
  andi t1, a1, -875
  lw a2, 36(s0)
  sub a1, a2, a0
  add a2, t0, t1
  srl a2, t4, a0
  RVTEST_PASS
  TEST_PASSFAIL
RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN
  TEST_DATA
  .align 4
scratch:
  .word 0x18074ae5
  .word 0xadfd295b
  .word 0x542da6d0
  .word 0x460cd339
  .word 0x0209da6c
  .word 0x83e6a37a
  .word 0xe3608ec6
  .word 0x52634c8a
  .word 0xf57dd6ab
  .word 0xf2dc18c6
  .word 0x1cb9eea1
  .word 0x5a346e04
  .word 0xec5f80dd
  .word 0xcdb64aa5
  .word 0xca7e0f4b
  .word 0xa42538db
  .word 0xb962ba01
  .word 0xd7e42f6a
  .word 0x203afa3a
  .word 0x9b2d537d
  .word 0xed5f40d0
  .word 0xded18ce5
  .word 0x45657cb4
  .word 0x67b8c2f8
  .word 0x17508f8c
  .word 0xadd31ecc
  .word 0x939ef122
  .word 0x9ee213b9
  .word 0xb9b22163
  .word 0x87198e7a
  .word 0x79bffa46
  .word 0x907f2360
  .word 0x6b314e0b
  .word 0x8927b27d
  .word 0xef13e695
  .word 0x64ce2877
  .word 0x4d149354
  .word 0xe5f84260
  .word 0x382a1bd2
  .word 0xa1fa8df8
  .word 0x4d7be03f
  .word 0x8c93547a
  .word 0x221468e5
  .word 0x0dcef328
  .word 0x999f975c
  .word 0x822ee60d
  .word 0x1c205729
  .word 0x2cd66a72
  .word 0x3d96bfb1
  .word 0x370bc2ff
  .word 0xe5b0fcb2
  .word 0x6f42bff6
  .word 0x46453b16
  .word 0x8bc3d38a
  .word 0x051dcf52
  .word 0x401b0277
  .word 0x89f0f4a1
  .word 0x455bf496
  .word 0xf1e09e06
  .word 0x87b7abb6
  .word 0x4301b666
  .word 0x7925de5f
  .word 0x20465604
  .word 0x673dd93b
RVTEST_DATA_END

