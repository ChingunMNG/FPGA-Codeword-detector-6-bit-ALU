// tb_fsm.v
// Unit testbench for seq_detector_fsm module
// Tests Moore FSM codeword 10010 detection in isolation
// Covers: basic detection, overlapping detection, non-detection, reset mid-sequence
// Clock: 10ns period (100MHz), tick_en always high for direct FSM testing
// No LFSR involved - serial_in driven manually with known vectors

`timescale 1ns / 1ps

module tb_fsm;

    // -------------------------------------------------------------------------
    // Signal declarations
    // -------------------------------------------------------------------------
    reg        clk;
    reg        reset;
    reg        tick_en;
    reg        serial_in;
    wire       detect;

    // pass/fail tracking
    integer pass_count;
    integer fail_count;

    // -------------------------------------------------------------------------
    // DUT instantiation
    // -------------------------------------------------------------------------
    seq_detector_fsm dut (
        .clk       (clk),
        .reset     (reset),
        .tick_en   (tick_en),
        .serial_in (serial_in),
        .detect    (detect)
    );

    // -------------------------------------------------------------------------
    // Clock generation: 10ns period = 100MHz
    // -------------------------------------------------------------------------
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // -------------------------------------------------------------------------
    // Task: apply one bit and check detect output
    // bit_val    - the bit to drive on serial_in
    // exp_detect - expected value of detect AFTER this bit is clocked in
    // label      - string for display
    // -------------------------------------------------------------------------
    task apply_bit;
        input       bit_val;
        input       exp_detect;
        input [127:0] label;
        begin
            serial_in = bit_val;
            @(posedge clk); #1;
            if (detect === exp_detect) begin
                $display("  PASS [%0s] bit=%b detect=%b state=%b",
                         label, bit_val, detect, dut.state);
                pass_count = pass_count + 1;
            end else begin
                $display("  FAIL [%0s] bit=%b detect=%b (exp %b) state=%b",
                         label, bit_val, detect, exp_detect, dut.state);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // -------------------------------------------------------------------------
    // Task: synchronous reset and verify FSM returns to S0, detect=0
    // -------------------------------------------------------------------------
    task do_reset;
        begin
            reset = 1'b1;
            @(posedge clk); #1;
            reset = 1'b0;
            if (dut.state === 3'b000 && detect === 1'b0) begin
                $display("  PASS [reset] FSM in S0, detect=0");
                pass_count = pass_count + 1;
            end else begin
                $display("  FAIL [reset] state=%b detect=%b", dut.state, detect);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // -------------------------------------------------------------------------
    // Main test sequence
    // -------------------------------------------------------------------------
    initial begin
        // initialise
        reset      = 1'b1;
        tick_en    = 1'b1;   // always enabled - testing FSM alone
        serial_in  = 1'b0;
        pass_count = 0;
        fail_count = 0;

        $display("====================================================");
        $display(" tb_fsm: seq_detector_fsm unit testbench            ");
        $display(" Codeword: 10010                                     ");
        $display(" Moore FSM, 6 states S0-S5                          ");
        $display("====================================================");

        // initial reset
        repeat(3) @(posedge clk);
        reset = 1'b0;
        @(posedge clk); #1;

        // =======================================================================
        // TEST 1: Basic single detection - feed exactly 10010
        // After clocking each bit, detect should go high only when in S5
        // State trace: S0->S1->S2->S3->S4->S5
        // detect is a Moore output - high when state==S5
        // detect goes high after the 5th bit (the final 0) is clocked in
        // =======================================================================
        $display("\n--- TEST 1: Basic detection of 10010 ---");
        do_reset;
        apply_bit(1'b1, 1'b0, "T1_b1_1");   // S0->S1, detect=0
        apply_bit(1'b0, 1'b0, "T1_b2_0");   // S1->S2, detect=0
        apply_bit(1'b0, 1'b0, "T1_b3_0");   // S2->S3, detect=0
        apply_bit(1'b1, 1'b0, "T1_b4_1");   // S3->S4, detect=0
        apply_bit(1'b0, 1'b1, "T1_b5_0");   // S4->S5, detect=1 *** DETECT ***

        // =======================================================================
        // TEST 2: Overlapping detection - 1001010010
        // First 10010 detected, then trailing 0 starts 100 prefix of next
        // S5 on input 0 -> S3 (overlap), then continue to second detection
        // =======================================================================
        $display("\n--- TEST 2: Overlapping detection 1001010010 ---");
        do_reset;
        // first codeword 10010
        apply_bit(1'b1, 1'b0, "T2_b1");
        apply_bit(1'b0, 1'b0, "T2_b2");
        apply_bit(1'b0, 1'b0, "T2_b3");
        apply_bit(1'b1, 1'b0, "T2_b4");
        apply_bit(1'b0, 1'b1, "T2_b5_detect1");  // first detect, S5
        // from S5, input 1 -> S1 (the 1 starts a new potential sequence)
        apply_bit(1'b1, 1'b0, "T2_b6");           // S5->S1
        apply_bit(1'b0, 1'b0, "T2_b7");           // S1->S2
        apply_bit(1'b0, 1'b0, "T2_b8");           // S2->S3
        apply_bit(1'b1, 1'b0, "T2_b9");           // S3->S4
        apply_bit(1'b0, 1'b1, "T2_b10_detect2");  // S4->S5, second detect

        // =======================================================================
        // TEST 3: Overlapping via S5->S3 path
        // Feed 100100010 - after first detect (S5), input 0 takes FSM to S3
        // so the trailing 0 of first codeword is reused as start of next 100..
        // =======================================================================
        $display("\n--- TEST 3: Overlap via S5->S3 path (100100010) ---");
        do_reset;
        apply_bit(1'b1, 1'b0, "T3_b1");           // S0->S1
        apply_bit(1'b0, 1'b0, "T3_b2");           // S1->S2
        apply_bit(1'b0, 1'b0, "T3_b3");           // S2->S3
        apply_bit(1'b1, 1'b0, "T3_b4");           // S3->S4
        apply_bit(1'b0, 1'b1, "T3_b5_detect1");   // S4->S5, detect
        // S5 with input 0 -> S3 (overlap: trailing 0 of 10010 is also 100 prefix)
        apply_bit(1'b0, 1'b0, "T3_b6_S5to3");     // S5->S3
        apply_bit(1'b0, 1'b0, "T3_b7");           // S3 with 0 -> S0
        apply_bit(1'b1, 1'b0, "T3_b8");           // S0->S1

        // =======================================================================
        // TEST 4: Non-detection sequences - wrong patterns
        // Feed 10011 - should NOT detect (gets to S4 then breaks on 1)
        // S4 with input 1 -> S1 (restart from the 1)
        // =======================================================================
        $display("\n--- TEST 4: Non-detection - wrong pattern 10011 ---");
        do_reset;
        apply_bit(1'b1, 1'b0, "T4_b1");    // S0->S1
        apply_bit(1'b0, 1'b0, "T4_b2");    // S1->S2
        apply_bit(1'b0, 1'b0, "T4_b3");    // S2->S3
        apply_bit(1'b1, 1'b0, "T4_b4");    // S3->S4
        apply_bit(1'b1, 1'b0, "T4_b5");    // S4->S1 (wrong bit, no detect)
        // verify still no detect after extra clocks
        apply_bit(1'b0, 1'b0, "T4_b6");    // S1->S2
        apply_bit(1'b0, 1'b0, "T4_b7");    // S2->S3

        // =======================================================================
        // TEST 5: All zeros - should never detect
        // =======================================================================
        $display("\n--- TEST 5: All zeros stream - no detection ---");
        do_reset;
        begin : test5_block
            integer i;
            for (i = 0; i < 10; i = i + 1) begin
                serial_in = 1'b0;
                @(posedge clk); #1;
                if (detect === 1'b0) begin
                    pass_count = pass_count + 1;
                end else begin
                    $display("  FAIL [T5] detect went high on all-zero stream, cycle %0d", i);
                    fail_count = fail_count + 1;
                end
            end
            $display("  PASS [T5] all-zero stream: no detection over 10 cycles");
        end

        // =======================================================================
        // TEST 6: All ones - should never detect
        // =======================================================================
        $display("\n--- TEST 6: All ones stream - no detection ---");
        do_reset;
        begin : test6_block
            integer j;
            for (j = 0; j < 10; j = j + 1) begin
                serial_in = 1'b1;
                @(posedge clk); #1;
                if (detect === 1'b0) begin
                    pass_count = pass_count + 1;
                end else begin
                    $display("  FAIL [T6] detect went high on all-one stream, cycle %0d", j);
                    fail_count = fail_count + 1;
                end
            end
            $display("  PASS [T6] all-one stream: no detection over 10 cycles");
        end

        // =======================================================================
        // TEST 7: Reset mid-sequence - reset after 3 bits of 100, verify clean restart
        // =======================================================================
        $display("\n--- TEST 7: Reset mid-sequence ---");
        do_reset;
        apply_bit(1'b1, 1'b0, "T7_b1");    // S0->S1
        apply_bit(1'b0, 1'b0, "T7_b2");    // S1->S2
        apply_bit(1'b0, 1'b0, "T7_b3");    // S2->S3
        // reset now - mid sequence
        reset = 1'b1;
        @(posedge clk); #1;
        reset = 1'b0;
        if (dut.state === 3'b000 && detect === 1'b0) begin
            $display("  PASS [T7_reset] mid-sequence reset: S0, detect=0");
            pass_count = pass_count + 1;
        end else begin
            $display("  FAIL [T7_reset] state=%b detect=%b", dut.state, detect);
            fail_count = fail_count + 1;
        end
        // now feed full codeword from clean state
        apply_bit(1'b1, 1'b0, "T7_c1");
        apply_bit(1'b0, 1'b0, "T7_c2");
        apply_bit(1'b0, 1'b0, "T7_c3");
        apply_bit(1'b1, 1'b0, "T7_c4");
        apply_bit(1'b0, 1'b1, "T7_c5_detect"); // should detect cleanly

        // =======================================================================
        // TEST 8: tick_en=0 - FSM should not advance when tick disabled
        // =======================================================================
        $display("\n--- TEST 8: tick_en=0 gates FSM ---");
        do_reset;
        apply_bit(1'b1, 1'b0, "T8_b1");    // S0->S1
        apply_bit(1'b0, 1'b0, "T8_b2");    // S1->S2
        // disable tick
        tick_en = 1'b0;
        serial_in = 1'b0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        if (dut.state === 3'b010) begin
            $display("  PASS [T8] FSM frozen in S2 with tick_en=0");
            pass_count = pass_count + 1;
        end else begin
            $display("  FAIL [T8] state changed to %b with tick_en=0", dut.state);
            fail_count = fail_count + 1;
        end
        // re-enable
        tick_en = 1'b1;

        // =======================================================================
        // Summary
        // =======================================================================
        $display("\n====================================================");
        $display(" tb_fsm RESULTS: %0d PASS, %0d FAIL", pass_count, fail_count);
        if (fail_count === 0)
            $display(" ALL TESTS PASSED");
        else
            $display(" SOME TESTS FAILED - check above");
        $display("====================================================");

        repeat(5) @(posedge clk);
        $stop;
    end

endmodule