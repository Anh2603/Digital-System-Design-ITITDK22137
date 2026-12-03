// Shared native DE2 Cyclone II board adapter for the original Lab 7 exercises 1-4.
// Physical target: EP2C35F672C6. The Terasic DE2 KEY inputs are active LOW.
// All 18 red LEDs and eight seven-segment digits are driven (unused outputs OFF).
module top_de2_lab_core #(parameter LAB=1)
    (input CLOCK_50,
     input [1:0] KEY,
     input [17:0] SW,
     output [17:0] LEDR,
     output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire rst, step;
  wire [9:0] lab_led;
  wire [15:0] lab_hex;

  // KEY0 = reset, KEY1 = one manually clocked pipeline step.
  // A 19-bit debounce period is approximately 10.5 ms at 50 MHz.
  debounce #(19) db_reset (CLOCK_50, ~KEY[0], rst);
  debounce #(19) db_step  (CLOCK_50, ~KEY[1], step);

  // The unmodified original lab_demos module selects the exercise at elaboration.
  lab_demos #(.LAB(LAB)) exercise (
      .clk(CLOCK_50), .btn_reset(rst), .btn_step(step),
      .sw(SW[9:0]), .led(lab_led), .hex(lab_hex));

  assign LEDR = {8'b0, lab_led};
  hex7seg h0 (lab_hex[3:0],   HEX0);
  hex7seg h1 (lab_hex[7:4],   HEX1);
  hex7seg h2 (lab_hex[11:8],  HEX2);
  hex7seg h3 (lab_hex[15:12], HEX3);
  assign HEX4 = 7'b1111111;
  assign HEX5 = 7'b1111111;
  assign HEX6 = 7'b1111111;
  assign HEX7 = 7'b1111111;
endmodule
