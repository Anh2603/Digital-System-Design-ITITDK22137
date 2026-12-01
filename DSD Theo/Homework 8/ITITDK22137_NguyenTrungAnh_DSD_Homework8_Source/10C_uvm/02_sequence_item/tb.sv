`timescale 1ns/1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

typedef enum bit [1:0] {ADD, SUB, AND_OP, OR_OP} op_t;

// Example 02: an object with constraint, UVM copy/clone/compare hooks.
class alu_item extends uvm_sequence_item;
  `uvm_object_utils(alu_item)

  rand bit [7:0] a, b;
  rand op_t op;
  bit [8:0] result;
  constraint c_sub { op == SUB -> a >= b; }

  function new(string name = "alu_item");
    super.new(name);
  endfunction

  function void do_copy(uvm_object rhs);
    alu_item r;
    if (!$cast(r, rhs)) `uvm_fatal("COPY", "wrong type")
    super.do_copy(rhs);
    a = r.a; b = r.b; op = r.op; result = r.result;
  endfunction

  function bit do_compare(uvm_object rhs, uvm_comparer comparer);
    alu_item r;
    if (!$cast(r, rhs)) return 0;
    return super.do_compare(rhs, comparer) &&
      a == r.a && b == r.b && op == r.op && result == r.result;
  endfunction

  function string convert2string();
    return $sformatf("%-6s a=%3d b=%3d result=%3d", op.name(), a, b, result);
  endfunction
endclass

class item_test extends uvm_test;
  `uvm_component_utils(item_test)

  function new(string name = "item_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    alu_item t1, t2;
    bit cmp_equal, cmp_changed;
    phase.raise_objection(this);
    t1 = alu_item::type_id::create("t1");
    repeat (3) begin
      if (!t1.randomize()) `uvm_error("ITEM", "randomization failed")
      `uvm_info("ITEM", t1.convert2string(), UVM_LOW)
    end
    if (!t1.randomize() with { op == SUB; a == 10; })
      `uvm_error("ITEM", "inline randomization failed")
    `uvm_info("ITEM", {"inline SUB a=10: ", t1.convert2string()}, UVM_LOW)
    if (!$cast(t2, t1.clone())) `uvm_fatal("ITEM", "clone cast failed")
    cmp_equal = t2.compare(t1);
    `uvm_info("ITEM", $sformatf("first compare = %0d (expected 1)", cmp_equal), UVM_LOW)
    t2.b++;
    cmp_changed = t2.compare(t1);
    `uvm_info("ITEM", $sformatf("second compare = %0d (expected 0)", cmp_changed), UVM_LOW)
    #1;
    phase.drop_objection(this);
  endtask
endclass

module tb;
  initial begin
    $timeformat(-9, 0, " ns", 0);
    run_test("item_test");
  end
endmodule
