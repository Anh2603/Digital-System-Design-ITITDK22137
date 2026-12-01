// DSD Homework 4B - P03
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
module det_sr #(parameter integer N=4)
  (input clk, reset, din, input [N-1:0] pattern, output z);
  // N >= 2. N-1 data bits and a minimal saturating warm-up counter.
  localparam integer COUNT_W = (N <= 2) ? 1 : $clog2(N);
  reg [N-2:0] window;
  reg [COUNT_W-1:0] seen;
  always @(posedge clk) begin
    if (reset) begin window <= 0; seen <= 0; end
    else begin
      window <= (window << 1) | din;
      if (seen < N-1) seen <= seen + 1'b1;
    end
  end
  assign z = (seen >= N-1) && ({window, din} == pattern);
endmodule
