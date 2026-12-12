// 3C7 Assignment 1 - Mini Arithmetic Logic Unit (Mini-ALU)
//
// PURPOSE
// Structural (instantiation-only) top-level ALU that selects
// one of 8 candidate 6-bit results based on fxn[2:0].

// This top-level ALU contains NO internal logic equations
// (no big case statement implementing functions directly).
// Instead it instantiates pre-defined operation blocks and
// a multiplexer to select the final output.
//
// SIGNAL FORMAT
// A and B are 6-bit two's complement inputs.
// X is a 6-bit output (two's complement where applicable).
// fxn selects the output function as follows:
//
// fxn  Operation                    X output
// 000  Pass-through A               X = A
// 001  Pass-through B               X = B
// 010  Negate A                     X = -A
// 011  Negate B                     X = -B
// 100  Signed compare               X = (A < B) ? 1 : 0
// 101  Bitwise XNOR                 X = ~(A ^ B)
// 110  Addition                     X = A + B
// 111  Subtraction                  X = A - B
//
// IMPLEMENTATION STRATEGY
// Compute all candidate results in parallel using small
// modules from alu_ops.v
// Feed them into an 8-to-1, 6-bit MUX (mux8_6bit.v)
// Output selected result on X

module mini_alu(
    input  wire [5:0] A,
    input  wire [5:0] B,
    input  wire [2:0] fxn,
    output wire [5:0] X
);
    wire [5:0] wA, wB, wNegA, wNegB, wLT, wXNOR, wADD, wSUB;

    // Optional flags 
    wire add_c, add_ov, sub_c, sub_ov;

// Instantiate one module per operation (no logic here)
// These modules are defined in alu_ops.v and re-use the
// previously-built ripple adder where required.
    op_passthroughA uA   (.A(A), .X(wA));
    op_passthroughB uB   (.B(B), .X(wB));
    op_negA         uNA  (.A(A), .X(wNegA));
    op_negB         uNB  (.B(B), .X(wNegB));
    op_lt_signed6   uLT  (.A(A), .B(B), .X(wLT));
    op_xnor6        uXN  (.A(A), .B(B), .X(wXNOR));
    op_add6         uADD (.A(A), .B(B), .X(wADD), .c_out(add_c), .overflow(add_ov));
    op_sub6         uSUB (.A(A), .B(B), .X(wSUB), .c_out(sub_c), .overflow(sub_ov));

// Output selection MUX (the "ALU selector")
// The mux chooses ONE of the candidate results based on fxn.
// This is the hardware equivalent of selecting which ALU
// function drives the output bus.
    mux8_6bit uMUX(
        .sel(fxn),
        .d0(wA),
        .d1(wB),
        .d2(wNegA),
        .d3(wNegB),
        .d4(wLT),
        .d5(wXNOR),
        .d6(wADD),
        .d7(wSUB),
        .y(X)
    );
endmodule