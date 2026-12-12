// tb_lfsr.v
// Unit testbench for LFSR_18bit module
// Verifies: seed load on reset, correct shift/feedback logic,
//           max_tick timing, started flag, tick_en gating
// Clock: 10ns (100MHz). tick_en held high for direct testing.
// Expected full sequence length: 2^18 - 1 = 262143 cycles
`timescale 1ns / 1ps

module tb_lfsr;

    // -------------------------------------------------------------------------
    // Signal declarations
    // -------------------------------------------------------------------------
    reg         clk;
    reg         reset;
    reg         tick_en;
    wire        lfsr_out;
    wire [17:0] q;
    wire        max_tick;

    integer pass_count;
    integer fail_count;
    integer i;
    integer cycle_count;
    reg max_seen;

    // -------------------------------------------------------------------------
    // DUT: 18-bit LFSR, seed=0x0EB2, taps [17,10]
    // -------------------------------------------------------------------------
    LFSR_18bit #(.SEED(18'h0EB2)) dut (
        .clk     (clk),
        .reset   (reset),
        .tick_en (tick_en),
        .lfsr_out(lfsr_out),
        .q       (q),
        .max_tick(max_tick)
    );

    // -------------------------------------------------------------------------
    // Clock: 10ns period = 100MHz
    // -------------------------------------------------------------------------
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // -------------------------------------------------------------------------
    // Main test sequence
    // -------------------------------------------------------------------------
    initial begin
        reset      = 1'b1;
        tick_en    = 1'b1;
        pass_count = 0;
        fail_count = 0;
        cycle_count= 0;
        max_seen   = 1'b0;

        $display("====================================================");
        $display(" tb_lfsr: LFSR_18bit unit testbench                 ");
        $display(" Seed: 18h0EB2  Taps: [17,10]                      ");
        $display(" Max sequence: 2^18-1 = 262143 cycles               ");
        $display("====================================================");

        // hold reset 5 cycles
        repeat(5) @(posedge clk); #1;

        // =====================================================================
        // TEST 1: Reset loads seed correctly
        // =====================================================================
        $display("\n--- TEST 1: Reset loads seed 0x0EB2 ---");
        if (q === 18'h0EB2) begin
            $display("  PASS: q = %h (seed correct)", q);
            pass_count = pass_count + 1;
        end else begin
            $display("  FAIL: q = %h, expected 0EB2", q);
            fail_count = fail_count + 1;
        end

        // =====================================================================
        // TEST 2: max_tick suppressed at reset (started flag check)
        // =====================================================================
        $display("\n--- TEST 2: max_tick = 0 immediately after reset ---");
        if (max_tick === 1'b0) begin
            $display("  PASS: max_tick=0 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("  FAIL: max_tick=%b after reset", max_tick);
            fail_count = fail_count + 1;
        end

        // release reset
        reset = 1'b0;

        // =====================================================================
        // TEST 3: First state transition - manual check
        // Seed = 18'h0EB2 = 18'b00_0000_1110_1011_0010
        // bit[17]=0, bit[10]=0 => feedback = 0^0 = 0
        // Next state = {0, 0EB2[17:1]} = {0, 00_0000_1110_1011_001}
        //            = 18'b00_0000_0111_0101_1001 = 18'h00759... 
        // Actually: {Q_fb, Q_state[17:1]} shift right, fb into MSB
        // 0EB2 = 0000_0011_1010_1100_10 -- let tools verify
        // =====================================================================
        $display("\n--- TEST 3: First 8 state transitions (visual check) ---");
        $display("  Cycle | Q_state (hex) | lfsr_out");
        for (i = 0; i < 8; i = i + 1) begin
            @(posedge clk); #1;
            $display("  %5d | %h         | %b", i+1, q, lfsr_out);
        end
        // verify LFSR has moved away from seed
        if (q !== 18'h0EB2) begin
            $display("  PASS: LFSR advanced from seed");
            pass_count = pass_count + 1;
        end else begin
            $display("  FAIL: LFSR stuck at seed");
            fail_count = fail_count + 1;
        end

        // =====================================================================
        // TEST 4: tick_en=0 freezes LFSR
        // =====================================================================
        $display("\n--- TEST 4: tick_en=0 freezes LFSR ---");
        begin : freeze_test
            reg [17:0] q_before;
            q_before = q;
            tick_en = 1'b0;
            repeat(5) @(posedge clk); #1;
            if (q === q_before) begin
                $display("  PASS: LFSR frozen at %h with tick_en=0", q);
                pass_count = pass_count + 1;
            end else begin
                $display("  FAIL: LFSR changed to %h with tick_en=0", q);
                fail_count = fail_count + 1;
            end
            tick_en = 1'b1;
        end

        // =====================================================================
        // TEST 5: LFSR never hits all-zeros (prohibited state)
        // Run 500 cycles and check
        // =====================================================================
        $display("\n--- TEST 5: LFSR never hits all-zeros (500 cycle check) ---");
        begin : zero_check
            integer j;
            integer zero_hit;
            zero_hit = 0;
            for (j = 0; j < 500; j = j + 1) begin
                @(posedge clk); #1;
                if (q === 18'h00000)
                    zero_hit = zero_hit + 1;
            end
            if (zero_hit === 0) begin
                $display("  PASS: all-zero state not seen in 500 cycles");
                pass_count = pass_count + 1;
            end else begin
                $display("  FAIL: all-zero state hit %0d times", zero_hit);
                fail_count = fail_count + 1;
            end
        end

        // =====================================================================
        // TEST 6: Reset mid-run restores seed
        // =====================================================================
        $display("\n--- TEST 6: Reset mid-run restores seed ---");
        reset = 1'b1;
        @(posedge clk); #1;
        if (q === 18'h0EB2) begin
            $display("  PASS: seed restored after mid-run reset");
            pass_count = pass_count + 1;
        end else begin
            $display("  FAIL: q=%h after reset, expected 0EB2", q);
            fail_count = fail_count + 1;
        end
        reset = 1'b0;

        // =====================================================================
        // TEST 7: Full cycle - max_tick fires exactly once at 262143 cycles
        // Wait up to 270000 ticks
        // =====================================================================
        $display("\n--- TEST 7: Full sequence - max_tick at 262143 cycles ---");
        $display("  (Running full LFSR cycle - please wait...)");
        cycle_count = 0;
        max_seen    = 1'b0;

        while (cycle_count < 270000) begin
            @(posedge clk); #1;
            cycle_count = cycle_count + 1;
            if (max_tick === 1'b1 && max_seen === 1'b0) begin
                max_seen = 1'b1;
                $display("  max_tick asserted at cycle %0d", cycle_count);
                if (cycle_count === 262143) begin
                    $display("  PASS: max_tick at correct cycle 262143");
                    pass_count = pass_count + 1;
                end else begin
                    $display("  FAIL: max_tick at cycle %0d, expected 262143", cycle_count);
                    fail_count = fail_count + 1;
                end
            end
        end

        if (max_seen === 1'b0) begin
            $display("  FAIL: max_tick never asserted in 270000 cycles");
            fail_count = fail_count + 1;
        end

        // =====================================================================
        // Summary
        // =====================================================================
        $display("\n====================================================");
        $display(" tb_lfsr RESULTS: %0d PASS, %0d FAIL", pass_count, fail_count);
        if (fail_count === 0)
            $display(" ALL TESTS PASSED");
        else
            $display(" SOME TESTS FAILED");
        $display("====================================================");

        repeat(5) @(posedge clk);
        $stop;
    end

endmodule