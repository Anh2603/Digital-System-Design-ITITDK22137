`timescale 1ns/1ps
`include "uvm_macros.svh"
import uvm_pkg::*;
import alu_types_pkg::*;
import alu_pkg::*;

module tb_top;
  bit clk = 0;
  always #5 clk = ~clk;

  alu_if vif(clk);
  alu dut(vif);

  initial begin
    $timeformat(-9, 0, " ns", 0);
    uvm_config_db#(virtual alu_if)::set(null, "uvm_test_top.env.agt.*", "vif", vif);
`ifdef EXT_L4
    uvm_config_db#(virtual alu_if)::set(null, "uvm_test_top.env.passive_agt.*", "vif", vif);
`endif
    run_test(); // +UVM_TESTNAME chooses alu_full_test or alu_random_test
  end

  initial begin
    #200000;
    $fatal(1, "Timeout: UVM simulation did not finish");
  end
endmodule
