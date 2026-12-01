// top_de2_cyclone_ii: Exercise 11 CPU demonstration on DE2-Cyclone II.
// Requires 50 MHz CLOCK_50 and standard DE2 pin assignments.
// KEY[0]: RESET (active low); KEY[1]: STEP (active low).
// SW[9]: RUN=1 (automatic 50 MHz/2^(DIV+1) clock), RUN=0 (step).
// SW[7:5]: debug select, SW[4:0]: register/word index; SW[8] unused.
// HEX7..HEX0: full 32-bit debug value, each digit active-low.
// LEDR[3:0]=state; LEDR[7]=CPU clock; [8]=MemWrite; [9]=done.
// DIV=23,DB=19 for 50MHz hardware; smaller values only for simulation.
module top_de2_cyclone_ii #(parameter DIV = 23, parameter DB = 19,
                            parameter MEMFILE = "memfile.dat")
                  (input         CLOCK_50,
                   input  [1:0]  KEY,
                   /* verilator lint_off UNUSEDSIGNAL */
                   input  [17:0] SW,
                   /* verilator lint_on UNUSEDSIGNAL */
                   output [17:0] LEDR,
                   output [6:0]  HEX0, HEX1, HEX2, HEX3,
                   output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire [31:0] value;
  wire [3:0] state;
  wire mw, done, cclk;
  cpu_board #(.DIV(DIV), .DB(DB), .MEMFILE(MEMFILE)) board
            (CLOCK_50, ~KEY[0], ~KEY[1], SW[9], SW[7:5], SW[4:0],
             value, state, mw, done, cclk);
  hex7seg h0 (value[3:0],   HEX0);
  hex7seg h1 (value[7:4],   HEX1);
  hex7seg h2 (value[11:8],  HEX2);
  hex7seg h3 (value[15:12], HEX3);
  hex7seg h4 (value[19:16], HEX4);
  hex7seg h5 (value[23:20], HEX5);
  hex7seg h6 (value[27:24], HEX6);
  hex7seg h7 (value[31:28], HEX7);
  assign LEDR = {8'b0, done, mw, cclk, 3'b0, state};
endmodule
