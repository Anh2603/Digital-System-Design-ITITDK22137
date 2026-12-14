`timescale 1ns/1ps
module soc_dma #(parameter INIT = "firmware.hex", parameter CPB = 868)
  (input clk, reset, input [15:0] sw, output [15:0] led, output uart_txd, output timer_irq, output [31:0] instret);
  // ------------------------------------------------ two bus masters: the processor and the DMA controller
  wire        c_valid, c_ready; wire [31:0] c_addr, c_wdata, c_rdata; wire [3:0] c_wstrb;
  wire        d_valid, d_ready, d_write; wire [31:0] d_addr, d_wdata, d_rdata;
  rv32_core cpu (clk, reset, c_valid, c_addr, c_wdata, c_wstrb, c_ready, c_rdata, instret);
  // ------------------------------------------------ arbiter: one shared bus
  wire        valid; wire [31:0] addr, wdata; wire [3:0] wstrb;
  reg         ready; reg  [31:0] rdata;
  bus_arbiter arb (clk, reset, c_valid, c_addr, c_wdata, c_wstrb, c_ready, c_rdata,
                   d_valid, d_addr, d_wdata, d_write ? 4'hF : 4'h0, d_ready, d_rdata,
                   valid, addr, wdata, wstrb, ready, rdata);
 
  // ------------------------------------------------ address decoder: one select signal per slave
  wire sel_ram   = (addr[31:28] == 4'h0);
  wire sel_io    = (addr[31:28] == 4'h1);
  wire sel_gpio  = sel_io && addr[15:12] == 4'h0;
  wire sel_timer = sel_io && addr[15:12] == 4'h1;
  wire sel_uart  = sel_io && addr[15:12] == 4'h2;
  wire sel_pop   = sel_io && addr[15:12] == 4'h3;
  wire sel_dma = sel_io && addr[15:12] == 4'h4;
  wire sel_none  = !(sel_ram | sel_gpio | sel_timer | sel_uart | sel_pop | sel_dma);
 
  // ------------------------------------------------ slaves
  wire r_ram, r_gpio, r_timer, r_uart, r_pop; wire [31:0] d_ram, d_gpio, d_timer, d_uart, d_pop;
  ram #(.WORDS(4096), .INIT(INIT)) mem (clk, valid & sel_ram, addr, wdata, wstrb, r_ram, d_ram);
  gpio     io   (clk, reset, valid & sel_gpio,  addr[3:0], wdata, wstrb, r_gpio, d_gpio, led, sw);
  timer    tim  (clk, reset, valid & sel_timer, addr[3:0], wdata, wstrb, r_timer, d_timer, timer_irq);
  uart_tx #(.CPB(CPB)) uart (clk, reset, valid & sel_uart, addr[3:0], wdata, wstrb, r_uart, d_uart, uart_txd);
  popcount pop  (clk, reset, valid & sel_pop,   addr[3:0], wdata, wstrb, r_pop, d_pop);
 
  wire r_dma, dma_irq; wire [31:0] dma_reg_data;
  dma mover (clk, reset, valid & sel_dma, addr[3:0], wdata, |wstrb, r_dma, dma_reg_data,
             d_valid, d_addr, d_wdata, d_write, d_ready, d_rdata, dma_irq);

  // unmapped addresses (and SIMCTRL) answer with ready and data 0, so that the processor never hangs
  reg r_none = 1'b0;
  always @(posedge clk) if (r_none) r_none <= 1'b0; else if (valid && sel_none) r_none <= 1'b1;
 
  // ------------------------------------------------ read-data multiplexer
  always @(*) begin
    ready = r_ram | r_gpio | r_timer | r_uart | r_pop | r_dma | r_none;
    rdata = sel_ram ? d_ram : sel_gpio ? d_gpio : sel_timer ? d_timer : sel_uart ? d_uart : sel_pop ? d_pop : sel_dma ? dma_reg_data : 32'b0;
  end
endmodule
