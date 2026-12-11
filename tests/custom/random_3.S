#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV32M
RVTEST_CODE_BEGIN
  la s0, scratch
  li t0, 189963082
  li t1, 446333181
  li t2, 1449418665
  li a0, -1141039821
  li a1, -101562192
  li a2, -1500591035
  li a3, 579222143
  li a4, 99562544
  li a5, 1036168857
  li t3, -1872470703
  li t4, 391269738
  addi a1, a4, 1127
  sh a3, 186(s0)
  sh t2, 224(s0)
  addi t2, a4, -271
  srl t4, a1, a3
  srli t3, a2, 26
  lhu t4, 234(s0)
  jal a1, L1
  lhu a5, 230(s0)
L1:
  lw t4, 108(s0)
  lbu a1, 72(s0)
  sra t4, a4, t1
  addi a3, t2, -1884
  srl t1, t0, t3
  lw a3, 168(s0)
  lhu a5, 60(s0)
  csrr a1, mscratch
  sub t3, a5, t0
  csrrw a3, mscratch, a1
  lh t0, 250(s0)
  blt a2, t2, L2
  slti a3, t4, -1208
  lbu a1, 110(s0)
L2:
  lh a1, 110(s0)
  csrr a5, mscratch
  ori t0, a3, 531
  sltu t3, t4, t2
  sll a4, a2, t4
  jal t3, L3
  sw t3, 28(s0)
  csrrw t0, mscratch, a2
L3:
  sra a1, t3, t3
  ori t2, a2, 976
  blt a1, a3, L4
  sw t3, 64(s0)
L4:
  andi t4, a1, -93
  sltiu a3, t4, -1254
  sll a2, t4, a0
  andi t1, a2, -262
  bge a1, a0, L5
  or a2, t3, t2
L5:
  blt t4, t1, L6
  andi a3, a1, 173
  srai a3, a1, 26
  lw a3, 76(s0)
L6:
  sra t3, a5, a3
  lh t0, 190(s0)
  srai a5, a1, 21
  beq t3, a1, L7
  sw t0, 100(s0)
L7:
  bge t3, t0, L8
  slli t2, a5, 19
L8:
  add a5, a5, a3
  sltu t1, a2, t2
  slt a4, t0, a2
  sub a5, t1, t2
  xor t2, t0, a4
  lb t0, 193(s0)
  xor t3, a5, a5
  xori a2, t0, -1599
  sw t1, 24(s0)
  add t1, a5, a5
  slli a2, t1, 22
  xori t3, a1, 907
  sll a3, t1, t2
  lb t1, 145(s0)
  sll a4, t3, t4
  sh t4, 204(s0)
  srl t0, a2, t4
  srai a2, a3, 26
  slli a0, a5, 17
  lw a3, 112(s0)
  addi a2, a2, 99
  sub t4, a5, a3
  lhu t3, 136(s0)
  sltu t0, a4, t2
  srl t0, a5, t1
  lb t2, 209(s0)
  sub t0, t1, t4
  srai a1, t3, 19
  sw t3, 120(s0)
  sub a5, t0, a5
  slti t2, t1, -65
  csrr t4, mscratch
  sltu a3, a1, a2
  lhu a5, 106(s0)
  csrr a3, mscratch
  srli t2, a3, 30
  srl t2, t2, t1
  srli a5, a4, 11
  or t2, t3, a5
  andi a5, a1, 1336
  lbu t3, 251(s0)
  or a1, t0, a1
  srli a0, t2, 23
  sra t2, a3, a4
  sw a4, 12(s0)
  srai t1, a3, 2
  slli a0, t4, 4
  csrrw a1, mscratch, a0
  blt t2, t2, L9
  sw a1, 84(s0)
  csrrw a2, mscratch, t2
  sltiu t1, t1, -1290
L9:
  xor t0, a2, a4
  lhu t0, 6(s0)
  xori a3, a4, -1410
  sltu a4, a3, t2
  lui t1, 576216
  srl t1, a4, a5
  jal t1, L10
  lhu a4, 74(s0)
  lhu t1, 192(s0)
