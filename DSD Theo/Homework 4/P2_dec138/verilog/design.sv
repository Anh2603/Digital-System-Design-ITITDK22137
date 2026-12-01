`timescale 1ns/1ps
// Le Doan Minh Ngoc - ITITDK23023
// B2 - 74HC138 3-to-8 decoder, active-LOW outputs
//   EN = G1 . G2A' . G2B'   ;   Yi' = (EN . mi)'

// ---- structural: AND3 for EN (two inverters) + one 4-input NAND per output (Figure 5) ----
module dec138_str (input wire [2:0] a, input wire g1, g2a_n, g2b_n,
                   output wire [7:0] y_n);
  wire g2a, g2b, en, a2b, a1b, a0b;
  not i0 (g2a, g2a_n);
  not i1 (g2b, g2b_n);
  and e0 (en, g1, g2a, g2b);
  not i2 (a2b, a[2]);
  not i3 (a1b, a[1]);
  not i4 (a0b, a[0]);
  nand y0 (y_n[0], en, a2b,  a1b,  a0b);
  nand y1 (y_n[1], en, a2b,  a1b,  a[0]);
  nand y2 (y_n[2], en, a2b,  a[1], a0b);
  nand y3 (y_n[3], en, a2b,  a[1], a[0]);
  nand y4 (y_n[4], en, a[2], a1b,  a0b);
  nand y5 (y_n[5], en, a[2], a1b,  a[0]);
  nand y6 (y_n[6], en, a[2], a[1], a0b);
  nand y7 (y_n[7], en, a[2], a[1], a[0]);
endmodule

// ---- dataflow: shift operator ----
module dec138_df (input wire [2:0] a, input wire g1, g2a_n, g2b_n,
                  output wire [7:0] y_n);
  wire en = g1 & ~g2a_n & ~g2b_n;
  assign y_n = en ? ~(8'b1 << a) : 8'hFF;
endmodule

// ---- behavioral: always @(*) with case ----
module dec138_beh (input wire [2:0] a, input wire g1, g2a_n, g2b_n,
                   output reg [7:0] y_n);
  always @(*) begin
    y_n = 8'hFF;                              // default: all outputs inactive
    if (g1 && !g2a_n && !g2b_n) begin
      case (a)
        3'd0: y_n = 8'b1111_1110;
        3'd1: y_n = 8'b1111_1101;
        3'd2: y_n = 8'b1111_1011;
        3'd3: y_n = 8'b1111_0111;
        3'd4: y_n = 8'b1110_1111;
        3'd5: y_n = 8'b1101_1111;
        3'd6: y_n = 8'b1011_1111;
        default: y_n = 8'b0111_1111;          // 3'd7
      endcase
    end
  end
endmodule
