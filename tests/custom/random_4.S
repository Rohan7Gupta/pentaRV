#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV32M
RVTEST_CODE_BEGIN
  la s0, scratch
  li t0, -1133664809
  li t1, -446426455
  li t2, -1481882790
  li a0, -1861803471
  li a1, 1795103241
  li a2, 1138864728
  li a3, 157539438
  li a4, -1691429874
  li a5, 1835993865
  li t3, 1317061808
  li t4, 1290413637
  xor a1, t4, a2
  sltu a2, t4, a3
  slli a0, a4, 17
  slt a1, t0, a1
  lhu a5, 48(s0)
  slti a1, a3, 1649
  xor a1, t0, t1
  xor a5, a5, t4
  srli t2, t4, 12
  or t4, t4, a4
  sll a3, t3, a2
  lh a2, 24(s0)
  bgeu a0, a1, L1
  lh t1, 84(s0)
  csrrw a1, mscratch, a4
  sll t1, a1, t4
L1:
  csrrw t0, mscratch, a2
  and t4, a3, t3
  lw a1, 96(s0)
  blt t2, a1, L2
  lh a2, 146(s0)
  add a4, t2, a2
L2:
  sh a1, 146(s0)
  or a3, a0, t1
  add t2, t3, t4
  csrr t3, mscratch
  sra t3, a0, a2
  csrr t1, mscratch
  blt a3, t4, L3
  slli a4, a3, 31
L3:
  srl a4, a0, t4
  bne a4, a0, L4
  xor a0, a5, a0
L4:
  sh a1, 36(s0)
  ori t3, t1, 1253
  csrrw t4, mscratch, t4
  bgeu t0, a4, L5
  or t3, t2, a2
  sra t4, a2, a3
L5:
  lui t4, 562663
  xori a4, t1, 246
  csrrw t4, mscratch, a0
  sltu t2, a1, t4
  bne t4, a4, L6
  srli a3, a0, 0
  and t0, t3, a1
  srl a0, a5, t0
L6:
  bne t2, t4, L7
  slti a4, a5, 1553
  add t3, t1, a4
  lhu t3, 198(s0)
L7:
  sll t1, a5, t0
  sll t1, t1, a5
  slli a1, a3, 14
  sh t1, 18(s0)
  sltu a2, a5, a3
  sltiu a4, t1, -444
  lb a3, 30(s0)
  sw a2, 80(s0)
  and a2, a4, a2
  add t2, t0, t4
  slti t1, a4, 1918
  lui a5, 514727
  ori a2, a0, -571
  csrr t4, mscratch
  add t3, a2, a5
  jal a4, L8
  csrrw a5, mscratch, a4
  lb a3, 36(s0)
L8:
  sltu a2, t4, a2
  sub t3, t2, t4
  sw a1, 188(s0)
  sll t4, t3, t1
  and a2, t4, a2
  ori t0, t3, -1884
  lui t1, 752918
  sw t2, 92(s0)
  lb t4, 146(s0)
  csrr t1, mscratch
  sw t2, 244(s0)
  lh t3, 200(s0)
  blt a3, t3, L9
  csrrw a0, mscratch, a1
L9:
  sltiu a2, a5, 1653
  bge a5, a3, L10
  srl t3, t0, a1
  slt a4, a5, t3
L10:
  bge a3, t3, L11
  sub a4, t4, a2
L11:
  lhu t1, 192(s0)
  or t4, a4, t3
  sw a0, 32(s0)
  add t2, a3, t3
  lbu a5, 67(s0)
  or t2, t1, a0
  sll t1, t1, a1
  xor t3, t4, t2
  sb a3, 243(s0)
  sub a5, a2, t0
  sb t2, 128(s0)
  andi a1, a4, -1493
  andi a1, a5, 1157
  lui a1, 840161
  xori t0, a3, -1819
  add a1, t2, t1
  sltu t0, a0, a0
  lb a5, 47(s0)
  bge t4, a3, L12
  csrrw a5, mscratch, t3
  sra t3, a2, a1
L12:
  csrrw a3, mscratch, t3
  sb a0, 65(s0)
  lbu a1, 200(s0)
  bgeu a2, t1, L13
  csrrw t1, mscratch, t4
