`timescale 1ns/1ps
// tb_l8.v  Lab Exercise 8: the program measures a loop and blinks LED 0 every 500 cycles using the timer
module tb_l8;
  reg clk = 1, reset = 1; reg [15:0] sw = 16'h0000; wire [15:0] led; wire irq; wire [31:0] instret;
  soc_l8 #(.INIT("sw/build/lab08_timer_sim.hex")) dut (clk, reset, sw, led, irq, instret);
  always #5 clk = ~clk;
  integer last = 0, first = 0, n = 0, errors = 0, d, drift;
  always @(led[0]) if (!reset) begin
    d = ($time - last) / 10;
    if (n > 0) begin
      drift = ($time - first) / 10 - 500 * n;          // deviation from the ideal time n x 500 cycles
      $display("LED0 = %b at %6.0f ns, %0d cycles after the previous change, deviation from n x 500: %0d", led[0], $realtime, d, drift);
      if (drift < -20 || drift > 20) errors = errors + 1;   // jitter of one polling loop, but no accumulation
    end else begin $display("LED0 = %b at %6.0f ns", led[0], $realtime); first = $time; end
    last = $time; n = n + 1;
  end
  always @(posedge clk)
    if (dut.valid && dut.ready && dut.addr == 32'h1000F000 && dut.wstrb != 0) begin
      $display("loop of 100 iterations measured by the program: %0d cycles", dut.mem.mem[3072]);
      $display("%0d LED changes, deviations larger than 20 cycles: %0d", n, errors);
      if (errors == 0 && n == 8) $display("PASS tb_l8"); else $display("FAIL tb_l8");
      $finish;
    end
  initial begin $dumpfile("sim/tb_l8.vcd"); $dumpvars(0, tb_l8); #22 reset = 0; #2000000 $display("TIMEOUT"); $finish; end
endmodule
