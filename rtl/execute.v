// EX stage: operand forwarding, ALU, branch/jump decision and target, and the
// EX/MEM pipeline register.
`default_nettype none
`include "defines.v"

module execute (
    input  wire        clk,
    input  wire        rst,
    input  wire        flushE,          // the instruction in EX is being flushed
    input  wire        flushM,          // insert a bubble into EX/MEM

    // from ID/EX
    input  wire        validE,
    input  wire [31:0] PCE,
    input  wire [31:0] instrE,
    input  wire [31:0] r1E,
    input  wire [31:0] r2E,
    input  wire [31:0] immE,
    input  wire [4:0]  rdE,
    input  wire        RegWriteE,
    input  wire        MemtoRegE,
    input  wire        MemWriteE,
    input  wire        PCBranchE,
    input  wire        JALRE,
    input  wire [3:0]  ALUopE,
    input  wire [1:0]  SrcASelE,
    input  wire [1:0]  SrcBSelE,
    input  wire [2:0]  strCtrlE,
    input  wire        IsMulDivE,
    input  wire        IsCsrE,
    input  wire        CsrWriteE,
    input  wire        IsMretE,
    input  wire        IsFenceIE,
    input  wire        excE,
    input  wire [4:0]  causeE,
    input  wire [31:0] tvalE,

    // forwarding (from the hazard unit): 00 register file, 10 MEM, 01 WB
    input  wire [1:0]  ForwardAE,
    input  wire [1:0]  ForwardBE,
    input  wire [31:0] resultW,

    // divide in progress: stall IF, ID, EX
    output wire        mulDivBusyE,

    // redirect to IF
    output wire        PCsrcE,
    output wire [31:0] PCtargetE,

    // EX/MEM pipeline register
    output reg         validM,
    output reg  [31:0] PCM,
    output reg  [31:0] instrM,
    output reg  [4:0]  rdM,
    output reg  [31:0] ALUoutM,
    output reg  [31:0] r2M,             // store data
    output reg         RegWriteM,
    output reg         MemtoRegM,
    output reg         MemWriteM,
    output reg  [2:0]  strCtrlM,
    output reg         IsCsrM,
    output reg         CsrWriteM,
    output reg         IsMretM,
    output reg         excM,
    output reg  [4:0]  causeM,
    output reg  [31:0] tvalM
);
    // hazard handling -> data forwarding
    wire [31:0] r1 = (ForwardAE == 2'b10) ? ALUoutM : (ForwardAE == 2'b01) ? resultW : r1E;
    wire [31:0] r2 = (ForwardBE == 2'b10) ? ALUoutM : (ForwardBE == 2'b01) ? resultW : r2E;

    wire [31:0] srcA = (SrcASelE == `SRCA_PC)   ? PCE :
                       (SrcASelE == `SRCA_ZERO) ? 32'd0 : r1;
    wire [31:0] srcB = (SrcBSelE == `SRCB_RS2)  ? r2 :
                       (SrcBSelE == `SRCB_IMM)  ? immE :
                       (SrcBSelE == `SRCB_FOUR) ? 32'd4 : 32'd0;

    wire [31:0] ALUoutE;
    wire        branchE;
    alu core (
        .aluIn1 (srcA),
        .aluIn2 (srcB),
        .aluOP  (ALUopE),
        .aluOut (ALUoutE),
        .branch (branchE)
    );

    // RV32M: multiply in one cycle; divide in 1 cycle (trivial cases) or
    // k + 2 cycles, 34 with DIV_FAST = 0 (busy stalls EX)
    wire [31:0] mulDivOutE;
    muldiv #(.DIV_FAST(`PENTARV_DIV_FAST)) mdu (
        .clk    (clk),
        .rst    (rst),
        .valid  (validE && IsMulDivE),
        .abort  (flushE),
        .op     (strCtrlE),
        .a      (r1),
        .b      (r2),
        .result (mulDivOutE),
        .busy   (mulDivBusyE)
    );

    // branch / jump target: PC + imm, or (rs1 + imm) with bit 0 cleared for jalr
    wire [31:0] pc         = JALRE ? r1 : PCE;
    wire [31:0] PCplusImmE = pc + immE;
    wire [31:0] targetE    = JALRE ? {PCplusImmE[31:1], 1'b0} : PCplusImmE;

    wire takenE = PCBranchE && branchE;
    // without compressed instructions every target must be 4-byte aligned;
    // the exception is reported on the branch / jump itself
    wire misalignE = takenE && targetE[1];

    assign PCsrcE    = (takenE && !misalignE) || IsFenceIE;
    assign PCtargetE = IsFenceIE ? PCE + 32'd4 : targetE;

    wire        excE2   = excE || misalignE;
    wire [4:0]  causeE2 = excE ? causeE : `CAUSE_INSN_MISALIGNED;
    wire [31:0] tvalE2  = excE ? tvalE  : targetE;

    // EX/MEM pipeline register
    always @(posedge clk) begin
        if (rst || flushM) begin
            validM    <= 1'b0;
            PCM       <= 32'd0;
            instrM    <= 32'h0000_0013;
            rdM       <= 5'd0;
            ALUoutM   <= 32'd0;
            r2M       <= 32'd0;
            RegWriteM <= 1'b0;
            MemtoRegM <= 1'b0;
            MemWriteM <= 1'b0;
            strCtrlM  <= 3'b000;
            IsCsrM    <= 1'b0;
            CsrWriteM <= 1'b0;
            IsMretM   <= 1'b0;
            excM      <= 1'b0;
            causeM    <= 5'd0;
            tvalM     <= 32'd0;
        end else begin
            validM    <= validE;
            PCM       <= PCE;
            instrM    <= instrE;
            rdM       <= rdE;
            ALUoutM   <= IsMulDivE ? mulDivOutE : ALUoutE;
            r2M       <= r2;
            RegWriteM <= RegWriteE;
            MemtoRegM <= MemtoRegE;
            MemWriteM <= MemWriteE;
            strCtrlM  <= strCtrlE;
            IsCsrM    <= IsCsrE;
            CsrWriteM <= CsrWriteE;
            IsMretM   <= IsMretE;
            excM      <= excE2;
            causeM    <= causeE2;
            tvalM     <= tvalE2;
        end
    end
endmodule

`default_nettype wire
