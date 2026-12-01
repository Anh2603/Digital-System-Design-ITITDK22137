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
// B5 - 4-bit LFSR with load and enable  (x^4 + x^3 + 1)
//   rst (async): q = 0001 ; else on rising clk: load -> q = d ; en -> q = {q[2:0], q[3]^q[2]} ; else hold

// ---- gate-level 2:1 multiplexer (s = 0 -> a, s = 1 -> b) ----
module mux2_g (input wire a, b, s, output wire y);
  wire sn, t1, t2;
  not g1 (sn, s);
  and g2 (t1, a, sn);
  and g3 (t2, b, s);
  or  g4 (y, t1, t2);
endmodule

// ---- structural: xor + two 2:1 muxes per bit + flip-flops (dff_s for q0, dff_r for q1..q3) ----
module lfsr4_str (input wire clk, rst, load, en, input wire [3:0] d, output wire [3:0] q);
  wire fb;
  wire [3:0] t, n;
  xor gx (fb, q[3], q[2]);                       // feedback into q0
  // bit 0: shift input = fb
  mux2_g m10 (q[0], fb,   en,   t[0]);
  mux2_g m20 (t[0], d[0], load, n[0]);
  dff_s  f0  (n[0], clk, rst, q[0]);             // resets to 1
  // bit 1: shift input = q0
  mux2_g m11 (q[1], q[0], en,   t[1]);
  mux2_g m21 (t[1], d[1], load, n[1]);
  dff_r  f1  (n[1], clk, rst, q[1]);
  // bit 2: shift input = q1
  mux2_g m12 (q[2], q[1], en,   t[2]);
  mux2_g m22 (t[2], d[2], load, n[2]);
  dff_r  f2  (n[2], clk, rst, q[2]);
  // bit 3: shift input = q2
  mux2_g m13 (q[3], q[2], en,   t[3]);
  mux2_g m23 (t[3], d[3], load, n[3]);
  dff_r  f3  (n[3], clk, rst, q[3]);
endmodule

// ---- dataflow: q_next with ?: and one register block that only copies q_next ----
module lfsr4_df (input wire clk, rst, load, en, input wire [3:0] d, output wire [3:0] q);
  reg  [3:0] q_r;
  wire [3:0] q_next = load ? d :
                      en   ? {q_r[2:0], q_r[3] ^ q_r[2]} : q_r;
  always @(posedge clk or posedge rst)
    if (rst) q_r <= 4'b0001;
    else     q_r <= q_next;
  assign q = q_r;
endmodule

// ---- behavioral: one clocked always block with if ... else if ----
module lfsr4_beh (input wire clk, rst, load, en, input wire [3:0] d, output reg [3:0] q);
  always @(posedge clk or posedge rst) begin
    if (rst)       q <= 4'b0001;
    else if (load) q <= d;
    else if (en)   q <= {q[2:0], q[3] ^ q[2]};
    // else hold
  end
endmodule
