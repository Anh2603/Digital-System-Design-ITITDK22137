// DSD HW5 Part C | Nguyen Trung Anh | ITITDK22137
// Example 8; manual clock; KEY3 displays 00022137.
module de2_top_ex08 #(
  parameter [31:0] STUDENT_ID = 32'h00022137
)(
  input CLOCK_50, input [3:0] KEY, input [17:0] SW,
  output [17:0] LEDR, output [8:0] LEDG,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);
wire clk;
clock_source #(.AUTO(0)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
wire ena = ~SW[1];
wire enb = ~SW[3];
wire contention = ena & enb & (SW[0] ^ SW[2]);
wire ta_safe = SW[1] | contention;
wire tb_safe = SW[3] | contention;
wire ag, ad, ab, bg, bd, bb;
three_st2_gate  a_gate (.t(ta_safe), .i(SW[0]), .o(ag));
three_st2_gate  b_gate (.t(tb_safe), .i(SW[2]), .o(bg));
three_st2_dataflow  a_dataflow (.t(ta_safe), .i(SW[0]), .o(ad));
three_st2_dataflow  b_dataflow (.t(tb_safe), .i(SW[2]), .o(bd));
three_st2_behav  a_behav (.t(ta_safe), .i(SW[0]), .o(ab));
three_st2_behav  b_behav (.t(tb_safe), .i(SW[2]), .o(bb));
wire vg = ena ? ag : bg;
wire vd = ena ? ad : bd;
wire vb = ena ? ab : bb;
wire any_enabled = (ena | enb) & ~contention;
wire bus_pin = any_enabled ? vg : 1'bz;
assign LEDR = {contention, 16'b0, bus_pin};
assign LEDG = {clk, ~any_enabled | ((vg == vd) & (vd == vb)), 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, enb, ena};
de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_display (
  .val({4'h0, 4'h0, 4'h0, 4'h0, 4'h0, 4'h0, 4'h0, 4'h0}), .on(8'h00), .show_id(~KEY[3]),
  .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
  .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
