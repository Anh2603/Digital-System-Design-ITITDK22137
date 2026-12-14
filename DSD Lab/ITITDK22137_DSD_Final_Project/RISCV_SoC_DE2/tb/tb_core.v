`timescale 1ns/1ps
// tb_core.v  Lab Exercise 5: the processor alone, connected to a memory model in the testbench.
// The memory answers after 1 + random(0..MAXWAIT) cycles, so the FSM's waiting states are exercised.
// The program is isa_test.S; it writes 0 (pass) or the number of the failing test to 0x1000_F000.
module tb_core;
  parameter MAXWAIT = 0;
  parameter HEX = "sw/build/isa_test.hex";
  reg clk = 1, reset = 1;
  wire valid; wire [31:0] addr, wdata; wire [3:0] wstrb; reg ready = 0; reg [31:0] rdata = 0;
  wire [31:0] instret;
  rv32_core dut (clk, reset, valid, addr, wdata, wstrb, ready, rdata, instret);
  always #5 clk = ~clk;
  // ---------------------------------------------------------------- memory model (16 KB) with wait states
  reg [31:0] mem [0:4095]; integer w = 0, cycles = 0, k;
  initial $readmemh(HEX, mem);
  always @(posedge clk) begin
    ready <= 1'b0;
    if (valid && !ready) begin
      if (w == 0) begin
        ready <= 1'b1;
        if (addr[31:28] == 0) begin
          for (k = 0; k < 4; k = k + 1) if (wstrb[k]) mem[addr[13:2]][8*k +: 8] <= wdata[8*k +: 8];
          rdata <= mem[addr[13:2]];
        end else rdata <= 32'b0;
        w = (MAXWAIT == 0) ? 0 : $unsigned($random) % (MAXWAIT + 1);
      end else w = w - 1;
    end
  end
  // ---------------------------------------------------------------- trace of the first instructions
  integer shown = 0;
  always @(posedge clk) if (!reset && dut.reg_we && shown < 12 && MAXWAIT == 0) begin
    $display("pc=%h  instr=%h  x%0d <= %h", dut.pc, dut.ir, dut.ir[11:7], dut.wd); shown = shown + 1;
  end
  // ---------------------------------------------------------------- end of test
  always @(posedge clk) begin
    if (!reset) cycles = cycles + 1;
    if (valid && ready && addr == 32'h1000F000 && wstrb != 0) begin
      $display("memory wait states 1..%0d: result %0d after %0d instructions, %0d cycles (CPI %0d.%02d)",
               1 + MAXWAIT, wdata, instret, cycles, cycles / instret, (100 * cycles / instret) % 100);
      if (wdata == 0) $display("PASS tb_core"); else $display("FAIL tb_core: test %0d failed", wdata);
      $finish;
    end
  end
  initial begin
    if (MAXWAIT == 0) $dumpfile("sim/tb_core.vcd"); else $dumpfile("sim/tb_core_wait.vcd");
    $dumpvars(0, tb_core);
    #22 reset = 0;
    #500000 $display("TIMEOUT"); $finish;
  end
endmodule
