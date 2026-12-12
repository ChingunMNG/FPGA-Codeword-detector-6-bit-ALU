
// Counts occurrences of codeword 10010 detected by FSM
// Adapted from Lab F bit_counter.v
// Freezes count after one full LFSR cycle (max_tick high)
// Expected count: 2^(18-5) = 8192 occurrences
// Reset: synchronous active-high
// Rising edge sensitive

module codeword_counter
    (
        input  wire        clk,
        input  wire        reset,
        input  wire        tick_en,
        input  wire        detect,
        input  wire        max_tick,
        output reg  [17:0] count,
        output reg         done
    );

    // counter and done flag
    always @(posedge clk) begin
        if (reset) begin
            count <= 18'd0;
            done  <= 1'b0;
        end
        else if (tick_en) begin
            if (done) begin
                // sequence complete - freeze count
                done <= 1'b1;
            end
            else begin
                // handle detect and max_tick simultaneously
                // if both high on same cycle both are processed
                if (detect)
                    count <= count + 1'b1;
                if (max_tick)
                    done <= 1'b1;
            end
        end
    end

endmodule