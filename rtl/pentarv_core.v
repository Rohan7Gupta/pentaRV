// PentaRV core: 5-stage in-order RV32I + Zicsr + Zifencei, machine mode.
//
//   IF -> ID -> EX -> MEM -> WB
//
// * Forwarding: EX/MEM and MEM/WB results into EX.
// * Load-use (and CSR-read-use) hazards stall IF/ID one cycle.
// * Branches and jumps resolve in EX; two younger instructions are flushed.
// * MEM is the commit point: stores, CSR writes, mret, trap entry and
//   interrupts all happen there, so traps are precise.
//
// Signal names carry their stage as a suffix: F, D, E, M, W.
`default_nettype none
`include "pentarv_defines.vh"

module pentarv_core (
    input  wire        clk,
    input  wire        rst,

    // instruction port (read in IF)
    output wire [31:0] imem_addr,
    input  wire [31:0] imem_rdata,
    input  wire        imem_fault,     // address not executable

    // data port (MEM)
    output wire [31:0] dmem_addr,
    output wire        dmem_re,
    output wire        dmem_we,
    output wire [1:0]  dmem_size,      // 0 byte, 1 half, 2 word
    output wire [3:0]  dmem_wmask,
    output wire [31:0] dmem_wdata,
    input  wire [31:0] dmem_rdata,
    input  wire        dmem_fault,     // address not mapped for this size

    // timer and interrupt lines
    input  wire [63:0] mtime,
    input  wire        irq_msip,
    input  wire        irq_mtip,
    input  wire        irq_meip
);
    // =====================================================================
    // Forward declarations of signals used across stages
    // =====================================================================
    wire        stallF, stallD, flushD, flushE, flushM;
    wire        redirectE, redirectM;
    wire [31:0] redirectPcE, redirectPcM;
    wire        trapTakeM;

    // =====================================================================
    // IF: fetch
    // =====================================================================
    reg  [31:0] pcF;
    wire [31:0] pcPlus4F = pcF + 32'd4;

    always @(posedge clk) begin
        if (rst)
            pcF <= `RESET_PC;
        else if (redirectM)
            pcF <= redirectPcM;
        else if (redirectE)
            pcF <= redirectPcE;
        else if (!stallF)
            pcF <= pcPlus4F;
    end

    assign imem_addr = pcF;

    // IF/ID pipeline register
    reg         validD;
    reg  [31:0] instrD, pcD;
    reg         fetchFaultD;

    always @(posedge clk) begin
        if (rst || flushD) begin
            validD      <= 1'b0;
            instrD      <= 32'h0000_0013;     // nop
            pcD         <= 32'd0;
            fetchFaultD <= 1'b0;
        end else if (!stallD) begin
            validD      <= 1'b1;
            instrD      <= imem_rdata;
            pcD         <= pcF;
            fetchFaultD <= imem_fault;
        end
    end

    // =====================================================================
    // ID: decode, register read
    // =====================================================================
    wire        decRegWrite, decMemRead, decMemWrite, decBranch, decJal, decJalr;
    wire [3:0]  decAluOp;
    wire [1:0]  decSrcA, decSrcB;
    wire [2:0]  decImmSel;
    wire        decUsesRs1, decUsesRs2;
    wire        decIsCsr, decCsrWrite, decIsMret, decIsFenceI;
    wire        decIsEcall, decIsEbreak, decIllegal;

    decoder u_decoder (
        .instr      (instrD),
        .reg_write  (decRegWrite),
        .mem_read   (decMemRead),
        .mem_write  (decMemWrite),
        .branch     (decBranch),
        .jal        (decJal),
        .jalr       (decJalr),
        .alu_op     (decAluOp),
        .src_a_sel  (decSrcA),
        .src_b_sel  (decSrcB),
        .imm_sel    (decImmSel),
        .uses_rs1   (decUsesRs1),
        .uses_rs2   (decUsesRs2),
        .is_csr     (decIsCsr),
        .csr_write  (decCsrWrite),
        .is_mret    (decIsMret),
        .is_fence_i (decIsFenceI),
        .is_ecall   (decIsEcall),
        .is_ebreak  (decIsEbreak),
        .illegal    (decIllegal)
    );

    // exceptions detected so far
    wire        excD = validD && (fetchFaultD || decIllegal || decIsEcall || decIsEbreak);
    wire [4:0]  causeD = fetchFaultD ? `CAUSE_INSN_FAULT :
                         decIllegal  ? `CAUSE_ILLEGAL :
                         decIsEcall  ? `CAUSE_ECALL_M :
                                       `CAUSE_BREAKPOINT;
    wire [31:0] tvalD  = fetchFaultD ? pcD :
                         decIllegal  ? instrD :
                         decIsEbreak ? pcD : 32'd0;

    // an instruction only has side effects if it is valid and has no exception
    wire        okD = validD && !excD;

    wire [4:0]  rs1D = instrD[19:15];
    wire [4:0]  rs2D = instrD[24:20];
    wire [4:0]  rdD  = instrD[11:7];

    // writeback port (driven in WB below)
    wire        regWriteW;
    wire [4:0]  rdW;
    wire [31:0] resultW;

    wire [31:0] r1D, r2D;
    regfile u_regfile (
        .clk (clk),
        .we  (regWriteW),
        .rd  (rdW),
        .wd  (resultW),
        .rs1 (rs1D),
        .rs2 (rs2D),
        .r1  (r1D),
        .r2  (r2D)
    );

    wire [31:0] immD;
    imm_gen u_imm_gen (
        .instr (instrD),
        .sel   (decImmSel),
        .imm   (immD)
    );

    // ID/EX pipeline register
    reg         validE;
    reg  [31:0] pcE, instrE, r1E, r2E, immE;
    reg  [4:0]  rs1E, rs2E, rdE;
    reg         regWriteE, memReadE, memWriteE, branchE, jalE, jalrE;
    reg  [3:0]  aluOpE;
    reg  [1:0]  srcAE, srcBE;
    reg         isCsrE, csrWriteE, isMretE, isFenceIE;
    reg         excE;
    reg  [4:0]  causeE;
    reg  [31:0] tvalE;

    always @(posedge clk) begin
        if (rst || flushE) begin
            validE    <= 1'b0;
            pcE       <= 32'd0;
            instrE    <= 32'h0000_0013;
            r1E       <= 32'd0;
            r2E       <= 32'd0;
            immE      <= 32'd0;
            rs1E      <= 5'd0;
            rs2E      <= 5'd0;
            rdE       <= 5'd0;
            regWriteE <= 1'b0;
            memReadE  <= 1'b0;
            memWriteE <= 1'b0;
            branchE   <= 1'b0;
            jalE      <= 1'b0;
            jalrE     <= 1'b0;
            aluOpE    <= `ALU_ADD;
            srcAE     <= `SRCA_RS1;
            srcBE     <= `SRCB_RS2;
            isCsrE    <= 1'b0;
            csrWriteE <= 1'b0;
            isMretE   <= 1'b0;
            isFenceIE <= 1'b0;
            excE      <= 1'b0;
            causeE    <= 5'd0;
            tvalE     <= 32'd0;
        end else begin
            validE    <= validD;
            pcE       <= pcD;
            instrE    <= instrD;
            r1E       <= r1D;
            r2E       <= r2D;
            immE      <= immD;
            rs1E      <= rs1D;
            rs2E      <= rs2D;
            rdE       <= rdD;
            regWriteE <= okD && decRegWrite;
            memReadE  <= okD && decMemRead;
            memWriteE <= okD && decMemWrite;
            branchE   <= okD && decBranch;
            jalE      <= okD && decJal;
            jalrE     <= okD && decJalr;
            aluOpE    <= decAluOp;
            srcAE     <= decSrcA;
            srcBE     <= decSrcB;
            isCsrE    <= okD && decIsCsr;
            csrWriteE <= okD && decCsrWrite;
            isMretE   <= okD && decIsMret;
            isFenceIE <= okD && decIsFenceI;
            excE      <= excD;
            causeE    <= causeD;
            tvalE     <= tvalD;
        end
    end

    // =====================================================================
    // EX: execute
    // =====================================================================
    reg         regWriteM;
    reg  [4:0]  rdM;
    reg  [31:0] aluOutM;

    // forwarding: the most recent producer wins (MEM before WB)
    wire fwdAM = regWriteM && rdM != 5'd0 && rdM == rs1E;
    wire fwdAW = regWriteW && rdW != 5'd0 && rdW == rs1E;
    wire fwdBM = regWriteM && rdM != 5'd0 && rdM == rs2E;
    wire fwdBW = regWriteW && rdW != 5'd0 && rdW == rs2E;

    wire [31:0] rs1ValE = fwdAM ? aluOutM : fwdAW ? resultW : r1E;
    wire [31:0] rs2ValE = fwdBM ? aluOutM : fwdBW ? resultW : r2E;

    wire [31:0] srcAValE = (srcAE == `SRCA_PC)   ? pcE :
                           (srcAE == `SRCA_ZERO) ? 32'd0 : rs1ValE;
    wire [31:0] srcBValE = (srcBE == `SRCB_RS2)  ? rs2ValE :
                           (srcBE == `SRCB_FOUR) ? 32'd4 : immE;

    wire [31:0] aluOutE;
    alu u_alu (
        .a  (srcAValE),
        .b  (srcBValE),
        .op (aluOpE),
        .y  (aluOutE)
    );

    // branch condition
    wire [2:0] funct3E = instrE[14:12];
    wire eqE  = rs1ValE == rs2ValE;
    wire ltE  = $signed(rs1ValE) < $signed(rs2ValE);
    wire ltuE = rs1ValE < rs2ValE;
    reg  condE;
    always @(*) begin
        case (funct3E)
            3'b000:  condE = eqE;
            3'b001:  condE = !eqE;
            3'b100:  condE = ltE;
            3'b101:  condE = !ltE;
            3'b110:  condE = ltuE;
            3'b111:  condE = !ltuE;
            default: condE = 1'b0;
        endcase
    end

    wire [31:0] targetE = jalrE ? ((rs1ValE + immE) & 32'hFFFF_FFFE) : (pcE + immE);
    wire        takenE  = jalE || jalrE || (branchE && condE);
    // with no compressed instructions, a target must be 4-byte aligned; the
    // exception is reported on the jump/branch itself
    wire        misalignE = takenE && targetE[1];

    assign redirectE   = (takenE && !misalignE) || isFenceIE;
    assign redirectPcE = isFenceIE ? pcE + 32'd4 : targetE;

    wire        excE2   = excE || misalignE;
    wire [4:0]  causeE2 = excE ? causeE : `CAUSE_INSN_MISALIGNED;
    wire [31:0] tvalE2  = excE ? tvalE  : targetE;

    // EX/MEM pipeline register
    reg         validM;
    reg  [31:0] pcM, instrM, storeDataM;
    reg         memReadM, memWriteM, isCsrM, csrWriteM, isMretM;
    reg         excM;
    reg  [4:0]  causeM;
    reg  [31:0] tvalM;

    always @(posedge clk) begin
        if (rst || flushM) begin
            validM     <= 1'b0;
            pcM        <= 32'd0;
            instrM     <= 32'h0000_0013;
            rdM        <= 5'd0;
            aluOutM    <= 32'd0;
            storeDataM <= 32'd0;
            regWriteM  <= 1'b0;
            memReadM   <= 1'b0;
            memWriteM  <= 1'b0;
            isCsrM     <= 1'b0;
            csrWriteM  <= 1'b0;
            isMretM    <= 1'b0;
            excM       <= 1'b0;
            causeM     <= 5'd0;
            tvalM      <= 32'd0;
        end else begin
            validM     <= validE;
            pcM        <= pcE;
            instrM     <= instrE;
            rdM        <= rdE;
            aluOutM    <= aluOutE;
            storeDataM <= rs2ValE;
            regWriteM  <= regWriteE;
            memReadM   <= memReadE;
            memWriteM  <= memWriteE;
            isCsrM     <= isCsrE;
            csrWriteM  <= csrWriteE;
            isMretM    <= isMretE;
            excM       <= excE2;
            causeM     <= causeE2;
            tvalM      <= tvalE2;
        end
    end

    // =====================================================================
    // MEM: memory access and commit
    // =====================================================================
    wire [2:0]  funct3M = instrM[14:12];
    wire [1:0]  sizeM   = funct3M[1:0];
    wire [31:0] addrM   = aluOutM;

    wire misalignedM = (sizeM == 2'd1 && addrM[0]) ||
                       (sizeM == 2'd2 && addrM[1:0] != 2'b00);

    // CSR file
    wire [31:0] csrRdataM, trapVector, mepc;
    wire        csrIllegalM, irqPending;
    wire [4:0]  irqCode;

    // exceptions raised in MEM (only if the instruction has none already)
    reg         memExcM;
    reg  [4:0]  memCauseM;
    always @(*) begin
        memExcM   = 1'b0;
        memCauseM = 5'd0;
        if (memReadM) begin
            if (misalignedM)     begin memExcM = 1'b1; memCauseM = `CAUSE_LOAD_MISALIGNED;  end
            else if (dmem_fault) begin memExcM = 1'b1; memCauseM = `CAUSE_LOAD_FAULT;       end
        end else if (memWriteM) begin
            if (misalignedM)     begin memExcM = 1'b1; memCauseM = `CAUSE_STORE_MISALIGNED; end
            else if (dmem_fault) begin memExcM = 1'b1; memCauseM = `CAUSE_STORE_FAULT;      end
        end else if (isCsrM && csrIllegalM) begin
            memExcM = 1'b1; memCauseM = `CAUSE_ILLEGAL;
        end
    end

    wire        excFinalM   = excM || memExcM;
    wire [4:0]  causeFinalM = excM ? causeM : memCauseM;
    wire [31:0] tvalFinalM  = excM ? tvalM :
                              (isCsrM ? instrM : addrM);

    // interrupts are taken on the instruction in MEM, which then does not
    // execute (mepc = its PC); they win over its own exceptions
    wire irqTakeM = validM && irqPending;
    assign trapTakeM = validM && (irqPending || excFinalM);
    wire [4:0]  trapCauseM = irqTakeM ? irqCode : causeFinalM;
    wire [31:0] trapTvalM  = irqTakeM ? 32'd0   : tvalFinalM;

    wire mretTakeM = validM && isMretM && !trapTakeM;
    wire commitM   = validM && !trapTakeM;

    assign redirectM   = trapTakeM || mretTakeM;
    assign redirectPcM = trapTakeM ? trapVector : mepc;

    csr_file u_csr (
        .clk          (clk),
        .rst          (rst),
        .addr         (instrM[31:20]),
        .op           (funct3M),
        .src          (aluOutM),
        .write_intent (csrWriteM),
        .we           (commitM && isCsrM && csrWriteM),
        .rdata        (csrRdataM),
        .illegal      (csrIllegalM),
        .trap_take    (trapTakeM),
        .trap_irq     (irqTakeM),
        .trap_cause   (trapCauseM),
        .trap_pc      (pcM),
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

    // data port
    assign dmem_addr  = addrM;
    assign dmem_size  = sizeM;
    assign dmem_re    = validM && memReadM;
    assign dmem_we    = commitM && memWriteM;
    assign dmem_wdata = (sizeM == 2'd0) ? {4{storeDataM[7:0]}} :
                        (sizeM == 2'd1) ? {2{storeDataM[15:0]}} : storeDataM;
    assign dmem_wmask = (sizeM == 2'd0) ? (4'b0001 << addrM[1:0]) :
                        (sizeM == 2'd1) ? (addrM[1] ? 4'b1100 : 4'b0011) : 4'b1111;

    // MEM/WB pipeline register (a trapping instruction does not reach WB)
    reg         validW;
    reg  [31:0] pcW, instrW, aluCsrW, loadRawW, addrW, storeDataW;
    reg  [4:0]  rdW_r;
    reg         regWriteW_r, memReadW, memWriteW;

    always @(posedge clk) begin
        if (rst || trapTakeM) begin
            validW      <= 1'b0;
            pcW         <= 32'd0;
            instrW      <= 32'h0000_0013;
            rdW_r       <= 5'd0;
            regWriteW_r <= 1'b0;
            memReadW    <= 1'b0;
            memWriteW   <= 1'b0;
            aluCsrW     <= 32'd0;
            loadRawW    <= 32'd0;
            addrW       <= 32'd0;
            storeDataW  <= 32'd0;
        end else begin
            validW      <= validM;
            pcW         <= pcM;
            instrW      <= instrM;
            rdW_r       <= rdM;
            regWriteW_r <= regWriteM;
            memReadW    <= memReadM;
            memWriteW   <= memWriteM;
            aluCsrW     <= isCsrM ? csrRdataM : aluOutM;
            loadRawW    <= dmem_rdata;
            addrW       <= addrM;
            storeDataW  <= storeDataM;
        end
    end

    // =====================================================================
    // WB: load alignment and register write
    // =====================================================================
    wire [2:0]  funct3W   = instrW[14:12];
    wire [31:0] loadShift = loadRawW >> {addrW[1:0], 3'b000};
    reg  [31:0] loadDataW;
    always @(*) begin
        case (funct3W)
            3'b000:  loadDataW = {{24{loadShift[7]}},  loadShift[7:0]};    // lb
            3'b001:  loadDataW = {{16{loadShift[15]}}, loadShift[15:0]};   // lh
            3'b100:  loadDataW = {24'b0, loadShift[7:0]};                  // lbu
            3'b101:  loadDataW = {16'b0, loadShift[15:0]};                 // lhu
            default: loadDataW = loadRawW;                                 // lw
        endcase
    end

    assign regWriteW = regWriteW_r;
    assign rdW       = rdW_r;
    assign resultW   = memReadW ? loadDataW : aluCsrW;

    // =====================================================================
    // Hazards
    // =====================================================================
    hazard_unit u_hazard (
        .rs1D      (rs1D),
        .rs2D      (rs2D),
        .usesRs1D  (okD && decUsesRs1),
        .usesRs2D  (okD && decUsesRs2),
        .lateE     (memReadE || isCsrE),
        .regWriteE (regWriteE),
        .rdE       (rdE),
        .redirectE (redirectE),
        .redirectM (redirectM),
        .stallF    (stallF),
        .stallD    (stallD),
        .flushD    (flushD),
        .flushE    (flushE),
        .flushM    (flushM)
    );

`ifdef PENTARV_ASSERTS
    // A late result (load / CSR read) must never need forwarding from MEM.
    always @(posedge clk) begin
        if (!rst && validE && (memReadM || isCsrM) && regWriteM && rdM != 5'd0 &&
            ((rdM == rs1E && (srcAE == `SRCA_RS1 || branchE || jalrE)) ||
             (rdM == rs2E && (srcBE == `SRCB_RS2 || branchE || memWriteE))))
            $display("ASSERTION: late result forwarded from MEM at pc %08x", pcE);
    end
`endif
endmodule

`default_nettype wire
