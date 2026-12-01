// DSD HW5 Part C | Nguyen Trung Anh | ITITDK22137
// Example 7; manual clock; KEY3 displays 00022137.
module de2_top_ex07 #(
  parameter [31:0] STUDENT_ID = 32'h00022137
)(
  input CLOCK_50, input [3:0] KEY, input [17:0] SW,
  output [17:0] LEDR, output [8:0] LEDG,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);
wire clk;
clock_source #(.AUTO(0)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
wire og, od, ob;
three_st_gate  u_gate (.t(SW[1]), .i(SW[0]), .o(og));
three_st_dataflow  u_df (.t(SW[1]), .i(SW[0]), .o(od));
three_st_behav  u_bh (.t(SW[1]), .i(SW[0]), .o(ob));
assign LEDR = {17'b0, og};
assign LEDG = {clk, SW[1] | ((og == od) & (od == ob)), 1'b0, 1'b0, 1'b0, 1'b0, SW[1] ? 1'b0 : ob, SW[1] ? 1'b0 : od, ~SW[1]};
de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_display (
  .val({4'h0, 4'h0, 4'h0, 4'h0, 4'h0, 4'h0, 4'h0, 4'h0}), .on(8'h00), .show_id(~KEY[3]),
  .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
  .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
