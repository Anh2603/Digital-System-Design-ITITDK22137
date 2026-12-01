// DSD Homework 4B - F07 / DE2 Cyclone II board integration
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
// Target: Terasic DE2 (EP2C35F672C6), 50 MHz clock
// KEY[0] = reset (active LOW), KEY[1] = next mode (active LOW)
// LEDG[0] = LED mode output
//
// The DE2 keys are Schmitt-trigger debounced on the board. This wrapper
// synchronizes KEY[1] and makes ONE clock pulse for each button press.
// The lecture exercise's blink_modes FSM remains in blink_modes.v.
module blink_modes_de2 #(
    parameter integer SLOW_T = 25000000, // 1 Hz: toggle every 0.5 s
    parameter integer FAST_T = 5000000   // 5 Hz: toggle every 0.1 s
)(
    input wire CLOCK_50,
    input wire [1:0] KEY,
    output wire [0:0] LEDG
);
    wire reset = ~KEY[0];
    reg key1_meta;
    reg key1_sync;
    reg key1_prev;

    // Synchronize the active-low pushbutton into CLOCK_50 domain.
    always @(posedge CLOCK_50 or negedge KEY[0]) begin
        if (!KEY[0]) begin
            key1_meta <= 1'b1;
            key1_sync <= 1'b1;
            key1_prev <= 1'b1;
        end else begin
            key1_meta <= KEY[1];
            key1_sync <= key1_meta;
            key1_prev <= key1_sync;
        end
    end

    // Falling edge of the synchronized KEY[1] -> one-clock pulse.
    wire btn_step = key1_prev && !key1_sync;

    wire led_value;
    wire [1:0] mode_unused;
    blink_modes #(.SLOW_T(SLOW_T), .FAST_T(FAST_T)) core (
        .clk(CLOCK_50),
        .reset(reset),
        .btn(btn_step),
        .led(led_value),
        .mode(mode_unused)
    );

    assign LEDG[0] = led_value;
endmodule
