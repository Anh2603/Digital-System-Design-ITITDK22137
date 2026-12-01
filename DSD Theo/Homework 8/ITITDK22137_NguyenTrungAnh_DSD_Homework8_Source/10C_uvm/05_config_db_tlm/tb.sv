`timescale 1ns/1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

interface tiny_if(input logic clk);
  logic [7:0] data;
  logic valid;
endinterface

class sample extends uvm_sequence_item;
  `uvm_object_utils(sample)
  bit [7:0] value;
  function new(string name = "sample");
    super.new(name);
  endfunction
endclass

class mon extends uvm_monitor;
  `uvm_component_utils(mon)
  virtual tiny_if vif;
  uvm_analysis_port #(sample) ap;
  int n_samples;
  function new(string name = "mon", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db#(virtual tiny_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "no virtual interface")
    if (!uvm_config_db#(int)::get(this, "", "n_samples", n_samples))
      n_samples = 3;
    `uvm_info("CFG", $sformatf("n_samples = %0d", n_samples), UVM_LOW)
  endfunction
  task run_phase(uvm_phase phase);
    sample s;
    phase.raise_objection(this);
    for (int i = 0; i < n_samples;) begin
      @(posedge vif.clk);
      if (vif.valid) begin
        s = sample::type_id::create("s");
        s.value = vif.data;
        ap.write(s);
        i++;
      end
    end
    #1; // Let the FIFO subscriber drain its final transaction.
    phase.drop_objection(this);
  endtask
endclass

class printer extends uvm_subscriber #(sample);
  `uvm_component_utils(printer)
  function new(string name = "printer", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  function void write(sample t);
    `uvm_info("PRINT", $sformatf("got %0d", t.value), UVM_LOW)
  endfunction
endclass

class summer extends uvm_component;
  `uvm_component_utils(summer)
  uvm_tlm_analysis_fifo #(sample) fifo;
  int total = 0;
  function new(string name = "summer", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    fifo = new("fifo", this);
  endfunction
  task run_phase(uvm_phase phase);
    sample s;
    forever begin
      fifo.get(s);
      total += int'(s.value);
    end
  endtask
  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("SUM", $sformatf("total = %0d", total), UVM_LOW)
  endfunction
endclass

class cfg_test extends uvm_test;
  `uvm_component_utils(cfg_test)
  mon m;
  printer p;
  summer s;
  function new(string name = "cfg_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    uvm_config_db#(int)::set(this, "m", "n_samples", 4);
    m = mon::type_id::create("m", this);
    p = printer::type_id::create("p", this);
    s = summer::type_id::create("s", this);
  endfunction
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    m.ap.connect(p.analysis_export);
    m.ap.connect(s.fifo.analysis_export);
  endfunction
endclass

module tb;
  bit clk = 0;
  always #5 clk = ~clk;
  tiny_if tif(clk);

  // Values 1,3,4,5 are sampled at 15,35,45,55 ns.
  initial begin
    tif.data = 0;
    tif.valid = 0;
    for (int tick = 1; tick <= 20; tick++) begin
      @(negedge clk);
      tif.data = 8'(tick);
      tif.valid = (tick != 2);
    end
  end

  initial begin
    $timeformat(-9, 0, " ns", 0);
    uvm_config_db#(virtual tiny_if)::set(null, "uvm_test_top.*", "vif", tif);
    run_test("cfg_test");
  end
endmodule
