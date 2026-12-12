// 14-bit Maximal Length LFSR
// Feedback: XOR from taps [13, 4, 2, 0] (0 indexed)
// Seed: 0xAB2 (assignment-specific)
// Prohibited value: 14'h0000 (all zeros - XOR lock-up state)
// Max count: 2^14 - 1 = 16383 cycles

module LFSR_14bit
//seed val parameter
    #(parameter SEED = 14'hAB2)
      //#(parameter SEED = 14'h0000)
    (
        input  wire clk,
        input  wire reset,
        output wire [13:0] q,
        output reg  max_tick_reg
    );

    // State registers
    reg  [13:0] Q_state;
    wire [13:0] Q_ns;
    wire        Q_fb;

    // Asynchronous active-high reset
    always @(posedge clk or posedge reset) begin
        if (reset)
            Q_state <= SEED;
        else
            Q_state <= Q_ns;
    end

    // XOR feedback from taps [13, 4, 2, 0]
    assign Q_fb = Q_state[13] ^ Q_state[4] ^ Q_state[2] ^ Q_state[0];

    // Next state: shift right, feedback into MSB
    assign Q_ns = {Q_fb, Q_state[13:1]};

    // Output
    assign q = Q_state;

    // max_tick_reg: goes high for one cycle when LFSR reaches end of sequence
    // For XOR LFSR, sequence ends just before returning to seed
    // max_tick asserts when next state will be the seed value
    always @(posedge clk or posedge reset) begin
        if (reset)
            max_tick_reg <= 1'b0;
        else
            max_tick_reg <= (Q_ns == SEED) ? 1'b1 : 1'b0;
    end

endmodule
