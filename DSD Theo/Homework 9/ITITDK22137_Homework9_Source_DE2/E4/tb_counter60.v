`timescale 1ns/1ps
module tb_counter60;
    reg clk=0,reset=0,en=0;
    wire [5:0] q; wire carry;
    integer i,expected;
    counter60 dut(clk,reset,en,q,carry);
    always #5 clk=~clk;
    initial begin
        if ($test$plusargs("wave")) begin
            $dumpfile("e4.vcd");
            $dumpvars(0,tb_counter60);
        end
    end
    initial begin
        #1 reset=1; #2 reset=0;
        @(negedge clk); en=1;
        for(i=0;i<120;i=i+1) begin
            @(posedge clk); #1;
            expected=(i+1)%60;
            if(q !== expected[5:0] || carry !== (expected==59))
                $fatal(1,"Counter mismatch at step %0d",i+1);
        end
        // Check hold when disabled, including terminal count.
        for(i=0;i<59;i=i+1) begin @(posedge clk); #1; end
        @(negedge clk); en=0; #1;
        if(q !== 6'd59 || carry !== 1'b0) $fatal(1,"Carry gating");
        repeat(3) begin
            @(posedge clk); #1;
            if(q !== 6'd59 || carry !== 1'b0) $fatal(1,"Hold");
        end
        @(negedge clk); en=1; #1;
        if(carry !== 1'b1) $fatal(1,"Carry re-enable");
        @(posedge clk); #1;
        if(q !== 6'd0 || carry !== 1'b0) $fatal(1,"Wrap");
        @(posedge clk); #1; #1 reset=1; #1;
        if(q !== 6'd0) $fatal(1,"Async reset mismatch");
        $display("PASS: two periods, hold, carry and reset");
        $finish;
    end
endmodule
