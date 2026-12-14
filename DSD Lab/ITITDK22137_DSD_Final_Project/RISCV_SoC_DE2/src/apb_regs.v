`timescale 1ns/1ps
// apb_regs.v  APB slave with four 32-bit registers (AMBA APB3)
// SETUP phase: psel = 1, penable = 0;  ACCESS phase: psel = 1, penable = 1, completes when pready = 1
module apb_regs (input pclk, presetn,
                 input psel, penable, pwrite, input [3:0] paddr, input [31:0] pwdata,
                 output reg [31:0] prdata, output pready, output pslverr);
  reg [31:0] r [0:3];
  assign pready  = 1'b1;                              // no wait states
  assign pslverr = 1'b0;
  wire access = psel & penable;
  always @(posedge pclk or negedge presetn)
    if (!presetn) begin r[0] <= 0; r[1] <= 0; r[2] <= 0; r[3] <= 0; end
    else if (access & pwrite) r[paddr[3:2]] <= pwdata;
  always @(*) prdata = r[paddr[3:2]];
endmodule
