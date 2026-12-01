`timescale 1ns/1ps
module alu (input logic clk,rst_n,valid_in,
            input logic [7:0] a,b,
            input logic [1:0] op,
            output logic valid_out,
            output logic [8:0] result);
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin result<='0;valid_out<=0;end
    else begin
      valid_out<=valid_in;
      if(valid_in) begin
        case(op)
          2'd0: begin
`ifdef BUG
            result <= (a==8'd255) ? {1'b0,b} : ({1'b0,a}+{1'b0,b});
`else
            result <= {1'b0,a}+{1'b0,b};
`endif
          end
          2'd1: result <= {1'b0,a}-{1'b0,b};
          2'd2: result <= {1'b0,(a&b)};
          2'd3: result <= {1'b0,(a|b)};
        endcase
      end
    end
  end
endmodule
