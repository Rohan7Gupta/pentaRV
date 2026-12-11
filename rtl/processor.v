// PentaRV core: 5-stage in-order RV32IM + Zicsr + Zifencei, machine mode.
//
//   fetch -> decode -> execute -> memory -> writeback
//
// MEM is the commit point: stores, CSR writes, mret, trap entry and
// interrupts all happen there, so traps are precise. This module wires the
// stages together and holds that commit / trap logic.
`default_nettype none
`include "defines.v"

module processor (
    input  wire        clk,
    input  wire        rst,

    // instruction memory port (IF)
    output wire [31:0] imem_addr,
    input  wire [31:0] imem_rdata,
    input  wire        imem_fault,

    // data memory port (MEM)
    output wire [31:0] dmem_addr,
    output wire        dmem_re,
    output wire        dmem_we,
    output wire [1:0]  dmem_size,
    output wire [3:0]  dmem_wmask,
    output wire [31:0] dmem_wdata,
    input  wire [31:0] dmem_rdata,
    input  wire        dmem_fault,

    // timer and interrupt lines
    input  wire [63:0] mtime,
    input  wire        irq_msip,
    input  wire        irq_mtip,
    input  wire        irq_meip
);
    // ------------------------------------------------------------------ wires
    // hazard control
    wire        stallF, stallD, stallE, flushD, flushE, flushM;
    wire [1:0]  ForwardAE, ForwardBE;

    // fetch -> decode
    wire        validD, fetchFaultD;
    wire [31:0] instrD, PCD, PCF;

    // decode -> execute
    wire [4:0]  rs1D, rs2D;
    wire        usesRs1D, usesRs2D;
    wire        validE;
    wire [31:0] PCE, instrE, r1E, r2E, immE;
    wire [4:0]  rs1E, rs2E, rdE;
    wire        RegWriteE, MemtoRegE, MemWriteE, PCBranchE, JALRE;
    wire [3:0]  ALUopE;
    wire [1:0]  SrcASelE, SrcBSelE;
    wire [2:0]  strCtrlE;
    wire        IsMulDivE, mulDivBusyE;
    wire        IsCsrE, CsrWriteE, IsMretE, IsFenceIE, excE;
    wire [4:0]  causeE;
    wire [31:0] tvalE;

    // execute -> memory
    wire        PCsrcE;
    wire [31:0] PCtargetE;
    wire        validM;
    wire [31:0] PCM, instrM, ALUoutM, r2M;
    wire [4:0]  rdM;
    wire        RegWriteM, MemtoRegM, MemWriteM;
    wire [2:0]  strCtrlM;
    wire        IsCsrM, CsrWriteM, IsMretM, excM;
    wire [4:0]  causeM;
    wire [31:0] tvalM;

    // memory -> writeback
    wire        memExcM;
    wire [4:0]  memCauseM;
    wire        validW;
    wire [31:0] PCW, instrW, ALUoutW, ReadDataW, addrW, r2W;
    wire [4:0]  rdW;
    wire        RegWriteW, MemtoRegW, MemWriteW;
    wire [2:0]  strCtrlW;
    wire [31:0] resultW;

    // commit / trap
    wire        redirectM;
    wire [31:0] redirectPCM;
    wire [31:0] csrRdataM, trapVector, mepc;
    wire        csrIllegalM, irqPending;
    wire [4:0]  irqCode;

    // ------------------------------------------------------------------ stages
    fetch fetch_unit (
        .clk         (clk),
        .rst         (rst),
        .stallF      (stallF),
        .stallD      (stallD),
        .flushD      (flushD),
        .PCsrcE      (PCsrcE),
        .PCtargetE   (PCtargetE),
        .redirectM   (redirectM),
        .redirectPCM (redirectPCM),
        .instrF      (imem_rdata),
        .instrFaultF (imem_fault),
        .PCF         (PCF),
        .validD      (validD),
        .instrD      (instrD),
        .PCD         (PCD),
        .fetchFaultD (fetchFaultD)
    );
    assign imem_addr = PCF;

    decode decode_unit (
        .clk         (clk),
        .rst         (rst),
        .flushE      (flushE),
        .stallE      (stallE),
        .validD      (validD),
        .instrD      (instrD),
        .PCD         (PCD),
        .fetchFaultD (fetchFaultD),
        .RegWriteW   (RegWriteW),
        .rdW         (rdW),
        .resultW     (resultW),
        .rs1D        (rs1D),
        .rs2D        (rs2D),
        .usesRs1D    (usesRs1D),
        .usesRs2D    (usesRs2D),
        .validE      (validE),
        .PCE         (PCE),
        .instrE      (instrE),
        .r1E         (r1E),
        .r2E         (r2E),
        .immE        (immE),
        .rs1E        (rs1E),
        .rs2E        (rs2E),
        .rdE         (rdE),
        .RegWriteE   (RegWriteE),
        .MemtoRegE   (MemtoRegE),
        .MemWriteE   (MemWriteE),
        .PCBranchE   (PCBranchE),
        .JALRE       (JALRE),
        .ALUopE      (ALUopE),
        .SrcASelE    (SrcASelE),
        .SrcBSelE    (SrcBSelE),
        .strCtrlE    (strCtrlE),
        .IsMulDivE   (IsMulDivE),
        .IsCsrE      (IsCsrE),
        .CsrWriteE   (CsrWriteE),
        .IsMretE     (IsMretE),
        .IsFenceIE   (IsFenceIE),
        .excE        (excE),
        .causeE      (causeE),
        .tvalE       (tvalE)
    );

    execute execute_unit (
        .clk       (clk),
        .rst       (rst),
        .flushE    (flushE),
        .flushM    (flushM),
        .validE    (validE),
        .PCE       (PCE),
        .instrE    (instrE),
        .r1E       (r1E),
        .r2E       (r2E),
        .immE      (immE),
        .rdE       (rdE),
        .RegWriteE (RegWriteE),
        .MemtoRegE (MemtoRegE),
        .MemWriteE (MemWriteE),
        .PCBranchE (PCBranchE),
        .JALRE     (JALRE),
        .ALUopE    (ALUopE),
        .SrcASelE  (SrcASelE),
        .SrcBSelE  (SrcBSelE),
        .strCtrlE  (strCtrlE),
        .IsMulDivE (IsMulDivE),
        .IsCsrE    (IsCsrE),
        .CsrWriteE (CsrWriteE),
        .IsMretE   (IsMretE),
        .IsFenceIE (IsFenceIE),
        .excE      (excE),
        .causeE    (causeE),
        .tvalE     (tvalE),
        .ForwardAE (ForwardAE),
        .ForwardBE (ForwardBE),
        .resultW   (resultW),
        .mulDivBusyE (mulDivBusyE),
        .PCsrcE    (PCsrcE),
        .PCtargetE (PCtargetE),
        .validM    (validM),
        .PCM       (PCM),
        .instrM    (instrM),
        .rdM       (rdM),
        .ALUoutM   (ALUoutM),
        .r2M       (r2M),
        .RegWriteM (RegWriteM),
        .MemtoRegM (MemtoRegM),
        .MemWriteM (MemWriteM),
        .strCtrlM  (strCtrlM),
        .IsCsrM    (IsCsrM),
        .CsrWriteM (CsrWriteM),
        .IsMretM   (IsMretM),
        .excM      (excM),
        .causeM    (causeM),
        .tvalM     (tvalM)
    );

    // ------------------------------------------------------------------ commit / trap (MEM)
    // Final exception of the instruction in MEM: one it already carries wins,
    // then load/store exceptions, then an illegal CSR access.
    wire        csrExcM     = IsCsrM && csrIllegalM;
    wire        excFinalM   = excM || memExcM || csrExcM;
    wire [4:0]  causeFinalM = excM    ? causeM :
                              memExcM ? memCauseM : `CAUSE_ILLEGAL;
    wire [31:0] tvalFinalM  = excM    ? tvalM :
                              memExcM ? ALUoutM : instrM;

    // Interrupts are taken on the instruction in MEM, which then does not
    // execute (mepc = its PC); they win over its own exceptions.
    wire        irqTakeM   = validM && irqPending;
    wire        trapTakeM  = validM && (irqPending || excFinalM);
    wire [4:0]  trapCauseM = irqTakeM ? irqCode : causeFinalM;
    wire [31:0] trapTvalM  = irqTakeM ? 32'd0   : tvalFinalM;
    wire        mretTakeM  = validM && IsMretM && !trapTakeM;
    wire        commitM    = validM && !trapTakeM;

    assign redirectM   = trapTakeM || mretTakeM;
    assign redirectPCM = trapTakeM ? trapVector : mepc;

    CSR_RegFile CSRs (
        .clk          (clk),
        .rst          (rst),
        .addr         (instrM[31:20]),
        .op           (strCtrlM),
        .src          (ALUoutM),
        .write_intent (CsrWriteM),
        .we           (commitM && IsCsrM && CsrWriteM),
        .rdata        (csrRdataM),
        .illegal      (csrIllegalM),
        .trap_take    (trapTakeM),
        .trap_irq     (irqTakeM),
        .trap_cause   (trapCauseM),
        .trap_pc      (PCM),
        .trap_tval    (trapTvalM),
        .trap_vector  (trapVector),
        .mret_take    (mretTakeM),
        .mepc_out     (mepc),
        .retire       (commitM),
        .mtime        (mtime),
        .irq_msip     (irq_msip),
        .irq_mtip     (irq_mtip),
        .irq_meip     (irq_meip),
        .irq_pending  (irqPending),
        .irq_code     (irqCode)
    );

    memory memory_unit (
        .clk       (clk),
        .rst       (rst),
        .flushW    (trapTakeM),
        .commitM   (commitM),
        .validM    (validM),
        .PCM       (PCM),
        .instrM    (instrM),
        .rdM       (rdM),
        .ALUoutM   (ALUoutM),
        .r2M       (r2M),
        .RegWriteM (RegWriteM),
        .MemtoRegM (MemtoRegM),
        .MemWriteM (MemWriteM),
        .strCtrlM  (strCtrlM),
        .IsCsrM    (IsCsrM),
        .csrRdataM (csrRdataM),
        .mem_addr  (dmem_addr),
        .mem_re    (dmem_re),
        .mem_we    (dmem_we),
        .mem_size  (dmem_size),
        .mem_wmask (dmem_wmask),
        .mem_wdata (dmem_wdata),
        .mem_rdata (dmem_rdata),
        .mem_fault (dmem_fault),
        .memExcM   (memExcM),
        .memCauseM (memCauseM),
        .validW    (validW),
        .PCW       (PCW),
        .instrW    (instrW),
        .rdW       (rdW),
        .RegWriteW (RegWriteW),
        .MemtoRegW (MemtoRegW),
        .MemWriteW (MemWriteW),
        .strCtrlW  (strCtrlW),
        .ALUoutW   (ALUoutW),
        .ReadDataW (ReadDataW),
        .addrW     (addrW),
        .r2W       (r2W)
    );

    writeback writeback_unit (
        .ALUoutW   (ALUoutW),
        .ReadDataW (ReadDataW),
        .addrLowW  (addrW[1:0]),
        .strCtrlW  (strCtrlW),
        .MemtoRegW (MemtoRegW),
        .resultW   (resultW)
    );

    hazard hazard_unit (
        .rs1D      (rs1D),
        .rs2D      (rs2D),
        .usesRs1D  (usesRs1D),
        .usesRs2D  (usesRs2D),
        .rs1E      (rs1E),
        .rs2E      (rs2E),
        .rdE       (rdE),
        .RegWriteE (RegWriteE),
        .lateE     (MemtoRegE || IsCsrE),
        .PCsrcE    (PCsrcE),
        .mulDivBusyE (mulDivBusyE),
        .rdM       (rdM),
        .RegWriteM (RegWriteM),
        .redirectM (redirectM),
        .rdW       (rdW),
        .RegWriteW (RegWriteW),
        .ForwardAE (ForwardAE),
        .ForwardBE (ForwardBE),
        .stallF    (stallF),
        .stallD    (stallD),
        .stallE    (stallE),
        .flushD    (flushD),
        .flushE    (flushE),
        .flushM    (flushM)
    );

`ifdef PENTARV_ASSERTS
    // A late result (load / CSR read) must never be forwarded from MEM.
    always @(posedge clk) begin
        if (!rst && validE && (MemtoRegM || IsCsrM) &&
            ((ForwardAE == 2'b10 && (SrcASelE == `SRCA_RS1 || JALRE)) ||
             (ForwardBE == 2'b10 && (SrcBSelE == `SRCB_RS2 || MemWriteE))))
            $display("ASSERTION: late result forwarded from MEM at pc %08x", PCE);
    end
`endif
endmodule

`default_nettype wire
