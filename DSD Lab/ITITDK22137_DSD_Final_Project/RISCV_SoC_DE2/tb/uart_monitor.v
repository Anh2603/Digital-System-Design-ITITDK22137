`timescale 1ns/1ps
// uart_monitor.v  testbench helper: receives the UART line like a PC terminal and prints the characters
// CPB = clock cycles per bit, TCLK = clock period in ns
module uart_monitor #(parameter CPB = 16, parameter TCLK = 10) (input txd);
  integer i; reg [7:0] c;
  initial forever begin
    @(negedge txd);                         // start bit begins
    #(CPB * TCLK / 2);                      // middle of the start bit
    for (i = 0; i < 8; i = i + 1) begin #(CPB * TCLK); c[i] = txd; end
    #(CPB * TCLK);                          // stop bit
    $write("%c", c);
  end
endmodule
