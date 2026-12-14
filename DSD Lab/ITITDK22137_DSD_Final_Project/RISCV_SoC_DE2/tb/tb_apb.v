`timescale 1ns/1ps
// tb_apb.v  APB master model: every transfer has a SETUP phase and an ACCESS phase
module tb_apb;
  reg pclk = 0, presetn = 0, psel = 0, penable = 0, pwrite = 0;
  reg [3:0] paddr = 0; reg [31:0] pwdata = 0;
  wire [31:0] prdata; wire pready, pslverr;
  apb_regs dut (pclk, presetn, psel, penable, pwrite, paddr, pwdata, prdata, pready, pslverr);
  always #5 pclk = ~pclk;
  task apb_write(input [3:0] a, input [31:0] d);
    begin
      @(negedge pclk); psel = 1; penable = 0; pwrite = 1; paddr = a; pwdata = d;   // SETUP
      @(negedge pclk); penable = 1;                                                 // ACCESS
      @(posedge pclk); while (!pready) @(posedge pclk);
      #1 psel = 0; penable = 0;
    end
  endtask
  task apb_read(input [3:0] a, output [31:0] d);
    begin
      @(negedge pclk); psel = 1; penable = 0; pwrite = 0; paddr = a;
      @(negedge pclk); penable = 1;
      @(posedge pclk); while (!pready) @(posedge pclk);
      d = prdata; #1 psel = 0; penable = 0;
    end
  endtask
  reg [31:0] model [0:3], d; integer i, a, errors = 0;
  initial begin
    $dumpfile("sim/tb_apb.vcd"); $dumpvars(0, tb_apb);
    for (i = 0; i < 4; i = i + 1) model[i] = 0;
    #22 presetn = 1;
    apb_write(4'h0, 32'h11112222); model[0] = 32'h11112222;
    apb_write(4'h4, 32'h33334444); model[1] = 32'h33334444;
    apb_read(4'h0, d); if (d !== model[0]) errors = errors + 1;
    apb_read(4'h4, d); if (d !== model[1]) errors = errors + 1;
    for (i = 0; i < 200; i = i + 1) begin
      a = $random & 3;
      if ($random & 1) begin d = $random; apb_write(a << 2, d); model[a] = d; end
      else begin apb_read(a << 2, d); if (d !== model[a]) errors = errors + 1; end
    end
    $display("204 APB transfers (two cycles each: SETUP and ACCESS): %0d errors", errors);
    if (errors == 0) $display("PASS tb_apb"); else $display("FAIL tb_apb");
    $finish;
  end
endmodule
