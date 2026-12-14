`timescale 1ns/1ps
 
// soc_l7.v  processor, RAM, address decoder and GPIO (Lab Exercise 7)
//
// memory map                 region
//   0x0000_0000 - 0x0000_3FFF  RAM (program and data)
//   0x1000_0000                GPIO      (LED, switches)
//   0x1000_F000                SIMCTRL   (simulation only: a write ends the test)
module soc_l7 #(parameter INIT = "firmware.hex")
  (input clk, reset, input [15:0] sw, output [15:0] led, output [31:0] instret);
  // ------------------------------------------------ bus master: the processor
  wire        valid; wire [31:0] addr, wdata; wire [3:0] wstrb;
  reg         ready; reg  [31:0] rdata;
  rv32_core cpu (clk, reset, valid, addr, wdata, wstrb, ready, rdata, instret);
 
  // ------------------------------------------------ address decoder: one select signal per slave
  wire sel_ram   = (addr[31:28] == 4'h0);
  wire sel_io    = (addr[31:28] == 4'h1);
  wire sel_gpio  = sel_io && addr[15:12] == 4'h0;
  wire sel_none  = !(sel_ram | sel_gpio);
 
  // ------------------------------------------------ slaves
  wire r_ram, r_gpio; wire [31:0] d_ram, d_gpio;
  ram #(.WORDS(4096), .INIT(INIT)) mem (clk, valid & sel_ram, addr, wdata, wstrb, r_ram, d_ram);
  gpio     io   (clk, reset, valid & sel_gpio,  addr[3:0], wdata, wstrb, r_gpio, d_gpio, led, sw);
 
  // unmapped addresses (and SIMCTRL) answer with ready and data 0, so that the processor never hangs
  reg r_none = 1'b0;
  always @(posedge clk) if (r_none) r_none <= 1'b0; else if (valid && sel_none) r_none <= 1'b1;
 
  // ------------------------------------------------ read-data multiplexer
  always @(*) begin
    ready = r_ram | r_gpio | r_none;
    rdata = sel_ram ? d_ram : sel_gpio ? d_gpio : 32'b0;
  end
endmodule
