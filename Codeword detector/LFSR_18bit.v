//18 bit maximal length XOR LFSR
//adapted from lab F 14-bit LFSR
//primitive polynomial: x^18 + x^11 + 1
//feedback XOR from taps [17,10] (0-indexed) = [18,11] (1-indexed)
//shift direction: LEFT - new bit into LSB, serial output from MSB [17]
//seed: 18'h0EB2 (assignment-specific)
//prohibited value: 18'h00000 - never reached with a valid non-zero seed
//max sequence length: 2^18 - 1 = 262143 cycles
//reset: synchronous, active high

module LFSR_18bit
    #(parameter SEED = 18'h0EB2)
    (
        input wire clk,
        input wire reset,
        input wire tick_en,
        output wire lfsr_out,
        output wire [17:0] q,
        output reg max_tick
    );
    
    reg [17:0] Q_state;
    wire [17:0] Q_ns;
    wire Q_fb;
    reg started;
    
    // state register
    always @(posedge clk) begin
        if (reset)
            Q_state <= SEED;
        else if (tick_en)
            Q_state <= Q_ns;
    end
    
    // started flag - goes high after first tick following reset
    always @(posedge clk) begin
        if (reset)
            started <= 1'b0;
        else if (tick_en)
            started <= 1'b1;
    end
    
    // feedback and next state logic
    // left-shift LFSR: feedback taps at [17] and [10], new bit into LSB
    // serial output taken from MSB bit[17]
    assign Q_fb     = Q_state[17] ^ Q_state[10];
    assign Q_ns     = {Q_state[16:0], Q_fb};
    assign lfsr_out = Q_state[17];
    assign q        = Q_state;
    
    // max_tick: pulses when LFSR completes full cycle
    // only fires after LFSR has actually started running
    always @(posedge clk) begin
        if (reset)
            max_tick <= 1'b0;
        else if (tick_en)
            max_tick <= (Q_ns == SEED) && started ? 1'b1 : 1'b0;
    end 
 
endmodule