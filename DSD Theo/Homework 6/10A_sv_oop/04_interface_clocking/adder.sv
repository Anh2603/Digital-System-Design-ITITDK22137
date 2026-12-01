`timescale 1ns/1ps
module adder_reg (input logic clk,rst_n,in_valid,
                  input logic [7:0] a,b,
                  output logic [8:0] sum,
                  output logic out_valid);
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin sum <= '0; out_valid <= 0; end
    else begin
      out_valid <= in_valid;
      if (in_valid) sum <= {1'b0,a}+{1'b0,b};
    end
endmodule
// The header above uses explicit ports. The homework asks you to rewrite it
// as: module adder_reg(add_if.DUT bus); then replace ports by bus.<signal>.
