// top_assign2.v 
// Top level module for Assignment 2
// Instantiates all submodules and connects them
// LFSR seed: 18'h0EB2 (assignment-specific)
// Codeword: 10010 (5 bits)
// Expected count: 8192 occurrences in 2^18-1 cycles
// Single clock domain: 100MHz with tick_en clock enable
// Reset: synchronous active-high

module top_assign2
    #(parameter THRESHOLD = 1000)
    (
        input  wire        clk,
        input  wire        reset,
        output wire [3:0]  an,
        output wire [7:0]  sseg,
        output wire [15:0] led
    );

   
    // internal wires
    wire        tick_en;
    wire        lfsr_out;
    wire        detect;
    wire        max_tick;
    wire [17:0] count;
    wire        done;

    
    // two flip flop synchroniser for reset button
    // ensures clean synchronous reset signal
    reg rst_ff1, rst_ff2;
    always @(posedge clk) begin
        rst_ff1 <= reset;
        rst_ff2 <= rst_ff1;
    end
    wire rst_clean = rst_ff2;

 
    // tick generator
    // generates clock enable at ~100kHz
    tick_gen #(.THRESHOLD(THRESHOLD)) tick_gen_inst
    (
        .clk    (clk),
        .reset  (rst_clean),
        .tick_en(tick_en)
    );

 
    // 18-bit LFSR
    // generates pseudo random bit stream
    LFSR_18bit lfsr_inst
    (
        .clk     (clk),
        .reset   (rst_clean),
        .tick_en (tick_en),
        .lfsr_out(lfsr_out),
        .q       (),
        .max_tick(max_tick)
    );

   
    // Moore FSM sequence detector
    // detects codeword 10010 in serial stream
    seq_detector_fsm fsm_inst
    (
        .clk      (clk),
        .reset    (rst_clean),
        .tick_en  (tick_en),
        .serial_in(lfsr_out),
        .detect   (detect)
    );

  
    // codeword counter
    // counts detections over full LFSR cycle
    codeword_counter counter_inst
    (
        .clk     (clk),
        .reset   (rst_clean),
        .tick_en (tick_en),
        .detect  (detect),
        .max_tick(max_tick),
        .count   (count),
        .done    (done)
    );


    // 7 segment display
    // shows count in hex across 4 digits
    disp_hex_mux disp_inst
    (
        .clk   (clk),
        .reset (rst_clean),
        .hex3  (count[15:12]),
        .hex2  (count[11:8]),
        .hex1  (count[7:4]),
        .hex0  (count[3:0]),
        .dp_in (4'b0000),
        .an    (an),
        .sseg  (sseg)
    );

 
    // LED output
    // lower 15 bits of count on leds
    // done flag on led[15]
    assign led[14:0] = count[14:0];
    assign led[15]   = done;

endmodule