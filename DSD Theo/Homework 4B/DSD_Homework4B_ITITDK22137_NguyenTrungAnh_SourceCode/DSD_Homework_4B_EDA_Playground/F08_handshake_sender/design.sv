// ---------- hs_sender.v ----------
`timescale 1ns/1ps
// DSD Homework 4B - F08
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
module hs_sender(input clk,reset,start,input [7:0] send_data,
 input ack,output reg req,output reg [7:0] data,output busy);
 localparam [1:0] IDLE=0,REQ=1,WAIT0=2;
 reg [1:0] state,next_state;
 always @*begin
  next_state=state;
  case(state)
   IDLE:if(start && !ack)next_state=REQ;
   REQ:if(ack)next_state=WAIT0;
   WAIT0:if(!ack)next_state=IDLE;
   default:next_state=IDLE;
  endcase
 end
 always @(posedge clk)begin
  if(reset)begin state<=IDLE;req<=0;data<=0;end
  else begin
   state<=next_state;
   case(state)
   IDLE:if(start && !ack)begin data<=send_data;req<=1;end
   REQ:if(ack)req<=0;
   WAIT0:req<=0;
   default:req<=0;
   endcase
  end
 end
 assign busy=(state!=IDLE);
endmodule
