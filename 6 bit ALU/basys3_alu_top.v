// basys3_alu_top.v
// 3C7 Assignment 1 Basys 3 Top-Level Wrapper
//
//   This is the FPGA TOP module used to generate the bitstream
//   for the Basys 3 board. It connects physical switches to the
//   ALU inputs (A, B, fxn) and drives LEDs with the ALU output X.
//
//   This file is NOT the ALU itself.
//   It is the board I/O wrapper ("glue").
//   Port names must match the XDC constraints file.
//   The provided constraints (adder.xdc) use lowercase port names:
//     sw[15:0] and led[15:0]
//   Therefore, this top module must also use sw and led.
//
//   Inputs:
//     sw[5:0]    -> A[5:0]        (SW0..SW5)
//     sw[11:6]   -> B[5:0]        (SW6..SW11)
//     sw[14:12]  -> fxn[2:0]      (SW12..SW14)
//
//   Output:
//     led[5:0]   -> X[5:0]        (LD0..LD5)
//     led[15:6]  -> 0             (unused LEDs off)
//
// NOTE ON BIT ORDER:
//   - sw[0] is the least significant bit (LSB) of A.
//   - led[0] is the least significant bit (LSB) of X.


module basys3_alu_top(
    input  wire [15:0] sw, // Basys3 slide switches (SW0..SW15)
    output wire [15:0] led
);

// Decode switch inputs into ALU operands and opcode
    wire [5:0] A   = sw[5:0];
    wire [5:0] B   = sw[11:6];
    wire [2:0] fxn = sw[14:12];

//alu output wire
    wire [5:0] X;

//instantisates the mini alu core
    mini_alu u_alu(
        .A(A),
        .B(B),
        .fxn(fxn),
        .X(X)
    );

// Drive LEDs with ALU result
// Only the lower 6 LEDs are used for X.
    assign led[5:0]  = X;
    assign led[15:6] = 10'b0;

endmodule