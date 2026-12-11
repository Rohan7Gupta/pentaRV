// PentaRV instruction decoder: control signals and legality.
// An illegal instruction gets all side-effect controls cleared and illegal = 1;
// the exception is raised when it reaches the MEM stage.
`default_nettype none
`include "pentarv_defines.vh"

module decoder (
    input  wire [31:0] instr,

    output reg         reg_write,    // writes rd
    output reg         mem_read,     // load
    output reg         mem_write,    // store
    output reg         branch,
    output reg         jal,
    output reg         jalr,
    output reg  [3:0]  alu_op,
    output reg  [1:0]  src_a_sel,
    output reg  [1:0]  src_b_sel,
    output reg  [2:0]  imm_sel,
    output reg         uses_rs1,
    output reg         uses_rs2,

    output reg         is_csr,       // csrrw/s/c(i); result produced in MEM
    output reg         csr_write,    // the CSR instruction writes its CSR
    output reg         is_mret,
    output reg         is_fence_i,
    output reg         is_ecall,
    output reg         is_ebreak,
    output reg         illegal
);
    wire [6:0] opcode = instr[6:0];
    wire [2:0] funct3 = instr[14:12];
    wire [6:0] funct7 = instr[31:25];
    wire [4:0] rs1    = instr[19:15];

    always @(*) begin
        reg_write  = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        branch     = 1'b0;
        jal        = 1'b0;
        jalr       = 1'b0;
        alu_op     = `ALU_ADD;
        src_a_sel  = `SRCA_RS1;
        src_b_sel  = `SRCB_IMM;
        imm_sel    = `IMM_I;
        uses_rs1   = 1'b0;
        uses_rs2   = 1'b0;
        is_csr     = 1'b0;
        csr_write  = 1'b0;
        is_mret    = 1'b0;
        is_fence_i = 1'b0;
        is_ecall   = 1'b0;
        is_ebreak  = 1'b0;
        illegal    = 1'b0;

        case (opcode)
            `OP_LUI: begin
                reg_write = 1'b1;
                src_a_sel = `SRCA_ZERO;
                imm_sel   = `IMM_U;
            end
            `OP_AUIPC: begin
                reg_write = 1'b1;
                src_a_sel = `SRCA_PC;
                imm_sel   = `IMM_U;
            end
            `OP_JAL: begin
                reg_write = 1'b1;
                jal       = 1'b1;
                src_a_sel = `SRCA_PC;     // link value = PC + 4
                src_b_sel = `SRCB_FOUR;
                imm_sel   = `IMM_J;
            end
            `OP_JALR: begin
                if (funct3 != 3'b000) illegal = 1'b1;
                reg_write = 1'b1;
                jalr      = 1'b1;
                uses_rs1  = 1'b1;
                src_a_sel = `SRCA_PC;
                src_b_sel = `SRCB_FOUR;
                imm_sel   = `IMM_I;
            end
            `OP_BRANCH: begin
                if (funct3 == 3'b010 || funct3 == 3'b011) illegal = 1'b1;
                branch    = 1'b1;
                uses_rs1  = 1'b1;
                uses_rs2  = 1'b1;
                imm_sel   = `IMM_B;
            end
            `OP_LOAD: begin
                if (funct3 == 3'b011 || funct3 == 3'b110 || funct3 == 3'b111) illegal = 1'b1;
                reg_write = 1'b1;
                mem_read  = 1'b1;
                uses_rs1  = 1'b1;
                imm_sel   = `IMM_I;
            end
            `OP_STORE: begin
                if (funct3[2] || funct3 == 3'b011) illegal = 1'b1;
                mem_write = 1'b1;
                uses_rs1  = 1'b1;
                uses_rs2  = 1'b1;
                imm_sel   = `IMM_S;
            end
            `OP_IMM: begin
                reg_write = 1'b1;
                uses_rs1  = 1'b1;
                imm_sel   = `IMM_I;
                if (funct3 == 3'b001) begin                     // SLLI
                    alu_op = `ALU_SLL;
                    if (funct7 != 7'b0000000) illegal = 1'b1;
                end else if (funct3 == 3'b101) begin            // SRLI / SRAI
                    alu_op = {funct7[5], funct3};
                    if (funct7 != 7'b0000000 && funct7 != 7'b0100000) illegal = 1'b1;
                end else begin
                    alu_op = {1'b0, funct3};
                end
            end
            `OP_REG: begin
                reg_write = 1'b1;
                uses_rs1  = 1'b1;
                uses_rs2  = 1'b1;
                src_b_sel = `SRCB_RS2;
                alu_op    = {funct7[5], funct3};
                if (funct7 == 7'b0100000) begin
                    if (funct3 != 3'b000 && funct3 != 3'b101) illegal = 1'b1;
                end else if (funct7 != 7'b0000000) begin
                    illegal = 1'b1;
                end
            end
            `OP_MISCMEM: begin                                  // FENCE / FENCE.I
                if (funct3 == 3'b001)      is_fence_i = 1'b1;
                else if (funct3 != 3'b000) illegal    = 1'b1;
            end
            `OP_SYSTEM: begin
                if (funct3 == 3'b000) begin
                    if (instr == 32'h0000_0073)      is_ecall  = 1'b1;
                    else if (instr == 32'h0010_0073) is_ebreak = 1'b1;
                    else if (instr == 32'h3020_0073) is_mret   = 1'b1;
                    else if (instr == 32'h1050_0073) ;          // WFI: no-op
                    else illegal = 1'b1;
                end else if (funct3 == 3'b100) begin
                    illegal = 1'b1;
                end else begin                                  // CSR instructions
                    reg_write = 1'b1;
                    is_csr    = 1'b1;
                    // csrrw/csrrwi always write; csrrs/c(i) only if rs1/uimm != 0
                    csr_write = (funct3[1:0] == 2'b01) || (rs1 != 5'd0);
                    if (funct3[2]) begin                        // immediate forms
                        src_a_sel = `SRCA_ZERO;
                        src_b_sel = `SRCB_IMM;
                        imm_sel   = `IMM_Z;
                    end else begin                              // operand = rs1 + 0
                        uses_rs1  = 1'b1;
                        src_a_sel = `SRCA_RS1;
                        src_b_sel = `SRCB_IMM;
                        imm_sel   = 3'd7;                       // imm_gen gives 0
                    end
                end
            end
            default: illegal = 1'b1;
        endcase

        if (illegal) begin
            reg_write  = 1'b0;
            mem_read   = 1'b0;
            mem_write  = 1'b0;
            branch     = 1'b0;
            jal        = 1'b0;
            jalr       = 1'b0;
            is_csr     = 1'b0;
            csr_write  = 1'b0;
            is_mret    = 1'b0;
            is_fence_i = 1'b0;
            uses_rs1   = 1'b0;
            uses_rs2   = 1'b0;
        end
    end
endmodule

`default_nettype wire
