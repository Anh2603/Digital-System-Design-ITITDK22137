`timescale 1ns/1ps
// tb_ram.v  Lab Exercise 3: valid/ready handshake, byte enables and $readmemh initialisation
module tb_ram;
  reg clk = 1, valid = 0; reg [31:0] addr = 0, wdata = 0; reg [3:0] wstrb = 0;
  wire ready; wire [31:0] rdata;
  ram #(.WORDS(64), .INIT("tb/ram_init64.hex")) dut (clk, valid, addr, wdata, wstrb, ready, rdata);
  always #5 clk = ~clk;
  integer errors = 0, waits;
  task xfer(input [31:0] a, input [31:0] d, input [3:0] s, output [31:0] q);
    begin
      @(negedge clk); valid = 1; addr = a; wdata = d; wstrb = s; waits = 0;
      @(posedge clk); while (!ready) begin waits = waits + 1; @(posedge clk); end
      q = rdata; #1 valid = 0; wstrb = 0;
    end
  endtask
  reg [31:0] q;
  initial begin
    $dumpfile("sim/tb_ram.vcd"); $dumpvars(0, tb_ram);
    xfer(32'h0, 0, 4'b0000, q);  $display("read  0x00 = %h (from ram_init.hex), wait states = %0d", q, waits);
    if (q !== 32'h00000013) errors = errors + 1;
    xfer(32'h10, 32'h11223344, 4'b1111, q);                      // sw
    xfer(32'h10, 32'hAAAAAAAA, 4'b0010, q);                      // sb to byte 1
    xfer(32'h10, 32'hBBBBBBBB, 4'b1100, q);                      // sh to the upper half
    xfer(32'h10, 0, 4'b0000, q); $display("read  0x10 = %h after sw 11223344, sb AA to byte 1, sh BBBB to bytes 3:2", q);
    if (q !== 32'hBBBBAA44) errors = errors + 1;
    xfer(32'h14, 0, 4'b0000, q); $display("read  0x14 = %h (from ram_init.hex)", q);
    if (q !== 32'hDEADBEEF) errors = errors + 1;
    $display("errors: %0d", errors);
    if (errors == 0) $display("PASS tb_ram"); else $display("FAIL tb_ram");
    $finish;
  end
endmodule
