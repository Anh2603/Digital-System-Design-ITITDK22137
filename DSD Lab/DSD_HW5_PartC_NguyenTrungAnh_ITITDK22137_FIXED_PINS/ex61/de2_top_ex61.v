// DSD HW5 Part C | Nguyen Trung Anh | ITITDK22137
// Example 61; manual clock; KEY3 displays 00022137.
module de2_top_ex61 #(
  parameter [31:0] STUDENT_ID = 32'h00022137
)(
  input CLOCK_50, input [3:0] KEY, input [17:0] SW,
  output [17:0] LEDR, output [8:0] LEDG,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);
wire clk;
clock_source #(.AUTO(0)) u_clk (.CLOCK_50(CLOCK_50), .key0_n(KEY[0]), .clk(clk));
wire [1:0] state;
wire outp;
wire [3:0] state_number = {2'b0, state} + 4'd1;
fsm3_behav_dbg  dut (.clk(clk), .reset(~KEY[1]), .x1(SW[0]), .outp(outp), .state_dbg(state));
assign LEDR = {16'b0, state};
assign LEDG = {clk, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, outp};
de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_display (
  .val({4'h0, 4'h0, 4'h0, 4'h0, 4'h0, 4'h0, 4'h0, state_number}), .on(8'h01), .show_id(~KEY[3]),
  .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
  .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7));
endmodule

// Behavioral copy with a synthesizable debug output.
module fsm3_behav_dbg (input clk, input reset, input x1, output reg outp, output [1:0] state_dbg);
  reg [1:0] state;
  reg [1:0] next_state;
  parameter s1 = 2'b00; parameter s2 = 2'b01;
  parameter s3 = 2'b10; parameter s4 = 2'b11;
  // process 1: state register
  always @(posedge clk or posedge reset)
  begin
    if (reset)
      state <= s1;
    else
      state <= next_state;
  end
  // process 2: next-state logic
  always @(state or x1)
  begin
    case (state)
      s1: if (x1 == 1'b1)
            next_state = s2;
          else
            next_state = s3;
      s2: next_state = s4;
      s3: next_state = s4;
      s4: next_state = s1;
    endcase
  end
  // process 3: output logic (ADDED - missing in the course template)
  always @(state)
  begin
    case (state)
      s1: outp = 1'b1;
      s2: outp = 1'b1;
      s3: outp = 1'b0;
      s4: outp = 1'b0;
    endcase
  end
assign state_dbg = state;
endmodule
