`timescale 1ns/1ps
// tb_l13.v  Lab Exercise 13: the SoC with DMA copies 256 words with the processor and with the DMA
module tb_l13;
  localparam CPB = 16;
  reg clk = 1, reset = 1; reg [15:0] sw = 0; wire [15:0] led; wire txd, irq; wire [31:0] instret;
  soc_dma #(.INIT("sw/build/lab13_dma_sim.hex"), .CPB(CPB)) dut (clk, reset, sw, led, txd, irq, instret);
  uart_monitor #(.CPB(CPB)) mon (txd);
  always #5 clk = ~clk;
  integer dma_xfers = 0, cpu_xfers = 0, code;
  always @(posedge clk) if (!reset) begin
    if (dut.d_valid && dut.d_ready) dma_xfers = dma_xfers + 1;
    if (dut.c_valid && dut.c_ready) cpu_xfers = cpu_xfers + 1;
    if (dut.valid && dut.ready && dut.addr == 32'h1000F000 && dut.wstrb != 0) begin
      code = dut.wdata;
      #(CPB * 10 * 12);
      $display("------ bus transfers: processor %0d, DMA %0d", cpu_xfers, dma_xfers);
      if (code == 0 && dma_xfers == 512) $display("PASS tb_l13"); else $display("FAIL tb_l13");
      $finish;
    end
  end
  initial begin $dumpfile("sim/tb_l13.vcd"); $dumpvars(0, tb_l13); #22 reset = 0; #8000000 $display("TIMEOUT"); $finish; end
endmodule
