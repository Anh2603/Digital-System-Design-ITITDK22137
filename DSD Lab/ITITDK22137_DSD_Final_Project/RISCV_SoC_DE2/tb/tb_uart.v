`timescale 1ns/1ps
// tb_uart.v  Lab Exercise 9: the UART transmitter alone. Three characters are written over the bus;
// the busy flag is polled like the driver does, and uart_monitor decodes the serial line.
module tb_uart;
  localparam CPB = 16;
  reg clk = 1, reset = 1, valid = 0; reg [3:0] addr = 0; reg [31:0] wdata = 0; reg [3:0] wstrb = 0;
  wire ready, txd; wire [31:0] rdata;
  uart_tx #(.CPB(CPB)) dut (clk, reset, valid, addr, wdata, wstrb, ready, rdata, txd);
  uart_monitor #(.CPB(CPB)) mon (txd);
  always #5 clk = ~clk;
  task bus(input [3:0] a, input [31:0] d, input wr, output [31:0] q);
    begin @(negedge clk); valid = 1; addr = a; wdata = d; wstrb = wr ? 4'h1 : 4'h0;
          @(posedge clk); while (!ready) @(posedge clk); q = rdata; #1 valid = 0; wstrb = 0; end
  endtask
  reg [31:0] q; integer polls, k, t0 = 0, t1 = 0, bitcycles;
  always @(negedge txd) if (t0 == 0) t0 = $time;          // first start bit
  always @(posedge txd) if (t0 != 0 && t1 == 0) t1 = $time; // end of the start bit ('O' has bit 0 = 1)
  reg [7:0] msg [0:2];
  initial begin
    $dumpfile("sim/tb_uart.vcd"); $dumpvars(0, tb_uart);
    msg[0] = "O"; msg[1] = "K"; msg[2] = "\n";
    #22 reset = 0;
    for (k = 0; k < 3; k = k + 1) begin
      polls = 0; q = 1;
      while (q[0]) begin bus(4'h4, 0, 0, q); polls = polls + 1; end     // wait while busy
      bus(4'h0, msg[k], 1, q);                                          // write TXDATA
    end
    q = 1; while (q[0]) bus(4'h4, 0, 0, q);
    #(CPB * 10 * 2);
    bitcycles = (t1 - t0) / 10;
    $display("start bit of 'O' (0x4F, bit 0 = 1): line low for %0d cycles = CPB", bitcycles);
    if (bitcycles == CPB) $display("PASS tb_uart"); else $display("FAIL tb_uart");
    $finish;
  end
endmodule
