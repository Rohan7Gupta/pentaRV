#!/usr/bin/env python3
"""PentaRV reference model: an instruction-set simulator (ISS) for the
architecture the RTL implements.

Architecture: RV32IM + Zicsr + Zifencei, machine mode only, 256 KiB RAM at 0x0,
CLINT-style timer at 0x0200_0000. This file is the executable specification:
the RTL must produce the same commit log for every test (see tools/tracediff.py).

Usage:
    iss.py program.hex [--log commit.log] [--max-insns N] [--tohost ADDR]

Exit code 0 = test passed (wrote 1 to tohost), 1 = failed, 2 = timeout.
"""
import argparse
import sys

MASK32 = 0xFFFFFFFF

RAM_BASE, RAM_SIZE = 0x00000000, 256 * 1024
CLINT_BASE, CLINT_SIZE = 0x02000000, 0x10000
MSIP_ADDR = 0x02000000
MTIMECMP_LO, MTIMECMP_HI = 0x02004000, 0x02004004
MTIME_LO, MTIME_HI = 0x0200BFF8, 0x0200BFFC

# CSR addresses
CSR = dict(
    mstatus=0x300, misa=0x301, mie=0x304, mtvec=0x305, mcountinhibit=0x320,
    mscratch=0x340, mepc=0x341, mcause=0x342, mtval=0x343, mip=0x344,
    mcycle=0xB00, minstret=0xB02, mcycleh=0xB80, minstreth=0xB82,
    cycle=0xC00, time=0xC01, instret=0xC02, cycleh=0xC80, timeh=0xC81,
    instreth=0xC82, mvendorid=0xF11, marchid=0xF12, mimpid=0xF13, mhartid=0xF14,
)
MISA_VALUE = 0x40001100          # MXL=1 (RV32), extensions I and M
MSTATUS_MIE, MSTATUS_MPIE = 1 << 3, 1 << 7
MSTATUS_MPP = 3 << 11            # hardwired to M
MIE_MASK = (1 << 3) | (1 << 7) | (1 << 11)   # MSIE, MTIE, MEIE
# CSRs whose values depend on timing; the trace diff ignores the values read
# CSRs that exist but read as zero and ignore writes: mstatush, mconfigptr,
# mhpmevent3-31, mhpmcounter3-31(h); and the read-only hpmcounter3-31(h)
ZERO_CSRS = ({0x310, 0xF15} | set(range(0x323, 0x340)) | set(range(0xB03, 0xB20)) |
             set(range(0xB83, 0xBA0)) | set(range(0xC03, 0xC20)) | set(range(0xC83, 0xCA0)))


def sext(v, bits):
    v &= (1 << bits) - 1
    return v - (1 << bits) if v >> (bits - 1) else v


class Trap(Exception):
    def __init__(self, cause, tval):
        super().__init__()
        self.cause, self.tval = cause, tval & MASK32


