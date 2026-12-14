`timescale 1ns/1ps
 
// soc_l6.v  minimal system: processor and RAM (Lab Exercise 6)
//
// memory map                 region
//   0x0000_0000 - 0x0000_3FFF  RAM (program and data)
//   0x1000_F000                SIMCTRL   (simulation only: a write ends the test)
module soc_l6 #(parameter INIT = "firmware.hex")
  (input clk, reset, output [31:0] instret);
  // ------------------------------------------------ bus master: the processor
  wire        valid; wire [31:0] addr, wdata; wire [3:0] wstrb;
  reg         ready; reg  [31:0] rdata;
  rv32_core cpu (clk, reset, valid, addr, wdata, wstrb, ready, rdata, instret);
 
  // ------------------------------------------------ address decoder: one select signal per slave
  wire sel_ram   = (addr[31:28] == 4'h0);
  wire sel_none  = !(sel_ram);
 
  // ------------------------------------------------ slaves
  wire r_ram; wire [31:0] d_ram;
  ram #(.WORDS(4096), .INIT(INIT)) mem (clk, valid & sel_ram, addr, wdata, wstrb, r_ram, d_ram);
 
  // unmapped addresses (and SIMCTRL) answer with ready and data 0, so that the processor never hangs
  reg r_none = 1'b0;
  always @(posedge clk) if (r_none) r_none <= 1'b0; else if (valid && sel_none) r_none <= 1'b1;
 
  // ------------------------------------------------ read-data multiplexer
  always @(*) begin
    ready = r_ram | r_none;
    rdata = sel_ram ? d_ram : 32'b0;
  end
endmodule
