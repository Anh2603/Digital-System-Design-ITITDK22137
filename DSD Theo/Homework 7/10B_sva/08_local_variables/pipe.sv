`timescale 1ns/1ps
module pipe(input logic clk,rst_n,vin,input logic [7:0] din,
            output logic vout,output logic [9:0] dout);
  logic [2:0] v;
  logic [9:0] s1,s2,s3;
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin v<=0; s1<=0; s2<=0; s3<=0; end
    else begin
      v<={v[1:0],vin};
      s1<=10'(din)*3;
      s2<=s1+1;
`ifdef BUG
      s3<=(s2==10'd301) ? 10'd0 : s2; // din=100 should give 301
`else
      s3<=s2;
`endif
    end
  end
  assign vout=v[2];
  assign dout=s3;
endmodule
