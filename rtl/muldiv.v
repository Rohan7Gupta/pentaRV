// RV32M unit, used in the EX stage.
//
// Multiply (mul, mulh, mulhsu, mulhu): one cycle. Both operands are extended
// to 33 bits (signed or unsigned per instruction) and multiplied into a
// 66-bit product; the low or high word is selected. On an FPGA this maps to
// DSP blocks.
//
// Divide (div, divu, rem, remu): radix-2 restoring division on the operands'
// magnitudes, one quotient bit per cycle, signs fixed at the end.
//
// With DIV_FAST = 1 (default) the divider skips work that cannot change the
// result:
//   * Fast paths, finished in the same cycle (no stall):
//       divisor 0          -> quotient all ones, remainder = dividend
//       |dividend| < |divisor| (includes dividend 0)
//                          -> quotient 0, remainder = dividend
//       |divisor| = 1      -> quotient = +/-dividend, remainder 0
//                             (div/rem by +/-1, divu/remu by 1; covers the
//                             -2^31 / -1 overflow case)
//   * Early termination: the quotient has at most
//       k = clz(|divisor|) - clz(|dividend|) + 1
//     significant bits. The dividend is pre-shifted so only those k bits
//     are left to process, and the divider runs k iterations instead of 32.
//     The bits above the window are already smaller than the divisor, so
//     they form the starting partial remainder. Results are identical to
//     the full 32-iteration loop.
//   A slow-path divide stays in EX for k + 2 cycles (load, k iterations,
//   done): 3 to 33 cycles, depending on the operand values.
//
// With DIV_FAST = 0 every divide takes a fixed 34 cycles (k = 32, no fast
// paths). Use this for constant-time code (the variable latency leaks
// information about the operands) or to save area: the leading-zero
// counters, pre-shifter and fast-path logic are then removed by synthesis.
//
// Timing note (DIV_FAST = 1): busy now depends on the forwarded operand
// values (negate, then 32-bit compare), and the pre-shift adds a path
// negate -> clz -> subtract -> 64-bit shifter into the divider registers.
// Both are combinational in EX; if they limit Fmax, register the operands
// first (one extra cycle per divide).
//
// busy is high while the divide in EX is not finished; the hazard unit uses
// it to stall IF, ID and EX. abort resets the divider when the instruction in
// EX is flushed (a trap on an older instruction).
//
// Credits / prior art for the early-termination scheme:
//   * CVA6 serdiv (OpenHW Group, core/serdiv.sv): leading-zero-count based
//     operand alignment and early exit, with a one-cycle divide-by-zero path.
//   * CV32E40P user manual (OpenHW Group): divide latency 3..35 cycles set by
//     the leading zeros of the divisor.
//   * Rocket MulDiv (divEarlyOut) and VexRiscv MulDivIterativePlugin: early
//     out and unrolling options for iterative dividers.
//   * E. Matthews, A. Lu, Z. Fang, L. Shannon, "Rethinking Integer Divider
//     Design for FPGA-based Soft-Processors", FCCM 2019 (the Quick-Div
//     divider: common-case divides in a few cycles).
//   * M. Angioli et al., "Design, Implementation and Evaluation of a New
//     Variable Latency Integer Division Scheme", IEEE Transactions on
//     Computers, 2024.
`default_nettype none

module muldiv #(
    parameter DIV_FAST = 1          // 1: fast paths + early termination, 0: fixed 34 cycles
) (
    input  wire        clk,
    input  wire        rst,
    input  wire        valid,       // a valid M-extension instruction is in EX
    input  wire        abort,       // the instruction in EX is being flushed
    input  wire [2:0]  op,          // funct3
    input  wire [31:0] a,           // rs1 (forwarded)
    input  wire [31:0] b,           // rs2 (forwarded)
    output wire [31:0] result,
    output wire        busy         // divide in EX not finished: stall
);
    // ------------------------------------------------------------ multiply
    // mulh: signed x signed, mulhsu: signed x unsigned, mulhu: unsigned x unsigned
    wire aSigned = (op == 3'b001) || (op == 3'b010);
    wire bSigned = (op == 3'b001);

    wire signed [32:0] mulA = {aSigned & a[31], a};
    wire signed [32:0] mulB = {bSigned & b[31], b};
    wire signed [65:0] product = mulA * mulB;

    wire [31:0] mulResult = (op == 3'b000) ? product[31:0] : product[63:32];

    // ------------------------------------------------------------ divide
    wire isDiv    = op[2];
    wire signedOp = !op[0];          // div, rem
    wire wantRem  = op[1];           // rem, remu

    localparam IDLE = 2'd0, RUN = 2'd1, DONE = 2'd2;
    reg  [1:0]  state;
    reg  [5:0]  count;
    reg  [31:0] quo, rem, divisor;
    reg         negQ, negR, remSel;

    // magnitudes of the operands
    wire        aNeg = signedOp && a[31];
    wire        bNeg = signedOp && b[31];
    wire [31:0] aAbs = aNeg ? (~a + 32'd1) : a;
    wire [31:0] bAbs = bNeg ? (~b + 32'd1) : b;

    // the quotient is negative when the signs differ, except for division
    // by zero (the result is then all ones); the remainder takes the
    // dividend's sign
    wire        negQIn = (aNeg ^ bNeg) && (b != 32'd0);
    wire        negRIn = aNeg;

    // ---- fast paths and early-termination setup (only when DIV_FAST)
    function [5:0] clz32;            // leading zeros, 32 for zero
        input [31:0] x;
        integer i;
        reg found;
        begin
            clz32 = 6'd32;
            found = 1'b0;
            for (i = 31; i >= 0; i = i - 1)
                if (!found && x[i]) begin
                    clz32 = 6'd31 - i[5:0];
                    found = 1'b1;
                end
        end
    endfunction

    wire        divZero  = (bAbs == 32'd0);
    wire        divSmall = (aAbs < bAbs);          // also dividend 0
    wire        divOne   = (bAbs == 32'd1);
    wire        fast     = (DIV_FAST != 0) && (divZero || divSmall || divOne);

    wire [31:0] fastQuo  = divZero ? 32'hFFFF_FFFF : (divSmall ? 32'd0 : aAbs);
    wire [31:0] fastRem  = divOne  ? 32'd0         : aAbs;
    wire [31:0] fastQOut = negQIn ? (~fastQuo + 32'd1) : fastQuo;
    wire [31:0] fastROut = negRIn ? (~fastRem + 32'd1) : fastRem;
    wire [31:0] fastResult = wantRem ? fastROut : fastQOut;

    // iteration count k = clz(|b|) - clz(|a|) + 1; on the slow path
    // |a| >= |b| >= 2, so 1 <= k <= 31. Without DIV_FAST, k = 32.
    wire [5:0]  clzA  = clz32(aAbs);
    wire [5:0]  clzB  = clz32(bAbs);
    wire [5:0]  iters = (DIV_FAST != 0) ? (clzB - clzA + 6'd1) : 6'd32;
    // pre-shift: {rem, quo} = |a| << (32 - k), so the k dividend bits that
    // can produce quotient bits are at the top of quo
    wire [63:0] aAligned = {32'd0, aAbs} << (6'd32 - iters);

    // one restoring-division step: shift {rem, quo} left, try to subtract
    wire [32:0] remShift = {rem, quo[31]};
    wire [33:0] trial    = {1'b0, remShift} - {2'b00, divisor};
    wire        fits     = !trial[33];

    always @(posedge clk) begin
        if (rst || abort) begin
            state <= IDLE;
        end else begin
            case (state)
                IDLE: if (valid && isDiv && !fast) begin
                    quo     <= aAligned[31:0];
                    rem     <= aAligned[63:32];
                    divisor <= bAbs;
                    count   <= iters;
                    negQ    <= negQIn;
                    negR    <= negRIn;
                    remSel  <= wantRem;
                    state   <= RUN;
                end
                RUN: begin
                    if (fits) begin
                        rem <= trial[31:0];
                        quo <= {quo[30:0], 1'b1};
                    end else begin
                        rem <= remShift[31:0];
                        quo <= {quo[30:0], 1'b0};
                    end
                    count <= count - 6'd1;
                    if (count == 6'd1)
                        state <= DONE;
                end
                default: state <= IDLE;    // DONE: the divide leaves EX this cycle
            endcase
        end
    end

    wire [31:0] quoOut    = negQ ? (~quo + 32'd1) : quo;
    wire [31:0] remOut    = negR ? (~rem + 32'd1) : rem;
    wire [31:0] divResult = remSel ? remOut : quoOut;

    // a fast-path divide finishes in IDLE, with its result taken directly
    // from the operands
    assign result = !isDiv                             ? mulResult :
                    ((DIV_FAST != 0) && (state == IDLE)) ? fastResult : divResult;
    assign busy   = valid && isDiv && ((state == IDLE) ? !fast : (state != DONE));
endmodule

`default_nettype wire
