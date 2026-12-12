// Listing 4.2
module d_type_ff
   (
    input wire clk, reset,
    input wire d,
    output reg q
   );

   // body (changes depending on asychronous, synchronous, positive or negative edge
   always @(posedge clk)
      if (reset)
         q <= 1'b0;
      else
         q <= d;

endmodule