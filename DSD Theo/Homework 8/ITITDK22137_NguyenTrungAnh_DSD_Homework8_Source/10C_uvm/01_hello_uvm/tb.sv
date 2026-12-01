`timescale 1ns/1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

// Example 01: run_test(), objections, message levels, report summary.
class hello_test extends uvm_test;
  `uvm_component_utils(hello_test)

  function new(string name = "hello_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    `uvm_info("HELLO", "Hello UVM world!", UVM_LOW)
    #10;
    `uvm_info("HELLO", $sformatf("time is now %0t", $time), UVM_MEDIUM)
    `uvm_info("HELLO", "this message needs +UVM_VERBOSITY=UVM_HIGH", UVM_HIGH)
    `uvm_warning("HELLO", "a warning is counted in the report")
    phase.drop_objection(this);
  endtask
endclass

module tb;
  initial begin
    $timeformat(-9, 0, " ns", 0);
    run_test("hello_test");
  end
endmodule
