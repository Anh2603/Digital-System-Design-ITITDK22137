`timescale 1ns/1ps

module tb_mux4_wave;
    reg [3:0] d0 = 4'h1;
    reg [3:0] d1 = 4'h2;
    reg [3:0] d2 = 4'h4;
    reg [3:0] d3 = 4'h8;
    reg [1:0] s;
    wire [3:0] y;

    mux4 #(4) dut (d0, d1, d2, d3, s, y);

    initial begin
        $dumpfile("sim/mux4_wave.vcd");
        $dumpvars(0, tb_mux4_wave);
        s = 2'b00;

        #10 s = 2'b01;
        #10 s = 2'b10;
        #10 s = 2'b11;
        #10 $finish;
    end
endmodule
