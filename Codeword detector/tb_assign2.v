// tb_assign2.v
// Top level testbench for Assignment 2
// Tests codeword 10010 detection system
// LFSR: 18-bit, seed=18'h0EB2, taps=[17,10]
// Expected count: 8192 occurrences in 2^18-1 = 262143 cycles
// THRESHOLD overridden to 1 for fast simulation
// Clock period: 10ns (100MHz)

`timescale 1ns / 1ps

module tb_assign2;


    // signal declarations
    reg         clk;
    reg         reset;
    wire [3:0]  an;
    wire [7:0]  sseg;
    wire [15:0] led;

    // timeout and loop variables
    // declared at top level to avoid issues
    integer timeout;
    integer timeout2;

    // instantiate top level module
    // THRESHOLD = 1 for fast simulation
    top_assign2 #(.THRESHOLD(1)) uut
    (
        .clk  (clk),
        .reset(reset),
        .an   (an),
        .sseg (sseg),
        .led  (led)
    );

    // clock generation
    // 10ns period = 100MHz
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // main test sequence
    initial begin

        // initialise
        reset   = 1'b1;
        timeout  = 0;
        timeout2 = 0;

        // display header
        $display("============================================");
        $display(" Assignment 2 Testbench                    ");
        $display(" Codeword: 10010                           ");
        $display(" LFSR: 18-bit seed=0x0EB2 taps=[17,10]    ");
        $display(" Expected detections: 8192                 ");
        $display(" Full sequence: 2^18-1 = 262143 cycles     ");
        $display("============================================");


        // TEST 1: Reset verification
        // hold reset for 20 cycles
        // verify system starts in known state
        $display("\n--- TEST 1: Reset verification ---");
        repeat(20) @(posedge clk);
        #1;

        // check count reset
        if (uut.count === 18'd0)
            $display("PASS: count reset to 0");
        else
            $display("FAIL: count = %0d, expected 0", uut.count);

        // check done reset
        if (uut.done === 1'b0)
            $display("PASS: done reset to 0");
        else
            $display("FAIL: done should be 0 after reset");

        // check FSM reset to S0
        if (uut.fsm_inst.state === 3'b000)
            $display("PASS: FSM reset to S0");
        else
            $display("FAIL: FSM state = %b, expected 000", uut.fsm_inst.state);

        // check LFSR reset to seed
        if (uut.lfsr_inst.Q_state === 18'h0EB2)
            $display("PASS: LFSR reset to seed 0x0EB2");
        else
            $display("FAIL: LFSR = %h, expected 0EB2", uut.lfsr_inst.Q_state);

        // release reset
        reset = 1'b0;
        $display("\nTime=%0t | Reset released - system running", $time);

        // TEST 2: Full sequence test
        // wait for done flag with timeout
        $display("\n--- TEST 2: Full sequence test ---");

        timeout = 0;
        while (uut.done === 1'b0 && timeout < 300000) begin
            @(posedge clk);
            timeout = timeout + 1;
        end

        if (timeout >= 300000)
            $display("FAIL: timeout waiting for done flag");
        else
            $display("Time=%0t | Done asserted after %0d cycles", $time, timeout);

        // settling delay
        repeat(5) @(posedge clk);
        #1;

        // check final count
        $display("Final count = %0d", uut.count);
        if (uut.count === 18'd8192)
            $display("PASS: count = 8192 as expected");
        else
            $display("FAIL: count = %0d, expected 8192", uut.count);

        // check done flag
        if (uut.done === 1'b1)
            $display("PASS: done flag high");
        else
            $display("FAIL: done flag should be high");

        // check led[15] done indicator
        if (led[15] === 1'b1)
            $display("PASS: led[15] high indicating done");
        else
            $display("FAIL: led[15] should be high");


        // TEST 3: Count freeze test
        // run extra 100 cycles after done
        // verify count stays frozen
        $display("\n--- TEST 3: Count freeze test ---");
        repeat(100) @(posedge clk);
        #1;

        if (uut.count === 18'd8192)
            $display("PASS: count frozen at 8192");
        else
            $display("FAIL: count changed to %0d", uut.count);

        // TEST 4: Mid operation reset
        // apply reset and verify restart
        $display("\n--- TEST 4: Mid operation reset ---");
        reset = 1'b1;
        repeat(20) @(posedge clk);
        #1;

        if (uut.count === 18'd0)
            $display("PASS: count reset to 0");
        else
            $display("FAIL: count = %0d after reset", uut.count);

        if (uut.done === 1'b0)
            $display("PASS: done reset to 0");
        else
            $display("FAIL: done should be 0");

        if (uut.fsm_inst.state === 3'b000)
            $display("PASS: FSM reset to S0");
        else
            $display("FAIL: FSM state = %b", uut.fsm_inst.state);

        if (uut.lfsr_inst.Q_state === 18'h0EB2)
            $display("PASS: LFSR reset to seed");
        else
            $display("FAIL: LFSR = %h", uut.lfsr_inst.Q_state);

 
        // release reset again

        reset = 1'b0;
        $display("\nTime=%0t | Reset released again", $time);

    
        // TEST 5: Second full sequence
        // verify correct operation after reset
 
        $display("\n--- TEST 5: Second full sequence ---");

        timeout2 = 0;
        while (uut.done === 1'b0 && timeout2 < 300000) begin
            @(posedge clk);
            timeout2 = timeout2 + 1;
        end

        if (timeout2 >= 300000)
            $display("FAIL: timeout on second sequence");
        else
            $display("Time=%0t | Done after %0d cycles", $time, timeout2);

        repeat(5) @(posedge clk);
        #1;

        if (uut.count === 18'd8192)
            $display("PASS: second sequence count = 8192");
        else
            $display("FAIL: second sequence count = %0d", uut.count);


        // end of all tests
     
        $display("\n============================================");
        $display(" All tests complete                         ");
        $display(" Check waveforms for detailed verification  ");
        $display("============================================");
        repeat(10) @(posedge clk);
        $stop;

    end

endmodule