L10:
  csrrw a2, mscratch, t4
  lbu t1, 170(s0)
  srli t0, a1, 11
  lh t2, 94(s0)
  bgeu a4, t1, L11
  csrrw t2, mscratch, a2
L11:
  lbu a3, 142(s0)
  andi a4, a4, 511
  sb t1, 27(s0)
  sb a5, 147(s0)
  sh t1, 68(s0)
  add t2, t0, a4
  slli a5, a2, 21
  csrrw a4, mscratch, a5
  sw a2, 252(s0)
  beq t2, a1, L12
  sub t3, t1, t2
  lbu a3, 171(s0)
  sb t2, 151(s0)
L12:
  lb a0, 139(s0)
  lui t3, 375157
  xor a2, a1, t0
  bge a3, a3, L13
  lbu a1, 162(s0)
  srai t4, a1, 30
L13:
  or t4, t0, t1
  sb a0, 125(s0)
  sra a0, a0, a5
  slt t4, a4, t1
  lh t2, 118(s0)
  sb t0, 6(s0)
  andi a5, t1, 2036
  lui a2, 677626
  ori t2, t1, -1770
  sb a2, 206(s0)
  sub a0, a3, a0
  slli t0, a3, 4
  bgeu t2, a3, L14
  slli a5, a3, 13
  lhu t0, 118(s0)
L14:
  srai a3, a4, 11
  slli a1, a2, 23
  ori t3, a3, -215
  csrr a0, mscratch
  sll t2, a4, a5
  or t0, t2, t3
  andi t4, t0, -908
  and a4, a4, t2
  add a3, a4, a2
  sltiu t0, a0, 1255
  sra t0, a0, a0
  sra a0, t2, a2
  lhu t1, 152(s0)
  xor a1, a4, a1
  srai a1, t0, 21
  lhu a2, 22(s0)
  srl t1, t3, t3
  add t4, t1, t0
  add a4, t0, a0
  lhu a0, 230(s0)
  csrr a4, mscratch
  xori a2, t4, -1768
  slti t4, a3, -1329
  csrrw t2, mscratch, a3
  srl a5, a2, a5
  lb t2, 214(s0)
  sb a3, 213(s0)
  csrrw a2, mscratch, t2
  xori a4, a0, 1593
  sh a2, 68(s0)
  bltu t3, a3, L15
  and t0, a4, t1
  sb t4, 24(s0)
L15:
  slti t4, t0, -1654
  sltiu t4, a2, 983
  or a3, t1, a2
  lw a4, 40(s0)
  bne a0, t0, L16
  csrrw t2, mscratch, t3
L16:
  csrr t1, mscratch
  or a0, a5, a5
  slti a2, a5, -507
  srai t1, t0, 7
  lw a0, 128(s0)
  sra a3, a0, t4
  lb t4, 223(s0)
  lb t3, 169(s0)
  addi a1, t3, 1586
  sw t1, 0(s0)
  srai t4, t1, 21
  xori t1, a5, 939
  sltiu t1, t3, -294
  add a2, a0, a3
  ori a0, a2, -695
  sw a0, 236(s0)
  csrrw a5, mscratch, a3
  andi t3, a3, 1918
  bge a4, t3, L17
  add t2, t1, t0
L17:
  sh a5, 132(s0)
  sra t0, a0, a0
  srl t0, a2, a4
  sb a1, 36(s0)
  xor a3, a4, t1
  sra a1, a3, t4
  andi a3, a1, 1746
  srai a0, a2, 18
  sra a2, a2, a1
  sb t0, 3(s0)
  slt t2, a5, t0
  add t0, a0, a4
  ori a5, t0, 1967
  add a1, a3, a2
  bltu a5, t1, L18
  andi t4, a4, 1378
  sh t0, 6(s0)
L18:
  sltiu t4, t2, -22
  csrrw a3, mscratch, a5
  sh a5, 34(s0)
  and t0, t0, a4
  lb a4, 133(s0)
  lbu a5, 106(s0)
  sltiu t2, a1, -550
  and a5, t1, a3
  sh a4, 70(s0)
  sh a1, 244(s0)
  lui t3, 660407
  add a3, a4, a0
  bltu t3, a1, L19
  slti a5, t1, 1946
