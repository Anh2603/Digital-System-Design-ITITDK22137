module lock_de2_top #(
    parameter [15:0] SECRET = 16'h2026,
    parameter integer BUTTON_STABLE_CYCLES = 500000,
    parameter [24:0] BLINK_HALF_CYCLES = 25'd25000000
)(
    input CLOCK_50,
    input [3:0] SW, KEY,
    input SW17,
    output [17:0] LEDR,
    output [8:0] LEDG,
    output [6:0] HEX0, HEX1, HEX2, HEX3,
    output [6:0] HEX4, HEX5, HEX6, HEX7
);
    localparam [6:0] BLANK = 7'b1111111, DASH = 7'b0111111;
    localparam [6:0] GLYPH_0 = 7'b1000000, GLYPH_P = 7'b0001100;
    localparam [6:0] GLYPH_E = 7'b0000110, GLYPH_N = 7'b0101011;
    localparam [24:0] BLINK_LAST = BLINK_HALF_CYCLES - 25'd1;

    reg [1:0] reset_sync = 2'b11;
    reg [3:0] digit_meta, digit_sync;
    wire reset = reset_sync[1];
    always @(posedge CLOCK_50) begin
        reset_sync <= {reset_sync[0], SW17};
        digit_meta <= SW;
        digit_sync <= digit_meta;
    end

    wire [3:0] key_pulse;
    genvar button;
    generate
        for (button=0; button<4; button=button+1) begin : buttons
            debounce #(.N(BUTTON_STABLE_CYCLES)) filter (
                .clk(CLOCK_50), .reset(reset), .raw(~KEY[button]),
                .pulse(key_pulse[button])
            );
        end
    endgenerate

    wire opened, alarm;
    wire [1:0] errors;
    wire [2:0] count;
    lock_core #(.SECRET(SECRET)) core (
        .clk(CLOCK_50), .reset(reset), .confirm(key_pulse[0]),
        .key_event(|key_pulse), .digit(digit_sync),
        .opened(opened), .alarm(alarm), .errors(errors), .count(count)
    );

    reg [24:0] blink_count;
    reg blink;
    always @(posedge CLOCK_50) begin
        if (reset || !alarm) begin
            blink_count <= 25'd0;
            blink <= 1'b1;
        end else if (blink_count == BLINK_LAST) begin
            blink_count <= 25'd0;
            blink <= ~blink;
        end else begin
            blink_count <= blink_count + 25'd1;
        end
    end

    function [6:0] error_glyph;
        input [1:0] value;
        begin
            case (value)
                2'd0: error_glyph = GLYPH_0;
                2'd1: error_glyph = 7'b1111001;
                2'd2: error_glyph = 7'b0100100;
                2'd3: error_glyph = 7'b0110000;
                default: error_glyph = BLANK;
            endcase
        end
    endfunction

    assign LEDR = alarm ? {18{blink}} : 18'd0;
    assign LEDG = alarm ? {9{blink}} : {8'd0, opened};
    assign HEX3 = opened ? GLYPH_0 : (count >= 3'd4 ? DASH : BLANK);
    assign HEX2 = opened ? GLYPH_P : (count >= 3'd3 ? DASH : BLANK);
    assign HEX1 = opened ? GLYPH_E : (count >= 3'd2 ? DASH : BLANK);
    assign HEX0 = opened ? GLYPH_N : (count != 3'd0 ? DASH : error_glyph(errors));
    assign {HEX7, HEX6, HEX5, HEX4} = {4{BLANK}};
endmodule
