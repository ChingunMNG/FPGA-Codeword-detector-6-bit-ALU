// top.v
// Top-level module for Part D: LFSR Target to Board
// Instantiates clock divider (50MHz -> 1Hz) and 14-bit LFSR
// Targets Basys 3 board

module top(
    input  wire CCLK,  //50MHz crystal oscillator (pin W5)
    input  wire reset, //active-high reset (BTNC)
    output wire max_tick,  //high for one cycle at end of sequence
    output wire [13:0] lfsr_reg // 14bit LFSR output -> LEDs
);

    // internal wire for 1Hz clock
    wire clk_1hz;
    wire clkscale;
    assign clkscale = 1'b0;

    // clock divider 50MHz -> 1Hz
    clock clk_div(
        .CCLK     (CCLK),
        .clkscale (clkscale),
        .clk      (clk_1hz)
    );

    // 14-bit LFSR
    LFSR_14bit lfsr_inst(
        .clk         (clk_1hz),
        .reset       (reset),
        .max_tick_reg(max_tick),
        .q           (lfsr_reg)
    );

endmodule