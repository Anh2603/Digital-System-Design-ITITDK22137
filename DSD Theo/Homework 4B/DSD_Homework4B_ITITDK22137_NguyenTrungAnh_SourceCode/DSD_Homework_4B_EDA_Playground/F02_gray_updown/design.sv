// ---------- gray2.v ----------
`timescale 1ns/1ps
// DSD Homework 4B - F02
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
module gray2(input clk,reset,en,up,output [1:0] q);
 localparam [1:0] S00=2'b00,S01=2'b01,S11=2'b11,S10=2'b10;
 reg [1:0] state,next_state;
 always @(posedge clk) begin
  if(reset) state<=S00; else state<=next_state;
 end
 always @* begin
  next_state=state;
  if(en) case(state)
   S00:next_state=up?S01:S10;
   S01:next_state=up?S11:S00;
   S11:next_state=up?S10:S01;
   S10:next_state=up?S00:S11;
   default:next_state=S00;
  endcase
 end
 assign q=state;
endmodule
