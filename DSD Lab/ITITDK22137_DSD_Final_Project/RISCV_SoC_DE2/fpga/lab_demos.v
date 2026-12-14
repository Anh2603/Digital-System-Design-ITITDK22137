`timescale 1ns/1ps
// lab_demos.v  small board designs of Lab Exercises 0 and 1 (generic 16 switches / 16 LEDs)
 
// Lab Exercise 0: the LEDs show the switches; LED 15 blinks to show that the clock runs
module lab0_demo #(parameter DIV = 26)            // LED 15 toggles every 2^(DIV-1) clock cycles
  (input clk, input [15:0] sw, output [15:0] led);
  reg [DIV-1:0] cnt = 0;
  always @(posedge clk) cnt <= cnt + 1'b1;
  assign led = {cnt[DIV-1], sw[14:0]};
endmodule
