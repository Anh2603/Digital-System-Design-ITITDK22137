// ---------- det0110_mealy.v ----------
`timescale 1ns/1ps
// DSD Homework 4B - P03
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
module det0110_mealy(input clk,reset,din,output reg z);
 localparam [1:0] S0=0,S1=1,S2=2,S3=3;
 reg [1:0] state,next_state;
 always @(posedge clk)begin if(reset)state<=S0;else state<=next_state;end
 always @*begin
  next_state=S0;z=0;
  case(state)
   S0:next_state=din?S0:S1;
   S1:next_state=din?S2:S1;
   S2:next_state=din?S3:S1;
   S3:begin next_state=din?S0:S1;z=~din;end
   default:begin next_state=S0;z=0;end
  endcase
 end
endmodule

// ---------- det_sr.v ----------
`timescale 1ns/1ps
// DSD Homework 4B - P03
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
module det_sr #(parameter integer N=4)
  (input clk, reset, din, input [N-1:0] pattern, output z);
  // N >= 2. N-1 data bits and a minimal saturating warm-up counter.
  localparam integer COUNT_W = (N <= 2) ? 1 : $clog2(N);
  reg [N-2:0] window;
  reg [COUNT_W-1:0] seen;
  always @(posedge clk) begin
    if (reset) begin window <= 0; seen <= 0; end
    else begin
      window <= (window << 1) | din;
      if (seen < N-1) seen <= seen + 1'b1;
    end
  end
  assign z = (seen >= N-1) && ({window, din} == pattern);
endmodule
