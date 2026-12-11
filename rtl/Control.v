// Control unit: decodes an instruction into control signals and checks that
// it is legal. An illegal instruction gets every side-effect control cleared;
// its exception is taken when it reaches the MEM stage.
`default_nettype none
`include "defines.v"

module Control (
    input  wire [31:0] instrD,

    output reg         RegWriteD,
    output reg         MemtoRegD,      // load
    output reg         MemWriteD,      // store
    output reg         PCBranchD,      // branch, jal or jalr
    output reg         JALRD,          // target = rs1 + imm instead of PC + imm
    output reg  [3:0]  ALUopD,
    output reg  [1:0]  SrcASelD,
    output reg  [1:0]  SrcBSelD,
    output reg  [2:0]  immSelD,
    output reg         usesRs1D,
    output reg         usesRs2D,

    output reg         IsMulDivD,      // RV32M instruction (result from muldiv.v)
    output reg         IsCsrD,         // csrrw/s/c(i): result produced in MEM
    output reg         CsrWriteD,      // the CSR instruction writes its CSR
    output reg         IsMretD,
    output reg         IsFenceID,
    output reg         IsEcallD,
    output reg         IsEbreakD,
    output reg         IllegalD
);
    wire [6:0] opcode = instrD[6:0];
    wire [2:0] funct3 = instrD[14:12];
    wire [6:0] funct7 = instrD[31:25];
    wire [4:0] rs1    = instrD[19:15];

    always @(*) begin
        RegWriteD = 1'b0;
        MemtoRegD = 1'b0;
        MemWriteD = 1'b0;
        PCBranchD = 1'b0;
        JALRD     = 1'b0;
        ALUopD    = `ADD;
        SrcASelD  = `SRCA_RS1;
        SrcBSelD  = `SRCB_IMM;
        immSelD   = `IMM_I;
        usesRs1D  = 1'b0;
        usesRs2D  = 1'b0;
        IsMulDivD = 1'b0;
        IsCsrD    = 1'b0;
        CsrWriteD = 1'b0;
        IsMretD   = 1'b0;
        IsFenceID = 1'b0;
        IsEcallD  = 1'b0;
        IsEbreakD = 1'b0;
        IllegalD  = 1'b0;

        case (opcode)
            `LUI: begin
                RegWriteD = 1'b1;
                SrcASelD  = `SRCA_ZERO;
                immSelD   = `IMM_U;
            end
            `AUIPC: begin
                RegWriteD = 1'b1;
                SrcASelD  = `SRCA_PC;
                immSelD   = `IMM_U;
            end
            `JAL: begin                                  // rd = PC + 4
                RegWriteD = 1'b1;
                PCBranchD = 1'b1;
                ALUopD    = `jal_jalr;
                SrcASelD  = `SRCA_PC;
                SrcBSelD  = `SRCB_FOUR;
                immSelD   = `IMM_J;
            end
            `JALR: begin
                if (funct3 != 3'b000) IllegalD = 1'b1;
                RegWriteD = 1'b1;
                PCBranchD = 1'b1;
                JALRD     = 1'b1;
                usesRs1D  = 1'b1;
                ALUopD    = `jal_jalr;
                SrcASelD  = `SRCA_PC;
                SrcBSelD  = `SRCB_FOUR;
                immSelD   = `IMM_I;
            end
            `Branch: begin                               // ALU compares rs1, rs2
                if (funct3 == 3'b010 || funct3 == 3'b011) IllegalD = 1'b1;
                PCBranchD = 1'b1;
                usesRs1D  = 1'b1;
                usesRs2D  = 1'b1;
                ALUopD    = {1'b0, funct3};
                SrcBSelD  = `SRCB_RS2;
                immSelD   = `IMM_B;
            end
            `Load: begin
                if (funct3 == 3'b011 || funct3 == 3'b110 || funct3 == 3'b111) IllegalD = 1'b1;
                RegWriteD = 1'b1;
                MemtoRegD = 1'b1;
                usesRs1D  = 1'b1;
                immSelD   = `IMM_I;
            end
            `Store: begin
                if (funct3[2] || funct3 == 3'b011) IllegalD = 1'b1;
                MemWriteD = 1'b1;
                usesRs1D  = 1'b1;
                usesRs2D  = 1'b1;
                immSelD   = `IMM_S;
            end
            `ALUimm: begin
                RegWriteD = 1'b1;
                usesRs1D  = 1'b1;
                immSelD   = `IMM_I;
                if (funct3 == 3'b001) begin                     // SLLI
                    ALUopD = `SLL;
                    if (funct7 != 7'b0000000) IllegalD = 1'b1;
                end else if (funct3 == 3'b101) begin            // SRLI / SRAI
                    ALUopD = {funct7[5], funct3};
                    if (funct7 != 7'b0000000 && funct7 != 7'b0100000) IllegalD = 1'b1;
                end else begin
                    ALUopD = {1'b0, funct3};
                end
            end
            `ALUreg: begin
                RegWriteD = 1'b1;
                usesRs1D  = 1'b1;
                usesRs2D  = 1'b1;
                SrcBSelD  = `SRCB_RS2;
                ALUopD    = {funct7[5], funct3};
                if (funct7 == 7'b0000001) begin                 // RV32M
                    IsMulDivD = 1'b1;
                end else if (funct7 == 7'b0100000) begin
                    if (funct3 != 3'b000 && funct3 != 3'b101) IllegalD = 1'b1;
                end else if (funct7 != 7'b0000000) begin
                    IllegalD = 1'b1;
                end
            end
            `MISCMEM: begin                                     // FENCE / FENCE.I
                if (funct3 == 3'b001)      IsFenceID = 1'b1;
                else if (funct3 != 3'b000) IllegalD  = 1'b1;
            end
            `SYSTEM: begin
                if (funct3 == 3'b000) begin
                    if (instrD == 32'h0000_0073)      IsEcallD  = 1'b1;
                    else if (instrD == 32'h0010_0073) IsEbreakD = 1'b1;
                    else if (instrD == 32'h3020_0073) IsMretD   = 1'b1;
                    else if (instrD == 32'h1050_0073) ;         // WFI: no-op
                    else IllegalD = 1'b1;
                end else if (funct3 == 3'b100) begin
                    IllegalD = 1'b1;
                end else begin                                  // CSR instructions
                    RegWriteD = 1'b1;
                    IsCsrD    = 1'b1;
                    // csrrw/csrrwi always write; csrrs/c(i) only if rs1/uimm != 0
                    CsrWriteD = (funct3[1:0] == 2'b01) || (rs1 != 5'd0);
                    if (funct3[2]) begin                        // operand = uimm
                        SrcASelD = `SRCA_ZERO;
                        SrcBSelD = `SRCB_IMM;
                        immSelD  = `IMM_Z;
                    end else begin                              // operand = rs1 + 0
                        usesRs1D = 1'b1;
                        SrcASelD = `SRCA_RS1;
                        SrcBSelD = `SRCB_ZERO;
                        immSelD  = `IMM_NONE;
                    end
                end
            end
            default: IllegalD = 1'b1;
        endcase

        if (IllegalD) begin
            RegWriteD = 1'b0;
            MemtoRegD = 1'b0;
            MemWriteD = 1'b0;
            PCBranchD = 1'b0;
            JALRD     = 1'b0;
            IsMulDivD = 1'b0;
            IsCsrD    = 1'b0;
            CsrWriteD = 1'b0;
            IsMretD   = 1'b0;
            IsFenceID = 1'b0;
            usesRs1D  = 1'b0;
            usesRs2D  = 1'b0;
        end
    end
endmodule

`default_nettype wire
