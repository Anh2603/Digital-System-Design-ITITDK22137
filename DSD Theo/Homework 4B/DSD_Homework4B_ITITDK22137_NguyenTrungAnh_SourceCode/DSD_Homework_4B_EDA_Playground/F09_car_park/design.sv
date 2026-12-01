// ---------- car_park.v ----------
`timescale 1ns/1ps
// DSD Homework 4B - F09
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
module car_park #(parameter CAP=12)(input clk,reset,input [1:0] ab,
 output enter,leave,output reg [7:0] count,output full);
 localparam [2:0] IDLE=0,IN10=1,IN11=2,IN01=3,
                  OUT01=4,OUT11=5,OUT10=6;
 reg [2:0] state,next_state;
 always @(posedge clk)begin if(reset)state<=IDLE;else state<=next_state;end
 always @*begin
  next_state=state;
  case(state)
   IDLE:case(ab) 2'b10:next_state=IN10;2'b01:next_state=OUT01;
                   default:next_state=IDLE;endcase
   IN10:case(ab) 2'b11:next_state=IN11;2'b00:next_state=IDLE;
                   2'b01:next_state=IDLE;default:next_state=IN10;endcase
   IN11:case(ab) 2'b01:next_state=IN01;2'b10:next_state=IN10;
                   2'b00:next_state=IDLE;default:next_state=IN11;endcase
   IN01:case(ab) 2'b00:next_state=IDLE;2'b11:next_state=IN11;
                   2'b10:next_state=IDLE;default:next_state=IN01;endcase
   OUT01:case(ab) 2'b11:next_state=OUT11;2'b00:next_state=IDLE;
                    2'b10:next_state=IDLE;default:next_state=OUT01;endcase
   OUT11:case(ab) 2'b10:next_state=OUT10;2'b01:next_state=OUT01;
                    2'b00:next_state=IDLE;default:next_state=OUT11;endcase
   OUT10:case(ab) 2'b00:next_state=IDLE;2'b11:next_state=OUT11;
                    2'b01:next_state=IDLE;default:next_state=OUT10;endcase
   default:next_state=IDLE;
  endcase
 end
 assign enter=(state==IN01 && ab==2'b00);
 assign leave=(state==OUT10 && ab==2'b00);
 always @(posedge clk)begin
  if(reset)count<=0;
  else if(enter && count<CAP)count<=count+1'b1;
  else if(leave && count>0)count<=count-1'b1;
 end
 assign full=(count==CAP);
endmodule
