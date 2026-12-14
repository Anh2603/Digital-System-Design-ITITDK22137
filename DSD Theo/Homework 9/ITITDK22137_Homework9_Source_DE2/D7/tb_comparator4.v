`timescale 1ns/1ps
module tb_comparator4;
    reg [3:0] a,b; wire eq,gt,lt;
    integer i,j;
    comparator4 dut(a,b,eq,gt,lt);
    initial begin
        if ($test$plusargs("wave")) begin
            $dumpfile("d7.vcd");
            $dumpvars(0,tb_comparator4);
        end
    end
    initial begin
        for(i=0;i<16;i=i+1)
            for(j=0;j<16;j=j+1) begin
                a=i[3:0]; b=j[3:0]; #1;
                if(eq !== (i==j) || gt !== (i>j) || lt !== (i<j))
                    $fatal(1,"Comparator mismatch: %0d,%0d",i,j);
            end
        $display("PASS: 256 input pairs"); $finish;
    end
endmodule
