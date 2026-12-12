`timescale 1ns / 1ps

//bit counter module for 14-bit LFSR advanced section
//counts number of 1s and 0s in MSB output over full 2^14-1 cycle sequence
//resets counts when LFSR restarts (max_tick_reg goes high)

module bit_counter(
    input  wire        clk,
    input  wire        reset,
    input  wire        msb_in,       //MSB of LFSR (Q[13])
    input  wire        max_tick,     //from LFSR, signals end of sequence
    output reg  [13:0] ones_count,   //number of 1s counted
    output reg  [13:0] zeros_count   //number of 0s counted
);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            ones_count  <= 14'd0;
            zeros_count <= 14'd0;
        end
        else if (max_tick) begin
            // restart counts when LFSR sequence completes
            ones_count  <= 14'd0;
            zeros_count <= 14'd0;
        end
        else begin
            if (msb_in == 1'b1)
                ones_count <= ones_count + 1;
            else
                zeros_count <= zeros_count + 1;
        end
    end

endmodule