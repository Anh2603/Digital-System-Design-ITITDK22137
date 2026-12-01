// DSD HW5 Part C | Nguyen Trung Anh | ITITDK22137
// Example 31; manual clock; KEY3 displays 00022137.
module de2_top_ex31 #(
  parameter [31:0] STUDENT_ID = 32'h00022137
)(
  input CLOCK_50, input [3:0] KEY, input [17:0] SW,
  output [17:0] LEDR, output [8:0] LEDG,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);
wire clk;
clock_source #(.AUTO(0)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
wire [2:0] og, od, ob;
wire [2:0] selected;
prio_enc_gate  u_gate (.sel(SW[7:0]), .code(og));
prio_enc_dataflow  u_df (.sel(SW[7:0]), .code(od));
prio_enc_behav  u_bh (.sel(SW[7:0]), .code(ob));
assign selected = (SW[17:16] == 2'b00) ? og : (SW[17:16] == 2'b01) ? od : ob;
assign LEDR = {15'b0, selected};
assign LEDG = {clk, (og == od) & (od == ob), 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, |SW[7:0]};
de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_display (
  .val({4'h0, 4'h0, 4'h0, 4'h0, 4'h0, 4'h0, 4'h0, {1'b0, selected}}), .on(8'h01), .show_id(~KEY[3]),
  .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
  .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
