#!/usr/bin/env bash
# Build the PentaRV test programs into tests/build/<name>.hex (+ .dump, .iss.log).
#
#   tools/build_tests.sh [path/to/riscv-tests]
#
# Needs either clang/lld (any recent LLVM, riscv32 target) or a RISC-V GNU
# toolchain (riscv64-unknown-elf-gcc or riscv32-unknown-elf-gcc). The riscv-tests
# repository defaults to third_party/riscv-tests (git submodule).
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/.." && pwd)
RT=${1:-$ROOT/third_party/riscv-tests}
OUT=$ROOT/tests/build
LINK=$ROOT/tests/env/link.ld
ENV=$RT/env/p
MACROS=$RT/isa/macros/scalar
mkdir -p "$OUT"

if command -v clang >/dev/null && command -v ld.lld >/dev/null &&
   command -v llvm-objcopy >/dev/null && command -v llvm-objdump >/dev/null; then
  CC=(clang --target=riscv32-unknown-elf -fuse-ld=lld)
  OBJCOPY=llvm-objcopy; OBJDUMP=llvm-objdump
else
  for p in riscv64-unknown-elf riscv32-unknown-elf; do
    if command -v $p-gcc >/dev/null; then
      CC=($p-gcc); OBJCOPY=$p-objcopy; OBJDUMP=$p-objdump; break
    fi
  done
fi
[ -n "${CC:-}" ] || { echo "no RISC-V toolchain found (clang + lld + llvm-objcopy/objdump, or riscv*-elf-gcc)"; exit 1; }
FLAGS=(-march=rv32im_zicsr_zifencei -mabi=ilp32 -mno-relax -nostdlib -static -T "$LINK")

# Tests that need features PentaRV deliberately does not implement:
#   breakpoint (debug triggers), pmpaddr (PMP),
#   ma_data (misaligned loads/stores in hardware; PentaRV traps instead)
SKIP="rv32mi-p-breakpoint rv32mi-p-pmpaddr rv32ui-p-ma_data"

build() {   # build <name> <source> <include dirs...>
  local name=$1 src=$2; shift 2
  local inc=(); for d in "$@"; do inc+=(-I "$d"); done
  # build inside $OUT with relative names so the .dump files hold no
  # machine-specific paths
  ( cd "$OUT" &&
    "${CC[@]}" "${FLAGS[@]}" "${inc[@]}" "$src" -o "$name.elf" &&
    $OBJCOPY -O binary "$name.elf" "$name.bin" &&
    python3 "$ROOT/tools/elf2hex.py" "$name.bin" "$name.hex" &&
    $OBJDUMP -d "$name.elf" > "$name.dump" &&
    rm -f "$name.bin" "$name.elf" )
}

list=()
for suite in rv32ui rv32um rv32mi; do
  for f in "$RT"/isa/$suite/*.S; do
    name=$suite-p-$(basename "$f" .S)
    case " $SKIP " in *" $name "*) continue ;; esac
    build "$name" "$f" "$ENV" "$MACROS" "$RT/isa/$suite"
    list+=("$name")
  done
done
for f in "$ROOT"/tests/custom/*.S; do
  [ -e "$f" ] || continue
  name=custom-$(basename "$f" .S)
  build "$name" "$f" "$ENV" "$MACROS" "$ROOT/tests/env"
  list+=("$name")
done

# Reference commit logs from the ISS
: > "$OUT/tests.txt"
for name in "${list[@]}"; do
  echo "$name" >> "$OUT/tests.txt"
  if python3 "$ROOT/tools/iss.py" "$OUT/$name.hex" --log "$OUT/$name.iss.log" > /dev/null; then
    printf "  %-28s ISS PASS\n" "$name"
  else
    printf "  %-28s ISS FAIL\n" "$name"
  fi
done
echo "built ${#list[@]} tests into $OUT"
