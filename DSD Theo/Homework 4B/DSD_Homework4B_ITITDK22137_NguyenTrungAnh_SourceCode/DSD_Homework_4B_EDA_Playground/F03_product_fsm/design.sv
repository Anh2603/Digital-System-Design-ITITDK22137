// ---------- odd1_even0.v ----------
`timescale 1ns/1ps
// DSD Homework 4B - F03
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
module odd1_even0(input clk,reset,din,output z);
 localparam [1:0] EE=2'b00,OE=2'b01,EO=2'b10,OO=2'b11;
 reg [1:0] state,next_state;
 always @(posedge clk) begin if(reset)state<=EE;else state<=next_state;end
 always @* begin
  next_state=EE;
  case(state)
   EE: next_state=din?OE:EO;
   OE: next_state=din?EE:OO;
   EO: next_state=din?OO:EE;
   OO: next_state=din?EO:OE;
   default:next_state=EE;
  endcase
 end
 assign z=(state==OE);
endmodule
