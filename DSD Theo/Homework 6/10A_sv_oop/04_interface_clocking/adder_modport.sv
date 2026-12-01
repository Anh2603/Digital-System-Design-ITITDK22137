`timescale 1ns/1ps
// Optional answer for E04 Analysis Question 5:
// the interface's DUT modport is now the module's ONLY port.
module adder_reg_modport(add_if.DUT bus);
  always_ff @(posedge bus.clk or negedge bus.rst_n)
    if (!bus.rst_n) begin
      bus.sum <= '0;
      bus.out_valid <= 0;
    end else begin
      bus.out_valid <= bus.in_valid;
      if (bus.in_valid) bus.sum <= {1'b0,bus.a}+{1'b0,bus.b};
    end
endmodule
