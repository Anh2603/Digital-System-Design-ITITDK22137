`timescale 1ns/1ps
module tb_bcd #(parameter FAULTY=0);
    reg clk=0,reset=0; wire [3:0] q;
    integer i,expected;
    bcd_counter #(.LIMIT(FAULTY?4'd10:4'd9)) dut(clk,reset,q);
    always #5 clk=~clk;
    initial begin
        if ($test$plusargs("wave")) begin
            if (FAULTY) $dumpfile("i2_faulty.vcd");
            else $dumpfile("i2.vcd");
            $dumpvars(0,tb_bcd);
        end
    end
    initial begin
        #1 reset=1; #2 reset=0;
        for(i=0;i<20;i=i+1) begin
            @(posedge clk); #1; expected=(i+1)%10;
            if(q !== expected[3:0])
                $fatal(1,"Cycle %0d: expected %0d, got %0d",i+1,expected,q);
        end
        $display("PASS: BCD counter"); $finish;
    end
endmodule
