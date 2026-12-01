`timescale 1ns/1ps
// F07 board wrapper directed testbench (small parameter values)
module tb_blink_modes_de2;
    reg clk = 0;
    reg [1:0] KEY = 2'b11;
    wire [0:0] LEDG;
    integer errors = 0;
    blink_modes_de2 #(.SLOW_T(8), .FAST_T(2)) dut (
        .CLOCK_50(clk), .KEY(KEY), .LEDG(LEDG)
    );
    always #10 clk = ~clk;
    task press_key1;
        begin
            @(negedge clk); KEY[1] = 0;
            repeat (8) @(negedge clk);
            KEY[1] = 1;
            repeat (8) @(negedge clk);
        end
    endtask
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0,tb_blink_modes_de2);
        @(negedge clk); KEY[0] = 0;
        repeat (3) @(negedge clk);
        KEY[0] = 1;
        repeat (4) @(negedge clk);
        if(dut.core.mode !== 2'd0) errors=errors+1;
        press_key1(); if(dut.core.mode !== 2'd1) errors=errors+1;
        press_key1(); if(dut.core.mode !== 2'd2) errors=errors+1;
        press_key1(); if(dut.core.mode !== 2'd3 || LEDG[0]!==1) errors=errors+1;
        press_key1(); if(dut.core.mode !== 2'd0 || LEDG[0]!==0) errors=errors+1;
        if(errors==0) $display("*** PASS board wrapper button press sequencing ***");
        else $display("*** FAIL board wrapper, errors=%0d ***",errors);
        $finish;
    end
endmodule
