`timescale 1ns/1ps
module tb_detect1010;
    reg clk=0,reset=0,x=0;
    wire moore_y,mealy_y;
    reg [3:0] history=0; reg expected;
    integer i,hits=0,seed=22137;
    moore1010 u1(clk,reset,x,moore_y);
    mealy1010 u2(clk,reset,x,mealy_y);
    always #5 clk=~clk;
    task send_bit;
        input bit_in;
        begin
            @(negedge clk); x=bit_in;
            history={history[2:0],x}; expected=(history==4'b1010);
            #1;
            if(mealy_y !== expected) $fatal(1,"Mealy mismatch");
            @(posedge clk); #1;
            if(moore_y !== expected) $fatal(1,"Moore mismatch");
            if(expected) hits=hits+1;
        end
    endtask
    initial begin
        if ($test$plusargs("wave")) begin
            $dumpfile("f2.vcd");
            $dumpvars(0,tb_detect1010);
        end
    end
    initial begin
        #1 reset=1; #2 reset=0;
        send_bit(1); send_bit(0); send_bit(1);
        send_bit(0); send_bit(1); send_bit(0);
        if(hits!=2) $fatal(1,"Overlap mismatch");
        for(i=0;i<400;i=i+1) send_bit(($random(seed) & 1)!=0);
        $display("PASS: 406 bits, %0d detections",hits);
        $finish;
    end
endmodule