L19:
  xor t1, a3, t4
  add a5, a4, t4
  ori a2, t2, 1092
  csrrw a3, mscratch, a2
  or t0, a2, a2
  lbu a1, 9(s0)
  xor a3, t1, a4
  or t1, a5, t1
  sw t4, 0(s0)
  csrrw t1, mscratch, a3
  sra a4, a1, a1
  lui t0, 366280
  and t2, t2, t2
  lb t4, 101(s0)
  lh a3, 12(s0)
  and a1, a0, t4
  bne t0, a5, L20
  lui a3, 224522
L20:
  andi t0, a1, -1193
  and a1, t2, a3
  slti t1, a0, -1988
  csrrw t2, mscratch, a4
  sll a5, a4, t1
  sh a4, 4(s0)
  sb a4, 145(s0)
  slti a5, a1, 1575
  sra a3, a0, t3
  and a1, t2, a2
  or t2, t0, t3
  csrr a3, mscratch
  lh t1, 146(s0)
  sub a3, t3, t4
  sltiu a1, t1, 1748
  lui a4, 683366
  sltu a0, a2, a4
  srli t4, a2, 22
  sb a2, 220(s0)
  lhu a1, 248(s0)
  csrr a1, mscratch
  sltu a5, a0, a2
  sw a1, 220(s0)
  csrr a4, mscratch
  sll a5, t2, t3
  lui a4, 108155
  srl a5, t3, a1
  srl a3, a0, t1
  andi t0, a5, 1999
  bge a3, a5, L21
  sll a5, a2, a3
  sltiu t4, t1, 2007
L21:
  or t0, a2, t1
  lh t1, 52(s0)
  ori a0, t0, -1816
  lui a2, 932067
  sb a0, 112(s0)
  slti t1, a5, 1050
  and a1, a1, a5
  RVTEST_PASS
  TEST_PASSFAIL
RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN
  TEST_DATA
  .align 4
scratch:
  .word 0x309e0342
  .word 0x1e0962eb
  .word 0xd2d6c7d2
  .word 0x2c758f1b
  .word 0x994e2d75
  .word 0xe1ee8a9f
  .word 0x15b7ecbe
  .word 0x6e4505da
  .word 0x072e44bc
  .word 0xcbc54289
  .word 0x59ece52b
  .word 0x61ffcc4b
  .word 0x01ea7f04
  .word 0x7d7ec31c
  .word 0xd51a27e0
  .word 0xfc53e5e9
  .word 0x2f045239
  .word 0x79008596
  .word 0x46302201
  .word 0x23d4f4ae
  .word 0x6386b8d0
  .word 0x342238a8
  .word 0x82ffba5f
  .word 0xa2c29ff7
  .word 0x6eae699c
  .word 0x96085c52
  .word 0xa0efd1bd
  .word 0xf31f07aa
  .word 0xa8eb7235
  .word 0x4c4461df
  .word 0x6fab6954
  .word 0x49744d13
  .word 0x18d7829d
  .word 0xa3f1cb6e
  .word 0xfaa7141c
  .word 0xbee34a6b
  .word 0xb0f37096
  .word 0xe0b16184
  .word 0x15631394
  .word 0x107a8c55
  .word 0x7112368f
  .word 0xe08e083b
  .word 0xc0ea1def
  .word 0xbefca917
  .word 0xfde52732
  .word 0x52352314
  .word 0x10e5d95a
  .word 0xd9945269
  .word 0x026e14ef
  .word 0x530a7079
  .word 0x7add555f
  .word 0xe9a4b5e8
  .word 0x6c0eee19
  .word 0xa1a0c65e
  .word 0xe4f7f14f
  .word 0x181bc877
  .word 0xd394a2d6
  .word 0xa8f89a26
  .word 0x54e21040
  .word 0xa4e8ae73
  .word 0x6b33fba4
  .word 0xe1ae57c6
  .word 0x953615c0
  .word 0x39db9f21
RVTEST_DATA_END

