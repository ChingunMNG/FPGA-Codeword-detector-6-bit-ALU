
module the6bit_ripple_adder(
    input [5:0] x,
    input [5:0] y,
    input       sel,
    output      overflow,
    output      c_out,
    output [5:0] sum
    
);
    // Carry chain
    wire [6:0] c;

    // Modified y for add/sub
    wire [5:0] y_mod;

    // Subtraction: x - y = x + (~y) + 1
    assign y_mod = y ^ {6{sel}};
    assign c[0]  = sel;

    // Ripple-carry full adders
    full_adder FA0(.a(x[0]), .b(y_mod[0]), .cin(c[0]), .s(sum[0]), .cout(c[1]));
    full_adder FA1(.a(x[1]), .b(y_mod[1]), .cin(c[1]), .s(sum[1]), .cout(c[2]));
    full_adder FA2(.a(x[2]), .b(y_mod[2]), .cin(c[2]), .s(sum[2]), .cout(c[3]));
    full_adder FA3(.a(x[3]), .b(y_mod[3]), .cin(c[3]), .s(sum[3]), .cout(c[4]));
    full_adder FA4(.a(x[4]), .b(y_mod[4]), .cin(c[4]), .s(sum[4]), .cout(c[5]));
    full_adder FA5(.a(x[5]), .b(y_mod[5]), .cin(c[5]), .s(sum[5]), .cout(c[6]));

    // Outputs
    assign c_out = c[6];

    // 2's complement overflow
    assign overflow = c[5] ^ c[6];

endmodule
