`timescale 1ns/1ps
// tb_l7.v  Lab Exercise 7: GPIO. The switches are set to 0xA5C3; the program first copies them to the LEDs,
// then shows a running light. A monitor prints every change of the LED register.
module tb_l7;
  reg clk = 1, reset = 1; reg [15:0] sw = 16'hA5C3; wire [15:0] led; wire [31:0] instret;
  soc_l7 #(.INIT("sw/build/lab07_gpio_sim.hex")) dut (clk, reset, sw, led, instret);
  always #5 clk = ~clk;
  reg [15:0] expv [0:6]; integer n = 0, errors = 0;
  initial begin expv[0] = 16'hA5C3; expv[1] = 1; expv[2] = 2; expv[3] = 4; expv[4] = 8; expv[5] = 16'h10; expv[6] = 16'h20; end
  always @(led) if (!reset && $time > 30) begin
    $display("t = %6.0f ns  LED = %h  %s", $realtime, led, (n < 7 && led === expv[n]) ? "ok" : "MISMATCH");
    if (!(n < 7 && led === expv[n])) errors = errors + 1;
    n = n + 1;
  end
  always @(posedge clk)
    if (dut.valid && dut.ready && dut.addr == 32'h1000F000 && dut.wstrb != 0) begin
      $display("%0d LED values, %0d errors", n, errors);
      if (errors == 0 && n == 7) $display("PASS tb_l7"); else $display("FAIL tb_l7");
      $finish;
    end
  initial begin $dumpfile("sim/tb_l7.vcd"); $dumpvars(0, tb_l7); #22 reset = 0; #2000000 $display("TIMEOUT"); $finish; end
endmodule
