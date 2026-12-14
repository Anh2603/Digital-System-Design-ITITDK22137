`timescale 1ns/1ps
module de2_top_core #(parameter LAB = 0, parameter INIT = "", parameter BLINK_DIV = 26,
                      parameter UART_CPB = 434)
 (input CLOCK_50, input [0:0] KEY, input [15:0] SW,
  output [17:0] LEDR, output [8:0] LEDG, output UART_TXD);
  // Asynchronous assertion from active-low KEY0, synchronous release.
  reg [1:0] reset_pipe = 2'b11;
  always @(posedge CLOCK_50 or negedge KEY[0])
    if (!KEY[0]) reset_pipe <= 2'b11;
    else reset_pipe <= {reset_pipe[0],1'b0};
  wire reset = reset_pipe[1];
  wire [15:0] led;
  wire irq;
  wire [31:0] instret;
  generate
    if (LAB == 0) begin : g_lab0
      lab0_demo #(.DIV(BLINK_DIV)) demo(CLOCK_50, SW, led);
      assign UART_TXD = 1'b1;
    end else if (LAB == 1) begin : g_lab1
      wire [31:0] a = {{28{SW[3]}}, SW[3:0]};
      wire [31:0] b = {{28{SW[7]}}, SW[7:4]};
      wire [31:0] y;
      alu calc(a, b, SW[11:8], y);
      assign led = {y == 32'b0, 7'b0, y[7:0]};
      assign UART_TXD = 1'b1;
    end else if (LAB == 7) begin : g_lab7
      soc_l7 #(.INIT(INIT)) soc(CLOCK_50,reset,SW,led,instret);
      assign UART_TXD = 1'b1;
    end else if (LAB == 8) begin : g_lab8
      soc_l8 #(.INIT(INIT)) soc(CLOCK_50,reset,SW,led,irq,instret);
      assign UART_TXD = 1'b1;
    end else if (LAB == 9) begin : g_lab9
      soc_l9 #(.INIT(INIT),.CPB(UART_CPB)) soc(CLOCK_50,reset,SW,led,UART_TXD,irq,instret);
    end else if (LAB == 13) begin : g_lab13
      soc_dma #(.INIT(INIT),.CPB(UART_CPB)) soc(CLOCK_50,reset,SW,led,UART_TXD,irq,instret);
    end else begin : g_complete
      soc_top #(.INIT(INIT),.CPB(UART_CPB)) soc(CLOCK_50,reset,SW,led,UART_TXD,irq,instret);
    end
  endgenerate
  assign LEDR = {2'b0,led};
  assign LEDG = 9'b0;
endmodule
