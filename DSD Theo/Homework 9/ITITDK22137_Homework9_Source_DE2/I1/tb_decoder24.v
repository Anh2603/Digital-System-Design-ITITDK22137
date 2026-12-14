`timescale 1ns/1ps
module tb_decoder24;
    reg en; reg [1:0] a; wire [3:0] y;
    reg [6:0] vectors[0:7]; reg [3:0] expected;
    integer i;
    decoder24 dut(en,a,y);
    initial begin
        if ($test$plusargs("wave")) begin
            $dumpfile("i1.vcd");
            $dumpvars(0,tb_decoder24);
        end
    end
    initial begin
        $readmemb("decoder.tv",vectors);
        for(i=0;i<8;i=i+1) begin
            {en,a,expected}=vectors[i]; #1;
            if(y !== expected) $fatal(1,"Vector %0d failed",i);
        end
        $display("PASS: 8 decoder vectors"); $finish;
    end
endmodule
