// ---------- blink_modes.v ----------
`timescale 1ns/1ps
// DSD Homework 4B - F07
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
module blink_modes #(parameter integer SLOW_T=8, FAST_T=2)
 (input clk,reset,btn,output reg led,output [1:0] mode);
 localparam [1:0] OFF=0,SLOW=1,FAST=2,ON=3;
 reg [1:0] state,next_state;
 reg [31:0] count;
 reg blink;
 wire [31:0] period=(state==SLOW)?SLOW_T:FAST_T;
 always @(posedge clk)begin if(reset)state<=OFF;else state<=next_state;end
 always @*begin
  next_state=state;
  if(btn)case(state)
   OFF:next_state=SLOW;
   SLOW:next_state=FAST;
   FAST:next_state=ON;
   ON:next_state=OFF;
   default:next_state=OFF;
  endcase
 end
 always @(posedge clk)begin
  if(reset || next_state!=state)begin count<=0;blink<=0;end
  else if(state==SLOW || state==FAST)begin
   if(count==period-1)begin count<=0;blink<=~blink;end
   else count<=count+1;
  end else begin count<=0;blink<=0;end
 end
 always @*begin
  led=0;
  case(state)
   OFF:led=0;
   ON:led=1;
   SLOW,FAST:led=blink;
   default:led=0;
  endcase
 end
 assign mode=state;
endmodule
