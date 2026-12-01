// ---------- det_1_00p_1.v ----------
`timescale 1ns/1ps
// DSD Homework 4B - P04
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
module det_1_00p_1(input clk,reset,din,output reg z);
 localparam [1:0] S0=0,S1=1,S2=2,S3=3;
 reg [1:0] state,next_state;
 always @(posedge clk)begin if(reset)state<=S0;else state<=next_state;end
 always @*begin
  next_state=S0;z=0;
  case(state)
   S0:next_state=din?S1:S0;
   S1:next_state=din?S1:S2;
   S2:next_state=din?S1:S3;
   S3:begin next_state=din?S1:S3;z=din;end
   default:next_state=S0;
  endcase
 end
endmodule
