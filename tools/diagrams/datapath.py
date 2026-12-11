# Generates docs/datapath.svg (run: python3 tools/diagrams/datapath.py)
W, H = 1600, 836
out = []
def a(s): out.append(s)
INK = '#1f2328'; GREY = '#57606a'; DATA = '#24292f'; FWD = '#0969da'; RED = '#cf222e'; CTL = '#8250df'; FILL = '#f6f8fa'; BAR = '#d0d7de'; ACC = '#ddf4ff'
def text(x, y, s, size=13, anchor='start', color=INK, weight='normal', italic=False):
    st = ' font-style="italic"' if italic else ''
    a(f'<text x="{x}" y="{y}" font-size="{size}" text-anchor="{anchor}" fill="{color}" font-weight="{weight}"{st}>{s}</text>')
def box(x, y, w, h, title, lines=(), fill=FILL, stroke=INK, tsize=14):
    a(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="6" fill="{fill}" stroke="{stroke}" stroke-width="1.5"/>')
    cy = y + 22
    text(x + w/2, cy, title, tsize, 'middle', INK, 'bold')
    for i, l in enumerate(lines):
        text(x + w/2, cy + 18 + 16*i, l, 12, 'middle', GREY)
def mux(x, y, h, labels, name=None, w=26):
    a(f'<polygon points="{x},{y} {x+w},{y+10} {x+w},{y+h-10} {x},{y+h}" fill="white" stroke="{INK}" stroke-width="1.5"/>')
    n = len(labels)
    for i, l in enumerate(labels):
        yy = y + h*(i+1)/(n+1) + 4
        text(x + 4, yy, l, 10, 'start', GREY)
    if name: text(x + w/2, y - 6, name, 11, 'middle', GREY)
def bar(x, label, y0=165, y1=620):
    a(f'<rect x="{x}" y="{y0}" width="14" height="{y1-y0}" rx="3" fill="{BAR}" stroke="{INK}" stroke-width="1.2"/>')
    text(x + 7, y0 - 8, label, 12, 'middle', INK, 'bold')
def wire(pts, color=DATA, width=1.5, arrow=True, dash=None):
    d = 'M' + ' L'.join(f'{x} {y}' for x, y in pts)
    m = {DATA: 'aD', FWD: 'aF', RED: 'aR', CTL: 'aC'}[color]
    ds = f' stroke-dasharray="{dash}"' if dash else ''
    me = f' marker-end="url(#{m})"' if arrow else ''
    a(f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{width}"{ds}{me}/>')
def dot(x, y, color=DATA):
    a(f'<circle cx="{x}" cy="{y}" r="3" fill="{color}"/>')

a(f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}" font-family="Helvetica, Arial, sans-serif">')
a('<defs>' + ''.join(f'<marker id="{i}" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0 0L10 5L0 10z" fill="{c}"/></marker>' for i, c in (('aD', DATA), ('aF', FWD), ('aR', RED), ('aC', CTL))) + '</defs>')
a(f'<rect width="{W}" height="{H}" fill="white"/>')
text(24, 34, 'PentaRV datapath: 5-stage RV32IM pipeline, machine mode', 20, 'start', INK, 'bold')

# stage labels
for x, s in ((150, 'IF'), (445, 'ID'), (795, 'EX'), (1145, 'MEM'), (1420, 'WB')):
    text(x, 112, s, 18, 'middle', GREY, 'bold')

# pipeline registers
bar(290, 'IF/ID'); bar(590, 'ID/EX'); bar(990, 'EX/MEM'); bar(1290, 'MEM/WB')

# ---------------- IF
mux(60, 250, 110, ['M', 'E', '+4'], 'next PC')
box(110, 275, 60, 60, 'PC')
box(190, 245, 90, 120, 'Instr', ['memory', '(RAM port)'])
box(190, 400, 70, 40, 'PC + 4')
wire([(86, 305), (108, 305)])
wire([(170, 305), (188, 305)])
dot(178, 305); wire([(178, 305), (178, 420), (188, 420)])
wire([(260, 420), (270, 420), (270, 470), (44, 470), (44, 335), (58, 335)])
wire([(280, 305), (288, 305)])
dot(178, 380); wire([(178, 380), (288, 380)], arrow=True); text(232, 375, 'PC', 11, 'middle', GREY)

# ---------------- ID
box(340, 150, 160, 70, 'Control', ['decode, legality check'])
box(340, 232, 160, 44, 'ID exceptions', [], tsize=13)
text(420, 268, 'illegal, ecall, ebreak, fetch fault', 10, 'middle', GREY)
box(360, 300, 140, 120, 'Register file', ['rs1, rs2 read', 'write on rising edge', 'WB bypass, x0 = 0'])
box(360, 450, 140, 60, 'immGen', ['I S B U J Z'])
wire([(304, 305), (320, 305), (320, 185), (338, 185)]); dot(320, 305)
wire([(320, 305), (358, 305)])
wire([(320, 305), (320, 480), (358, 480)])
wire([(320, 254), (338, 254)]); dot(320, 254)
wire([(500, 185), (588, 185)], CTL); text(545, 178, 'controls', 11, 'middle', CTL)
wire([(500, 254), (588, 254)], RED); text(545, 247, 'exc, cause', 11, 'middle', RED)
wire([(500, 330), (588, 330)]); text(545, 323, 'rs1 value', 11, 'middle', GREY)
wire([(500, 412), (588, 412)]); text(545, 405, 'rs2 value', 11, 'middle', GREY)
wire([(500, 480), (588, 480)]); text(545, 473, 'imm', 11, 'middle', GREY)
wire([(304, 380), (310, 380), (310, 560), (588, 560)]); text(545, 553, 'PC', 11, 'middle', GREY)

# ---------------- EX
mux(640, 312, 72, ['RF', 'WB', 'MEM'], 'ForwardA')
mux(640, 394, 72, ['RF', 'WB', 'MEM'])
text(653, 480, 'ForwardB', 11, 'middle', GREY)
mux(710, 270, 80, ['rs1', 'PC', '0'], 'srcA')
mux(710, 380, 90, ['rs2', 'imm', '4', '0'], 'srcB')
a(f'<polygon points="780,270 840,300 840,430 780,460 780,385 795,365 780,345" fill="{FILL}" stroke="{INK}" stroke-width="1.5"/>')
text(818, 370, 'ALU', 14, 'middle', INK, 'bold')
box(760, 488, 130, 60, 'muldiv', ['mul 1 cycle, div 1-33'], fill=ACC, stroke=FWD)
box(760, 566, 130, 44, 'target', [], tsize=13)
text(825, 602, 'PC or rs1 + imm', 10, 'middle', GREY)
mux(920, 330, 160, ['ALU', 'M'], 'result')
a(f'<rect x="900" y="200" width="44" height="30" rx="4" fill="white" stroke="{INK}" stroke-width="1.5"/>')
text(922, 220, 'AND', 11, 'middle', INK, 'bold')
wire([(604, 330), (638, 330)])
wire([(604, 412), (638, 412)])
wire([(666, 348), (690, 348), (690, 290), (708, 290)])
wire([(666, 430), (690, 430), (690, 398), (708, 398)])
wire([(604, 560), (700, 560), (700, 310), (708, 310)])
wire([(604, 480), (696, 480), (696, 416), (708, 416)])
wire([(736, 310), (778, 310)])
wire([(736, 425), (778, 425)])
dot(680, 348); wire([(680, 348), (680, 505), (758, 505)])
dot(684, 430); wire([(684, 430), (684, 530), (758, 530)])
wire([(840, 365), (918, 365)]); text(880, 358, 'aluOut', 11, 'middle', GREY)
wire([(890, 518), (905, 518), (905, 455), (918, 455)])
wire([(840, 300), (870, 300), (870, 222), (898, 222)], CTL); text(874, 262, 'branch', 10, 'start', CTL)
wire([(604, 185), (880, 185), (880, 208), (898, 208)], CTL); text(800, 178, 'PCBranchE', 10, 'middle', CTL)
wire([(946, 410), (988, 410)])
dot(684, 530); wire([(684, 530), (684, 556), (970, 556), (970, 470), (988, 470)])
text(900, 552, 'store data', 10, 'start', GREY)
wire([(890, 588), (960, 588)], RED, arrow=False)
wire([(944, 215), (960, 215)], RED, arrow=False)
a(f'<path d="M960 215 V 588" fill="none" stroke="{RED}" stroke-width="1.5"/>')
dot(960, 215, RED)
wire([(960, 215), (960, 80), (32, 80), (32, 305), (58, 305)], RED)
text(500, 74, 'PCsrcE, PCtargetE: taken branch or jump (flushes IF/ID, ID/EX)', 12, 'middle', RED)
text(762, 632, 'busy: hold IF, ID, EX; bubbles into MEM', 10, 'start', FWD)

# ---------------- MEM
box(1030, 140, 220, 70, 'Commit / trap logic', ['exceptions, interrupts, mret'], fill='#fff1f0', stroke=RED)
box(1030, 230, 220, 80, 'CSR file', ['machine CSRs, counters', 'mtvec, mepc, mcause...'])
box(1060, 340, 160, 120, 'Data memory', ['RAM + CLINT', 'byte lanes, write mask', 'misaligned / fault exc'])
wire([(1004, 410), (1058, 410)]); text(1030, 403, 'addr', 11, 'middle', GREY)
wire([(1004, 470), (1020, 470), (1020, 440), (1058, 440)])
dot(1012, 410); wire([(1012, 410), (1012, 520), (1288, 520)]); text(1150, 513, 'ALUoutM', 11, 'middle', GREY)
wire([(1004, 254), (1018, 254), (1018, 175), (1028, 175)], RED)
dot(1012, 290); wire([(1012, 410), (1012, 290), (1028, 290)])
wire([(1250, 270), (1270, 270), (1270, 500), (1288, 500)])
wire([(1220, 400), (1288, 400)]); text(1255, 393, 'load data', 10, 'middle', GREY)
wire([(1240, 140), (1240, 60), (40, 60), (40, 275), (58, 275)], RED)
text(640, 54, 'redirectM, redirectPCM: trap vector or mepc (flushes IF/ID, ID/EX, EX/MEM)', 12, 'middle', RED)
text(1140, 225, '', 10)

# ---------------- WB
box(1330, 360, 110, 80, 'Load align', ['byte / half', 'sign or zero'])
mux(1470, 360, 160, ['load', 'ALU/CSR'], 'result')
wire([(1304, 400), (1328, 400)])
wire([(1440, 400), (1468, 400)])
wire([(1304, 510), (1468, 510)])
wire([(1496, 440), (1540, 440), (1540, 720), (345, 720), (345, 405), (358, 405)])
text(1540, 432, 'resultW', 12, 'start', INK, 'bold')
text(1160, 714, 'write rd (rdW, resultW)', 11, 'middle', GREY)

# ---------------- forwarding
wire([(1012, 520), (1012, 660), (620, 660), (620, 448), (638, 448)], FWD)
wire([(620, 448), (620, 366), (638, 366)], FWD); dot(620, 448, FWD)
text(820, 654, 'forward from MEM (Forward = 10)', 11, 'middle', FWD)
dot(1540, 690)
wire([(1540, 690), (628, 690), (628, 430), (638, 430)], FWD)
wire([(628, 430), (628, 348), (638, 348)], FWD); dot(628, 430, FWD)
text(1160, 684, 'forward from WB (Forward = 01)', 11, 'middle', FWD)

# ---------------- hazard unit
a(f'<rect x="290" y="760" width="1014" height="56" rx="8" fill="{FILL}" stroke="{INK}" stroke-width="1.5"/>')
text(797, 784, 'Hazard unit (hazard.v)', 14, 'middle', INK, 'bold')
text(797, 804, 'ForwardAE / ForwardBE  ·  load-use stall  ·  divide stall (busy)  ·  stallF, stallD, stallE  ·  flushD, flushE, flushM', 12, 'middle', GREY)
for x in (297, 597, 997, 1297):
    wire([(x, 758), (x, 622)], CTL, 1.2, True, '4 3')
wire([(288, 788), (140, 788), (140, 337)], CTL, 1.2, True, '4 3'); text(146, 650, 'stallF (PC enable)', 11, 'start', CTL)

# legend
lx, ly = 1330, 190
for i, (c, s) in enumerate(((DATA, 'data'), (CTL, 'control'), (FWD, 'forwarding, M-extension'), (RED, 'exceptions, redirects'))):
    yy = ly + 18*i
    a(f'<line x1="{lx}" y1="{yy}" x2="{lx+30}" y2="{yy}" stroke="{c}" stroke-width="2"/>')
    text(lx + 38, yy + 4, s, 12, 'start', GREY)
a('</svg>')
open(__import__('os').path.join(__import__('os').path.dirname(__file__), '..', '..', 'docs', 'datapath.svg'), 'w').write('\n'.join(out))
