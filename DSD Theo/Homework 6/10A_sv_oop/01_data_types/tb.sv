`timescale 1ns/1ps
// HW6 E01: sizes, signed overflow, enums, packed struct and strings.
module tb;
  typedef enum logic [1:0] {IDLE, READ, WRITE, DONE} state_t;
`ifdef SWAP_STRUCT
  typedef struct packed {logic [7:0] data; logic [3:0] opcode;} instr_t;
`else
  typedef struct packed {logic [3:0] opcode; logic [7:0] data;} instr_t;
`endif
  logic [3:0] l4;
  bit [3:0] b4;
  byte s8;
  byte unsigned u8;
  shortint s16;
  int s32;
  longint s64;
  state_t state;
  instr_t instr;
  string name;
  initial begin
    $display("E01 DATA TYPES");
    $display("widths: byte=%0d shortint=%0d int=%0d longint=%0d", $bits(s8), $bits(s16), $bits(s32), $bits(s64));
    s8 = 8'hff; u8 = 8'hff;
    $display("8'hFF: signed byte=%0d unsigned byte=%0d", s8, u8);
    s8 = 127; s8++;
    $display("byte 127 + 1 = %0d (signed wrap)", s8);
    l4 = 4'b1010; b4 = l4;
    $display("logic=%b bit=%b", l4, b4);
    state = IDLE;
    $display("enum initial=%s", state.name());
    repeat (4) begin state = state.next(); $display("enum next=%s", state.name()); end
    state = state.next();
    $display("enum fifth next=%s", state.name());
    instr.opcode = 4'ha;
    instr.data = 8'h3c;
    $display("struct opcode=%h data=%h packed=%03h bits=%0d", instr.opcode, instr.data, instr, $bits(instr));
    name = "systemverilog";
    $display("string length=%0d substring=%s uppercase=%s", name.len(), name.substr(0,5), name.toupper());
    $display("concatenated=%s", {name,"_tb"});
    $finish;
  end
endmodule
