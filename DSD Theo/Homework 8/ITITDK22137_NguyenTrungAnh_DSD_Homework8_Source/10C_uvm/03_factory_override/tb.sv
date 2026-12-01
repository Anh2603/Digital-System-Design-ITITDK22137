`timescale 1ns/1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

class base_driver extends uvm_component;
  `uvm_component_utils(base_driver)
  function new(string name = "base_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  virtual task drive(int n);
    `uvm_info(get_type_name(), $sformatf("driving item %0d normally", n), UVM_LOW)
  endtask
endclass

class error_driver extends base_driver;
  `uvm_component_utils(error_driver)
  function new(string name = "error_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  virtual task drive(int n);
    if (n == 2)
      `uvm_info(get_type_name(), $sformatf("item %0d: INJECTING a parity error", n), UVM_LOW)
    else
      super.drive(n);
  endtask
endclass

class my_env extends uvm_env;
  `uvm_component_utils(my_env)
  base_driver drv;
  function new(string name = "my_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    drv = base_driver::type_id::create("drv", this);
  endfunction
  task run_phase(uvm_phase phase);
    phase.raise_objection(this);
    for (int i = 1; i <= 3; i++) begin
      drv.drive(i);
      #1;
    end
    phase.drop_objection(this);
  endtask
endclass

class normal_test extends uvm_test;
  `uvm_component_utils(normal_test)
  my_env env;
  function new(string name = "normal_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = my_env::type_id::create("env", this);
  endfunction
endclass

class error_test extends normal_test;
  `uvm_component_utils(error_test)
  function new(string name = "error_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    // Override BEFORE super.build_phase creates the environment and driver.
    base_driver::type_id::set_type_override(error_driver::get_type());
    super.build_phase(phase);
  endfunction
  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_factory::get().print();
    uvm_top.print_topology();
  endfunction
endclass

module tb;
  initial begin
    $timeformat(-9, 0, " ns", 0);
    run_test(); // Pick test with +UVM_TESTNAME.
  end
endmodule
