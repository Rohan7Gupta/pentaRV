// ID stage: decode, register read, immediate, ID-stage exceptions and the
// ID/EX pipeline register.
`default_nettype none
`include "defines.v"

module decode (
    input  wire        clk,
    input  wire        rst,
    input  wire        flushE,          // insert a bubble into ID/EX
    input  wire        stallE,          // hold ID/EX (divide in progress)

    // from IF/ID
    input  wire        validD,
    input  wire [31:0] instrD,
    input  wire [31:0] PCD,
    input  wire        fetchFaultD,

    // register write port (from WB)
    input  wire        RegWriteW,
    input  wire [4:0]  rdW,
    input  wire [31:0] resultW,

    // to the hazard unit
    output wire [4:0]  rs1D,
    output wire [4:0]  rs2D,
    output wire        usesRs1D,
    output wire        usesRs2D,

    // ID/EX pipeline register
    output reg         validE,
    output reg  [31:0] PCE,
    output reg  [31:0] instrE,
    output reg  [31:0] r1E,
    output reg  [31:0] r2E,
    output reg  [31:0] immE,
    output reg  [4:0]  rs1E,
    output reg  [4:0]  rs2E,
    output reg  [4:0]  rdE,
    output reg         RegWriteE,
    output reg         MemtoRegE,
    output reg         MemWriteE,
    output reg         PCBranchE,
    output reg         JALRE,
    output reg  [3:0]  ALUopE,
    output reg  [1:0]  SrcASelE,
    output reg  [1:0]  SrcBSelE,
    output reg  [2:0]  strCtrlE,        // funct3: load/store width, CSR op, M op
    output reg         IsMulDivE,
    output reg         IsCsrE,
    output reg         CsrWriteE,
    output reg         IsMretE,
    output reg         IsFenceIE,
    output reg         excE,
    output reg  [4:0]  causeE,
    output reg  [31:0] tvalE
);
    wire        RegWriteD, MemtoRegD, MemWriteD, PCBranchD, JALRD;
    wire [3:0]  ALUopD;
    wire [1:0]  SrcASelD, SrcBSelD;
    wire [2:0]  immSelD;
    wire        ctlUsesRs1D, ctlUsesRs2D;
    wire        IsMulDivD;
    wire        IsCsrD, CsrWriteD, IsMretD, IsFenceID, IsEcallD, IsEbreakD, IllegalD;

    Control control (
        .instrD    (instrD),
        .RegWriteD (RegWriteD),
        .MemtoRegD (MemtoRegD),
        .MemWriteD (MemWriteD),
        .PCBranchD (PCBranchD),
        .JALRD     (JALRD),
        .ALUopD    (ALUopD),
        .SrcASelD  (SrcASelD),
        .SrcBSelD  (SrcBSelD),
        .immSelD   (immSelD),
        .usesRs1D  (ctlUsesRs1D),
        .usesRs2D  (ctlUsesRs2D),
        .IsMulDivD (IsMulDivD),
        .IsCsrD    (IsCsrD),
        .CsrWriteD (CsrWriteD),
        .IsMretD   (IsMretD),
        .IsFenceID (IsFenceID),
        .IsEcallD  (IsEcallD),
        .IsEbreakD (IsEbreakD),
        .IllegalD  (IllegalD)
    );

    assign rs1D = instrD[19:15];
    assign rs2D = instrD[24:20];
    wire [4:0] rdD = instrD[11:7];

    wire [31:0] r1D, r2D;
    RegFile regs (
        .clk (clk),
        .we  (RegWriteW),
        .rs1 (rs1D),
        .rs2 (rs2D),
        .rd  (rdW),
        .wd  (resultW),
        .r1  (r1D),
        .r2  (r2D)
    );

    wire [31:0] immD;
    immGen immG (
        .instrD  (instrD[31:7]),
        .immSelD (immSelD),
        .immD    (immD)
    );

    // ID-stage exceptions; they travel with the instruction to MEM
    wire        excD   = validD && (fetchFaultD || IllegalD || IsEcallD || IsEbreakD);
    wire [4:0]  causeD = fetchFaultD ? `CAUSE_INSN_FAULT :
                         IllegalD    ? `CAUSE_ILLEGAL :
                         IsEcallD    ? `CAUSE_ECALL_M :
                                       `CAUSE_BREAKPOINT;
    wire [31:0] tvalD  = fetchFaultD ? PCD :
                         IllegalD    ? instrD :
                         IsEbreakD   ? PCD : 32'd0;

    // only a valid instruction without an exception may have side effects
    wire okD = validD && !excD;
    assign usesRs1D = okD && ctlUsesRs1D;
    assign usesRs2D = okD && ctlUsesRs2D;

    // ID/EX pipeline register (flush wins over stall)
    always @(posedge clk) begin
        if (rst || flushE) begin
            validE    <= 1'b0;
            PCE       <= 32'd0;
            instrE    <= 32'h0000_0013;
            r1E       <= 32'd0;
            r2E       <= 32'd0;
            immE      <= 32'd0;
            rs1E      <= 5'd0;
            rs2E      <= 5'd0;
            rdE       <= 5'd0;
            RegWriteE <= 1'b0;
            MemtoRegE <= 1'b0;
            MemWriteE <= 1'b0;
            PCBranchE <= 1'b0;
            JALRE     <= 1'b0;
            ALUopE    <= `ADD;
            SrcASelE  <= `SRCA_RS1;
            SrcBSelE  <= `SRCB_RS2;
            strCtrlE  <= 3'b000;
            IsMulDivE <= 1'b0;
            IsCsrE    <= 1'b0;
            CsrWriteE <= 1'b0;
            IsMretE   <= 1'b0;
            IsFenceIE <= 1'b0;
            excE      <= 1'b0;
            causeE    <= 5'd0;
            tvalE     <= 32'd0;
        end else if (!stallE) begin
            validE    <= validD;
            PCE       <= PCD;
            instrE    <= instrD;
            r1E       <= r1D;
            r2E       <= r2D;
            immE      <= immD;
            rs1E      <= rs1D;
            rs2E      <= rs2D;
            rdE       <= rdD;
            RegWriteE <= okD && RegWriteD;
            MemtoRegE <= okD && MemtoRegD;
            MemWriteE <= okD && MemWriteD;
            PCBranchE <= okD && PCBranchD;
            JALRE     <= okD && JALRD;
            ALUopE    <= ALUopD;
            SrcASelE  <= SrcASelD;
            SrcBSelE  <= SrcBSelD;
            strCtrlE  <= instrD[14:12];
            IsMulDivE <= okD && IsMulDivD;
            IsCsrE    <= okD && IsCsrD;
            CsrWriteE <= okD && CsrWriteD;
            IsMretE   <= okD && IsMretD;
            IsFenceIE <= okD && IsFenceID;
            excE      <= excD;
            causeE    <= causeD;
            tvalE     <= tvalD;
        end
    end
endmodule

`default_nettype wire
