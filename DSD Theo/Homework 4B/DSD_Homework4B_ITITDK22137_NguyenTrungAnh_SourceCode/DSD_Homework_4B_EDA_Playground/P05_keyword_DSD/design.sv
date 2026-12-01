// ---------- det_dsd.v ----------
`timescale 1ns/1ps
// DSD Homework 4B - P05
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
module det_dsd(input clk,reset,input [7:0] ch,input valid,
 output reg match);
 localparam [1:0] IDLE=0,GOT_D=1,GOT_DS=2;
 reg [1:0] state,next_state;
 always @(posedge clk)begin if(reset)state<=IDLE;else state<=next_state;end
 always @*begin
  next_state=state;
  if(valid)case(state)
   IDLE:next_state=(ch=="D")?GOT_D:IDLE;
   GOT_D:if(ch=="D")next_state=GOT_D;
         else if(ch=="S")next_state=GOT_DS;
         else next_state=IDLE;
   GOT_DS:next_state=(ch=="D")?GOT_D:IDLE;
   default:next_state=IDLE;
  endcase
 end
 always @(posedge clk)begin
  if(reset)match<=0;
  else match<=valid && (state==GOT_DS) && (ch=="D");
 end
endmodule