L13:
  csrr t0, mscratch
  lbu a4, 252(s0)
  csrrw t1, mscratch, t2
  sh a5, 138(s0)
  bgeu a0, t0, L14
  lhu t3, 232(s0)
L14:
  xor t1, a5, a5
  beq a0, t3, L15
  lw t0, 4(s0)
  slli a0, a2, 15
L15:
  bgeu a2, a1, L16
  lb t0, 44(s0)
  addi a5, a5, 399
L16:
  lhu a0, 180(s0)
  sh t2, 54(s0)
  srl a1, a2, a3
  csrrw a3, mscratch, a2
  sw a1, 140(s0)
  slli a3, a1, 18
  lh t3, 194(s0)
  andi t3, t1, -315
  csrrw a1, mscratch, t4
  sra t1, t4, a2
  sltu a0, t2, t1
  sub t1, a2, a1
  bltu t4, t2, L17
  and t0, t2, t4
  add t3, a2, t4
  slti a2, t2, -641
L17:
  sw t0, 80(s0)
  lw t4, 132(s0)
  sb t4, 215(s0)
  slli t2, a3, 30
  lb a5, 82(s0)
  sltiu a3, t0, -1738
  sll a0, a1, a0
  andi t3, t4, 770
  slti t1, a0, -487
  csrr t2, mscratch
  csrr a0, mscratch
  sub a0, a1, a2
  csrrw a4, mscratch, t0
  csrrw a3, mscratch, t2
  srl t3, a4, a2
  xori t2, a4, -1805
  sb a3, 54(s0)
  xor t3, a5, t0
  bge t2, t4, L18
  sltu a0, t3, a2
  lw a3, 220(s0)
  sltu t2, t3, t0
L18:
  sltu a1, a0, a3
  sb t4, 95(s0)
  sll t4, a5, t4
  csrrw a2, mscratch, a1
  lbu t0, 139(s0)
  sltu a0, a4, a4
  beq t4, t3, L19
  csrr t2, mscratch
L19:
  lh t3, 214(s0)
  sll t1, t0, t3
  and a1, t3, t0
  xor a0, t4, a4
  sb t0, 227(s0)
  srl t0, t0, a2
  lui a2, 151093
  sub a3, t0, a1
  or t2, a0, t1
  csrr t0, mscratch
  blt a5, a5, L20
  addi a5, t4, 725
  lh a5, 176(s0)
  lui t0, 135176
L20:
  and t1, a5, a2
  srai a1, t2, 7
  lbu t1, 154(s0)
  csrrw t2, mscratch, t0
  sb t4, 108(s0)
  sb a2, 246(s0)
  sb a2, 137(s0)
  srai a4, t2, 30
  csrr t3, mscratch
  lui t3, 406597
  sltu t4, t3, t3
  csrrw a4, mscratch, a2
  and a2, a1, a2
  sb a4, 158(s0)
  sll t4, t2, a2
  or a2, t4, a0
  sub a1, t0, a5
  add t4, t4, a5
  or a2, t4, a3
  sltiu a4, a3, 332
  srli t0, t1, 11
  add a3, t2, a3
  lw a5, 112(s0)
  csrr a2, mscratch
  srai t2, t0, 22
  xori t3, a0, 1965
  slti a3, a5, -1301
  addi a4, a3, -322
  sw a1, 48(s0)
  sra a4, a2, a3
  sltiu a1, a3, -1205
  sh a3, 250(s0)
  slli a4, a3, 23
  bltu t3, t2, L21
  sll a5, t0, a5
  csrrw t4, mscratch, t4
L21:
  lbu t2, 198(s0)
  srai a2, a3, 28
  sltiu t1, a4, -1952
  bge a2, a4, L22
  sw t2, 168(s0)
  ori a5, t3, 1918
  sw a4, 196(s0)
