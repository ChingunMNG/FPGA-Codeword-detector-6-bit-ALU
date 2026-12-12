// alu_ops.v
// 3C7 Assignment 1 Mini-ALU Operation Blocks
//
// PURPOSE
//   This file contains small, single-purpose modules used by the
//   structural top-level ALU (mini_alu.v).
//
// DESIGN RULE
//   Keep each ALU function in its own module (easy testing)
//   Reuse previously built modules wherever possible,
//     especially the 6-bit ripple adder/subtractor.
//
// REUSE
//   the6bit_ripple_adder (from previous lab work) is reused for:
//     A + B
//     A - B
//    -A (computed as 0 - A)
//    -B (computed as 0 - B)
//     Signed compare A < B (via subtraction + overflow logic)
//
// NOTE ON TWO'S COMPLEMENT
//   A and B are 6-bit two's complement values.
//   Negation is achieved by: -A = 0 - A

module op_passthroughA(input wire [5:0] A, output wire [5:0] X);
    assign X = A;
endmodule

module op_passthroughB(input wire [5:0] B, output wire [5:0] X);
    assign X = B;
endmodule

// Bitwise logic operation
module op_xnor6(input wire [5:0] A, input wire [5:0] B, output wire [5:0] X);
    assign X = ~(A ^ B);
endmodule

// A + B (sel=0)
module op_add6(
    input  wire [5:0] A,
    input  wire [5:0] B,
    output wire [5:0] X,
    output wire       c_out,
    output wire       overflow
);
// Reuse ripple adder in ADD mode (sel=0)
    the6bit_ripple_adder u_add(
        .x(A), .y(B), .sel(1'b0),
        .overflow(overflow),
        .c_out(c_out),
        .sum(X)
    );
endmodule

// A - B (sel=1)
module op_sub6(
    input  wire [5:0] A,
    input  wire [5:0] B,
    output wire [5:0] X,
    output wire       c_out,
    output wire       overflow
);
    the6bit_ripple_adder u_sub(
        .x(A), .y(B), .sel(1'b1),
        .overflow(overflow),
        .c_out(c_out),
        .sum(X)
    );
endmodule

// -A = 0 - A
module op_negA(
    input  wire [5:0] A,
    output wire [5:0] X
);
// These debug outputs are unused, but the adder requires them.
    wire dummy_c, dummy_ov;

    the6bit_ripple_adder u_negA(
        .x(6'b000000), .y(A), .sel(1'b1),
        .overflow(dummy_ov),
        .c_out(dummy_c),
        .sum(X)
    );
endmodule

// -B = 0 - B
module op_negB(
    input  wire [5:0] B,
    output wire [5:0] X
);
    wire dummy_c, dummy_ov;

    the6bit_ripple_adder u_negB(
        .x(6'b000000), .y(B), .sel(1'b1),
        .overflow(dummy_ov),
        .c_out(dummy_c),
        .sum(X)
    );
endmodule

// Signed A < B using subtraction + overflow correction
// lt = sign(diff) XOR overflow_sub
// Output is 000001 if true, else 000000
module op_lt_signed6(
    input  wire [5:0] A,
    input  wire [5:0] B,
    output wire [5:0] X
);
    wire [5:0] diff;
    wire c_sub;
    wire ov_sub;

    the6bit_ripple_adder u_sub_for_cmp(
        .x(A), .y(B), .sel(1'b1),
        .overflow(ov_sub),
        .c_out(c_sub),
        .sum(diff)
    );

    wire lt = diff[5] ^ ov_sub;  // signed compare
    assign X = lt ? 6'b000001 : 6'b000000;
endmodule