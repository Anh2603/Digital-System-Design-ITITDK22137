// DSD HW5 Part C | Nguyen Trung Anh | ITITDK22137
// Example 28; manual clock; KEY3 displays 00022137.
module de2_top_ex28 #(
  parameter [31:0] STUDENT_ID = 32'h00022137
)(
  input CLOCK_50, input [3:0] KEY, input [17:0] SW,
  output [17:0] LEDR, output [8:0] LEDG,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);
wire clk;
clock_source #(.AUTO(0)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
wire [0:0] og, od, ob;
wire [0:0] selected;
mux3_latch_gate  u_gate (.a(SW[0]), .b(SW[1]), .c(SW[2]), .d(SW[3]), .s(SW[5:4]), .o(og));
mux3_latch_dataflow  u_df (.a(SW[0]), .b(SW[1]), .c(SW[2]), .d(SW[3]), .s(SW[5:4]), .o(od));
mux3_latch_behav  u_bh (.a(SW[0]), .b(SW[1]), .c(SW[2]), .d(SW[3]), .s(SW[5:4]), .o(ob));
assign selected = (SW[17:16] == 2'b00) ? og : (SW[17:16] == 2'b01) ? od : ob;
assign LEDR = {17'b0, selected};
assign LEDG = {clk, (og == od) & (od == ob), 1'b0, 1'b0, 1'b0, 1'b0, ob[0], od[0], og[0]};
de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_display (
  .val({4'h0, 4'h0, 4'h0, {2'b0, SW[17:16]}, 4'h0, 4'h0, 4'h0, {2'b0, SW[5:4]}}), .on(8'h11), .show_id(~KEY[3]),
  .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
  .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
