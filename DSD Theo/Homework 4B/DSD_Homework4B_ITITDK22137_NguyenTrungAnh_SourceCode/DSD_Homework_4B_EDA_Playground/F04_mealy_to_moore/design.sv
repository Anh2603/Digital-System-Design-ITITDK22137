// ---------- eq_mealy.v ----------
`timescale 1ns/1ps
// DSD Homework 4B - F04
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
module eq_mealy(input clk,reset,din,output reg z);
 localparam [1:0] START=0,L0=1,L1=2;
 reg [1:0] state,next_state;
 always @(posedge clk) begin if(reset)state<=START;else state<=next_state;end
 always @* begin
  next_state=START;z=0;
  case(state)
   START:next_state=din?L1:L0;
   L0:begin next_state=din?L1:L0;z=~din;end
   L1:begin next_state=din?L1:L0;z=din;end
   default:begin next_state=START;z=0;end
  endcase
 end
endmodule

// ---------- eq_moore.v ----------
`timescale 1ns/1ps
// DSD Homework 4B - F04
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
module eq_moore(input clk,reset,din,output z);
 localparam [2:0] START=0,L0_N=1,L0_Y=2,L1_N=3,L1_Y=4;
 reg [2:0] state,next_state;
 always @(posedge clk) begin if(reset)state<=START;else state<=next_state;end
 always @* begin
  next_state=START;
  case(state)
   START:next_state=din?L1_N:L0_N;
   L0_N,L0_Y:next_state=din?L1_N:L0_Y;
   L1_N,L1_Y:next_state=din?L1_Y:L0_N;
   default:next_state=START;
  endcase
 end
 assign z=(state==L0_Y || state==L1_Y);
endmodule
