`timescale 1ns/1ps
// tb_l9.v  Lab Exercise 9: the program prints over the UART; uart_monitor shows the text like a terminal
module tb_l9;
  localparam CPB = 16;
  reg clk = 1, reset = 1; reg [15:0] sw = 16'h1234; wire [15:0] led; wire txd, irq; wire [31:0] instret;
  soc_l9 #(.INIT("sw/build/lab09_uart_sim.hex"), .CPB(CPB)) dut (clk, reset, sw, led, txd, irq, instret);
  uart_monitor #(.CPB(CPB)) mon (txd);
  always #5 clk = ~clk;
  integer chars = 0, cycles = 0;
  always @(posedge clk) begin
    if (!reset) cycles = cycles + 1;
    if (dut.valid && dut.ready && dut.addr == 32'h10002000 && dut.wstrb != 0) chars = chars + 1;
    if (dut.valid && dut.ready && dut.addr == 32'h1000F000 && dut.wstrb != 0) begin
      #(CPB * 10 * 12);                                   // let the monitor print the last character
      $display("---- %0d characters written to TXDATA, %0d instructions, %0d cycles", chars, instret, cycles);
      if (dut.wdata == 0 && chars == 134) $display("PASS tb_l9"); else $display("FAIL tb_l9 (%0d characters)", chars);
      $finish;
    end
  end
  initial begin $dumpfile("sim/tb_l9.vcd"); $dumpvars(0, tb_l9); #22 reset = 0; #5000000 $display("TIMEOUT"); $finish; end
endmodule
