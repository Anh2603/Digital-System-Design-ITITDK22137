`timescale 1ns/1ps
// tb_timer.v  Lab Exercise 8: the timer peripheral alone; bus transfers are made by tasks
module tb_timer;
  reg clk = 1, reset = 1, valid = 0; reg [3:0] addr = 0; reg [31:0] wdata = 0; reg [3:0] wstrb = 0;
  wire ready, irq; wire [31:0] rdata;
  timer dut (clk, reset, valid, addr, wdata, wstrb, ready, rdata, irq);
  always #5 clk = ~clk;
  task bus(input [3:0] a, input [31:0] d, input wr, output [31:0] q);
    begin @(negedge clk); valid = 1; addr = a; wdata = d; wstrb = wr ? 4'hF : 4'h0;
          @(posedge clk); while (!ready) @(posedge clk); q = rdata; #1 valid = 0; wstrb = 0; end
  endtask
  reg [31:0] q, c0, c1; integer errors = 0, t_irq;
  initial begin
    $dumpfile("sim/tb_timer.vcd"); $dumpvars(0, tb_timer);
    #22 reset = 0;
    bus(4'h0, 0, 0, c0); repeat (10) @(posedge clk); bus(4'h0, 0, 0, c1);
    $display("COUNT read twice, 12 cycles apart: %0d and %0d (difference %0d)", c0, c1, c1 - c0);
    if (c1 - c0 !== 12) errors = errors + 1;
    bus(4'h0, 0, 0, q); bus(4'h4, q + 50, 1, q);           // COMPARE = now + 50
    bus(4'h8, 0, 0, q); $display("STATUS before the match: %0d", q); if (q !== 0) errors = errors + 1;
    @(posedge irq); t_irq = $time;
    bus(4'h8, 0, 0, q); $display("STATUS after the match:  %0d  (irq rose at %0d ns)", q, t_irq); if (q !== 1) errors = errors + 1;
    bus(4'h8, 1, 1, q);                                     // write 1 to clear
    bus(4'h8, 0, 0, q); $display("STATUS after writing 1:  %0d  (write-1-to-clear)", q); if (q !== 0 || irq) errors = errors + 1;
    $display("errors: %0d", errors);
    if (errors == 0) $display("PASS tb_timer"); else $display("FAIL tb_timer");
    $finish;
  end
endmodule
