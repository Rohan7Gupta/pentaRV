// PentaRV shared definitions
`ifndef PENTARV_DEFINES_VH
`define PENTARV_DEFINES_VH

// ---------------------------------------------------------------- opcodes
`define OP_LUI      7'b0110111
`define OP_AUIPC    7'b0010111
`define OP_JAL      7'b1101111
`define OP_JALR     7'b1100111
`define OP_BRANCH   7'b1100011
`define OP_LOAD     7'b0000011
`define OP_STORE    7'b0100011
`define OP_IMM      7'b0010011
`define OP_REG      7'b0110011
`define OP_MISCMEM  7'b0001111
`define OP_SYSTEM   7'b1110011

// ---------------------------------------------------------------- ALU ops
// {funct7[5], funct3} for register ops, so most codes come straight from the
// instruction.
`define ALU_ADD     4'b0000
`define ALU_SLL     4'b0001
`define ALU_SLT     4'b0010
`define ALU_SLTU    4'b0011
`define ALU_XOR     4'b0100
`define ALU_SRL     4'b0101
`define ALU_OR      4'b0110
`define ALU_AND     4'b0111
`define ALU_SUB     4'b1000
`define ALU_SRA     4'b1101

// ---------------------------------------------------------------- operand selects
`define SRCA_RS1    2'd0
`define SRCA_PC     2'd1
`define SRCA_ZERO   2'd2

`define SRCB_RS2    2'd0
`define SRCB_IMM    2'd1
`define SRCB_FOUR   2'd2

// ---------------------------------------------------------------- immediates
`define IMM_I       3'd0
`define IMM_S       3'd1
`define IMM_B       3'd2
`define IMM_U       3'd3
`define IMM_J       3'd4
`define IMM_Z       3'd5   // CSR uimm: zero-extended rs1 field

// ---------------------------------------------------------------- exception causes
`define CAUSE_INSN_MISALIGNED   5'd0
`define CAUSE_INSN_FAULT        5'd1
`define CAUSE_ILLEGAL           5'd2
`define CAUSE_BREAKPOINT        5'd3
`define CAUSE_LOAD_MISALIGNED   5'd4
`define CAUSE_LOAD_FAULT        5'd5
`define CAUSE_STORE_MISALIGNED  5'd6
`define CAUSE_STORE_FAULT       5'd7
`define CAUSE_ECALL_M           5'd11

// ---------------------------------------------------------------- memory map
`define RESET_PC    32'h0000_0000

`endif
