# Generates docs/datapath-detailed.svg: every pipeline signal by name, for reference
# (run: python3 tools/diagrams/datapath_detailed.py)
import os
W, H = 2440, 1560
out = []
def a(s): out.append(s)
INK = '#1f2328'; GREY = '#57606a'; DATA = '#24292f'; FWD = '#0969da'; RED = '#cf222e'; CTL = '#8250df'
HZ = '#9a6700'; FILL = '#f6f8fa'; BAR = '#d0d7de'; ACC = '#ddf4ff'; TRAP = '#fff1f0'
MK = {DATA: 'aD', FWD: 'aF', RED: 'aR', CTL: 'aC', HZ: 'aH'}

def text(x, y, s, size=12, anchor='start', color=INK, weight='normal'):
    s = s.replace('&', '&amp;').replace('<', '&lt;').replace('>', '&gt;')
    a(f'<text x="{x}" y="{y}" font-size="{size}" text-anchor="{anchor}" fill="{color}" font-weight="{weight}">{s}</text>')
def box(x, y, w, h, title, lines=(), fill=FILL, stroke=INK, tsize=14, lsize=11, align='middle'):
    a(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="6" fill="{fill}" stroke="{stroke}" stroke-width="1.5"/>')
    text(x + w/2, y + 20, title, tsize, 'middle', INK, 'bold')
    for i, l in enumerate(lines):
        if align == 'middle': text(x + w/2, y + 38 + 15*i, l, lsize, 'middle', GREY)
        else: text(x + 8, y + 38 + 15*i, l, lsize, 'start', GREY)
def mux(x, y, h, labels, name=None, w=34, sel=None, outside=False):
    a(f'<polygon points="{x},{y} {x+w},{y+12} {x+w},{y+h-12} {x},{y+h}" fill="white" stroke="{INK}" stroke-width="1.5"/>')
    n = len(labels)
    ys = [y + h*(i+1)/(n+1) for i in range(n)]
    for yy, l in zip(ys, labels):
        if outside: text(x - 4, yy - 3, l, 9.5, 'end', GREY)
        else: text(x + 4, yy + 4, l, 10, 'start', GREY)
    if name: text(x + w/2, y - 6, name, 11, 'middle', INK, 'bold')
    if sel: text(x + w/2, y + h + 14, sel, 10, 'middle', CTL)
    return ys, (x + w, y + h/2)
def wire(pts, color=DATA, width=1.4, arrow=True, dash=None):
    d = 'M' + ' L'.join(f'{x} {y}' for x, y in pts)
    ds = f' stroke-dasharray="{dash}"' if dash else ''
    me = f' marker-end="url(#{MK[color]})"' if arrow else ''
    a(f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{width}"{ds}{me}/>')
def dot(x, y, color=DATA): a(f'<circle cx="{x}" cy="{y}" r="3" fill="{color}"/>')
def lab(x, y, s, color=GREY, anchor='start', size=10.5): text(x, y, s, size, anchor, color)

a(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" font-family="Helvetica, Arial, sans-serif">')
a('<defs>' + ''.join(f'<marker id="{i}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse"><path d="M0 0L10 5L0 10z" fill="{c}"/></marker>' for c, i in MK.items()) + '</defs>')
a(f'<rect width="{W}" height="{H}" fill="white"/>')
text(30, 36, 'PentaRV detailed datapath: 5-stage RV32IM pipeline (signal names as in rtl/)', 22, 'start', INK, 'bold')

# ------------------------------------------------------------ pipeline registers
B = {'IFID': 440, 'IDEX': 930, 'EXMEM': 1630, 'MEMWB': 2090}
BY0, BY1 = 190, 1290
for k, lbl, note in (('IFID', 'IF/ID', 'en: !stallD   clr: flushD'), ('IDEX', 'ID/EX', 'en: !stallE   clr: flushE'),
                     ('EXMEM', 'EX/MEM', 'clr: flushM'), ('MEMWB', 'MEM/WB', 'clr: trapTakeM')):
    x = B[k]
    a(f'<rect x="{x}" y="{BY0}" width="16" height="{BY1-BY0}" rx="3" fill="{BAR}" stroke="{INK}" stroke-width="1.2"/>')
    text(x + 8, BY0 - 8, lbl, 13, 'middle', INK, 'bold')
    text(x + 8, BY1 + 16, note, 10.5, 'middle', HZ)
for x, s in ((230, 'IF  fetch.v'), (685, 'ID  decode.v'), (1280, 'EX  execute.v'), (1860, 'MEM  memory.v'), (2265, 'WB  writeback.v')):
    text(x, 150, s, 16, 'middle', GREY, 'bold')
XR = lambda k: B[k] + 16   # right edge of a bar

# ------------------------------------------------------------ redirect buses (top)
YM, YE = 62, 86
lab(1200, YM - 6, 'redirectM, redirectPCM = trapTakeM ? trapVector : mepc   (flushes IF/ID, ID/EX, EX/MEM)', RED, 'middle', 12)
lab(780, YE - 6, 'PCsrcE, PCtargetE   (taken branch / jump, or fence.i: flushes IF/ID, ID/EX)', RED, 'middle', 12)

# ------------------------------------------------------------ IF
pcm_ys, pcm_out = mux(60, 560, 130, ['PC+4F', 'PCtargetE', 'redirectPCM'], 'nextPCF', w=70)
lab(50, 708, 'priority: redirectM > PCsrcE', CTL, 'start', 10)
box(150, 590, 64, 70, 'PC', ['PC_module'], lsize=10)
lab(182, 676, 'en: redirectM ||', HZ, 'middle'); lab(182, 690, 'PCsrcE || !stallF', HZ, 'middle')
box(250, 540, 140, 160, 'Instruction', ['memory (imem)', '', 'A: imem_addr = PCF', 'RD: imem_rdata', 'imem_fault'], lsize=10.5)
box(250, 760, 110, 50, 'PC + 4', [], tsize=13)
wire([pcm_out, (148, 625)])
wire([(214, 625), (248, 625)]); lab(218, 618, 'PCF', GREY, 'start', 9.5)
dot(228, 625); wire([(228, 625), (228, 785), (248, 785)])
wire([(360, 785), (380, 785), (380, 840), (40, 840), (40, pcm_ys[0]), (58, pcm_ys[0])]); lab(300, 834, 'PCplus4F')
wire([(390, 600), (438, 600)]); lab(396, 594, 'instrF')
wire([(390, 680), (428, 680), (428, 505), (438, 505)], RED)
dot(228, 880); wire([(228, 785), (228, 880), (438, 880)]); lab(300, 874, 'PCF')
wire([(1600, YE), (30, YE), (30, pcm_ys[1]), (58, pcm_ys[1])], RED, arrow=True)
wire([(2050, YM), (20, YM), (20, pcm_ys[2]), (58, pcm_ys[2])], RED)

# ------------------------------------------------------------ control bundle
ctl = [  # name, stages present, consumer description
    ('valid', 'DEMW', None), ('RegWrite', 'DEMW', 'RegFile WE3, hazard'), ('MemtoReg', 'DEMW', None),
    ('MemWrite', 'DEMW', None), ('strCtrl (funct3)', 'DEMW', None), ('PCBranch', 'DE', None),
    ('JALR', 'DE', None), ('ALUop', 'DE', None), ('SrcASel', 'DE', None), ('SrcBSel', 'DE', None),
    ('IsMulDiv', 'DE', None), ('IsFenceI', 'DE', None), ('IsCsr', 'DEM', None), ('CsrWrite', 'DEM', None),
    ('IsMret', 'DEM', None)]
CY = {}
box(470, 190, 160, 280, 'Control', ['Control.v', '', 'decodes instrD,', 'checks legality;', 'illegal: all', 'controls cleared', '', 'also: immSelD,', 'usesRs1D/2D'], lsize=10.5)
for i, (n, st, _) in enumerate(ctl):
    y = 200 + 17*i
    CY[n] = y
    base = n.split(' ')[0]
    ends = {'D': B['IDEX'], 'E': B['EXMEM'], 'M': B['MEMWB'], 'W': None}
    last = st[-1]
    x_end = {'D': B['IDEX'], 'E': B['EXMEM'], 'M': B['MEMWB'], 'W': 2400}[last]
    a(f'<path d="M630 {y} H {x_end}" fill="none" stroke="{CTL}" stroke-width="1.1"/>')
    for s, x0 in (('D', 640), ('E', XR('IDEX') + 6), ('M', XR('EXMEM') + 6), ('W', XR('MEMWB') + 6)):
        if s in st:
            lab(x0, y - 3, base + s + (' (funct3)' if '(' in n and s == 'D' else ''), CTL, 'start', 9.5)
# exception bundle (red)
YX = 200 + 17*len(ctl) + 6
box(650, YX + 12, 250, 52, 'ID exceptions', ['illegal, ecall, ebreak, fetch fault'], fill=TRAP, stroke=RED, tsize=12)
wire([(775, YX + 12), (775, YX)], RED, arrow=False)
a(f'<path d="M775 {YX} H {B["MEMWB"]}" fill="none" stroke="{RED}" stroke-width="1.4"/>')
lab(XR('IDEX') + 6, YX - 3, 'excE, causeE, tvalE', RED, 'start', 9.5)
lab(XR('EXMEM') + 6, YX - 3, 'excM, causeM, tvalM', RED, 'start', 9.5)
lab(790, YX - 3, 'excD, causeD, tvalD', RED, 'start', 9.5)
wire([(XR('IFID'), 505), (648, 505)], RED); lab(462, 499, 'fetchFaultD', RED, 'start', 9.5)

# ------------------------------------------------------------ ID datapath
wire([(XR('IFID'), 600), (520, 600)], arrow=False); lab(462, 594, 'instrD')
dot(520, 600); wire([(520, 600), (520, 472)])
lab(526, 490, 'instrD', GREY, 'start', 9.5)
box(560, 560, 200, 230, 'Register file', ['RegFile.v', 'x0 = 0, write on posedge,', 'same-cycle WB bypass'], lsize=10.5)
for yy, l in ((650, 'A1: rs1D = instrD[19:15]'), (680, 'A2: rs2D = instrD[24:20]'), (710, 'A3: rdW'), (736, 'WD3: resultW'), (762, 'WE3: RegWriteW')):
    lab(566, yy + 4, l, GREY, 'start', 10)
wire([(520, 600), (520, 650), (558, 650)])
wire([(520, 650), (520, 680), (558, 680)])
lab(764, 644, 'RD1', GREY, 'start', 10); lab(764, 704, 'RD2', GREY, 'start', 10)
wire([(760, 650), (928, 650)]); lab(840, 644, 'r1D')
wire([(760, 710), (928, 710)]); lab(840, 704, 'r2D')
box(560, 820, 200, 110, 'immGen', ['immGen.v', 'I  S  B  U  J  Z', 'sign-extended (Z: zero)', 'select: immSelD'], lsize=10.5)
wire([(520, 680), (520, 875), (558, 875)])
wire([(760, 875), (928, 875)]); lab(840, 869, 'immD')
wire([(XR('IFID'), 880), (470, 880), (470, 960), (928, 960)]); lab(840, 954, 'PCD')
wire([(520, 875), (520, 1000), (928, 1000)]); lab(700, 994, 'instrD (to instrE, instrM: tval, CSR address)')
wire([(520, 1000), (520, 1060), (928, 1060)]); lab(760, 1054, 'rs1D, rs2D, rdD (instruction fields)')
for yy in (650, 680, 875, 1000): dot(520, yy)
lab(526, 1090, 'rs1D, rs2D to hazard unit', HZ, 'start', 10)
wire([(510, 1060), (510, 1326)], HZ, 1.1, True, '4 3'); dot(510, 1060, HZ)
wire([(520, 1060), (510, 1060)], arrow=False)

# ------------------------------------------------------------ EX
FW = 74
fa_ys, fa_out = mux(970, 600, 90, ['00 r1E', '01 resultW', '10 ALUoutM'], 'ForwardAE', w=FW)
fb_ys, fb_out = mux(970, 710, 90, ['00 r2E', '01 resultW', '10 ALUoutM'], 'ForwardBE', w=FW)
wire([(XR('IDEX'), 650), (955, 650), (955, fa_ys[0]), (968, fa_ys[0])])
wire([(XR('IDEX'), 710), (955, 710), (955, fb_ys[0]), (968, fb_ys[0])])
SX = 1090
sa_ys, sa_out = mux(SX, 540, 90, ['00 PCE', '01 0', '11 r1'], 'srcA', w=58)
sb_ys, sb_out = mux(SX, 680, 110, ['00 r2', '01 immE', '10 4', '11 0'], 'srcB', w=58)
wire([fa_out, (1062, fa_out[1]), (1062, sa_ys[2]), (SX - 2, sa_ys[2])]); lab(1047, fa_out[1] - 4, 'r1', GREY, 'start', 10)
wire([fb_out, (1062, fb_out[1]), (1062, sb_ys[0]), (SX - 2, sb_ys[0])]); lab(1047, fb_out[1] - 4, 'r2', GREY, 'start', 10)
wire([(XR('IDEX'), 960), (950, 960), (950, 524), (1078, 524), (1078, sa_ys[0]), (SX - 2, sa_ys[0])]); lab(1000, 518, 'PCE')
wire([(XR('IDEX'), 875), (1080, 875), (1080, sb_ys[1]), (SX - 2, sb_ys[1])]); lab(1000, 869, 'immE')
a(f'<polygon points="1190,540 1270,575 1270,745 1190,780 1190,680 1208,660 1190,640" fill="{FILL}" stroke="{INK}" stroke-width="1.5"/>')
text(1236, 655, 'ALU', 15, 'middle', INK, 'bold'); text(1236, 672, 'alu.v', 10, 'middle', GREY)
wire([sa_out, (1188, sa_out[1])]); lab(1152, sa_out[1] - 4, 'srcA', GREY, 'start', 10)
wire([sb_out, (1188, sb_out[1])]); lab(1152, sb_out[1] - 4, 'srcB', GREY, 'start', 10)
box(1190, 815, 160, 112, 'muldiv', ['muldiv.v (RV32M)', 'a = r1, b = r2, op = strCtrlE', 'valid = validE & IsMulDivE', 'abort = flushE', 'DIV_FAST = 1'], fill=ACC, stroke=FWD, lsize=10)
dot(1056, fa_out[1]); wire([(1056, fa_out[1]), (1056, 835), (1188, 835)])
dot(1068, fb_out[1]); wire([(1068, fb_out[1]), (1068, 855), (1188, 855)])
rm_ys, rm_out = mux(1410, 660, 120, ['0 ALUoutE', '1 mulDivOutE'], 'result', w=70, sel='IsMulDivE')
wire([(1270, 700), (1408, 700)]); lab(1300, 694, 'ALUoutE')
wire([(1350, 870), (1380, 870), (1380, rm_ys[1]), (1408, rm_ys[1])])
wire([rm_out, (1628, rm_out[1])]); lab(1490, rm_out[1] - 4, 'to ALUoutM')
wire([(1350, 910), (1365, 910), (1365, 1326)], FWD); lab(1371, 1120, 'mulDivBusyE', FWD)
dot(1072, fb_out[1]); wire([(1072, fb_out[1]), (1072, 800), (1628, 800)]); lab(1490, 794, 'r2 (store data)')
# jump / branch target
tb_ys, tb_out = mux(1090, 950, 64, ['0 PCE', '1 r1'], 'base', w=46, sel='JALRE')
dot(950, 960); wire([(950, 960), (950, 971), (1088, 971)])
dot(1050, fa_out[1]); wire([(1050, fa_out[1]), (1050, 992), (1088, 992)])
box(1190, 950, 110, 64, '+ immE', ['PCplusImmE'], tsize=13)
wire([tb_out, (1188, 982)])
dot(1080, 875); wire([(1080, 875), (1170, 875), (1170, 940), (1245, 940), (1245, 948)])
box(1320, 950, 130, 64, 'JALR: bit 0 = 0', ['targetE'], tsize=12)
wire([(1300, 982), (1318, 982)])
pt_ys, pt_out = mux(1500, 940, 84, ['0 targetE', '1 PCE + 4'], 'PCtargetE', w=70, sel='IsFenceIE')
wire([(1450, 982), (1470, 982), (1470, pt_ys[0]), (1498, pt_ys[0])])
wire([(1470, 1040), (1484, 1040), (1484, pt_ys[1]), (1498, pt_ys[1])]); lab(1466, 1044, 'PCE + 4', GREY, 'end', 10)
wire([pt_out, (1605, pt_out[1]), (1605, YE)], RED, arrow=False)
# branch decision
box(1400, 525, 180, 112, 'PCsrcE logic', ['taken = PCBranchE & branchE', 'misalign = taken & targetE[1]', 'PCsrcE = (taken & !misalign)', '              | IsFenceIE', 'misalign: excE set, cause 0'], fill=TRAP, stroke=RED, tsize=12, lsize=9.5, align='start')
wire([(1270, 590), (1310, 590), (1310, 600), (1398, 600)], CTL); lab(1300, 584, 'branchE', CTL)
wire([(1530, 525), (1530, YE)], RED, arrow=False)
def drop(sig, x, y1, color=CTL):
    dot(x, CY[sig], color); wire([(x, CY[sig]), (x, y1)], color, 1.1)
drop('SrcASel', SX + 29, 544)
wire([(1172, CY['SrcBSel']), (1172, 664), (SX + 29, 664), (SX + 29, 682)], CTL, 1.1); dot(1172, CY['SrcBSel'], CTL)
drop('ALUop', 1230, 556)
drop('IsMulDiv', 1445, 665)
drop('PCBranch', 1440, 523)
wire([(1590, CY['IsFenceI']), (1590, 920), (1535, 920), (1535, 944)], CTL, 1.1); dot(1590, CY['IsFenceI'], CTL)
drop('JALR', 1113, 954)

# ------------------------------------------------------------ MEM
wire([(XR('EXMEM'), 720), (1665, 720), (1665, 820), (2026, 820), (2026, 583), (2032, 583)])
lab(1680, 814, 'ALUoutM (address, CSR source, ALU result)')
dot(1665, 720); wire([(1665, 720), (1665, 600), (1698, 600)])
box(1700, 560, 140, 200, 'Data memory', ['RAM + CLINT', '(dmem port)', '', 'A: ALUoutM', 'WD: r2M on byte lanes', 'wmask, size =', 'strCtrlM[1:0]', 're = validM & MemtoRegM', 'we = commitM &', 'MemWriteM'], lsize=9.5)
wire([(XR('EXMEM'), 800), (1680, 800), (1680, 740), (1698, 740)]); lab(1652, 794, 'r2M', GREY, 'start', 10)
box(1880, 560, 140, 200, 'CSR file', ['CSR_RegFile.v', '', 'addr = instrM[31:20]', 'op = strCtrlM', 'src = ALUoutM', 'we = commitM & IsCsrM', '      & CsrWriteM', 'out: csrRdataM,', 'trapVector, mepc,', 'irqPending, irqCode'], lsize=9.5)
dot(1950, 820); wire([(1950, 820), (1950, 762)])
cs_ys, cs_out = mux(2034, 560, 70, ['0', '1'], None, w=36, sel=None, outside=False)
text(2048, 646, '1: csrRdataM', 9, 'middle', GREY); text(2052, 548, 'IsCsrM', 9.5, 'middle', CTL)
wire([(2020, 600), (2030, 600), (2030, cs_ys[1]), (2032, cs_ys[1])])
wire([cs_out, (2088, cs_out[1])])
wire([(1780, 760), (1780, 845), (2088, 845)]); lab(1870, 839, 'mem_rdata (to ReadDataW)')
wire([(1720, 760), (1720, 878)], RED); lab(1726, 870, 'memExcM, memCauseM', RED, 'start', 9.5)
wire([(1990, 760), (1990, 878)], RED); lab(1996, 870, 'trapVector, mepc', RED, 'start', 9.5)
box(1660, 880, 415, 140, 'Commit / trap logic (processor.v)', ['excFinalM = excM | memExcM | (IsCsrM & csrIllegalM)', 'irqTakeM = validM & irqPending', 'trapTakeM = validM & (irqPending | excFinalM)', 'mretTakeM = validM & IsMretM & !trapTakeM;   commitM = validM & !trapTakeM', 'redirectM = trapTakeM | mretTakeM'], fill=TRAP, stroke=RED, align='start', lsize=10.5)
wire([(2075, 950), (2083, 950), (2083, YM)], RED, arrow=False)
a(f'<path d="M2083 {YM} H 2050" fill="none" stroke="{RED}" stroke-width="1.4"/>')
drop('MemWrite', 1770, 558)
drop('CsrWrite', 1950, 558)
drop('IsCsr', 2052, 538)
drop('IsMret', 1866, 878, RED)
a(f'<path d="M1852 {YX} V 878" fill="none" stroke="{RED}" stroke-width="1.4" marker-end="url(#aR)"/>'); dot(1852, YX, RED)
drop('valid', 1654, 878)

# ------------------------------------------------------------ WB
box(2130, 690, 130, 130, 'Load align', ['writeback.v', 'byte / half by', 'addrW[1:0]', 'sign or zero', 'by strCtrlW'], lsize=10)
wire([(XR('MEMWB'), 845), (2115, 845), (2115, 755), (2128, 755)]); lab(2110, 860, 'ReadDataW', GREY, 'start', 9.5)
wb_ys, wb_out = mux(2300, 560, 180, ['0 ALUoutW', '1 LOAD_data'], None, w=70, sel='MemtoRegW')
wire([(XR('MEMWB'), 595), (2112, 595), (2112, wb_ys[0]), (2298, wb_ys[0])]); lab(2140, wb_ys[0] - 6, 'ALUoutW')
wire([(2260, 755), (2280, 755), (2280, wb_ys[1]), (2298, wb_ys[1])])
drop('MemtoReg', 2335, 566)
wire([wb_out, (2410, wb_out[1]), (2410, 1250), (540, 1250), (540, 736), (558, 736)])
text(2406, wb_out[1] - 8, 'resultW', 13, 'end', INK, 'bold')
lab(1500, 1244, 'resultW to RegFile WD3, and forwarded to EX (Forward = 01)')
lab(2400, CY['RegWrite'] - 3, 'RegWriteW: RegFile WE3, hazard', CTL, 'end', 9.5)
# rd path
wire([(XR('IDEX'), 1060), (1612, 1060), (1612, 1150), (1628, 1150)], arrow=False)
a(f'<path d="M{XR("EXMEM")} 1150 H {B["MEMWB"]}" fill="none" stroke="{DATA}" stroke-width="1.4"/>')
a(f'<path d="M{XR("MEMWB")} 1150 H 2390 V 1270 H 548 V 710 H 558" fill="none" stroke="{DATA}" stroke-width="1.4" marker-end="url(#aD)"/>')
lab(1000, 1054, 'rs1E, rs2E, rdE (to hazard unit)'); lab(1660, 1144, 'rdM'); lab(2110, 1144, 'rdW'); lab(1500, 1264, 'rdW to RegFile A3')

# ------------------------------------------------------------ forwarding
wire([(1665, 820), (1665, 1200), (962, 1200), (962, fb_ys[2]), (968, fb_ys[2])], FWD); dot(1665, 820, FWD)
wire([(962, fb_ys[2]), (962, fa_ys[2]), (968, fa_ys[2])], FWD); dot(962, fb_ys[2], FWD)
lab(1300, 1194, 'ALUoutM forwarded from MEM (Forward = 10)', FWD)
wire([(2400, 1250), (2400, 1225), (958, 1225), (958, fb_ys[1]), (968, fb_ys[1])], FWD); dot(2400, 1250, FWD)
wire([(958, fb_ys[1]), (958, fa_ys[1]), (968, fa_ys[1])], FWD); dot(958, fb_ys[1], FWD)
lab(1300, 1219, 'resultW forwarded from WB (Forward = 01)', FWD)

# ------------------------------------------------------------ hazard unit
a(f'<rect x="440" y="1330" width="1666" height="150" rx="8" fill="{FILL}" stroke="{HZ}" stroke-width="1.6"/>')
text(1273, 1354, 'Hazard unit  (hazard.v)', 15, 'middle', INK, 'bold')
rows = ['in from ID:   rs1D, rs2D, usesRs1D, usesRs2D',
        'in from EX:   rs1E, rs2E, rdE, RegWriteE, lateE = MemtoRegE | IsCsrE, PCsrcE, mulDivBusyE',
        'in from MEM / WB:   rdM, RegWriteM, redirectM, rdW, RegWriteW',
        'ForwardAE / ForwardBE = 10 if rdM == rs1E / rs2E (RegWriteM, rd != x0);  01 if rdW matches;  else 00',
        'loadUse = lateE & RegWriteE & rdE != 0 & (rdE == rs1D | rdE == rs2D);   stallF = stallD = loadUse | mulDivBusyE;   stallE = mulDivBusyE',
        'flushD = PCsrcE | redirectM;   flushE = PCsrcE | redirectM | loadUse;   flushM = redirectM | mulDivBusyE']
for i, r in enumerate(rows):
    text(460, 1378 + 16*i, r, 11.5, 'start', GREY)
for x in (B['IFID'] + 8, B['IDEX'] + 8, B['EXMEM'] + 8, B['MEMWB'] + 8):
    wire([(x, 1328), (x, BY1 + 22)], HZ, 1.2, True, '4 3')
wire([(440, 1405), (182, 1405), (182, 696)], HZ, 1.2, True, '4 3'); lab(181, 1100, 'stallF', HZ)

# legend
lx, ly = 2130, 1345
for i, (c, s) in enumerate(((DATA, 'data'), (CTL, 'control, carried stage to stage'), (FWD, 'forwarding, M extension'),
                            (RED, 'exceptions, traps, redirects'), (HZ, 'hazard unit: enables, clears'))):
    yy = ly + 24*i
    a(f'<line x1="{lx}" y1="{yy}" x2="{lx+30}" y2="{yy}" stroke="{c}" stroke-width="2"/>')
    text(lx + 38, yy + 4, s, 11.5, 'start', GREY)
a('</svg>')
open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'docs', 'datapath-detailed.svg'), 'w').write('\n'.join(out))
