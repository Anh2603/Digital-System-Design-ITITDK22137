`timescale 1ns/1ps
module alu(alu_if.dut bus);
  import alu_types_pkg::*;
  always_ff @(posedge bus.clk or negedge bus.rst_n) begin
    if (!bus.rst_n) begin
      bus.valid_out <= 1'b0;
      bus.result <= 9'd0;
    end else begin
      bus.valid_out <= bus.valid_in;
      if (bus.valid_in) begin
        case (bus.op)
          ADD: begin
`ifdef BUG
            // Injected bug: ADD with a=255 returns b instead of a+b.
            if (bus.a == 8'hff)
              bus.result <= {1'b0, bus.b};
            else
              bus.result <= {1'b0, bus.a} + {1'b0, bus.b};
`else
            bus.result <= {1'b0, bus.a} + {1'b0, bus.b};
`endif
          end
          SUB: bus.result <= {1'b0, bus.a} - {1'b0, bus.b};
          AND_OP: bus.result <= {1'b0, (bus.a & bus.b)};
          OR_OP:  bus.result <= {1'b0, (bus.a | bus.b)};
          default: bus.result <= 9'd0;
        endcase
      end
    end
  end
endmodule
