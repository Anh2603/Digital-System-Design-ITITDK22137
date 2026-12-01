// top_de2_cyclone_ii_lab: DE2 (Cyclone II EP2C35F672C6) board wrapper.
// Labs/Exercises 0-5 and 9: change LAB to 0, 1, 2, 3, 4, 5 or 9.
// KEY[0]: active-low RESET; KEY[1]: active-low STEP; 50 MHz clock.
// Set DB=2 only for simulation; keep DB=19 for 50 MHz hardware.
// SW[9:0] -> lab_demos, LEDR[9:0] <- lab_demos; HEX3..0 are displayed.
// The unused upper 8 switches are deliberately ignored. HEX4..7 off.
module top_de2_cyclone_ii_lab #(parameter LAB = 9, parameter DB = 19)
                  (input         CLOCK_50,
                   input  [1:0]  KEY,
                   input  [17:0] SW,
                   output [17:0] LEDR,
                   output [6:0]  HEX0, HEX1, HEX2, HEX3,
                   output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire btn_reset, btn_step;
  wire [15:0] hex;
  debounce #(DB) db_reset (CLOCK_50, ~KEY[0], btn_reset);
  debounce #(DB) db_step  (CLOCK_50, ~KEY[1], btn_step);
  lab_demos #(LAB) demo (CLOCK_50, btn_reset, btn_step,
                         SW[9:0], LEDR[9:0], hex);
  assign LEDR[17:10] = 8'b0;
  hex7seg h0 (hex[3:0],   HEX0);
  hex7seg h1 (hex[7:4],   HEX1);
  hex7seg h2 (hex[11:8],  HEX2);
  hex7seg h3 (hex[15:12], HEX3);
  assign HEX4 = 7'b1111111;
  assign HEX5 = 7'b1111111;
  assign HEX6 = 7'b1111111;
  assign HEX7 = 7'b1111111;
endmodule
