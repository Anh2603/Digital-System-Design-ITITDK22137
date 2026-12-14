`timescale 1ns/1ps
module tb_traffic;
    reg clk=0,reset=0,TA=0,TB=0;
    wire [1:0] LA,LB;
    integer i;
    traffic_min3 dut(clk,reset,TA,TB,LA,LB);
    always #5 clk=~clk;
    task check_lights;
        input [1:0] a,b;
        begin
            if(LA !== a || LB !== b) $fatal(1,"Light mismatch");
        end
    endtask
    initial begin
        if ($test$plusargs("extend_green"))
            $dumpfile("traffic_extended.vcd");
        else
            $dumpfile("traffic.vcd");
        $dumpvars(0,tb_traffic);
        #1 reset=1; #1; check_lights(2'b10,2'b00);
        #1 reset=0;
        for(i=0;i<2;i=i+1) begin
            @(posedge clk); #1; check_lights(2'b10,2'b00);
        end
        @(posedge clk); #1; check_lights(2'b01,2'b00);
        @(posedge clk); #1; check_lights(2'b00,2'b10);
        @(posedge clk); #1; check_lights(2'b00,2'b01);
        @(posedge clk); #1; check_lights(2'b10,2'b00);
        repeat(2) begin
            @(posedge clk); #1; check_lights(2'b10,2'b00);
        end
        @(posedge clk); #1; check_lights(2'b01,2'b00);
        if (!$test$plusargs("extend_green")) begin
            $display("PASS: three A-green intervals with TA=0 throughout");
            $finish;
        end
        // Additional run: a traffic request extends A-green.
        @(negedge clk); TA=1;
        repeat(3) @(posedge clk); #1; check_lights(2'b10,2'b00);
        repeat(4) begin
            @(posedge clk); #1; check_lights(2'b10,2'b00);
        end
        @(negedge clk); TA=0;
        @(posedge clk); #1; check_lights(2'b01,2'b00);
        $display("PASS: minimum and extended A-green"); $finish;
    end
endmodule
