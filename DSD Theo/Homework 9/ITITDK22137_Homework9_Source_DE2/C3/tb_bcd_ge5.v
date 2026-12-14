`timescale 1ns/1ps
module tb_bcd_ge5;
    reg [3:0] d;
    wire y;
    integer i;
    bcd_ge5 dut(d, y);
    initial begin
        if ($test$plusargs("wave")) begin
            $dumpfile("c3.vcd");
            $dumpvars(0,tb_bcd_ge5);
        end
    end
    initial begin
        for (i=0; i<10; i=i+1) begin
            d = i[3:0]; #1;
            if (y !== (i >= 5))
                $fatal(1, "Mismatch: digit=%0d", i);
        end
        $display("PASS: 10 BCD inputs");
        $finish;
    end
endmodule
