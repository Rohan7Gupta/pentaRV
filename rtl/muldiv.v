// RV32M unit, used in the EX stage.
//
// Multiply (mul, mulh, mulhsu, mulhu): one cycle. Both operands are extended
// to 33 bits (signed or unsigned per instruction) and multiplied into a
// 66-bit product; the low or high word is selected. On an FPGA this maps to
// DSP blocks.
//
// Divide (div, divu, rem, remu): radix-2 restoring division, one quotient bit
// per cycle on the operands' magnitudes, signs fixed at the end. A divide
// stays in EX for 34 cycles:
//   cycle 0       load the operands (state IDLE -> RUN)
//   cycles 1-32   one iteration each
//   cycle 33      result ready (state DONE), the divide leaves EX
// busy is high while the divide in EX is not finished; the hazard unit uses
// it to stall IF, ID and EX. abort resets the divider when the instruction in
// EX is flushed (a trap on an older instruction).
//
// Spec-defined edge cases come out of the algorithm directly:
//   x / 0      -> quotient all ones, remainder x (no sign fix-up for /0)
//   -2^31 / -1 -> quotient -2^31, remainder 0
`default_nettype none

module muldiv (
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

    // one restoring-division step: shift {rem, quo} left, try to subtract
    wire [32:0] remShift = {rem, quo[31]};
    wire [33:0] trial    = {1'b0, remShift} - {2'b00, divisor};
    wire        fits     = !trial[33];

    always @(posedge clk) begin
        if (rst || abort) begin
            state <= IDLE;
        end else begin
            case (state)
                IDLE: if (valid && isDiv) begin
                    quo     <= aAbs;
                    rem     <= 32'd0;
                    divisor <= bAbs;
                    count   <= 6'd32;
                    // the quotient is negative when the signs differ, except
                    // for division by zero (the result is then all ones)
                    negQ    <= (aNeg ^ bNeg) && (b != 32'd0);
                    negR    <= aNeg;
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

    assign result = isDiv ? divResult : mulResult;
    assign busy   = valid && isDiv && (state != DONE);
endmodule

`default_nettype wire
