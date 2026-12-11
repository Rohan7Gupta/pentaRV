# Demo program

A small C program that checks PentaRV end to end: iterative and recursive
Fibonacci (loops, calls, the stack), a bubble sort (loads, stores, signed
compares), signed and unsigned byte loads, and halfword stores and loads.
`main()` returns 0 when every result is right, and `start.S` turns that into a
PASS through `tohost`; otherwise the testbench prints `FAIL test <n>` with the
number of the first check that failed.

Run it on the RTL and compare every committed instruction with the reference
model:

```bash
make -C sim prog PROG=../sw/demo/demo
```

Expected: `PASS (7437 cycles, 5854 instructions, CPI 1.27)` followed by
`match (5854 lines)`. The cycle count is a prediction from a cycle-level model
of the pipeline; the instruction count and trace are exact.

`demo.hex`, `demo.dump` and `demo.iss.log` are prebuilt. To rebuild after
editing `main.c` (needs `clang`, `lld` and `llvm`):

```bash
sw/demo/build.sh
```

Programs run bare-metal: no C library, RV32IM (so `*`, `/` and `%` compile to
hardware instructions), stack below 0x3F000, and the result reported through
`tohost`.
