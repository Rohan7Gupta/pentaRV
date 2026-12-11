// PentaRV register file: 2 read ports (combinational), 1 write port (posedge).
// A write in the same cycle as a read of the same register is bypassed to the
// read port, so writeback -> decode needs no extra forwarding. x0 reads 0.
// No reset: on FPGAs this maps to LUT RAM, which cannot be reset; the initial
// block gives every register a defined power-on value instead.
`default_nettype none

module regfile (
    input  wire        clk,
    input  wire        we,
    input  wire [4:0]  rd,
    input  wire [31:0] wd,
    input  wire [4:0]  rs1,
    input  wire [4:0]  rs2,
    output wire [31:0] r1,
    output wire [31:0] r2
);
    reg [31:0] regs [0:31];

    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1)
            regs[i] = 32'd0;
    end

    always @(posedge clk) begin
        if (we && rd != 5'd0)
            regs[rd] <= wd;
    end

    wire bypass1 = we && rd != 5'd0 && rd == rs1;
    wire bypass2 = we && rd != 5'd0 && rd == rs2;

    assign r1 = (rs1 == 5'd0) ? 32'd0 : bypass1 ? wd : regs[rs1];
    assign r2 = (rs2 == 5'd0) ? 32'd0 : bypass2 ? wd : regs[rs2];
endmodule

`default_nettype wire
