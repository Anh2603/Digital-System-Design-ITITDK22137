// DSD HW5 Part C | Nguyen Trung Anh | ITITDK22137
// Example 25; manual clock; KEY3 displays 00022137.
module de2_top_ex25 #(
  parameter [31:0] STUDENT_ID = 32'h00022137
)(
  input CLOCK_50, input [3:0] KEY, input [17:0] SW,
  output [17:0] LEDR, output [8:0] LEDG,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);
wire clk;
clock_source #(.AUTO(0)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
wire [7:0] q;
sh_lr_behav  dut (.clk(clk), .si(SW[0]), .po(q), .left_right(SW[1]));
assign LEDR = {10'b0, q};
assign LEDG = {clk, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_display (
  .val({4'h0, 4'h0, 4'h0, 4'h0, 4'h0, 4'h0, q[7:4], q[3:0]}), .on(8'h03), .show_id(~KEY[3]),
  .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
  .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
