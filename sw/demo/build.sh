#!/usr/bin/env bash
# Build demo.hex for PentaRV (needs clang and lld: sudo apt install clang lld llvm)
set -e
cd "$(dirname "$0")"
ROOT=../..
clang --target=riscv32-unknown-elf -march=rv32im -mabi=ilp32 -O1 -ffreestanding -fno-builtin \
      -nostdlib -static -fuse-ld=lld -mno-relax -T $ROOT/tests/env/link.ld \
      start.S main.c -o demo.elf
llvm-objcopy -O binary demo.elf demo.bin
python3 $ROOT/tools/elf2hex.py demo.bin demo.hex
llvm-objdump -d demo.elf > demo.dump
rm -f demo.bin
python3 $ROOT/tools/iss.py demo.hex --log demo.iss.log
