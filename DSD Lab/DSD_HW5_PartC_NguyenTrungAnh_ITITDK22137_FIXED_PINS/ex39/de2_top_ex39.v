// DSD HW5 Part C | Nguyen Trung Anh | ITITDK22137
// Example 39; manual clock; KEY3 displays 00022137.
module de2_top_ex39 #(
  parameter [31:0] STUDENT_ID = 32'h00022137
)(
  input CLOCK_50, input [3:0] KEY, input [17:0] SW,
  output [17:0] LEDR, output [8:0] LEDG,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);
wire clk;
clock_source #(.AUTO(0)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
wire [35:0] product;
mult_p1_behav  dut (.clk(clk), .a({9'b0, SW[8:0]}), .b({9'b0, SW[17:9]}), .mult(product));
assign LEDR = {14'b0, product[35:32]};
assign LEDG = {clk, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_display (
  .val({product[31:28], product[27:24], product[23:20], product[19:16], product[15:12], product[11:8], product[7:4], product[3:0]}), .on(8'hFF), .show_id(~KEY[3]),
  .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
  .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
