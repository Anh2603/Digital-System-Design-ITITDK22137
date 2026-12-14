`timescale 1ns/1ps
module tb_gcd6;
    reg clk=0,reset=0,start=0;
    reg [5:0] a,b; wire [5:0] gcd; wire done;
    integer i,j,expected,cycles;
    gcd6 dut(clk,reset,start,a,b,gcd,done);
    always #5 clk=~clk;
    function integer reference_gcd;
        input integer u,v;
        integer x,y,t;
        begin
            x=u; y=v;
            while(y!=0) begin t=x%y; x=y; y=t; end
            reference_gcd=x;
        end
    endfunction
    initial begin
        if ($test$plusargs("wave")) begin
            $dumpfile("j3.vcd");
            $dumpvars(0,tb_gcd6);
        end
    end
    initial begin
        #1 reset=1; #2 reset=0;
        for(i=0;i<=63;i=i+1)
            for(j=0;j<=63;j=j+1) begin
                @(negedge clk); a=i[5:0]; b=j[5:0]; start=1;
                @(negedge clk); start=0; cycles=0;
                while(!done && cycles<128) begin
                    @(posedge clk); #1; cycles=cycles+1;
                end
                expected=reference_gcd(i,j);
                if(!done || gcd !== expected[5:0])
                    $fatal(1,"GCD failed for %0d,%0d",i,j);
                @(posedge clk); #1;
            end
        $display("PASS: 4096 pairs (3969 positive)"); $finish;
    end
endmodule
