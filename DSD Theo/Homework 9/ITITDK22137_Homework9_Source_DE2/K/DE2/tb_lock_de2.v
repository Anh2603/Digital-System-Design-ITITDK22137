`timescale 1ns/1ps
module tb_lock_de2;
    reg CLOCK_50 = 0;
    reg [3:0] SW = 0, KEY = 4'hf;
    reg SW17 = 1;
    wire [17:0] LEDR;
    wire [8:0] LEDG;
    wire [6:0] HEX0, HEX1, HEX2, HEX3;
    wire [6:0] HEX4, HEX5, HEX6, HEX7;
    integer i;
    reg seen_lit, seen_dark;

    lock_de2_top #(.BUTTON_STABLE_CYCLES(3), .BLINK_HALF_CYCLES(4)) dut (
        .CLOCK_50(CLOCK_50), .SW(SW), .KEY(KEY), .SW17(SW17),
        .LEDR(LEDR), .LEDG(LEDG), .HEX0(HEX0), .HEX1(HEX1),
        .HEX2(HEX2), .HEX3(HEX3), .HEX4(HEX4), .HEX5(HEX5),
        .HEX6(HEX6), .HEX7(HEX7)
    );
    always #10 CLOCK_50 = ~CLOCK_50;

    task enter_digit;
        input [3:0] digit;
        begin
            @(negedge CLOCK_50);
            SW = digit;
            repeat (4) @(negedge CLOCK_50);
            KEY[0] = 0;
            repeat (10) @(negedge CLOCK_50);
            KEY[0] = 1;
            repeat (8) @(negedge CLOCK_50);
        end
    endtask

    task enter_code;
        input [15:0] digits;
        begin
            enter_digit(digits[15:12]);
            enter_digit(digits[11:8]);
            enter_digit(digits[7:4]);
            enter_digit(digits[3:0]);
        end
    endtask

    initial begin
        repeat (6) @(negedge CLOCK_50);
        SW17 = 0;
        repeat (6) @(negedge CLOCK_50);
        if (LEDG !== 0 || LEDR !== 0 || HEX0 !== 7'b1000000)
            $fatal(1, "Incorrect reset display or LEDs");
        enter_digit(2);
        if ({HEX1, HEX0} !== {7'b1111111,7'b0111111})
            $fatal(1, "Exactly one dash expected after a held press");
        enter_digit(0);
        enter_digit(2);
        enter_digit(6);
        if (LEDG !== 9'b1 || LEDR !== 0 ||
            {HEX3,HEX2,HEX1,HEX0} !== {7'b1000000,7'b0001100,7'b0000110,7'b0101011})
            $fatal(1, "Correct code should display 0PEn and light LEDG0");
        if ({HEX7,HEX6,HEX5,HEX4} !== {28{1'b1}})
            $fatal(1, "Unused displays should stay blank");
        KEY[2] = 0;
        repeat (10) @(negedge CLOCK_50);
        KEY[2] = 1;
        repeat (8) @(negedge CLOCK_50);
        if (LEDG !== 0 || HEX0 !== 7'b1000000)
            $fatal(1, "KEY2 should relock and clear OPEN display");
        enter_code(16'h0000);
        if (HEX0 !== 7'b1111001) $fatal(1, "Error count should display 1");
        enter_code(16'h0000);
        if (HEX0 !== 7'b0100100) $fatal(1, "Error count should display 2");
        enter_code(16'h0000);
        if (HEX0 !== 7'b0110000) $fatal(1, "Error count should display 3");
        seen_lit = 0;
        seen_dark = 0;
        for (i=0; i<12; i=i+1) begin
            @(negedge CLOCK_50);
            case ({LEDR,LEDG})
                {27{1'b1}}: seen_lit = 1;
                27'd0: seen_dark = 1;
                default: $fatal(1, "Alarm LEDs must switch in unison");
            endcase
        end
        if (!seen_lit || !seen_dark) $fatal(1, "Alarm did not blink");
        SW17 = 1;
        repeat (6) @(negedge CLOCK_50);
        SW17 = 0;
        repeat (6) @(negedge CLOCK_50);
        if (LEDG !== 0 || LEDR !== 0 || HEX0 !== 7'b1000000)
            $fatal(1, "SW17 should clear the alarm");
        $display("PASS: DE2 keys, HEX display, relock, alarm blink and reset");
        $finish;
    end
endmodule
