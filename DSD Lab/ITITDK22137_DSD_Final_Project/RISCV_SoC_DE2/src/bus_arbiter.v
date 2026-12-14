`timescale 1ns/1ps
// bus_arbiter.v  connects two bus masters (m0 = processor, m1 = DMA) to one shared bus.
// A transfer, once granted, keeps the bus until its handshake (valid & ready) completes.
// When both masters request, the one that was NOT served last is chosen (round robin).
module bus_arbiter (input clk, reset,
  input  m0_valid, input [31:0] m0_addr, m0_wdata, input [3:0] m0_wstrb, output m0_ready, output [31:0] m0_rdata,
  input  m1_valid, input [31:0] m1_addr, m1_wdata, input [3:0] m1_wstrb, output m1_ready, output [31:0] m1_rdata,
  output valid,    output [31:0] addr, wdata,    output [3:0] wstrb,    input ready,     input [31:0] rdata);
  reg busy, owner;                     // owner: master of the transfer in progress (or the one served last)
  // choose: keep the owner while busy; otherwise m1 if it requests and (m0 is idle or m0 was served last)
  wire sel = busy ? owner : (m1_valid && (!m0_valid || owner == 1'b0));
  always @(posedge clk or posedge reset)
    if (reset) begin busy <= 1'b0; owner <= 1'b0; end
    else if (valid && ready) begin busy <= 1'b0; owner <= sel; end                   // transfer finished
    else if (valid && !busy)  begin busy <= 1'b1; owner <= sel; end   // transfer starts: lock the grant
  assign valid    = sel ? m1_valid : m0_valid;
  assign addr     = sel ? m1_addr  : m0_addr;
  assign wdata    = sel ? m1_wdata : m0_wdata;
  assign wstrb    = sel ? m1_wstrb : m0_wstrb;
  assign m0_ready = ready & ~sel;
  assign m1_ready = ready &  sel;
  assign m0_rdata = rdata;
  assign m1_rdata = rdata;
endmodule
