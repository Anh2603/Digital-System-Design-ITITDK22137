// DE2 Cyclone II native top-level for DSD Lab 7 Exercise 4.
module top_de2_ex04 (input CLOCK_50,
     input [1:0] KEY,
     input [17:0] SW,
     output [17:0] LEDR,
     output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  top_de2_lab_core #(.LAB(4)) core (
    .CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .LEDR(LEDR),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
