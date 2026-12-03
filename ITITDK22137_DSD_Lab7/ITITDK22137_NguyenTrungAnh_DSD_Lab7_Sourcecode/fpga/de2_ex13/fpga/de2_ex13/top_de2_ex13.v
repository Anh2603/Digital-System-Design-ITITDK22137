// DSD Lab 7 E13: five-stage pipelined MIPS on Terasic DE2 Cyclone II.
// SW9 = RUN, SW8 = upper 16 bits, SW7:5 = 3-bit display select,
// SW4:0 = register/memory address. KEY0 = reset; KEY1 = manual STEP.
// HEX3:HEX0 = selected 16-bit word; HEX4 = forwarding; HEX5 = selector.
// LEDR[9] = done, [8] = MemWrite, [7] = CPU clock;
// LEDR[3] = ForwardAD|ForwardBD, [2] = FlushD, [1] = FlushE, [0] = StallD.
module top_de2_ex13 (
  input CLOCK_50,
  input [1:0] KEY,
  input [17:0] SW,
  output [17:0] LEDR,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);
  wire [31:0] value;
  wire [7:0] hz;
  wire memwrite, done, cpuclock;
  wire [15:0] half = SW[8] ? value[31:16] : value[15:0];

  cpu_board #(.DIV(23), .DB(19), .MEMFILE("mipstest.hex")) board (
    .clk(CLOCK_50), .btn_reset(~KEY[0]), .btn_step(~KEY[1]),
    .run(SW[9]), .sel(SW[7:5]), .addr(SW[4:0]),
    .value(value), .hz(hz), .memwrite_led(memwrite),
    .done_led(done), .cpu_clk_led(cpuclock));

  hex7seg h0 (half[3:0],   HEX0);
  hex7seg h1 (half[7:4],   HEX1);
  hex7seg h2 (half[11:8],  HEX2);
  hex7seg h3 (half[15:12], HEX3);
  hex7seg h4 ({hz[4:3], hz[6:5]}, HEX4);
  hex7seg h5 ({1'b0,SW[7:5]}, HEX5);
  assign HEX6 = 7'b1111111;
  assign HEX7 = 7'b1111111;
  assign LEDR = {8'b0,done,memwrite,cpuclock,3'b0,hz[7],hz[2:0]};
endmodule
