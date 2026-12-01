
 // ============================================================================
 // DSD Lab 2 - Experiment 2: 4-bit ALU with status flags (Z, C, V, N)
 // Board: Altera DE2 - Cyclone II EP2C35F672C6
 // ============================================================================
 // op  | Operation | Y         | C                  | V
 // 000 | ADD       | A + B     | Carry out          | Signed overflow
 // 001 | SUB       | A - B     | 1 = No borrow      | Signed overflow
 // 010 | AND       | A & B     | 0                  | 0
 // 011 | OR        | A | B     | 0                  | 0
 // 100 | XOR       | A ^ B     | 0                  | 0
 // 101 | NOT       | ~A        | 0                  | 0
 // 110 | SHL       | A << 1    | A[3]               | 0
 // 111 | SHR       | A >> 1    | A[0]               | 0
 // Z = (Y == 0), N = Y[3]
 // ============================================================================

 module alu4 (
     input [3:0] a,
     input [3:0] b,
     input [2:0] op,
     output reg [3:0] y,
     output reg c,
     output reg v,
     output z,
     output n
 );

     reg [4:0] t;

     always @(*) begin

         // Default assignments prevent unintended latches
         t = 5'b00000;
         y = 4'b0000;
         c = 1'b0;
         v = 1'b0;

         case (op)

             // ADD: A + B
             3'b000: begin
                 t = {1'b0, a} + {1'b0, b};
                 y = t[3:0];
                 c = t[4];
                 v = (~(a[3] ^ b[3])) & (a[3] ^ y[3]);
             end

             // SUB: A - B
             3'b001: begin
                 t = {1'b0, a} + {1'b0, ~b} + 5'd1;
                 y = t[3:0];
                 c = t[4];
                 v = (a[3] ^ b[3]) & (a[3] ^ y[3]);
             end

             // AND
             3'b010: begin
                 y = a & b;
             end

             // OR
             3'b011: begin
                 y = a | b;
             end

             // XOR
             3'b100: begin
                 y = a ^ b;
             end

             // NOT A
             3'b101: begin
                 y = ~a;
             end

             // Shift left
             3'b110: begin
                 y = a << 1;
                 c = a[3];
             end

             // Shift right (logical)
             3'b111: begin
                 y = a >> 1;
                 c = a[0];
             end

             default: begin
                 y = 4'b0000;
             end

         endcase
     end

     // Zero flag
     assign z = (y == 4'b0000);

     // Negative flag
     assign n = y[3];

 endmodule

 // ---------------------------------------------------------------------------
 // Top-level module
 // A = SW[3:0], B = SW[7:4], op = SW[10:8]
 //
 // HEX6 = A, HEX4 = B, HEX2 = op, HEX0 = Y
 // HEX7, HEX5, HEX3, HEX1 are blank
 // LEDG[3:0] = {N, V, C, Z}
 // ---------------------------------------------------------------------------

 module lab2_ex2 (
     input CLOCK_50,
     input [3:0] KEY,
     input [17:0] SW,

     output [17:0] LEDR,
     output [7:0] LEDG,

     output [6:0] HEX0, HEX1, HEX2, HEX3,
     output [6:0] HEX4, HEX5, HEX6, HEX7
 );

     wire [3:0] a = SW[3:0];
     wire [3:0] b = SW[7:4];
     wire [3:0] y;
     wire [2:0] op = SW[10:8];

     wire c, v, z, n;

     // Instantiate the 4-bit ALU
     alu4 u_alu (
         .a(a),
         .b(b),
         .op(op),
         .y(y),
         .c(c),
         .v(v),
         .z(z),
         .n(n)
     );

     // Display input switches on red LEDs
     assign LEDR = {7'b0, SW[10:0]};

     // Status flags: LEDG3=N, LEDG2=V, LEDG1=C, LEDG0=Z
     assign LEDG = {4'b0000, n, v, c, z};

     // Display A, B, operation and result
     hex7seg h0 (.hex(y),          .seg(HEX0));
     hex7seg h2 (.hex({1'b0, op}), .seg(HEX2));
     hex7seg h4 (.hex(b),          .seg(HEX4));
     hex7seg h6 (.hex(a),          .seg(HEX6));

     // Turn off unused displays
     assign HEX1 = 7'h7F;
     assign HEX3 = 7'h7F;
     assign HEX5 = 7'h7F;
     assign HEX7 = 7'h7F;

 endmodule
