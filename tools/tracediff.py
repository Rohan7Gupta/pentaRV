#!/usr/bin/env python3
"""Compare an RTL commit log with the ISS reference log.

    tracediff.py reference.iss.log rtl.log [--dump test.dump]

Values that legitimately depend on timing are not compared: reads of
mcycle/cycle/time (and their high halves) and loads from the CLINT mtime
registers. Values *computed from* those reads are compared, so tests must not
let timing-dependent values flow into other registers, and must not read
mip.MTIP while mtimecmp is near mtime. Self-modifying code must use fence.i
(the RTL fetches ahead, as the spec allows; the ISS does not). Prints the first mismatch with a few lines of context, and the
disassembly of the PCs involved if a .dump file is given.
Exit code 0 = logs match.
"""
import argparse
import re
import sys

VOLATILE_CSRS = {0xB00, 0xB80, 0xC00, 0xC80, 0xC01, 0xC81}
VOLATILE_LOADS = {0x0200BFF8, 0x0200BFFC}


def normalize(line):
    """Return the comparable form of a log line."""
    f = line.split()
    if not f or f[0] == "trap":
        return line.strip()
    insn = int(f[1], 16)
    volatile = False
    if insn & 0x7F == 0x73 and (insn >> 12) & 7 not in (0, 4):
        volatile = (insn >> 20) in VOLATILE_CSRS
    if "ld" in f:
        volatile |= int(f[f.index("ld") + 1], 16) in VOLATILE_LOADS
    if len(f) > 3 and f[2].startswith("x"):
        f[2] = "x%d" % int(f[2][1:])          # x05 and x5 compare equal
        if volatile:
            f[3] = "--------"
    return " ".join(f)


def load_dump(path):
    dis = {}
    if not path:
        return dis
    for line in open(path):
        m = re.match(r"\s*([0-9a-f]+):\s+(?:[0-9a-f]{2} ){4}\s*(.*)", line)
        if m:
            dis[int(m.group(1), 16)] = m.group(2).strip()
    return dis


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("reference")
    ap.add_argument("rtl")
    ap.add_argument("--dump")
    ap.add_argument("--context", type=int, default=6)
    a = ap.parse_args()

    ref = [l.rstrip("\n") for l in open(a.reference)]
    rtl = [l.rstrip("\n") for l in open(a.rtl)]
    dis = load_dump(a.dump)

    def show(lines, i):
        lo = max(0, i - a.context)
        for k in range(lo, min(len(lines), i + 1)):
            txt = lines[k]
            f = txt.split()
            note = ""
            if f and f[0] != "trap":
                note = dis.get(int(f[0], 16), "")
            mark = ">>" if k == i else "  "
            print("  %s %6d  %-48s %s" % (mark, k + 1, txt, note))

    for i, r in enumerate(ref):
        if i >= len(rtl):
            print("RTL log ends early at line %d (reference has %d lines)" % (i + 1, len(ref)))
            print("last RTL lines:")
            show(rtl, len(rtl) - 1)
            sys.exit(1)
        if normalize(r) != normalize(rtl[i]):
            print("MISMATCH at line %d" % (i + 1))
            print("reference (ISS):")
            show(ref, i)
            print("RTL:")
            show(rtl, i)
            sys.exit(1)
    if len(rtl) > len(ref):
        print("RTL log has %d extra line(s) after the reference ends" % (len(rtl) - len(ref)))
        show(rtl, len(ref))
        sys.exit(1)
    print("match (%d lines)" % len(ref))


if __name__ == "__main__":
    main()
