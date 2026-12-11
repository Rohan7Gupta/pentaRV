// PentaRV shared definitions (included by the RTL files, not compiled on its own)
`ifndef PENTARV_DEFINES_V
`define PENTARV_DEFINES_V

// ALU operations: {funct7[5], funct3} for register ops
`define     ADD          4'b0000    //add
`define     SLL          4'b0001    //sll
`define     SLT          4'b0010    //slt
`define     SLTU         4'b0011    //sltu
`define     XOR          4'b0100    //xor
`define     SRL          4'b0101    //srl
`define     OR           4'b0110    //or
`define     AND          4'b0111    //and
`define     SUB          4'b1000    //sub
`define     SRA          4'b1101    //sra

// load / store widths (funct3)
`define     LSB          3'b000
`define     LSH          3'b001
`define     LSW          3'b010
`define     LSBU         3'b100
`define     LSHU         3'b101

// branch conditions: the ALU op of a branch is {1'b0, funct3}
`define     BEQ          4'b0000
`define     BNE          4'b0001
`define     BLT          4'b0100
`define     BGE          4'b0101
`define     BLTU         4'b0110
`define     BGEU         4'b0111
`define     jal_jalr     4'b1111 //jal,jalr

`define     SB           3'b000
`define     SH           3'b001
`define     SW           3'b010

// opcodes
`define     ALUreg     7'b0110011  // rd <- rs1 OP rs2
`define     ALUimm     7'b0010011  // rd <- rs1 OP Iimm
`define     Branch     7'b1100011  // if(rs1 OP rs2) PC<-PC+Bimm
`define     JALR       7'b1100111  // rd <- PC+4; PC<-rs1+Iimm
`define     JAL        7'b1101111  // rd <- PC+4; PC<-PC+Jimm
`define     AUIPC      7'b0010111  // rd <- PC + Uimm
`define     LUI        7'b0110111  // rd <- Uimm
`define     Load       7'b0000011  // rd <- mem[rs1+Iimm]
`define     Store      7'b0100011  // mem[rs1+Simm] <- rs2
`define     MISCMEM    7'b0001111  // fence, fence.i
`define     SYSTEM     7'b1110011  // system operation

// ALU operand selects (SrcASel / SrcBSel)
`define     SRCA_PC      2'b00
`define     SRCA_ZERO    2'b01
`define     SRCA_RS1     2'b11
`define     SRCB_RS2     2'b00
`define     SRCB_IMM     2'b01
`define     SRCB_FOUR    2'b10
`define     SRCB_ZERO    2'b11

// immediate selects (immSel)
`define     IMM_I        3'o0      // ALUimm, JALR, Load
`define     IMM_U        3'o1      // LUI, AUIPC
`define     IMM_S        3'o2      // Store
`define     IMM_B        3'o3      // Branch
`define     IMM_J        3'o4      // JAL
`define     IMM_Z        3'o5      // CSR uimm (zero-extended rs1 field)
`define     IMM_NONE     3'o7      // no immediate (immD = 0)

// exception causes (mcause)
`define     CAUSE_INSN_MISALIGNED   5'd0
`define     CAUSE_INSN_FAULT        5'd1
`define     CAUSE_ILLEGAL           5'd2
`define     CAUSE_BREAKPOINT        5'd3
`define     CAUSE_LOAD_MISALIGNED   5'd4
`define     CAUSE_LOAD_FAULT        5'd5
`define     CAUSE_STORE_MISALIGNED  5'd6
`define     CAUSE_STORE_FAULT       5'd7
`define     CAUSE_ECALL_M           5'd11

`define     RESET_PC     32'h0000_0000

// Divider: 1 = fast paths + early termination (3..33 cycles, 1 for the
// trivial cases), 0 = fixed 34 cycles. Override with +define / -D, e.g.
// `make regress DIV_FAST=0` in sim/.
`ifndef PENTARV_DIV_FAST
`define     PENTARV_DIV_FAST     1
`endif

`endif
