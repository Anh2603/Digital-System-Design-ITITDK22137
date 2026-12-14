module top_de2(input CLOCK_50, input [0:0] KEY, input [15:0] SW,
 output [17:0] LEDR, output [8:0] LEDG, output UART_TXD);
 de2_top_core #(.LAB(10), .INIT("../firmware/lab10_accel.hex")) hw(CLOCK_50,KEY,SW,LEDR,LEDG,UART_TXD);
endmodule
