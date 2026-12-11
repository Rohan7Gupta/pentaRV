# PentaRV

**A 5-stage pipelined RISC-V processor core in Verilog (RV32IM + Zicsr + Zifencei, machine mode)**

![Language](https://img.shields.io/badge/HDL-Verilog--2005-blue)
![ISA](https://img.shields.io/badge/ISA-RV32IM__Zicsr__Zifencei-orange)
![Simulator](https://img.shields.io/badge/sim-Icarus%20Verilog-lightgrey)
![License](https://img.shields.io/badge/license-Apache--2.0-green)

PentaRV is a single-issue, in-order, 5-stage pipelined implementation of the RISC-V base integer ISA and the M (multiply/divide) extension, with machine-mode privileged support: precise exceptions, CSR instructions, `mret`, and timer, software and external interrupts. The microarchitecture follows the classic Harris & Harris pipeline, adapted from MIPS to RISC-V.

The design is checked against an executable reference model. Every test produces a commit log from the RTL, and each line must match the log of a Python instruction-set simulator that implements the same architecture.

---

## Table of Contents

- [Features](#features)
- [Microarchitecture](#microarchitecture)
- [Memory Map](#memory-map)
- [Traps and Interrupts](#traps-and-interrupts)
- [Repository Layout](#repository-layout)
- [Getting Started](#getting-started)
- [Verification](#verification)
- [Status](#status)
- [Roadmap](#roadmap)
- [References](#references)
- [License](#license)

---

## Features

- **ISA:** RV32I, M (multiply/divide), Zicsr, Zifencei; machine mode only
- **Multiply/divide:** single-cycle multiplier (all four variants from one 33×33 multiply); iterative divider with early termination. Division by zero, by 1 (or −1 for signed `div`/`rem`), and a dividend smaller in magnitude than the divisor finish in one cycle with no stall; other divides stall EX for k + 2 cycles, where k = clz(|divisor|) − clz(|dividend|) + 1 is the number of quotient bits (3 to 33 cycles, e.g. 6 for `100 / 10`). The `DIV_FAST` parameter of `muldiv.v` set to 0 gives a fixed 34-cycle divide instead, for constant-time code or a smaller design. An interrupt that arrives during a divide is taken when the divide reaches MEM: the divide is discarded and runs again after `mret`, so interrupt latency can grow by up to the divide time.
- **Pipeline:** IF, ID, EX, MEM, WB, with a valid bit per stage
- **Hazards:**
  - Full forwarding from EX/MEM and MEM/WB into EX
  - One-cycle stall when an instruction needs a load result (or CSR read) from the instruction just before it
  - Branches and jumps resolve in EX; two younger instructions are flushed when one is taken
  - Register file writes are bypassed to reads in the same cycle
- **Precise traps:** MEM is the commit point. Stores, CSR writes, `mret`, trap entry and interrupts all happen there, so a trapping or interrupted instruction never leaves partial side effects.
- **CSRs:** `mstatus`, `misa`, `mie`, `mip`, `mtvec` (direct and vectored), `mscratch`, `mepc`, `mcause`, `mtval`, `mcountinhibit`, `mcycle[h]`, `minstret[h]`, `cycle[h]`, `time[h]`, `instret[h]`, `mvendorid`, `marchid`, `mimpid`, `mhartid`
- **Timer:** CLINT-compatible `msip`, `mtimecmp` and `mtime` at the standard addresses

## Microarchitecture

![PentaRV 5-stage pipeline datapath (original version)](docs/datapath-v1.jpg)

*The diagram shows the original datapath. The current design adds the CSR file and trap logic in MEM, and moves load alignment to WB.*

| Stage | Module(s) | Responsibility |
|-------|-----------|----------------|
| **IF** | `fetch.v`, `PC_module.v` | PC register; next PC from PC+4, a branch/jump target (EX), or a trap vector / `mepc` (MEM); IF/ID register |
| **ID** | `decode.v`, `Control.v`, `immGen.v`, `RegFile.v` | Decode and legality check, immediates, register read; illegal instruction, `ecall` and `ebreak` exceptions; ID/EX register |
| **EX** | `execute.v`, `alu.v`, `muldiv.v` | Forwarding muxes, ALU (which also evaluates branch conditions), multiply/divide, jump targets, misaligned-target exception; EX/MEM register |
| **MEM** | `memory.v`, `CSR_RegFile.v`, `processor.v` | Store byte lanes and masks, load/store exceptions, CSR read/write, trap entry, `mret`, interrupts (the commit point); MEM/WB register |
| **WB** | `writeback.v` | Load alignment and sign extension, result select |
| — | `hazard.v` | Forwarding control, load-use stall, divide stall, flushes |
| — | `processor.v` | Wires the stages together; commit and trap logic |
| — | `pentarv_soc.v`, `MEM.v`, `clint.v` | System: memory, timer, address decoding |

The ALU uses one 33-bit subtraction for SUB, SLT, SLTU and all six branch conditions, and one right shifter for both shift directions (the left shift reverses the operand bits); both tricks are from swapforth/J1.

## Memory Map

| Address range | Size | Region |
|---------------|------|--------|
| `0x0000_0000` – `0x0003_FFFF` | 256 KiB | RAM (code and data); execution starts at `0x0` |
| `0x0200_0000` | 4 B | CLINT `msip` |
| `0x0200_4000` – `0x0200_4007` | 8 B | CLINT `mtimecmp` |
| `0x0200_BFF8` – `0x0200_BFFF` | 8 B | CLINT `mtime` (counts clock cycles) |

Loads and stores must be naturally aligned; misaligned accesses trap. The whole `0x0200_xxxx` block is decoded as the CLINT and accepts word accesses only; unused CLINT offsets read 0 and ignore writes. Any address outside RAM and the CLINT raises an access fault.

## Traps and Interrupts

| `mcause` | Event | Raised in |
|----------|-------|-----------|
| 0 | Instruction address misaligned (on the branch or jump) | EX |
| 1 | Instruction access fault | IF |
| 2 | Illegal instruction (`mtval` = instruction bits) | ID, or MEM for CSR accesses |
| 3 | Breakpoint (`ebreak`) | ID |
| 4 / 6 | Load / store address misaligned | MEM |
| 5 / 7 | Load / store access fault | MEM |
| 11 | Environment call from M-mode (`ecall`) | ID |
| 0x8000_0003 | Machine software interrupt | MEM |
| 0x8000_0007 | Machine timer interrupt | MEM |
| 0x8000_000B | Machine external interrupt | MEM |

Exceptions travel with their instruction and are taken when it reaches MEM. Interrupts are taken on the instruction in MEM, which does not execute; `mepc` points to it.

## Repository Layout

```
pentaRV/
├── rtl/                     RTL (MEM.v is a simulation model; FPGA memories come later)
│   ├── processor.v          core top: stages, commit and trap logic
│   ├── fetch.v  PC_module.v                       IF
│   ├── decode.v  Control.v  immGen.v  RegFile.v   ID
│   ├── execute.v  alu.v  muldiv.v                 EX
│   ├── memory.v  CSR_RegFile.v                    MEM
│   ├── writeback.v                                WB
│   ├── hazard.v             forwarding, stalls, flushes
│   ├── pentarv_soc.v        system: core + MEM + CLINT
│   ├── MEM.v  clint.v
│   └── defines.v            shared macros (included, not compiled)
├── tb/tb_top.v              testbench: loads a program, writes the commit log
├── sim/Makefile             build, run, compare, regress, lint
├── tests/
│   ├── custom/              PentaRV-specific tests (CSRs, interrupts, hazards, multiply/divide, random)
│   ├── env/link.ld          link script for the memory map
│   └── build/               prebuilt programs (.hex), disassembly, reference logs
├── tools/
│   ├── iss.py               reference instruction-set simulator
│   ├── tracediff.py         compares RTL and ISS commit logs
│   ├── regress.py           runs the whole suite
│   ├── build_tests.sh       rebuilds tests/build
│   ├── gen_random.py        random test generator
│   └── elf2hex.py
├── third_party/riscv-tests  official RISC-V tests (git submodule)
├── docs/                    diagrams
└── documents/               RISC-V specifications and reference material
```

## Getting Started

### Prerequisites

- [Icarus Verilog](https://steveicarus.github.io/iverilog/) 11 or newer, and Python 3
- Optional: [GTKWave](https://gtkwave.sourceforge.net/) for waveforms, [Verilator](https://www.veripool.org/verilator/) for lint

```bash
sudo apt-get install iverilog gtkwave verilator     # Debian/Ubuntu
```

### Run the regression

```bash
git clone --recursive https://github.com/Rohan7Gupta/pentaRV.git
cd pentaRV
make -C sim regress
```

This runs every test in `tests/build` on the RTL and compares each commit log with the reference log. The prebuilt programs mean no RISC-V compiler is needed.

### Other targets

```bash
make -C sim run  TEST=rv32ui-p-add     # one test; log in sim/build/<test>.rtl.log
make -C sim diff TEST=rv32ui-p-add     # one test, compared line by line with the ISS
make -C sim wave TEST=rv32ui-p-add     # one test with a VCD, opened in GTKWave
make -C sim lint                       # Verilator lint
```

On Windows, use WSL or MSYS2 with the same commands.

### Rebuilding the test programs

`tools/build_tests.sh` rebuilds `tests/build` from the riscv-tests submodule and `tests/custom`. It needs clang with lld (any recent LLVM) or a RISC-V GNU toolchain (`riscv64-unknown-elf-gcc`).

```bash
git submodule update --init --recursive
tools/build_tests.sh
```

## Verification

| Layer | What it checks |
|-------|----------------|
| `tools/iss.py` | Executable specification of the architecture: RV32IM, Zicsr, the CSR set, trap and interrupt rules, the memory map |
| riscv-tests `rv32ui` (42 tests) | Every user-level instruction, including forwarding and load-use cases |
| riscv-tests `rv32um` (8 tests) | Every multiply, divide and remainder instruction, including division by zero and overflow |
| riscv-tests `rv32mi` (14 tests) | Illegal instructions, misaligned accesses and fetches, `ecall`/`ebreak`, CSR access, counters |
| `tests/custom` (13 tests) | `mscratch` read/modify/write, read-only and missing CSRs, software and timer interrupts in direct and vectored mode, hazards on load and CSR results, `minstret` and `mcountinhibit`; multiply/divide in the pipeline (forwarding, divide after a load, back-to-back divides, a trap cancelling a divide, an interrupt during a divide, divides around branches, `fence.i` and `mret`); divider fast paths and early termination on boundary operands, with forwarding into and out of 1-cycle divides; random programs with and without RV32M |
| `tools/tracediff.py` | Every committed instruction (PC, instruction, register write, memory access) and every trap must match the ISS exactly. Timing-dependent reads (`mcycle`, `time`, `mtime`) are not compared. |

Not run, because PentaRV deliberately omits the feature: `rv32mi-breakpoint` (debug triggers), `rv32mi-pmpaddr` (PMP) and `rv32ui-ma_data` (misaligned accesses in hardware; PentaRV traps instead).

Two rules for writing tests that compare cleanly: self-modifying code must execute `fence.i` before running the modified instructions (the pipeline fetches ahead, which the spec allows), and values read from `mcycle`, `time` or `mtime` must not flow into other registers, since cycle counts differ between the RTL and the ISS.

## Status

| Area | Status |
|------|--------|
| RV32I, Zicsr, Zifencei | ✅ |
| RV32M (multiply/divide) | ✅ |
| Forwarding, load-use stall, branch flush | ✅ |
| Precise exceptions, `ecall`, `ebreak`, `mret` | ✅ |
| Timer and software interrupts; vectored `mtvec` | ✅ |
| External interrupt input (`irq_external`) | ✅ implemented, not yet exercised by a test (the testbench ties it low) |
| Counters (`mcycle`, `minstret`, `time`, `mcountinhibit`); `mstatush`, `mconfigptr` and HPM counters read as zero | ✅ |
| FPGA version (synchronous block RAM, UART, boot loader) | 🚧 Planned |
| Xpai ML extension | 🚧 Planned |

## Roadmap

- [x] Load-use stall and single-driver hazard/flush logic
- [x] Precise traps, Zicsr, `mret`, interrupts, counters
- [x] Self-checking regression: riscv-tests, ISS trace comparison, CI
- [x] RV32M extension (single-cycle multiply, early-terminating iterative divide)
- [ ] FPGA-ready memories (synchronous block RAM), UART boot loader, board bring-up
- [ ] Xpai ML instructions and accelerator

## References

- D. M. Harris and S. L. Harris, *Digital Design and Computer Architecture: RISC-V Edition*, whose 5-stage pipeline this design follows
- A. Waterman and K. Asanović (eds.), *The RISC-V Instruction Set Manual, Volume I: Unprivileged ISA*
- A. Waterman and K. Asanović (eds.), *The RISC-V Instruction Set Manual, Volume II: Privileged Architecture*
- [riscv-tests](https://github.com/riscv-software-src/riscv-tests), the official RISC-V ISA tests
- J. Winans, *RISC-V Assembly Language Programming* (`documents/rvalp.pdf`), and John's Basement RISC-V lecture series (YouTube)
- R. Baruch, *LMARV-1 reboot* video series
- [rvcodec.js](https://luplab.gitlab.io/rvcodecjs/), a RISC-V instruction encoder/decoder
- Divider early termination and fast paths (`rtl/muldiv.v`) follow published designs:
  - [CVA6](https://github.com/openhwgroup/cva6) `serdiv` (OpenHW Group): leading-zero alignment of the operands, early exit, one-cycle divide by zero
  - [CV32E40P user manual](https://docs.openhwgroup.org/projects/cv32e40p-user-manual/) (OpenHW Group): divide latency set by the divisor's leading zeros
  - [Rocket Chip](https://github.com/chipsalliance/rocket-chip) `MulDiv` (`divEarlyOut`) and [VexRiscv](https://github.com/SpinalHDL/VexRiscv) `MulDivIterativePlugin`: early-out and unrolled iterative dividers
  - E. Matthews, A. Lu, Z. Fang and L. Shannon, "Rethinking Integer Divider Design for FPGA-based Soft-Processors", FCCM 2019 (the Quick-Div divider)
  - M. Angioli et al., "Design, Implementation and Evaluation of a New Variable Latency Integer Division Scheme", *IEEE Transactions on Computers*, 2024
- Related open-source cores used for reference:
  - [merldsu/RISCV_Pipeline_Core](https://github.com/merldsu/RISCV_Pipeline_Core)
  - [Moo-osama/RISCV-verilog](https://github.com/Moo-osama/RISCV-verilog)
  - [Fahad-Habib/RISC-V-Pipelined-Processor-with-CSR](https://github.com/Fahad-Habib/RISC-V-Pipelined-Processor-with-CSR)

## License

Distributed under the Apache License 2.0. See [`LICENSE`](LICENSE). The riscv-tests submodule has its own license.

## Author

**Rohan Gupta**: [@Rohan7Gupta](https://github.com/Rohan7Gupta)
