// Focused regression for the final store forwarding to Mem[84].
// WARNING: simulation checks RTL semantics, NOT Quartus RAM inference.
`timescale 1ns/1ps
module tb_ex13_store_check;
  reg clk = 0, btn_reset = 1, btn_step = 0;
  reg [2:0] sel = 0;
  reg [4:0] addr = 0;
  wire [31:0] value;
  wire [7:0] hz;
  wire mw, done, cclk;
  integer n;
  cpu_board #(.DIV(4), .DB(2), .MEMFILE("fpga/mipstest.hex")) dut
      (clk, btn_reset, btn_step, 1'b0, sel, addr, value,
       hz, mw, done, cclk);
  always #10 clk = ~clk;
  task press;
  begin
    btn_step = 1;
    repeat (12) @(posedge clk);
    btn_step = 0;
    repeat (12) @(posedge clk);
  end
  endtask
  task check32;
    input [31:0] got, want;
    input [160*8-1:0] label;
  begin
    if (got !== want) begin
      $display("FAIL %0s: got %h expected %h", label, got, want);
      $fatal(1);
    end else $display("ok %0s = %h", label, got);
  end
  endtask
  initial begin
    repeat (12) @(posedge clk);
    btn_reset = 0;
    repeat (12) @(posedge clk);
    for (n = 1; n <= 26; n = n + 1) begin
      press;
      if (n == 22) begin
        sel = 5; #1; check32(value, 32'd22, "cycle 22");
        sel = 6; #1; check32(value, 32'd84, "MemWrite address at cycle 22");
        sel = 7; #1; check32(value, 32'd7, "WriteDataM at cycle 22");
        if (mw !== 1'b1) $fatal(1, "FAIL MemWrite not asserted at cycle 22");
        else $display("ok MemWrite asserted at cycle 22");
      end
      if (n == 23) begin
        sel = 4; addr = 21; #1;
        check32(value, 32'd7, "Mem[84] after final store");
        if (done !== 1'b1) $fatal(1, "FAIL Done at cycle 23");
        else $display("ok Done asserted at cycle 23");
      end
    end
    sel = 3; addr = 2; #1; check32(value, 32'd7, "register 2 final");
    sel = 4; addr = 20; #1; check32(value, 32'd7, "Mem[80] final");
    sel = 4; addr = 21; #1; check32(value, 32'd7, "Mem[84] final");
    sel = 5; #1; check32(value, 32'd26, "cycles final");
    if (done !== 1'b1) $fatal(1, "FAIL Done final");
    $display("PASS tb_ex13_store_check");
    $finish;
  end
endmodule
