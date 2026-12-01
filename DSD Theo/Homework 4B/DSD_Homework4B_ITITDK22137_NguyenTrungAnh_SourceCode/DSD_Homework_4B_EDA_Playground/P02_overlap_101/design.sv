// ---------- count101.v ----------
`timescale 1ns/1ps
// DSD Homework 4B - P02
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
module count101(input clk,reset,din,output reg zo,zn,
 output reg [7:0] count_o,count_n);
 localparam [1:0] S0=0,S1=1,S2=2;
 reg [1:0] so,no,ns_so,ns_no;
 always @(posedge clk)begin if(reset)begin so<=S0;no<=S0;end
  else begin so<=ns_so;no<=ns_no;end end
 always @*begin
  ns_so=S0;ns_no=S0;zo=0;zn=0;
  case(so)
   S0:ns_so=din?S1:S0;
   S1:ns_so=din?S1:S2;
   S2:begin ns_so=din?S1:S0;zo=din;end
   default:ns_so=S0;
  endcase
  case(no)
   S0:ns_no=din?S1:S0;
   S1:ns_no=din?S1:S2;
   S2:begin ns_no=S0;zn=din;end
   default:ns_no=S0;
  endcase
 end
 always @(posedge clk)begin
  if(reset)begin count_o<=0;count_n<=0;end
  else begin if(zo)count_o<=count_o+1'b1;
             if(zn)count_n<=count_n+1'b1;end
 end
endmodule