class Hart:
    def __init__(self, image, log=None):
        self.ram = bytearray(RAM_SIZE)
        self.ram[:len(image)] = image
        self.x = [0] * 32
        self.pc = 0
        self.log = log
        # CSR state
        self.mstatus = 0          # only MIE / MPIE stored; MPP reads as 3
        self.mie = 0
        self.mtvec = 0
        self.mscratch = 0
        self.mepc = 0
        self.mcause = 0
        self.mtval = 0
        self.mcountinhibit = 0
        self.mcycle = 0
        self.minstret = 0
        # CLINT
        self.msip = 0
        self.mtime = 0
        self.mtimecmp = 0xFFFFFFFFFFFFFFFF
        self.ext_irq = 0
        self.tohost = None
        # per-instruction bookkeeping for the log
        self._wrote_instret = False
        self._wrote_cycle = False

    # ------------------------------------------------------------- memory
    def _in_ram(self, a, n):
        return RAM_BASE <= a and a + n <= RAM_BASE + RAM_SIZE

    def load(self, a, n, cause=5):
        if self._in_ram(a, n):
            return int.from_bytes(self.ram[a:a + n], "little")
        if n == 4 and CLINT_BASE <= a < CLINT_BASE + CLINT_SIZE:
            if a == MSIP_ADDR:
                return self.msip
            if a == MTIMECMP_LO:
                return self.mtimecmp & MASK32
            if a == MTIMECMP_HI:
                return self.mtimecmp >> 32
            if a == MTIME_LO:
                return self.mtime & MASK32
            if a == MTIME_HI:
                return self.mtime >> 32
            return 0
        raise Trap(cause, a)

    def store(self, a, n, v):
        v &= (1 << (8 * n)) - 1
        if self._in_ram(a, n):
            self.ram[a:a + n] = v.to_bytes(n, "little")
            return
        if n == 4 and CLINT_BASE <= a < CLINT_BASE + CLINT_SIZE:
            if a == MSIP_ADDR:
                self.msip = v & 1
            elif a == MTIMECMP_LO:
                self.mtimecmp = (self.mtimecmp & ~MASK32) | v
            elif a == MTIMECMP_HI:
                self.mtimecmp = (self.mtimecmp & MASK32) | (v << 32)
            elif a == MTIME_LO:
                self.mtime = (self.mtime & ~MASK32) | v
            elif a == MTIME_HI:
                self.mtime = (self.mtime & MASK32) | (v << 32)
            return
        raise Trap(7, a)

    # ---------------------------------------------------------------- CSRs
    def mip(self):
        return (self.msip << 3) | ((self.mtime >= self.mtimecmp) << 7) | (self.ext_irq << 11)

    def csr_read(self, addr):
        c = CSR
        if addr == c["mstatus"]:
            return self.mstatus | MSTATUS_MPP
        if addr == c["misa"]:
            return MISA_VALUE
        if addr == c["mie"]:
            return self.mie
        if addr == c["mtvec"]:
            return self.mtvec
        if addr == c["mcountinhibit"]:
            return self.mcountinhibit
        if addr == c["mscratch"]:
            return self.mscratch
        if addr == c["mepc"]:
            return self.mepc
        if addr == c["mcause"]:
            return self.mcause
        if addr == c["mtval"]:
            return self.mtval
        if addr == c["mip"]:
            return self.mip()
        if addr in (c["mcycle"], c["cycle"]):
            return self.mcycle & MASK32
        if addr in (c["mcycleh"], c["cycleh"]):
            return self.mcycle >> 32
        if addr in (c["minstret"], c["instret"]):
            return self.minstret & MASK32
        if addr in (c["minstreth"], c["instreth"]):
            return self.minstret >> 32
        if addr == c["time"]:
            return self.mtime & MASK32
        if addr == c["timeh"]:
            return self.mtime >> 32
        if addr in (c["mvendorid"], c["marchid"], c["mimpid"], c["mhartid"]):
            return 0
        if addr in ZERO_CSRS:
            return 0
        return None                       # not implemented -> illegal

    def csr_write(self, addr, v):
        c = CSR
        v &= MASK32
        if addr == c["mstatus"]:
            self.mstatus = v & (MSTATUS_MIE | MSTATUS_MPIE)
        elif addr == c["misa"]:
            pass                          # WARL, read-only in practice
        elif addr == c["mie"]:
            self.mie = v & MIE_MASK
        elif addr == c["mtvec"]:
            self.mtvec = v & 0xFFFFFFFD   # MODE: direct (0) or vectored (1)
        elif addr == c["mcountinhibit"]:
            self.mcountinhibit = v & 0x5  # CY and IR
        elif addr == c["mscratch"]:
            self.mscratch = v
        elif addr == c["mepc"]:
            self.mepc = v & 0xFFFFFFFC
        elif addr == c["mcause"]:
            self.mcause = v
        elif addr == c["mtval"]:
            self.mtval = v
        elif addr == c["mip"] or addr in ZERO_CSRS:
            pass                          # read-only bits / hardwired zero
        elif addr == c["mcycle"]:
            self.mcycle = (self.mcycle & ~MASK32) | v
            self._wrote_cycle = True
        elif addr == c["mcycleh"]:
            self.mcycle = (self.mcycle & MASK32) | (v << 32)
            self._wrote_cycle = True
        elif addr == c["minstret"]:
            self.minstret = (self.minstret & ~MASK32) | v
            self._wrote_instret = True
        elif addr == c["minstreth"]:
            self.minstret = (self.minstret & MASK32) | (v << 32)
            self._wrote_instret = True
        else:
            raise AssertionError("csr_write on unchecked CSR %x" % addr)

    # --------------------------------------------------------------- traps
    def take_trap(self, cause, tval, interrupt=False):
        self.mepc = self.pc
        self.mcause = ((1 << 31) | cause) if interrupt else cause
        self.mtval = tval
        mie = 1 if self.mstatus & MSTATUS_MIE else 0
        self.mstatus = (MSTATUS_MPIE if mie else 0)
        base = self.mtvec & 0xFFFFFFFC
        if interrupt and (self.mtvec & 1):
            self.pc = (base + 4 * cause) & MASK32
        else:
            self.pc = base
        if self.log:
            self.log.write("trap %08x %08x %08x\n" % (self.mcause, self.mepc, self.mtval))

    def pending_interrupt(self):
        if not (self.mstatus & MSTATUS_MIE):
            return None
        p = self.mip() & self.mie
        for code in (11, 3, 7):           # MEI > MSI > MTI
            if p & (1 << code):
                return code
        return None

    # ---------------------------------------------------------------- step
    def step(self):
        """Execute one instruction (or take one trap). Advances time by one."""
        # counter inhibit as it was before this instruction (a write to
        # mcountinhibit takes effect from the next instruction)
        self._inhibit = self.mcountinhibit
        irq = self.pending_interrupt()
        if irq is not None:
            self.take_trap(irq, 0, interrupt=True)
            self._tick(retired=False)
            return
        self._wrote_instret = self._wrote_cycle = False
        pc = self.pc
        try:
            if not self._in_ram(pc, 4):
                raise Trap(1, pc)
            insn = self.load(pc, 4)
            entry = self.execute(pc, insn)
        except Trap as t:
            self.take_trap(t.cause, t.tval)
            self._tick(retired=False)
            return
        if self.log:
            self.log.write(entry + "\n")
        self._tick(retired=True)

    def _tick(self, retired):
        if not (self._inhibit & 1) and not self._wrote_cycle:
            self.mcycle = (self.mcycle + 1) & 0xFFFFFFFFFFFFFFFF
        if retired and not (self._inhibit & 4) and not self._wrote_instret:
            self.minstret = (self.minstret + 1) & 0xFFFFFFFFFFFFFFFF
        self.mtime = (self.mtime + 1) & 0xFFFFFFFFFFFFFFFF
        self._wrote_instret = self._wrote_cycle = False

    def execute(self, pc, insn):
        x = self.x
        op = insn & 0x7F
        rd = (insn >> 7) & 31
        f3 = (insn >> 12) & 7
        rs1 = (insn >> 15) & 31
        rs2 = (insn >> 20) & 31
        f7 = insn >> 25
        a, b = x[rs1], x[rs2]
        imm_i = sext(insn >> 20, 12)
        imm_s = sext(((insn >> 25) << 5) | ((insn >> 7) & 31), 12)
        imm_b = sext((((insn >> 31) & 1) << 12) | (((insn >> 7) & 1) << 11) |
                     (((insn >> 25) & 0x3F) << 5) | (((insn >> 8) & 0xF) << 1), 13)
        imm_u = insn & 0xFFFFF000
        imm_j = sext((((insn >> 31) & 1) << 20) | (((insn >> 12) & 0xFF) << 12) |
                     (((insn >> 20) & 1) << 11) | (((insn >> 21) & 0x3FF) << 1), 21)
        illegal = Trap(2, insn)

        result = None                     # value written to rd, if any
        next_pc = (pc + 4) & MASK32
        extra = ""

        def jump(target):
            target &= MASK32
            if target & 3:
                raise Trap(0, target)
            return target

        if op == 0x37:                                     # LUI
            result = imm_u
        elif op == 0x17:                                   # AUIPC
            result = (pc + imm_u) & MASK32
        elif op == 0x6F:                                   # JAL
            next_pc = jump(pc + imm_j)
            result = (pc + 4) & MASK32
        elif op == 0x67:                                   # JALR
            if f3 != 0:
                raise illegal
            next_pc = jump((a + imm_i) & ~1)
            result = (pc + 4) & MASK32
        elif op == 0x63:                                   # branches
            sa, sb = sext(a, 32), sext(b, 32)
            conds = {0: a == b, 1: a != b, 4: sa < sb, 5: sa >= sb, 6: a < b, 7: a >= b}
            if f3 not in conds:
                raise illegal
            if conds[f3]:
                next_pc = jump(pc + imm_b)
        elif op == 0x03:                                   # loads
            sizes = {0: 1, 1: 2, 2: 4, 4: 1, 5: 2}
            if f3 not in sizes:
                raise illegal
            n = sizes[f3]
            addr = (a + imm_i) & MASK32
            if addr % n:
                raise Trap(4, addr)
            v = self.load(addr, n, cause=5)
            result = sext(v, 8 * n) & MASK32 if f3 < 4 else v
            extra = " ld %08x" % addr
        elif op == 0x23:                                   # stores
            sizes = {0: 1, 1: 2, 2: 4}
            if f3 not in sizes:
                raise illegal
            n = sizes[f3]
            addr = (a + imm_s) & MASK32
            if addr % n:
                raise Trap(6, addr)
            self.store(addr, n, b)
            if addr == self.tohost_addr and b != 0:
                self.tohost = b
            extra = " st %08x %08x %d" % (addr, b & ((1 << (8 * n)) - 1), n)
        elif op == 0x13:                                   # OP-IMM
            sh = rs2
            if f3 == 0:
                result = a + imm_i
            elif f3 == 2:
                result = int(sext(a, 32) < imm_i)
            elif f3 == 3:
                result = int(a < (imm_i & MASK32))
            elif f3 == 4:
                result = a ^ (imm_i & MASK32)
            elif f3 == 6:
                result = a | (imm_i & MASK32)
            elif f3 == 7:
                result = a & (imm_i & MASK32)
            elif f3 == 1:
                if f7 != 0:
                    raise illegal
                result = a << sh
            elif f3 == 5:
                if f7 == 0:
                    result = a >> sh
                elif f7 == 0x20:
                    result = sext(a, 32) >> sh
                else:
                    raise illegal
            result &= MASK32
        elif op == 0x33 and f7 == 0x01:                    # RV32M
            sa, sb = sext(a, 32), sext(b, 32)
            if f3 == 0:
                result = a * b
            elif f3 == 1:
                result = (sa * sb) >> 32
            elif f3 == 2:
                result = (sa * b) >> 32
            elif f3 == 3:
                result = (a * b) >> 32
            elif f3 == 4:                                  # div
                if b == 0:
                    result = MASK32
                elif sa == -2**31 and sb == -1:
                    result = a
                else:
                    q = abs(sa) // abs(sb)
                    result = -q if (sa < 0) != (sb < 0) else q
            elif f3 == 5:                                  # divu
                result = MASK32 if b == 0 else a // b
            elif f3 == 6:                                  # rem
                if b == 0:
                    result = a
                elif sa == -2**31 and sb == -1:
                    result = 0
                else:
                    r = abs(sa) % abs(sb)
                    result = -r if sa < 0 else r
            else:                                          # remu
                result = a if b == 0 else a % b
            result &= MASK32
        elif op == 0x33:                                   # OP
            if f7 not in (0, 0x20) or (f7 == 0x20 and f3 not in (0, 5)):
                raise illegal
            sh = b & 31
            if f3 == 0:
                result = a - b if f7 else a + b
            elif f3 == 1:
                result = a << sh
            elif f3 == 2:
                result = int(sext(a, 32) < sext(b, 32))
            elif f3 == 3:
                result = int(a < b)
            elif f3 == 4:
                result = a ^ b
            elif f3 == 5:
                result = sext(a, 32) >> sh if f7 else a >> sh
            elif f3 == 6:
                result = a | b
            else:
                result = a & b
            result &= MASK32
        elif op == 0x0F:                                   # FENCE / FENCE.I
            if f3 not in (0, 1):
                raise illegal
        elif op == 0x73:                                   # SYSTEM
            if f3 == 0:
                if insn == 0x00000073:
                    raise Trap(11, 0)                      # ECALL from M-mode
                if insn == 0x00100073:
                    raise Trap(3, pc)                      # EBREAK
                if insn == 0x30200073:                     # MRET
                    mpie = self.mstatus & MSTATUS_MPIE
                    self.mstatus = MSTATUS_MPIE | (MSTATUS_MIE if mpie else 0)
                    next_pc = self.mepc
                elif insn == 0x10500073:                   # WFI: no-op
                    pass
                else:
                    raise illegal
            elif f3 in (1, 2, 3, 5, 6, 7):
                csr = insn >> 20
                src = rs1 if f3 >= 5 else a                # uimm or register
                op2 = f3 & 3
                writes = op2 == 1 or rs1 != 0
                old = self.csr_read(csr)
                if old is None:
                    raise illegal
                if writes and (csr >> 10) == 3:            # read-only CSR
                    raise illegal
                if writes:
                    new = src if op2 == 1 else (old | src) if op2 == 2 else (old & ~src)
                    self.csr_write(csr, new)
                result = old
            else:
                raise illegal
        else:
            raise illegal

        entry = "%08x %08x" % (pc, insn)
        if result is not None and rd != 0:
            x[rd] = result & MASK32
            entry += " x%02d %08x" % (rd, x[rd])
        entry += extra
        self.pc = next_pc
        return entry


def read_hex(path):
    """Read a $readmemh-style word file (one 32-bit word per line)."""
    words = []
    for line in open(path):
        line = line.split("//")[0].strip()
        if not line:
            continue
        if line.startswith("@"):
            addr = int(line[1:], 16)
            words.extend([0] * (addr - len(words)))
            continue
        words.append(int(line, 16))
    return b"".join(w.to_bytes(4, "little") for w in words)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("hex")
    ap.add_argument("--log")
    ap.add_argument("--max-insns", type=int, default=200000)
    ap.add_argument("--tohost", type=lambda s: int(s, 0), default=0x3F000)
    args = ap.parse_args()
    log = open(args.log, "w") if args.log else None
    hart = Hart(read_hex(args.hex), log)
    hart.tohost_addr = args.tohost
    for _ in range(args.max_insns):
        hart.step()
        if hart.tohost is not None:
            break
    if log:
        log.close()
    if hart.tohost is None:
        print("TIMEOUT")
        sys.exit(2)
    if hart.tohost == 1:
        print("PASS")
        sys.exit(0)
    print("FAIL test %d" % (hart.tohost >> 1))
    sys.exit(1)


if __name__ == "__main__":
    main()
