`timescale 1ns/1ps
module counter #(parameter int W=4)(
  input logic clk, rst_n, en, up,
  output logic [W-1:0] count,
  output logic at_max
);
  logic [W-1:0] next_count;
  always_comb begin
    next_count=count;
    unique case ({en,up})
      2'b10: next_count=count-1'b1;
      2'b11: next_count=count+1'b1;
      default: next_count=count;
    endcase
  end
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) count <= '0;
    else count <= next_count;
  assign at_max=(count=='1);
endmodule
