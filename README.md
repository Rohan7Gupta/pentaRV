# PentaRV

**A 5-stage pipelined RV32I RISC-V processor core in Verilog**

![Language](https://img.shields.io/badge/HDL-Verilog--2005-blue)
![ISA](https://img.shields.io/badge/ISA-RV32I-orange)
![Simulator](https://img.shields.io/badge/sim-Icarus%20Verilog-lightgrey)
![License](https://img.shields.io/badge/license-Apache--2.0-green)

PentaRV is a single-issue, in-order, 5-stage pipelined implementation of the RISC-V base integer ISA (RV32I) with machine-mode exception handling. The microarchitecture follows the classic Harris & Harris pipelined design, adapted from MIPS to RISC-V, and adds a machine-mode CSR file for precise traps.

The project is written for learning and experimentation: the RTL is small (~1k lines), readable, and simulates with open-source tools.

---

## Table of Contents

- [Features](#features)
- [Microarchitecture](#microarchitecture)
- [Memory Map](#memory-map)
- [Exceptions and Traps](#exceptions-and-traps)
- [Repository Layout](#repository-layout)
- [Getting Started](#getting-started)
- [Writing and Running Programs](#writing-and-running-programs)
- [Current Status and Limitations](#current-status-and-limitations)
- [Roadmap](#roadmap)
- [References](#references)
- [License](#license)

---

## Features

- **ISA:** RV32I base integer instruction set (ALU, immediate, load/store, branch, `JAL`/`JALR`, `LUI`/`AUIPC`)
- **Pipeline:** 5 stages: Fetch, Decode, Execute, Memory, Writeback
- **Hazard handling:**
  - Full data forwarding from the MEM and WB stages to EX
  - Branches and jumps resolved in EX; the wrong-path instructions in IF/ID are flushed
  - Register file writes on the falling clock edge, so WB→ID needs no forwarding
- **Memory:** unified, byte-addressable, little-endian, 256 KiB, with byte/halfword/word loads and stores (sign- and zero-extended)
- **Privileged support (M-mode):**
  - CSRs: `mstatus`, `mie`, `mip`, `mtvec`, `mepc`, `mcause`, `mtval`, `mvendorid`, `marchid`
  - Synchronous exceptions for causes 0–7 (see [below](#exceptions-and-traps)) with a full pipeline flush and redirect to `mtvec`
- **ALU:** a single 33-bit subtractor handles `SUB` and every comparison, and one shifter handles left and right shifts (bit-reversal trick from swapforth/J1)

## Microarchitecture

![PentaRV 5-stage pipeline datapath](RV32%205-stage%20pipeline%20data-path%20(7).jpg)

| Stage | Module(s) | Responsibility |
|-------|-----------|----------------|
| **IF** | `fetch.v`, `PC_module.v` | PC register, next-PC select (PC+4 / branch target / trap vector), IF/ID register |
| **ID** | `decode.v`, `Control.v`, `immGen.v`, `RegFile.v` | Instruction decode, control signals, immediate generation, register read, illegal-instruction detection |
| **EX** | `execute.v`, `alu.v` | Operand forwarding muxes, ALU, branch condition, branch/jump target computation |
| **MEM** | `memory.v`, `MEM.v` | Store byte-lane/mask generation, load alignment and sign extension, misalignment and access-fault detection |
| **WB** | `writeback.v` | Selects ALU result or load data for write-back |
| — | `hazard.v` | Forwarding unit and branch flush control |
| — | `CSR_RegFile.v` | Machine-mode CSRs, trap entry, next-PC on trap |
| — | `processor.v` | Top-level integration of all stages |

## Memory Map

Memory is unified (instructions and data share one array) and byte-addressable. Word accesses must be 4-byte aligned and halfword accesses 2-byte aligned.

| Address range | Size | Region |
|---------------|------|--------|
| `0x0000_0000` – `0x0000_1FFF` | 8 KiB | Code (loaded from `memfile.hex`) |
| `0x0000_2000` – `0x0000_3FFF` | 8 KiB | Trap vector table (`mtvec = 0x2000`) + reserved |
| `0x0000_4000` – `0x0003_FFFF` | 240 KiB | Data |

## Exceptions and Traps

The following synchronous exceptions from the RISC-V Privileged Specification are detected:

| `mcause` | Exception | Detected in |
|----------|-----------|-------------|
| 0 | Instruction address misaligned | MEM unit (fetch port) |
| 1 | Instruction access fault | MEM unit (fetch port) |
| 2 | Illegal instruction | Decode |
| 4 | Load address misaligned | MEM unit |
| 5 | Load access fault | MEM unit |
| 6 | Store/AMO address misaligned | MEM unit |
| 7 | Store/AMO access fault | MEM unit |

When an exception occurs, the faulting PC is saved in `mepc`, the cause in `mcause` and the faulting address or instruction bits in `mtval`; all pipeline stages are then flushed and fetch continues at `mtvec`. The default handler at `0x2000` is an `ebreak`, which stops simulation, so a trap currently ends the run. `ecall` likewise ends simulation.

## Repository Layout

```
pentaRV/
├── code/                    RTL, testbench and build files
│   ├── processor.v          Top-level core
│   ├── fetch.v  decode.v  execute.v  memory.v  writeback.v
│   ├── alu.v  Control.v  immGen.v  RegFile.v  PC_module.v
│   ├── hazard.v             Forwarding + flush logic
│   ├── CSR_RegFile.v        Machine-mode CSRs and trap logic
│   ├── MEM.v                Unified memory model (simulation)
│   ├── defines.v            Opcode / funct3 / ALU-op macros
│   ├── top_tb.v             Testbench
│   ├── memfile.hex          Program image loaded at reset
│   ├── memfile_tests        Collection of hand-written test programs
│   └── Makefile
├── documents/               RISC-V specifications and reference material
└── RV32 5-stage pipeline data-path (7).jpg
```

## Getting Started

### Prerequisites

- [Icarus Verilog](https://steveicarus.github.io/iverilog/) (`iverilog`, `vvp`)
- [GTKWave](https://gtkwave.sourceforge.net/) to view waveforms (optional)

On Debian/Ubuntu:

```bash
sudo apt-get install iverilog gtkwave
# or
cd code && make install
```

### Build and simulate

```bash
git clone https://github.com/Rohan7Gupta/pentaRV.git
cd pentaRV/code

make            # compile, simulate and open GTKWave
make compile    # compile only
make simulate   # run the simulation
make view       # open rv32i.vcd in GTKWave
make clean      # remove generated files
```

On Windows with MinGW, use `mingw32-make` in place of `make`.

The simulation produces:

- `rv32i.vcd`: waveform dump of the whole design
- `memory_dump.txt`: full memory contents at the end of the run
- console messages for every memory write and every trap taken

## Writing and Running Programs

1. Write an RV32I program and assemble it to machine code, for example with the [rvcodec.js](https://luplab.gitlab.io/rvcodecjs/) online encoder or the RISC-V GNU toolchain (`riscv64-unknown-elf-as -march=rv32i`, then `objcopy -O verilog`).
2. Put the instructions in `code/memfile.hex`, one 32-bit word per line in hex, starting at address 0 (`@00000000`).
3. End the program with `ecall` (`00000073`) to stop simulation.
4. Run `make` and check `memory_dump.txt` and the waveform.

Example programs live in `code/memfile_tests`.

## Current Status and Limitations

| Area | Status |
|------|--------|
| RV32I computational, load/store, branch, jump | ✅ Implemented |
| Data forwarding (EX/MEM, MEM/WB → EX) | ✅ Implemented |
| Branch/jump flush | ✅ Implemented |
| Exceptions, causes 0–7 | ✅ Implemented |
| Load-use hazard stall | ⚠️ Not yet: insert one `nop` between a load and an instruction that uses its result |
| CSR instructions (`csrrw`, `csrrs`, `csrrc`, …, Zicsr) | 🚧 Planned |
| `mret` | 🚧 Planned |
| Interrupts (timer / external) | 🚧 Planned (CSR support stubbed) |
| Memory-mapped I/O | 🚧 Planned |
| `fence` | ➖ Not needed (single hart, in-order) |

## Roadmap

- [ ] Hazard unit with load-use stall and pipeline-register enables
- [ ] Zicsr instructions and `mret`, for complete trap entry and return
- [ ] Machine timer and external interrupts (`mtime`/`mtimecmp`, `mie`/`mip`)
- [ ] Self-checking regression suite, plus compliance testing with [riscv-tests](https://github.com/riscv-software-src/riscv-tests) / [riscv-arch-test](https://github.com/riscv-non-isa/riscv-arch-test)
- [ ] Working GitHub Actions CI that runs the regression on every push
- [ ] Synthesizable cleanup (separate instruction/data ports, no simulation-only constructs) and an FPGA build
- [ ] Memory-mapped UART/GPIO peripherals
- [ ] RV32M extension

## References

- D. M. Harris and S. L. Harris, *Digital Design and Computer Architecture: RISC-V Edition*, whose 5-stage pipeline this design follows
- A. Waterman and K. Asanović (eds.), *The RISC-V Instruction Set Manual, Volume I: Unprivileged ISA*
- A. Waterman and K. Asanović (eds.), *The RISC-V Instruction Set Manual, Volume II: Privileged Architecture*
- J. Winans, *RISC-V Assembly Language Programming* (`documents/rvalp.pdf`), and John's Basement RISC-V lecture series (YouTube)
- R. Baruch, *LMARV-1 reboot* video series
- swapforth/J1, the source of the ALU comparison and shifter tricks
- [rvcodec.js](https://luplab.gitlab.io/rvcodecjs/), a RISC-V instruction encoder/decoder
- Related open-source cores used for reference:
  - [merldsu/RISCV_Pipeline_Core](https://github.com/merldsu/RISCV_Pipeline_Core)
  - [Moo-osama/RISCV-verilog](https://github.com/Moo-osama/RISCV-verilog)
  - [Fahad-Habib/RISC-V-Pipelined-Processor-with-CSR](https://github.com/Fahad-Habib/RISC-V-Pipelined-Processor-with-CSR)

## License

Distributed under the Apache License 2.0. See [`LICENSE`](LICENSE).

## Author

**Rohan Gupta**: [@Rohan7Gupta](https://github.com/Rohan7Gupta)
