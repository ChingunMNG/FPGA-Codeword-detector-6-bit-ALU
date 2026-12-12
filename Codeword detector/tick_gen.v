//clock enable generator
//generates a single cycle pulse at 100khz from 100MHZ clock
//used to control the lfsr, fsm and counter advance rate
//allows single clock domain design with no derived clocks
//reset is also synchronous high

module tick_gen
    #(parameter THRESHOLD = 1000)
    (
        input wire clk,
        input wire reset,
        output reg tick_en
    );
    
    //counter register
    //log2(1000) - 10 bits needed
    reg[9:0] counter;
    
    
    always @(posedge clk) begin
        if (reset) begin
            counter <= 10'd0;
            tick_en <= 1'b0;
        end
        else if(counter == THRESHOLD - 1) begin
            counter <= 10'd0;
            tick_en <= 1'b1;
        end
        else begin
            counter <= counter + 1'b1;
            tick_en <= 1'b0;
        end
     end
 
 endmodule
 