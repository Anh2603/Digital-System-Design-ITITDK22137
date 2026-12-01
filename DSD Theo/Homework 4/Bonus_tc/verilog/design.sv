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
// Bonus - Mealy serial two's complementer (LSB first)
//   state q: 0 = A (no 1 seen yet, copy x), 1 = B (invert x)
//   z = x ^ q ;  q_next = q | x ;  rst (async) -> A

// ---- structural: one dff_r + XOR + OR ----
module tc_str (input wire clk, rst, x, output wire z);
  wire q, qn;
  xor g1 (z, x, q);
  or  g2 (qn, q, x);
  dff_r f0 (qn, clk, rst, q);
endmodule

// ---- dataflow ----
module tc_df (input wire clk, rst, x, output wire z);
  reg  q;
  wire q_next = q | x;
  always @(posedge clk or posedge rst)
    if (rst) q <= 1'b0;
    else     q <= q_next;
  assign z = x ^ q;
endmodule

// ---- behavioral: two states A / B with a case ----
module tc_beh (input wire clk, rst, x, output reg z);
  localparam A = 1'b0, B = 1'b1;
  reg st, nx;
  always @(posedge clk or posedge rst)
    if (rst) st <= A;
    else     st <= nx;
  always @(*) begin
    nx = A; z = 1'b0;
    case (st)
      A: begin z = x;  nx = x ? B : A; end     // copy up to and including the first 1
      B: begin z = ~x; nx = B;         end     // invert everything after it
    endcase
  end
endmodule