L22:
  sh t3, 130(s0)
  sw t4, 220(s0)
  sltu t2, t4, a5
  add a4, t4, t3
  addi t0, a0, 736
  sll a4, t3, a0
  add t4, t1, t0
  sltiu t4, a0, -207
  srai t1, a5, 10
  add a0, a5, a0
  add a5, a4, a2
  slti a3, t3, -969
  sh t4, 162(s0)
  lbu a1, 67(s0)
  sll t0, a3, t1
  or t0, a4, a3
  sltiu t1, t2, 1605
  sh a5, 208(s0)
  sltiu t1, t2, -866
  sra a5, a5, a4
  blt t3, a3, L23
  csrrw a1, mscratch, a1
L23:
  lhu a3, 176(s0)
  lhu t1, 40(s0)
  slli t2, a3, 8
  lbu a0, 143(s0)
  bltu t1, a1, L24
  sra t4, t1, t4
L24:
  lui a1, 554921
  bne t1, a1, L25
  slti a1, t0, -1213
  slti t2, a4, 766
  csrrw a0, mscratch, a4
L25:
  csrrw t2, mscratch, t2
  addi a0, a0, 1762
  csrrw a2, mscratch, t2
  lhu t3, 130(s0)
  sltiu a4, a2, 638
  csrr t1, mscratch
  sh a1, 66(s0)
  xor a4, t3, a5
  lb t1, 68(s0)
  slti t1, t3, 428
  lh a3, 130(s0)
  bgeu a3, a4, L26
  or t4, a0, a3
L26:
  lui a0, 983116
  sh a1, 98(s0)
  srl a0, t4, t0
  sb t0, 199(s0)
  bne t0, a5, L27
  addi t2, a2, -1626
  sh a3, 204(s0)
L27:
  ori a4, a2, 1212
  lb t2, 35(s0)
  srli t2, a4, 23
  slti t1, t2, -835
  slti t4, t2, -1534
  srai a5, t0, 17
  lh t0, 110(s0)
  xori t2, t0, -1154
  srl a1, a5, a4
  jal t1, L28
  sra t2, t0, a2
  xor a3, a2, t0
L28:
  lh a3, 218(s0)
  sub a0, t3, t1
  sltu a1, a3, t1
  csrr a3, mscratch
  RVTEST_PASS
  TEST_PASSFAIL
RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN
  TEST_DATA
  .align 4
scratch:
  .word 0xc744d0a0
  .word 0x77c024cd
  .word 0x8582976b
  .word 0xa15c875b
  .word 0x72a209da
  .word 0x939b4877
  .word 0xe188a571
  .word 0xf0be7283
  .word 0x29fe6901
  .word 0xac694f51
  .word 0xd9e794c5
  .word 0x79feac83
  .word 0x83c518ff
  .word 0x2c8afd54
  .word 0x491b9aa8
  .word 0xd848d367
  .word 0x599505f3
  .word 0xe00280fa
  .word 0x474a08fb
  .word 0xad91c350
  .word 0xa1ee128e
  .word 0x12053841
  .word 0x70d54d08
  .word 0xafc115bd
  .word 0x84a0fb21
  .word 0x9952646d
  .word 0xa6343179
  .word 0xbabe5259
  .word 0xdc0a0166
  .word 0x86109c89
  .word 0xb2c4480c
  .word 0x3100976a
  .word 0x4bb57c78
  .word 0xff288bd4
  .word 0xaa69a129
  .word 0xb5008b27
  .word 0xb13791aa
  .word 0x887663f6
  .word 0xe87c546d
  .word 0xcaaaf5b9
  .word 0x62dd7ba3
  .word 0x42daca22
  .word 0x883ca7e2
  .word 0x77ee131f
  .word 0xc1aeaf84
  .word 0x861ee198
  .word 0x55a7f310
  .word 0x0fbd80ef
  .word 0x537f8e14
  .word 0xc8b12f0e
  .word 0x9ef745bb
  .word 0x76281668
  .word 0x5fa20709
  .word 0x8c41df70
  .word 0xd8eb0753
  .word 0xd8ada9b4
  .word 0x58e08517
  .word 0x2445e0bc
  .word 0x38609b72
  .word 0x3baa95c7
  .word 0x9c1eff8a
  .word 0x5e2ba3da
  .word 0x992fd350
  .word 0x13743409
RVTEST_DATA_END

