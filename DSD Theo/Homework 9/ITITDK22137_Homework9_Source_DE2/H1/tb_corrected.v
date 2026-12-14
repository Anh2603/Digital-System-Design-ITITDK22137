`timescale 1ns/1ps
module tb_corrected;
    reg clk=0,reset=0,sel=0;
    reg [7:0] a=8'hFF,b=8'h02;
    wire [7:0] y,q,sum;
    corrected dut(clk,reset,sel,a,b,y,q,sum);
    always #5 clk=~clk;
    initial begin
        if ($test$plusargs("wave")) begin
            $dumpfile("h1.vcd");
            $dumpvars(0,tb_corrected);
        end
    end
    initial begin
        #1 reset=1; #1;
        if(q!==8'h00 || y!==8'h02 || sum!==8'h01) $fatal(1,"H1");
        #1 reset=0; sel=1;
        @(posedge clk); #1;
        if(q!==8'h00 || y!==8'hFF) $fatal(1,"Wrap or mux");
        @(negedge clk); a=8'hA0; b=8'h12;
        @(posedge clk); #1;
        if(q!==8'hA1 || sum!==8'hB2 || y!==8'hA0) $fatal(1,"H1");
        #1 reset=1; #1;
        if(q!==8'h00) $fatal(1,"Reset");
        $display("PASS: corrected RTL"); $finish;
    end
endmodule
