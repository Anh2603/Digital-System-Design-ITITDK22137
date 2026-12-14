`timescale 1ns/1ps
module tb_lock;
    reg clk=0,reset=1,confirm=0,key_event=0;
    reg [3:0] digit=0;
    reg raw=0; wire db_pulse; integer db_hits=0;
    debounce #(.N(3)) db(clk,reset,raw,db_pulse);
    always @(posedge clk)
        if(reset) db_hits<=0;
        else if(db_pulse) db_hits<=db_hits+1;
    wire opened,alarm; wire [1:0] errors; wire [2:0] count;
    lock_core dut(clk,reset,confirm,key_event,digit,
                  opened,alarm,errors,count);
    always #5 clk=~clk;
    task enter_digit;
        input [3:0] d;
        begin
            @(negedge clk); digit=d; confirm=1; key_event=1;
            @(negedge clk); confirm=0; key_event=0;
            @(posedge clk); #1;
        end
    endtask
    task enter_code;
        input [15:0] c;
        begin
            enter_digit(c[15:12]); enter_digit(c[11:8]);
            enter_digit(c[7:4]); enter_digit(c[3:0]);
        end
    endtask
    task reset_lock;
        begin
            @(negedge clk); reset=1;
            @(negedge clk); reset=0; #1;
        end
    endtask
    task check_state;
        input o,a; input [1:0] e; input [2:0] n;
        begin
            if(opened!==o || alarm!==a || errors!==e || count!==n)
                $fatal(1,"Lock mismatch: o=%b a=%b e=%d n=%d",
                       opened,alarm,errors,count);
        end
    endtask
    initial begin
        $dumpfile("lock.vcd"); $dumpvars(0,tb_lock);
        @(negedge clk); reset=0;
        enter_code(16'h2026); check_state(1,0,0,0); // correct
        @(negedge clk); key_event=1;
        @(negedge clk); key_event=0; check_state(0,0,0,0); // relock
        enter_code(16'h1234); check_state(0,0,1,0); // wrong 1
        enter_code(16'h0000); check_state(0,0,2,0); // wrong 2
        enter_code(16'h1111); check_state(0,1,3,0); // alarm
        enter_code(16'h2026); check_state(0,1,3,0); // stays alarm
        reset_lock; check_state(0,0,0,0);
        enter_digit(2); enter_digit(0); check_state(0,0,0,2);
        reset_lock; check_state(0,0,0,0); // reset during entry
        enter_digit(4'hA); check_state(0,0,0,0); // invalid digit
        enter_code(16'h1234); check_state(0,0,1,0);
        enter_code(16'h2026); check_state(1,0,0,0); // clear errors
        // Short bounce, sustained press, release, second press.
        @(negedge clk); raw=1; @(negedge clk); raw=0;
        repeat(6) @(negedge clk);
        if(db_hits!=0) $fatal(1,"Bounce produced a pulse");
        raw=1; repeat(8) @(negedge clk);
        if(db_hits!=1) $fatal(1,"First press");
        repeat(8) @(negedge clk);
        if(db_hits!=1) $fatal(1,"Held button retriggered");
        raw=0; repeat(8) @(negedge clk);
        raw=1; repeat(8) @(negedge clk);
        if(db_hits!=2) $fatal(1,"Second press");
        $display("PASS: lock and debounce tests"); $finish;
    end
endmodule
