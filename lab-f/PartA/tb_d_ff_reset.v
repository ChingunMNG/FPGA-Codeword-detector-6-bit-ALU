`timescale 1ns / 1ps
module tb_d_ff_reset;
    reg clk;
    reg reset;
    reg d;
    wire q;

    d_type_ff uut (
        .clk(clk),
        .reset(reset),
        .d(d),
        .q(q)
    );

    // clock 20ns period, rising at t=10,30,50 falling at t=20,40,60...
    initial begin
        clk = 0;
        forever #10 clk = ~clk;
    end

    initial begin
        reset = 1;
        d = 0;

        #25  d = 1;       // 25ns between falling(20) and rising(30)
        #20  reset = 0;   // 45ns between falling(40) and rising(50)
        #20  d = 0;       // 65ns between falling(60) and rising(70)
        #20  d = 1;       // 85ns between falling(80) and rising(90)
        #20  reset = 1;   // 105ns
        #20  reset = 0;   // 125ns
        #20  d = 0;       // 145ns
        #40  $stop;
    end

endmodule