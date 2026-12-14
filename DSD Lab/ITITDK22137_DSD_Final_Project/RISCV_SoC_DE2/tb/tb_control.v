`timescale 1ns/1ps
// tb_control.v  Lab Exercise 4: drives one instruction class at a time into the control FSM and checks
// the state sequence, the number of cycles and the control signals in EXECUTE (Table 4.2)
module tb_control;
  reg clk = 1, reset = 1; reg [6:0] opcode = 7'b0010011; reg [2:0] f3 = 0; reg f7b5 = 0, taken = 0;
  reg mem_ready = 0;
  wire [2:0] state, wd_sel; wire [1:0] pc_sel; wire [3:0] alu_op;
  wire mem_valid, mem_fetch, mem_write, ir_we, ab_we, maddr_we, mdr_we, reg_we, pc_we, alu_bsel;
  control dut (clk, reset, opcode, f3, f7b5, taken, mem_ready, state, mem_valid, mem_fetch, mem_write,
               ir_we, ab_we, maddr_we, mdr_we, reg_we, wd_sel, pc_we, pc_sel, alu_bsel, alu_op);
  always #5 clk = ~clk;
  always @(posedge clk) mem_ready <= mem_valid & ~mem_ready;     // memory model: one wait state
  integer errors = 0, cyc; reg left;
  reg [8*24:1] seq; reg [2:0] ex_wd; reg [1:0] ex_pc; reg [3:0] ex_op; reg ex_rw, ex_bs;
  function [7:0] letter(input [2:0] s);
    case (s) 0: letter = "F"; 1: letter = "D"; 2: letter = "E"; 3: letter = "M"; 4: letter = "W"; default: letter = "?"; endcase
  endfunction
  // run one instruction from FETCH back to FETCH; record the sequence and the EXECUTE controls
  task run(input [8*8:1] name, input [6:0] opc, input [2:0] f, input b5, input tk,
           input integer ecyc, input [2:0] ewd, input [1:0] epc, input [3:0] eop, input erw);
    begin
      opcode = opc; f3 = f; f7b5 = b5; taken = tk; seq = ""; cyc = 0; left = 0;
      while (!(left && state == 0)) begin            // from the first FETCH cycle to the next FETCH
        seq = {seq, letter(state)}; cyc = cyc + 1;
        if (state != 0) left = 1;
        if (state == 2) begin ex_wd = wd_sel; ex_pc = pc_sel; ex_op = alu_op; ex_rw = reg_we; ex_bs = alu_bsel; end
        @(negedge clk);
      end
      if (cyc !== ecyc || (ecyc < 7 && ex_wd !== ewd && erw) || ex_pc !== epc || ex_op !== eop || ex_rw !== erw) begin
        errors = errors + 1; $display("MISMATCH %0s", name);
      end
      $display("%-8s %-8s %0d cycles  reg_we=%b wd_sel=%0d pc_sel=%0d alu_op=%b alu_bsel=%b", name, seq, cyc, ex_rw, ex_wd, ex_pc, ex_op, ex_bs);
    end
  endtask
  initial begin
    $dumpfile("sim/tb_control.vcd"); $dumpvars(0, tb_control);
    #22 reset = 0; @(negedge clk);
    $display("instr    states   cycles  controls in EXECUTE");
    //   name       opcode       f3     b5 taken cycles wd pc alu_op  reg_we
    run("add",     7'b0110011, 3'b000, 0, 0, 4, 0, 0, 4'b0000, 1);
    run("sub",     7'b0110011, 3'b000, 1, 0, 4, 0, 0, 4'b1000, 1);
    run("addi",    7'b0010011, 3'b000, 1, 0, 4, 0, 0, 4'b0000, 1);   // imm bit 30 set: must still add
    run("srai",    7'b0010011, 3'b101, 1, 0, 4, 0, 0, 4'b1101, 1);
    run("lui",     7'b0110111, 3'b000, 0, 0, 4, 1, 0, 4'b0000, 1);
    run("auipc",   7'b0010111, 3'b000, 0, 0, 4, 2, 0, 4'b0000, 1);
    run("jal",     7'b1101111, 3'b000, 0, 0, 4, 3, 1, 4'b0000, 1);
    run("jalr",    7'b1100111, 3'b000, 0, 0, 4, 3, 2, 4'b0000, 1);
    run("beq T",   7'b1100011, 3'b000, 0, 1, 4, 0, 1, 4'b0000, 0);
    run("beq NT",  7'b1100011, 3'b000, 0, 0, 4, 0, 0, 4'b0000, 0);
    run("lw",      7'b0000011, 3'b010, 0, 0, 7, 0, 0, 4'b0010, 0);
    run("sw",      7'b0100011, 3'b010, 0, 0, 6, 0, 0, 4'b0010, 0);
    $display("errors: %0d", errors);
    if (errors == 0) $display("PASS tb_control"); else $display("FAIL tb_control");
    $finish;
  end
endmodule
