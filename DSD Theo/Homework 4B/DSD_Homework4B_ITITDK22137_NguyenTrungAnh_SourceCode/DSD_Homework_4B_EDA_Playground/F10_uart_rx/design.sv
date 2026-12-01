// ---------- uart_rx.v ----------
`timescale 1ns/1ps
// DSD Homework 4B - F10
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
module uart_rx #(parameter integer CPB=16)
 (input clk,reset,rx,output reg [7:0] data,
 output reg valid,ferr);
 localparam [1:0] IDLE=0,START=1,DATA=2,STOP=3;
 reg [1:0] state,next_state;
 reg [15:0] baud_cnt;
 reg [2:0] bit_idx;
 reg [7:0] shift_data;
 // Three-block state machine: state register / transitions / outputs+datapath.
 always @(posedge clk)begin if(reset)state<=IDLE;else state<=next_state;end
 always @*begin
  next_state=state;
  case(state)
   IDLE:if(!rx)next_state=START;
   START:if(baud_cnt==CPB/2-1)next_state=rx?IDLE:DATA;
   DATA:if(baud_cnt==CPB-1 && bit_idx==7)next_state=STOP;
   STOP:if(baud_cnt==CPB-1)next_state=IDLE;
   default:next_state=IDLE;
  endcase
 end
 always @(posedge clk)begin
  if(reset)begin baud_cnt<=0;bit_idx<=0;shift_data<=0;data<=0;valid<=0;ferr<=0;end
  else begin
   valid<=0;ferr<=0;
   case(state)
    IDLE:begin baud_cnt<=0;bit_idx<=0;end
    START:if(baud_cnt==CPB/2-1)baud_cnt<=0;
          else baud_cnt<=baud_cnt+1'b1;
    DATA:if(baud_cnt==CPB-1)begin
      baud_cnt<=0;shift_data[bit_idx]<=rx;
      if(bit_idx<7)bit_idx<=bit_idx+1'b1;
     end else baud_cnt<=baud_cnt+1'b1;
    STOP:if(baud_cnt==CPB-1)begin
      baud_cnt<=0;
      if(rx)begin data<=shift_data;valid<=1;end
      else ferr<=1;
     end else baud_cnt<=baud_cnt+1'b1;
    default:baud_cnt<=0;
   endcase
  end
 end
endmodule
