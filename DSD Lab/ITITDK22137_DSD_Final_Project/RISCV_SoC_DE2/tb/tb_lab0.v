`timescale 1ns/1ps
// tb_lab0.v  Lab Exercise 0: the first testbench. LEDs follow the switches; LED 15 blinks (DIV = 4 here)
module tb_lab0;
  reg clk = 1; reg [15:0] sw = 0; wire [15:0] led; integer errors = 0, toggles = 0, i;
  lab0_demo #(.DIV(4)) dut (clk, sw, led);
  always #5 clk = ~clk;
  always @(led[15]) if ($time > 0) toggles = toggles + 1;     // ignore the start value at t = 0
  initial begin
    $dumpfile("sim/tb_lab0.vcd"); $dumpvars(0, tb_lab0);
    for (i = 0; i < 8; i = i + 1) begin
      sw = 16'h0001 << i | 16'h00F0; #20;
      if (led[14:0] !== sw[14:0]) begin errors = errors + 1; $display("MISMATCH sw=%h led=%h", sw, led); end
      else $display("ok  sw = %h  led = %h", sw, led);
    end
    #1; // wait for the final rising-edge nonblocking updates
    $display("LED 15 changed %0d times in 160 ns (DIV = 4: once every 8 clock cycles)", toggles);
    if (errors == 0 && toggles == 2) $display("PASS tb_lab0"); else $display("FAIL tb_lab0");
    $finish;
  end
endmodule
