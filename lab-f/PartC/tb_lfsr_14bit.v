`timescale 1ns / 1ps

module tb_lfsr_14bit;

    //signal declarations
    reg         clk;
    reg         reset;
    wire [13:0] q;              //14-bit LFSR output
    wire        max_tick_reg;   //pulses high for one cycle at end of sequence
    wire [13:0] ones_count;     //number of 1s counted in MSB over full sequence
    wire [13:0] zeros_count;    //number of 0s counted in MSB over full sequence

  
    //instantiates the 14-bit LFSR (Device Under Test)
    //seed is 0xAB2 (assignment-specific)
    //XOR feedback from taps [13, 4, 2, 0]
    LFSR_14bit uut (
        .clk         (clk),
        .reset       (reset),
        .q           (q),
        .max_tick_reg(max_tick_reg)
    );

    //instantiate bit counter (Advanced Section)
    //takes MSB of LFSR (q[13]) and counts 1s and 0s
    //resets counts when max_tick_reg goes high (sequence restart)
    bit_counter counter_inst (
        .clk        (clk),
        .reset      (reset),
        .msb_in     (q[13]),        // MSB of LFSR fed into counter
        .max_tick   (max_tick_reg), // signals end of sequence to reset counts
        .ones_count (ones_count),   // output: number of 1s in MSB
        .zeros_count(zeros_count)   // output: number of 0s in MSB
    );

    //clock gen 10ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    //reset active high for 10 clock cycles
    initial begin
        reset = 1;
        #100 reset = 0;
    end

    
    //simulation duration
    //2^14 - 1 = 16383 cycles x 10ns = 163830ns
    //+ 100ns reset + 110ns buffer = 164040ns total
    initial begin
        #164040 $stop;
    end

    //monitor: print signal changes to console
    //includes ones and zeros counts from bit_counter
    initial begin
        $monitor("Time=%0t | reset=%b | q=%h | max_tick_reg=%b | ones=%0d | zeros=%0d",
                  $time, reset, q, max_tick_reg, ones_count, zeros_count);
    end

endmodule