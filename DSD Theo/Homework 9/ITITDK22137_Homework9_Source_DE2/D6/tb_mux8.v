`timescale 1ns/1ps
module tb_mux8;
    reg [7:0] d; reg [2:0] s;
    wire y1,y2; integer i,j;
    mux8_case u1(d,s,y1); mux8_tree u2(d,s,y2);
    initial begin
        if ($test$plusargs("wave")) begin
            $dumpfile("d6.vcd");
            $dumpvars(0,tb_mux8);
        end
    end
    initial begin
        for(i=0;i<256;i=i+1)
            for(j=0;j<8;j=j+1) begin
                d=i[7:0]; s=j[2:0]; #1;
                if(y1 !== y2 || y1 !== d[s])
                    $fatal(1,"MUX mismatch: d=%h s=%0d",d,s);
            end
        $display("PASS: 2048 combinations");
        $finish;
    end
endmodule
