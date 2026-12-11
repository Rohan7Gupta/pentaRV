// PentaRV machine-mode CSR file.
// CSR instructions are executed in the MEM stage, the pipeline's commit point,
// together with trap entry and mret. That keeps every architectural side effect
// in one place, so a trap or interrupt never leaves a half-executed instruction.
`default_nettype none

module csr_file (
    input  wire        clk,
    input  wire        rst,

    // CSR instruction access (MEM stage)
    input  wire [11:0] addr,
    input  wire [2:0]  op,            // funct3 of the CSR instruction
    input  wire [31:0] src,           // rs1 value or zero-extended uimm
    input  wire        write_intent,  // instruction would write the CSR
    input  wire        we,            // commit the write (no trap this cycle)
    output reg  [31:0] rdata,
    output wire        illegal,       // CSR missing, or write to read-only CSR

    // trap entry / return
    input  wire        trap_take,
    input  wire        trap_irq,
    input  wire [4:0]  trap_cause,
    input  wire [31:0] trap_pc,
    input  wire [31:0] trap_tval,
    output wire [31:0] trap_vector,
    input  wire        mret_take,
    output wire [31:0] mepc_out,

    // counters and interrupts
    input  wire        retire,        // one instruction committed this cycle
    input  wire [63:0] mtime,
    input  wire        irq_msip,
    input  wire        irq_mtip,
    input  wire        irq_meip,
    output wire        irq_pending,
    output reg  [4:0]  irq_code
);
    localparam MSTATUS   = 12'h300, MISA     = 12'h301, MIE     = 12'h304,
               MTVEC     = 12'h305, MCOUNTINHIBIT = 12'h320,
               MSCRATCH  = 12'h340, MEPC     = 12'h341, MCAUSE  = 12'h342,
               MTVAL     = 12'h343, MIP      = 12'h344,
               MCYCLE    = 12'hB00, MINSTRET = 12'hB02,
               MCYCLEH   = 12'hB80, MINSTRETH = 12'hB82,
               CYCLE     = 12'hC00, TIME     = 12'hC01, INSTRET = 12'hC02,
               CYCLEH    = 12'hC80, TIMEH    = 12'hC81, INSTRETH = 12'hC82,
               MVENDORID = 12'hF11, MARCHID  = 12'hF12, MIMPID  = 12'hF13,
               MHARTID   = 12'hF14, MSTATUSH = 12'h310, MCONFIGPTR = 12'hF15;

    localparam [31:0] MISA_VALUE = 32'h4000_0100;   // RV32I

    // ------------------------------------------------------------ state
    reg        mstatus_mie, mstatus_mpie;
    reg [31:0] mie_r;          // only bits 3, 7, 11 implemented
    reg [31:0] mtvec;          // bit 1 always 0: MODE is direct or vectored
    reg [31:0] mscratch, mepc, mcause, mtval;
    reg [2:0]  mcountinhibit;  // bits 0 (CY) and 2 (IR) implemented
    reg [63:0] mcycle, minstret;

    wire [31:0] mstatus = {19'b0, 2'b11, 3'b0, mstatus_mpie, 3'b0, mstatus_mie, 3'b0};
    wire [31:0] mip     = {20'b0, irq_meip, 3'b0, irq_mtip, 3'b0, irq_msip, 3'b0};

    // ------------------------------------------------------------ read
    // mhpmevent3-31, mhpmcounter3-31(h), hpmcounter3-31(h): exist, read 0
    wire hpm_zero = (addr >= 12'h323 && addr <= 12'h33F) ||
                    (addr >= 12'hB03 && addr <= 12'hB1F) ||
                    (addr >= 12'hB83 && addr <= 12'hB9F) ||
                    (addr >= 12'hC03 && addr <= 12'hC1F) ||
                    (addr >= 12'hC83 && addr <= 12'hC9F);

    reg exists;
    always @(*) begin
        exists = 1'b1;
        case (addr)
            MSTATUS:            rdata = mstatus;
            MISA:               rdata = MISA_VALUE;
            MIE:                rdata = mie_r;
            MTVEC:              rdata = mtvec;
            MCOUNTINHIBIT:      rdata = {29'b0, mcountinhibit};
            MSCRATCH:           rdata = mscratch;
            MEPC:               rdata = mepc;
            MCAUSE:             rdata = mcause;
            MTVAL:              rdata = mtval;
            MIP:                rdata = mip;
            MCYCLE, CYCLE:      rdata = mcycle[31:0];
            MCYCLEH, CYCLEH:    rdata = mcycle[63:32];
            MINSTRET, INSTRET:  rdata = minstret[31:0];
            MINSTRETH, INSTRETH: rdata = minstret[63:32];
            TIME:               rdata = mtime[31:0];
            TIMEH:              rdata = mtime[63:32];
            MVENDORID, MARCHID, MIMPID, MHARTID, MSTATUSH, MCONFIGPTR: rdata = 32'd0;
            default: begin
                rdata  = 32'd0;
                exists = hpm_zero;   // unimplemented HPM counters/events read 0
            end
        endcase
    end

    assign illegal = !exists || (write_intent && addr[11:10] == 2'b11);

    // value to write for csrrw / csrrs / csrrc
    reg [31:0] wdata;
    always @(*) begin
        case (op[1:0])
            2'b01:   wdata = src;
            2'b10:   wdata = rdata | src;
            default: wdata = rdata & ~src;
        endcase
    end

    wire wr = we && !illegal;
    wire wr_mcycle    = wr && addr == MCYCLE;
    wire wr_mcycleh   = wr && addr == MCYCLEH;
    wire wr_minstret  = wr && addr == MINSTRET;
    wire wr_minstreth = wr && addr == MINSTRETH;

    // ------------------------------------------------------------ interrupts
    wire [31:0] pending = mip & mie_r;
    assign irq_pending = mstatus_mie && (pending != 32'd0);
    always @(*) begin
        if (pending[11])     irq_code = 5'd11;   // machine external
        else if (pending[3]) irq_code = 5'd3;    // machine software
        else                 irq_code = 5'd7;    // machine timer
    end

    wire [31:0] tvec_base = {mtvec[31:2], 2'b00};
    assign trap_vector = (mtvec[0] && trap_irq) ? tvec_base + {25'b0, trap_cause, 2'b00}
                                                : tvec_base;
    assign mepc_out = mepc;

    // ------------------------------------------------------------ update
    always @(posedge clk) begin
        if (rst) begin
            mstatus_mie   <= 1'b0;
            mstatus_mpie  <= 1'b0;
            mie_r         <= 32'd0;
            mtvec         <= 32'd0;
            mscratch      <= 32'd0;
            mepc          <= 32'd0;
            mcause        <= 32'd0;
            mtval         <= 32'd0;
            mcountinhibit <= 3'b000;
            mcycle        <= 64'd0;
            minstret      <= 64'd0;
        end else begin
            // counters: a CSR write in the same cycle takes precedence
            if (wr_mcycle)
                mcycle <= {mcycle[63:32], wdata};
            else if (wr_mcycleh)
                mcycle <= {wdata, mcycle[31:0]};
            else if (!mcountinhibit[0])
                mcycle <= mcycle + 64'd1;

            if (wr_minstret)
                minstret <= {minstret[63:32], wdata};
            else if (wr_minstreth)
                minstret <= {wdata, minstret[31:0]};
            else if (retire && !mcountinhibit[2])
                minstret <= minstret + 64'd1;

            if (trap_take) begin
                mepc         <= {trap_pc[31:2], 2'b00};
                mcause       <= {trap_irq, 26'b0, trap_cause};
                mtval        <= trap_tval;
                mstatus_mpie <= mstatus_mie;
                mstatus_mie  <= 1'b0;
            end else if (mret_take) begin
                mstatus_mie  <= mstatus_mpie;
                mstatus_mpie <= 1'b1;
            end else if (wr) begin
                case (addr)
                    MSTATUS: begin
                        mstatus_mie  <= wdata[3];
                        mstatus_mpie <= wdata[7];
                    end
                    MIE:           mie_r         <= wdata & 32'h0000_0888;
                    MTVEC:         mtvec         <= {wdata[31:2], 1'b0, wdata[0]};
                    MCOUNTINHIBIT: mcountinhibit <= {wdata[2], 1'b0, wdata[0]};
                    MSCRATCH:      mscratch      <= wdata;
                    MEPC:          mepc          <= {wdata[31:2], 2'b00};
                    MCAUSE:        mcause        <= wdata;
                    MTVAL:         mtval         <= wdata;
                    default: ;     // misa, mip, counters (above), read-only
                endcase
            end
        end
    end
endmodule

`default_nettype wire
