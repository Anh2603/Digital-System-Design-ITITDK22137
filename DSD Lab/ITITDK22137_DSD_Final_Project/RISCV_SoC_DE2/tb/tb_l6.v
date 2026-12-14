`timescale 1ns/1ps
// tb_l6.v  Lab Exercise 6: the first C program on the minimal system (processor + RAM)
module tb_l6;
  reg clk = 1, reset = 1; wire [31:0] instret; integer cycles = 0, i, errors = 0;
  soc_l6 #(.INIT("sw/build/lab06_sum_sim.hex")) dut (clk, reset, instret);
  always #5 clk = ~clk;
  reg [31:0] expv [0:5];
  initial begin expv[0] = 365; expv[1] = 6765; expv[2] = 4; expv[3] = 99; expv[4] = 32'hFFFFFFFB; expv[5] = 32'h44332211; end
  always @(posedge clk) begin
    if (!reset) cycles = cycles + 1;
    if (dut.valid && dut.ready && dut.addr == 32'h1000F000 && dut.wstrb != 0) begin
      $display("main returned %0d after %0d instructions and %0d cycles", dut.wdata, instret, cycles);
      $display("RAM result area 0x3000:");
      for (i = 0; i < 6; i = i + 1) begin
        $display("  RESULT[%0d] = %h  expected %h  %s", i, dut.mem.mem[3072 + i], expv[i], dut.mem.mem[3072 + i] === expv[i] ? "ok" : "MISMATCH");
        if (dut.mem.mem[3072 + i] !== expv[i]) errors = errors + 1;
      end
      if (errors == 0 && dut.wdata == 0) $display("PASS tb_l6"); else $display("FAIL tb_l6");
      $finish;
    end
  end
  initial begin $dumpfile("sim/tb_l6.vcd"); $dumpvars(0, tb_l6); #22 reset = 0; #2000000 $display("TIMEOUT"); $finish; end
endmodule
