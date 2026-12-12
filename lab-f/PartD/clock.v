// clock.v
//clock divider: divides 50MHz CCLK down to 1Hz
//for 50MHz input: toggle output every 25,000,000 cycles

module clock (
    input  wire CCLK,       //50MHz board clock
    input  wire clkscale,   //unused here, tied low; kept for top.v interface match
    output reg  clk         //1Hz output clock
);

    //counter needs to count to 25,000,000 before toggling
    //log2(25,000,000) ~ 25 bits needed
    reg [24:0] counter;

    always @(posedge CCLK) begin
        if (counter == 25_000_000 - 1) begin
            counter <= 25'd0;
            clk     <= ~clk;        // toggle output ? full period = 1s
        end else begin
            counter <= counter + 1'b1;
        end
    end

    //initialise to known state (for simulation synthesiser ignores)
    initial begin
        counter = 25'd0;
        clk     = 1'b0;
    end

endmodule