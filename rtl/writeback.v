// WB stage: align and extend load data, select the value written to rd.
`default_nettype none
`include "defines.v"

module writeback (
    input  wire [31:0] ALUoutW,
    input  wire [31:0] ReadDataW,       // raw memory word
    input  wire [1:0]  addrLowW,        // byte offset of the load
    input  wire [2:0]  strCtrlW,        // funct3 of the load
    input  wire        MemtoRegW,
    output wire [31:0] resultW
);
    // All memory accesses are aligned on 32 bits boundary; select the
    // halfword / byte using the low address bits
    wire [15:0] LOAD_halfword = addrLowW[1] ? ReadDataW[31:16] : ReadDataW[15:0];
    wire [7:0]  LOAD_byte     = addrLowW[0] ? LOAD_halfword[15:8] : LOAD_halfword[7:0];

    wire mem_byteAccess     = strCtrlW[1:0] == 2'b00;
    wire mem_halfwordAccess = strCtrlW[1:0] == 2'b01;

    // strCtrlW[2] (instr[14]): 0 -> sign-extend, 1 -> zero-extend
    wire LOAD_sign = !strCtrlW[2] & (mem_byteAccess ? LOAD_byte[7] : LOAD_halfword[15]);

    wire [31:0] LOAD_data = mem_byteAccess     ? {{24{LOAD_sign}}, LOAD_byte} :
                            mem_halfwordAccess ? {{16{LOAD_sign}}, LOAD_halfword} :
                                                 ReadDataW;

    assign resultW = MemtoRegW ? LOAD_data : ALUoutW;
endmodule

`default_nettype wire
