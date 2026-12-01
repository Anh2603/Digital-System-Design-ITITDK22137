// DSD HW5 Part C | Nguyen Trung Anh | ITITDK22137
// Example 54; manual clock; KEY3 displays 00022137.
module de2_top_ex54 #(
  parameter [31:0] STUDENT_ID = 32'h00022137
)(
  input CLOCK_50, input [3:0] KEY, input [17:0] SW,
  output [17:0] LEDR, output [8:0] LEDG,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);
wire clk;
clock_source #(.AUTO(0)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
wire [3:0] qa, qb;
dpram_fsr_behav  dut (.clk(clk), .we(SW[17]), .a(SW[4:0]), .dpra(SW[9:5]), .di(SW[13:10]), .spo(qa), .dpo(qb));
assign LEDR = {10'b0, qb, qa};
assign LEDG = {clk, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, SW[17]};
de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_display (
  .val({{3'b0, SW[4]}, SW[3:0], {3'b0, SW[9]}, SW[8:5], 4'h0, 4'h0, qb, qa}), .on(8'hF3), .show_id(~KEY[3]),
  .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
  .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
