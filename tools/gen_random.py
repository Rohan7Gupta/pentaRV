#!/usr/bin/env python3
"""Generate a random self-checking-by-comparison test program.

    gen_random.py SEED N_INSNS [--m] > tests/custom/random_SEED.S

--m also mixes in RV32M multiplies, divides and remainders. Division by
zero comes up often; the -2^31 / -1 overflow practically never does (it is
covered by rv32um and tests/custom/muldiv_cancel.S).

The program is a dense mix of dependent ALU operations, loads and stores into
a scratch buffer, short forward branches and jumps, and mscratch CSR accesses,
drawn from a small register pool so that nearly every instruction depends on a
recent one. It always ends in RVTEST_PASS: correctness comes from comparing
the RTL commit log with the ISS log, not from in-program checks.
"""
import random
import sys

POOL = ["t0", "t1", "t2", "a0", "a1", "a2", "a3", "a4", "a5", "t3", "t4"]
RR = ["add", "sub", "and", "or", "xor", "sll", "srl", "sra", "slt", "sltu"]
RI = ["addi", "andi", "ori", "xori", "slti", "sltiu"]
SH = ["slli", "srli", "srai"]
LD = [("lw", 4), ("lh", 2), ("lhu", 2), ("lb", 1), ("lbu", 1)]
ST = [("sw", 4), ("sh", 2), ("sb", 1)]
BR = ["beq", "bne", "blt", "bge", "bltu", "bgeu"]
MD = ["mul", "mulh", "mulhsu", "mulhu", "div", "divu", "rem", "remu"]


def main():
    seed, n = int(sys.argv[1]), int(sys.argv[2])
    use_m = "--m" in sys.argv[3:]
    rnd = random.Random(seed)
    r = lambda: rnd.choice(POOL)
    out = ['#include "riscv_test.h"', '#include "test_macros.h"', "",
           "RVTEST_RV32M", "RVTEST_CODE_BEGIN", "  la s0, scratch"]
    for reg in POOL:
        out.append("  li %s, %d" % (reg, rnd.randint(-2**31, 2**31 - 1)))
    label = 0
    pending = []          # (countdown, label) for forward branch targets
    for i in range(n):
        for p in [p for p in pending if p[0] == 0]:
            out.append("L%d:" % p[1])
        pending = [(c - 1, l) for c, l in pending if c > 0]
        k = rnd.random()
        if use_m and rnd.random() < 0.15:
            out.append("  %s %s, %s, %s" % (rnd.choice(MD), r(), r(), r()))
            continue
        if k < 0.30:
            out.append("  %s %s, %s, %s" % (rnd.choice(RR), r(), r(), r()))
        elif k < 0.45:
            out.append("  %s %s, %s, %d" % (rnd.choice(RI), r(), r(), rnd.randint(-2048, 2047)))
        elif k < 0.52:
            out.append("  %s %s, %s, %d" % (rnd.choice(SH), r(), r(), rnd.randint(0, 31)))
        elif k < 0.55:
            out.append("  lui %s, %d" % (r(), rnd.randint(0, 0xFFFFF)))
        elif k < 0.70:
            op, sz = rnd.choice(LD)
            out.append("  %s %s, %d(s0)" % (op, r(), sz * rnd.randint(0, 252 // sz)))
        elif k < 0.82:
            op, sz = rnd.choice(ST)
            out.append("  %s %s, %d(s0)" % (op, r(), sz * rnd.randint(0, 252 // sz)))
        elif k < 0.90 and not pending:
            label += 1
            out.append("  %s %s, %s, L%d" % (rnd.choice(BR), r(), r(), label))
            pending.append((rnd.randint(1, 3), label))
        elif k < 0.93 and not pending:
            label += 1
            out.append("  jal %s, L%d" % (r(), label))
            pending.append((rnd.randint(1, 2), label))
        elif k < 0.965:
            out.append("  csrrw %s, mscratch, %s" % (r(), r()))
        else:
            out.append("  csrr %s, mscratch" % r())
    for p in pending:
        out.append("L%d:" % p[1])
    out += ["  RVTEST_PASS", "  TEST_PASSFAIL", "RVTEST_CODE_END", "", "  .data",
            "RVTEST_DATA_BEGIN", "  TEST_DATA", "  .align 4", "scratch:"]
    out += ["  .word 0x%08x" % rnd.getrandbits(32) for _ in range(64)]
    out += ["RVTEST_DATA_END", ""]
    print("\n".join(out))


if __name__ == "__main__":
    main()
