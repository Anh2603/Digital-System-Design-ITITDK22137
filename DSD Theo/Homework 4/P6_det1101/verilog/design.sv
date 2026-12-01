`timescale 1ns/1ps
// Le Doan Minh Ngoc - ITITDK23023
// cells_hw4.v : leaf flip-flops allowed in the structural models
module dff_r (input wire d, clk, rst, output reg q);   // async reset to 0
  always @(posedge clk or posedge rst) if (rst) q <= 1'b0; else q <= d;
endmodule
module dff_s (input wire d, clk, rst, output reg q);   // async set to 1
  always @(posedge clk or posedge rst) if (rst) q <= 1'b1; else q <= d;
endmodule

`timescale 1ns/1ps
// Le Doan Minh Ngoc - ITITDK23023
// B6 - Moore "1101" sequence detector (overlapping), z = 1 in the cycle after ...1101
//   S0 none, S1 "1", S2 "11", S3 "110", S4 "1101" (z = 1)
//   one-hot: n0 = x'(s0+s1+s3+s4)  n1 = x.s0  n2 = x(s1+s2+s4)  n3 = x'.s2  n4 = x.s3  z = s4

// ---- structural: one-hot, dff_s for S0, dff_r for S1..S4 ----
module det1101_str (input wire clk, rst, x, output wire z);
  wire xn, s0, s1, s2, s3, s4, n0, n1, n2, n3, n4, t0, t2;
  not g0 (xn, x);
  or  g1 (t0, s0, s1, s3, s4);
  and g2 (n0, xn, t0);
  and g3 (n1, x, s0);
  or  g4 (t2, s1, s2, s4);
  and g5 (n2, x, t2);
  and g6 (n3, xn, s2);
  and g7 (n4, x, s3);
  dff_s f0 (n0, clk, rst, s0);        // reset state S0 = 1
  dff_r f1 (n1, clk, rst, s1);
  dff_r f2 (n2, clk, rst, s2);
  dff_r f3 (n3, clk, rst, s3);
  dff_r f4 (n4, clk, rst, s4);
  buf  g8 (z, s4);
endmodule

// ---- dataflow: binary code S0 = 000 ... S4 = 100, chain of ?: , register block ----
module det1101_df (input wire clk, rst, x, output wire z);
  localparam [2:0] S0 = 3'd0, S1 = 3'd1, S2 = 3'd2, S3 = 3'd3, S4 = 3'd4;
  reg  [2:0] st;
  wire [2:0] st_n = (st == S0) ? (x ? S1 : S0) :
                    (st == S1) ? (x ? S2 : S0) :
                    (st == S2) ? (x ? S2 : S3) :
                    (st == S3) ? (x ? S4 : S0) :
                    (st == S4) ? (x ? S2 : S0) : S0;
  always @(posedge clk or posedge rst)
    if (rst) st <= S0;
    else     st <= st_n;
  assign z = (st == S4);
endmodule

// ---- behavioral: state register block + next-state case block ----
module det1101_beh (input wire clk, rst, x, output reg z);
  localparam [2:0] S0 = 3'd0, S1 = 3'd1, S2 = 3'd2, S3 = 3'd3, S4 = 3'd4;
  reg [2:0] st, nx;
  always @(posedge clk or posedge rst)       // state register
    if (rst) st <= S0;
    else     st <= nx;
  always @(*) begin                          // next-state logic and Moore output
    nx = S0; z = 1'b0;
    case (st)
      S0: nx = x ? S1 : S0;
      S1: nx = x ? S2 : S0;
      S2: nx = x ? S2 : S3;
      S3: nx = x ? S4 : S0;
      S4: begin nx = x ? S2 : S0; z = 1'b1; end
      default: nx = S0;
    endcase
  end
endmodule
