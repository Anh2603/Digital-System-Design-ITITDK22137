`timescale 1ns/1ps
// axil_regs.v  AXI4-Lite slave with four 32-bit registers.
// The write side and the read side are two independent FSMs.
//   write FSM:  W_IDLE -> (address and data accepted, in any order) -> W_RESP -> W_IDLE
//   read FSM:   R_IDLE -> R_DATA -> R_IDLE
module axil_regs (input aclk, aresetn,
  // write address channel          write data channel                       write response channel
  input  [3:0] awaddr, input awvalid, output reg awready,
  input [31:0] wdata, input [3:0] wstrb, input wvalid, output reg wready,
  output [1:0] bresp, output reg bvalid, input bready,
  // read address channel           read data channel
  input  [3:0] araddr, input arvalid, output reg arready,
  output reg [31:0] rdata, output [1:0] rresp, output reg rvalid, input rready);
 
  reg [31:0] r [0:3];
  assign bresp = 2'b00; assign rresp = 2'b00;          // OKAY
 
  // ------------------------------------------------ write FSM
  localparam W_IDLE = 2'd0, W_HAVE_A = 2'd1, W_HAVE_D = 2'd2, W_RESP = 2'd3;
  reg [1:0] ws; reg [3:0] wa; reg [31:0] wd; reg [3:0] wst;
  task do_write(input [3:0] a, input [31:0] d, input [3:0] s);
    integer k; begin for (k = 0; k < 4; k = k + 1) if (s[k]) r[a[3:2]][8*k +: 8] <= d[8*k +: 8]; end
  endtask
  always @(posedge aclk or negedge aresetn)
    if (!aresetn) begin
      ws <= W_IDLE; awready <= 1'b1; wready <= 1'b1; bvalid <= 1'b0;
      r[0] <= 0; r[1] <= 0; r[2] <= 0; r[3] <= 0;
    end else
      case (ws)
        W_IDLE:
          if (awvalid && wvalid) begin                  // both arrive together
            do_write(awaddr, wdata, wstrb);
            awready <= 0; wready <= 0; bvalid <= 1; ws <= W_RESP;
          end else if (awvalid) begin                   // address first: wait for data
            wa <= awaddr; awready <= 0; ws <= W_HAVE_A;
          end else if (wvalid) begin                    // data first: wait for address
            wd <= wdata; wst <= wstrb; wready <= 0; ws <= W_HAVE_D;
          end
        W_HAVE_A: if (wvalid)  begin do_write(wa, wdata, wstrb); wready <= 0; bvalid <= 1; ws <= W_RESP; end
        W_HAVE_D: if (awvalid) begin do_write(awaddr, wd, wst); awready <= 0; bvalid <= 1; ws <= W_RESP; end
        W_RESP:   if (bready)  begin bvalid <= 0; awready <= 1; wready <= 1; ws <= W_IDLE; end
      endcase
 
  // ------------------------------------------------ read FSM
  localparam R_IDLE = 1'b0, R_DATA = 1'b1;
  reg rs;
  always @(posedge aclk or negedge aresetn)
    if (!aresetn) begin rs <= R_IDLE; arready <= 1'b1; rvalid <= 1'b0; rdata <= 0; end
    else
      case (rs)
        R_IDLE: if (arvalid) begin rdata <= r[araddr[3:2]]; arready <= 0; rvalid <= 1; rs <= R_DATA; end
        R_DATA: if (rready)  begin rvalid <= 0; arready <= 1; rs <= R_IDLE; end
      endcase
endmodule
