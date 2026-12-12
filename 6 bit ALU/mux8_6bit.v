
// mux8_6bit.v
// 3C7 Assignment 1 - 8-to-1 Multiplexer (6-bit wide)
//   Selects ONE of eight 6-bit inputs (d0..d7) based on sel[2:0].
//   This is used as the final output selector for the ALU.
//
//   In a typical ALU, multiple candidate results are computed
//   in parallel, and a multiplexer selects which result is routed
//   to the output based on the opcode.
//
//   sel : 3-bit select signal
//   d0..d7 : 6-bit candidate data inputs
//
//   y : selected 6-bit output
//
// SYNTHESIS NOTE
//   This always/case style is synthesizable and will infer
//   combinational mux logic.


module mux8_6bit (
    input  wire [2:0] sel,
    input  wire [5:0] d0,
    input  wire [5:0] d1,
    input  wire [5:0] d2,
    input  wire [5:0] d3,
    input  wire [5:0] d4,
    input  wire [5:0] d5,
    input  wire [5:0] d6,
    input  wire [5:0] d7,
    output reg  [5:0] y
);

// Combinational selection
    always @(*) begin
        case (sel)
            3'b000: y = d0;
            3'b001: y = d1;
            3'b010: y = d2;
            3'b011: y = d3;
            3'b100: y = d4;
            3'b101: y = d5;
            3'b110: y = d6;
            3'b111: y = d7;
            default: y = 6'b000000;
        endcase
    end
endmodule