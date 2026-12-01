// ---------- mult4.v ----------
`timescale 1ns/1ps
// DSD Homework 4B - F06
// Student: Nguyen Trung Anh | Student ID: ITITDK22137
// Separate controller, datapath and top-level multiplier wrapper.
module mult4_controller(input clk, reset, start, b0, last,
                        output load, add, shift, done);
  localparam [1:0] IDLE=0, ADD=1, SHIFT=2, DONE=3;
  reg [1:0] state, next_state;
  always @(posedge clk) begin
    if (reset) state <= IDLE;
    else state <= next_state;
  end
  always @* begin
    next_state = state;
    case (state)
      IDLE:  if (start) next_state = ADD;
      ADD:   next_state = SHIFT;
      SHIFT: next_state = last ? DONE : ADD;
      DONE:  next_state = IDLE;
      default: next_state = IDLE;
    endcase
  end
  assign load = (state == IDLE) && start;
  assign add = (state == ADD) && b0;
  assign shift = (state == SHIFT);
  assign done = (state == DONE);
endmodule

module mult4_datapath(input clk, reset, load, add, shift,
                      input [3:0] a, b,
                      output b0, last,
                      output [7:0] product);
  reg [7:0] ra, acc;
  reg [3:0] rb;
  reg [2:0] cnt;
  always @(posedge clk) begin
    if (reset) begin
      ra <= 0; rb <= 0; acc <= 0; cnt <= 0;
    end else if (load) begin
      ra <= {4'b0, a}; rb <= b; acc <= 0; cnt <= 0;
    end else begin
      if (add) acc <= acc + ra;
      if (shift) begin
        ra <= ra << 1;
        rb <= rb >> 1;
        cnt <= cnt + 1'b1;
      end
    end
  end
  assign b0 = rb[0];
  assign last = (cnt == 3);
  assign product = acc;
endmodule

module mult4(input clk, reset, start,
             input [3:0] a, b,
             output [7:0] product,
             output done);
  wire load, add, shift, b0, last;
  mult4_controller ctrl(.clk(clk), .reset(reset), .start(start),
                         .b0(b0), .last(last), .load(load),
                         .add(add), .shift(shift), .done(done));
  mult4_datapath dp(.clk(clk), .reset(reset),
                     .load(load), .add(add), .shift(shift),
                     .a(a), .b(b), .b0(b0), .last(last),
                     .product(product));
endmodule
