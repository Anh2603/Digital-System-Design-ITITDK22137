// DSD HW5 Part C | Nguyen Trung Anh | ITITDK22137
// Example 45; manual clock; KEY3 displays 00022137.
module de2_top_ex45 #(
  parameter [31:0] STUDENT_ID = 32'h00022137
)(
  input CLOCK_50, input [3:0] KEY, input [17:0] SW,
  output [17:0] LEDR, output [8:0] LEDG,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);
wire clk;
clock_source #(.AUTO(0)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
wire [7:0] og, od, ob;
wire [7:0] selected;
rshare_gate  u_gate (.a({2'b0, SW[5:0]}), .b({2'b0, SW[11:6]}), .c({2'b0, SW[17:12]}), .oper(~KEY[2]), .res(og));
rshare_dataflow  u_df (.a({2'b0, SW[5:0]}), .b({2'b0, SW[11:6]}), .c({2'b0, SW[17:12]}), .oper(~KEY[2]), .res(od));
rshare_behav  u_bh (.a({2'b0, SW[5:0]}), .b({2'b0, SW[11:6]}), .c({2'b0, SW[17:12]}), .oper(~KEY[2]), .res(ob));
assign selected = ob;
assign LEDR = {10'b0, selected};
assign LEDG = {clk, (og == od) & (od == ob), 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0};
de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_display (
  .val({4'h0, 4'h0, 4'h0, 4'h0, 4'h0, 4'h0, selected[7:4], selected[3:0]}), .on(8'h03), .show_id(~KEY[3]),
  .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
  .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule
