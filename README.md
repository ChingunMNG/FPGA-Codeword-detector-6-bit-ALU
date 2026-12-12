# FPGA Digital Design (Verilog, Basys 3)

Coursework for the 3C7 digital design module (Trinity College Dublin): a lab, a Codeword detector, a 6 bit ALU implemented in Verilog on a Basys 3 (Artix-7) board with Vivado. Individual work.

> **Keep this repository private unless the module coordinator confirms that publishing is allowed.** These are assessed assignments.

## Contents

| Folder | Topic |
|---|---|
| `lab-f/` | D-type flip-flop with reset, practical flip-flop on the board, 14-bit LFSR with a bit counter, LFSR on the board with a clock divider |
| `assignment-1/` | 6-bit mini ALU: structural design with a ripple-carry adder, 8 functions (pass A, pass B, negate A, negate B, signed compare, XNOR, add, subtract), testbench, Basys 3 top level |
| `assignment-2/` | LFSR codeword detector: 18-bit maximal-length LFSR, state-minimised Moore FSM, detection counter, 100 kHz clock enable |

### Codeword detector results

- One 100 MHz clock domain with a 100 kHz clock enable (no derived clocks).
- 8,192 codeword detections counted over the full 262,143-cycle LFSR sequence, in simulation and on the board.
- Timing met with 6.5 ns of worst-case slack.
- Self-checking testbenches for the LFSR, the FSM and the full system.

## What is not included

- Course-supplied or third-party files: `debouncer.v` and `sevenseg.v` (supplied for Lab F), `adder.xdc` (supplied for Assignment 1) and `disp_hex_mux.v` (a textbook display driver, Listing 4.15). Designs that use them will not build until you add them.
- Generated bitstreams (`*.bit`) and Vivado project files.

## Notes

- The `.xdc` files are edited copies of the Digilent Basys 3 master constraints. Assignment 1's top level also used a course-provided `adder.xdc`, which is not included.
- Lab F Part D's clock divider is written for a 50 MHz input, but the Basys 3 clock is 100 MHz, so the output runs faster than the nominal 1 Hz. Adjust the divider constant if you need the nominal rate.
- The 18-bit LFSR and counter in Assignment 2 were adapted from Lab F.
