#!/usr/bin/env python3
"""Convert a flat binary image (from objcopy -O binary) into a sparse
$readmemh word file: one 32-bit little-endian word per line, with @<word index>
markers to skip runs of zeros."""
import sys


def main():
    src, dst = sys.argv[1], sys.argv[2]
    data = open(src, "rb").read()
    data += b"\0" * (-len(data) % 4)
    words = [int.from_bytes(data[i:i + 4], "little") for i in range(0, len(data), 4)]
    out, expect = [], None
    for i, w in enumerate(words):
        if w == 0:
            continue
        if i != expect:
            out.append("@%08x" % i)
        out.append("%08x" % w)
        expect = i + 1
    open(dst, "w").write("\n".join(out) + "\n")


if __name__ == "__main__":
    main()
