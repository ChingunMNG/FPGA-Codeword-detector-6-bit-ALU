`timescale 1ns/1ps
// 3C7 Assignment 1 - Mini ALU Testbench (Behavioral Simulation)
//   Verify correct operation of the mini-ALU for all 8 opcodes
//   using an appropriate set of test vectors.
//
// (Assignment Instruction 7 / 8):
//  Create a top-level testbench that instantiates the ALU.
//  Use a set of test vectors that exercise full functionality.
//  The FIRST test vector must use the last 6 bits of the board
//     number.
//
// BOARD NUMBER (given): EE6
//   Numeric value = 6
//   Last 6 bits of 6 = 6'b000110
//
// TEST STRATEGY
//   For each test vector (A,B pair), we cycle fxn through all
//   8 opcodes (000..111). This guarantees every ALU function is
//   exercised under multiple input conditions.
//
// WAVEFORM READABILITY
//   STEP sets the time spacing between opcodes so waveforms are
//   easy to read and screenshot (Instruction 8).



module tb_mini_alu;
// DUT inputs/outputs
  reg  [5:0] A, B;// two 6-bit two's complement operands
  reg  [2:0] fxn;// opcode select
  wire [5:0] X;// ALU output

 // Instantiate the ALU (Device Under Test)
  mini_alu dut(.A(A), .B(B), .fxn(fxn), .X(X));

  // Make opcode segments wider for screenshots
  localparam integer STEP = 50;

  // Helper function: returns a readable string for each opcode.
  // This is used for console printing during simulation.
  function [79:0] fxn_name;
    input [2:0] f;
    begin
      case (f)
        3'b000: fxn_name = "000 : X=A";
        3'b001: fxn_name = "001 : X=B";
        3'b010: fxn_name = "010 : X=-A";
        3'b011: fxn_name = "011 : X=-B";
        3'b100: fxn_name = "100 : X=(A<B)?1:0  (signed)";
        3'b101: fxn_name = "101 : X=A XNOR B (bitwise)";
        3'b110: fxn_name = "110 : X=A+B";
        3'b111: fxn_name = "111 : X=A-B";
        default: fxn_name = "???";
      endcase
    end
  endfunction


 // Cycles fxn from 0 to 7 so all ALU functions are tested for
  // the current A and B values.
  //
  // Prints a readable line per opcode to the console
  //  time
  //  A and B (signed + hex)
  //  fxn and opcode meaning
  // X (signed + hex)
  task run_all_ops;
    integer i;
    begin
      for (i=0; i<8; i=i+1) begin
        fxn = i[2:0];
        // Small delay to allow signals to settle before printing
        #1; // tiny settle time before printing
        $display("t=%0t ns | A=%0d (0x%0h) | B=%0d (0x%0h) | fxn=%b | %s | X=%0d (0x%0h)",
                 $time, $signed(A), A, $signed(B), B, fxn, fxn_name(fxn), $signed(X), X);
        #(STEP-1);
      end
    end
  endtask


// Sets A and B to a given test vector, prints a header label,
  // then runs all operations using run_all_ops().
  task apply_vector;
    input [5:0] a_in;
    input [5:0] b_in;
    input [127:0] label;
    begin
      A = a_in;
      B = b_in;
      $display("\n=== %s ===", label);
      run_all_ops();
    end
  endtask

  initial begin
    // Vector 1: Board number EE6 -> 6 -> 000110
    apply_vector(6'b000110, 6'b000001, "Vector 1 (Board EE6): A=6, B=1");

    // Vector 2: Mixed sign (-3, +5)
    apply_vector(6'b111101, 6'b000101, "Vector 2: A=-3, B=+5");

    // Vector 3: Both negative (-8, -1)
    apply_vector(6'b111000, 6'b111111, "Vector 3: A=-8, B=-1");

    // Vector 4: Edge values (+31, -32)
    apply_vector(6'b011111, 6'b100000, "Vector 4: A=+31, B=-32");

    // Vector 5: Equality case (A=B)
    apply_vector(6'b001101, 6'b001101, "Vector 5: A=13, B=13 (equality check)");

    // Vector 6: Overflow-ish add case (+31 + +1 wraps in 6-bit signed)
    apply_vector(6'b011111, 6'b000001, "Vector 6: A=+31, B=+1 (add overflow behavior)");

    $display("\nAll tests complete.");
    $finish;
  end

endmodule