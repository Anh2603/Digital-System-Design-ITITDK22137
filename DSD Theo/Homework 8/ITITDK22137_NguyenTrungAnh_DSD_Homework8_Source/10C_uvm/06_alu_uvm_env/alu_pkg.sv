`timescale 1ns/1ps
package alu_pkg;
  import uvm_pkg::*;
  import alu_types_pkg::*;
  `include "uvm_macros.svh"

  // Transaction object: no SUB constraint so every 4x4x4 corner is legal.
  class alu_item extends uvm_sequence_item;
    `uvm_object_utils(alu_item)
    rand bit [7:0] a, b;
    rand op_t op;
    bit [8:0] result;
    function new(string name = "alu_item");
      super.new(name);
    endfunction
    function string convert2string();
      return $sformatf("%-6s a=%3d b=%3d result=%3d", op.name(), a, b, result);
    endfunction
  endclass

  class alu_rand_seq extends uvm_sequence #(alu_item);
    `uvm_object_utils(alu_rand_seq)
    int n = 50;
    function new(string name = "alu_rand_seq");
      super.new(name);
    endfunction
    task body();
      alu_item req;
      repeat (n) begin
        req = alu_item::type_id::create("req");
        start_item(req);
        if (!req.randomize()) `uvm_error("SEQ", "randomize failed")
        finish_item(req);
      end
    endtask
  endclass

  class alu_corner_seq extends uvm_sequence #(alu_item);
    `uvm_object_utils(alu_corner_seq)
    function new(string name = "alu_corner_seq");
      super.new(name);
    endfunction
    task body();
      alu_item req;
      bit [7:0] v[4] = '{0, 1, 254, 255};
      foreach (v[i]) begin
        foreach (v[j]) begin
          for (int o = 0; o < 4; o++) begin
            req = alu_item::type_id::create("req");
            start_item(req);
            // An exact directed corner: equivalent to a fully constrained randomization.
            req.a = v[i];
            req.b = v[j];
            req.op = op_t'(o);
            finish_item(req);
          end
        end
      end
    endtask
  endclass

  typedef uvm_sequencer #(alu_item) alu_sequencer;

  class alu_driver extends uvm_driver #(alu_item);
    `uvm_component_utils(alu_driver)
    virtual alu_if vif;
    function new(string name = "alu_driver", uvm_component parent = null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
        `uvm_fatal("NOVIF", "driver: vif not set")
    endfunction
    task run_phase(uvm_phase phase);
      alu_item req;
      vif.rst_n <= 1'b0;
`ifdef PLAIN_VIF
      vif.valid_in <= 1'b0;
      repeat (2) @(negedge vif.clk);
      vif.rst_n <= 1'b1;
      forever begin
        seq_item_port.get_next_item(req);
        @(negedge vif.clk);
        vif.a <= req.a;
        vif.b <= req.b;
        vif.op <= req.op;
        vif.valid_in <= 1'b1;
        @(negedge vif.clk);
        vif.valid_in <= 1'b0;
        seq_item_port.item_done();
      end
`else
      vif.drv_cb.valid_in <= 1'b0;
      repeat (2) @(vif.drv_cb);
      vif.rst_n <= 1'b1;
      forever begin
        seq_item_port.get_next_item(req);
        @(vif.drv_cb);
        vif.drv_cb.a <= req.a;
        vif.drv_cb.b <= req.b;
        vif.drv_cb.op <= req.op;
        vif.drv_cb.valid_in <= 1'b1;
        @(vif.drv_cb);
        vif.drv_cb.valid_in <= 1'b0;
        seq_item_port.item_done();
      end
`endif
    endtask
  endclass

  class alu_monitor extends uvm_monitor;
    `uvm_component_utils(alu_monitor)
    virtual alu_if vif;
    uvm_analysis_port #(alu_item) ap;
    alu_item pending[$];
    function new(string name = "alu_monitor", uvm_component parent = null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      ap = new("ap", this);
      if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
        `uvm_fatal("NOVIF", "monitor: vif not set")
    endfunction
    task run_phase(uvm_phase phase);
      alu_item t;
      logic sampled_rst_n, sampled_valid_in, sampled_valid_out;
      logic [7:0] sampled_a, sampled_b;
      op_t sampled_op;
      logic [8:0] sampled_result;
      forever begin
`ifdef PLAIN_VIF
        // At posedge: sample pre-NBA values, so registered responses appear next cycle.
        @(posedge vif.clk);
        sampled_rst_n = vif.rst_n;
        sampled_valid_in = vif.valid_in;
        sampled_valid_out = vif.valid_out;
        sampled_a = vif.a;
        sampled_b = vif.b;
        sampled_op = vif.op;
        sampled_result = vif.result;
`else
        @(vif.mon_cb);
        sampled_rst_n = vif.mon_cb.rst_n;
        sampled_valid_in = vif.mon_cb.valid_in;
        sampled_valid_out = vif.mon_cb.valid_out;
        sampled_a = vif.mon_cb.a;
        sampled_b = vif.mon_cb.b;
        sampled_op = vif.mon_cb.op;
        sampled_result = vif.mon_cb.result;
`endif
        if (!sampled_rst_n) begin
          pending.delete();
        end else begin
          if (sampled_valid_out && pending.size() > 0) begin
            t = pending.pop_front();
            t.result = sampled_result;
            ap.write(t);
          end
          if (sampled_valid_in) begin
            t = alu_item::type_id::create("t");
            t.a = sampled_a;
            t.b = sampled_b;
            t.op = sampled_op;
            pending.push_back(t);
          end
        end
      end
    endtask
  endclass

  class alu_agent extends uvm_agent;
    `uvm_component_utils(alu_agent)
    alu_sequencer sqr;
    alu_driver drv;
    alu_monitor mon;
    function new(string name = "alu_agent", uvm_component parent = null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      mon = alu_monitor::type_id::create("mon", this);
      if (get_is_active() == UVM_ACTIVE) begin
        sqr = alu_sequencer::type_id::create("sqr", this);
        drv = alu_driver::type_id::create("drv", this);
      end
    endfunction
    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      if (get_is_active() == UVM_ACTIVE)
        drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction
  endclass

  class alu_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(alu_scoreboard)
    uvm_analysis_imp #(alu_item, alu_scoreboard) imp;
    int n_pass = 0;
    int n_fail = 0;
    function new(string name = "alu_scoreboard", uvm_component parent = null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      imp = new("imp", this);
    endfunction
    function automatic bit [8:0] predict(alu_item t);
      case (t.op)
        ADD:    return {1'b0, t.a} + {1'b0, t.b};
        SUB:    return {1'b0, t.a} - {1'b0, t.b};
        AND_OP: return {1'b0, (t.a & t.b)};
        OR_OP:  return {1'b0, (t.a | t.b)};
        default: return 9'd0;
      endcase
    endfunction
    function void write(alu_item t);
      bit [8:0] exp;
      exp = predict(t);
      if (t.result === exp) begin
        n_pass++;
        `uvm_info("SCB", {"PASS ", t.convert2string()}, UVM_HIGH)
      end else begin
        n_fail++;
        `uvm_error("SCB", $sformatf("FAIL %s expected %0d", t.convert2string(), exp))
      end
    endfunction
    function void report_phase(uvm_phase phase);
      super.report_phase(phase);
      `uvm_info("SCB", $sformatf("checked=%0d pass=%0d fail=%0d", n_pass+n_fail, n_pass, n_fail), UVM_LOW)
    endfunction
  endclass

  // Compatibility coverage: manual 22-bin tracking instead of a simulator-native
  // covergroup, because Verilator 5.032 may ignore covergroup declarations.
  // Bins: cp_op (4), cp_a (3), cp_b (3), op_x_a (12).
  class alu_coverage extends uvm_subscriber #(alu_item);
    `uvm_component_utils(alu_coverage)
    bit hit_op[4];
    bit hit_a[3];
    bit hit_b[3];
    bit hit_op_a[4][3];
    int total = 0;
    function new(string name = "alu_coverage", uvm_component parent = null);
      super.new(name, parent);
    endfunction
    function int classify(bit [7:0] val);
      if (val == 0) return 0;
      if (val == 255) return 1;
      return 2;
    endfunction
    function void write(alu_item t);
      int o, aa, bb;
      o = int'(t.op);
      aa = classify(t.a);
      bb = classify(t.b);
      hit_op[o] = 1;
      hit_a[aa] = 1;
      hit_b[bb] = 1;
      hit_op_a[o][aa] = 1;
      total++;
    endfunction
    function int covered_bins();
      int n = 0;
      foreach (hit_op[i]) if (hit_op[i]) n++;
      foreach (hit_a[i]) if (hit_a[i]) n++;
      foreach (hit_b[i]) if (hit_b[i]) n++;
      foreach (hit_op_a[i,j]) if (hit_op_a[i][j]) n++;
      return n;
    endfunction
    function void report_phase(uvm_phase phase);
      int hit, n_op, n_a, n_b, n_cross;
      real pct, average_pct;
      super.report_phase(phase);
      hit = covered_bins();
      n_op = 0;
      n_a = 0;
      n_b = 0;
      n_cross = 0;
      foreach (hit_op[i]) if (hit_op[i]) n_op++;
      foreach (hit_a[i]) if (hit_a[i]) n_a++;
      foreach (hit_b[i]) if (hit_b[i]) n_b++;
      foreach (hit_op_a[i,j]) if (hit_op_a[i][j]) n_cross++;
      pct = real'(hit) * 100.0 / 22.0;
      average_pct = (100.0*n_op/4.0 + 100.0*n_a/3.0 + 100.0*n_b/3.0 + 100.0*n_cross/12.0) / 4.0;
      `uvm_info("COV", $sformatf("samples=%0d bins=%0d/22 combined=%0.1f%% average=%0.1f%%", total, hit, pct, average_pct), UVM_LOW)
      `uvm_info("COV", $sformatf("cp_op=%0d/4 cp_a=%0d/3 cp_b=%0d/3 op_x_a=%0d/12", n_op, n_a, n_b, n_cross), UVM_LOW)
      for (int i = 0; i < 4; i++) begin
        for (int k = 0; k < 3; k++) begin
          if (!hit_op_a[i][k])
            `uvm_info("COV", $sformatf("MISSING op_x_a: op=%0d, a_bin=%0d (0=zero,1=max,2=mid)", i, k), UVM_HIGH)
        end
      end
    endfunction
  endclass

  class alu_env extends uvm_env;
    `uvm_component_utils(alu_env)
    alu_agent agt;
    alu_scoreboard scb;
    alu_coverage cov;
`ifdef EXT_L4
    alu_agent passive_agt;
    alu_scoreboard passive_scb;
`endif
    function new(string name = "alu_env", uvm_component parent = null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      agt = alu_agent::type_id::create("agt", this);
      scb = alu_scoreboard::type_id::create("scb", this);
      cov = alu_coverage::type_id::create("cov", this);
`ifdef EXT_L4
      uvm_config_db#(uvm_active_passive_enum)::set(this, "passive_agt", "is_active", UVM_PASSIVE);
      passive_agt = alu_agent::type_id::create("passive_agt", this);
      passive_scb = alu_scoreboard::type_id::create("passive_scb", this);
`endif
    endfunction
    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      agt.mon.ap.connect(scb.imp);
      agt.mon.ap.connect(cov.analysis_export);
`ifdef EXT_L4
      passive_agt.mon.ap.connect(passive_scb.imp);
`endif
    endfunction
  endclass

  class alu_base_test extends uvm_test;
    `uvm_component_utils(alu_base_test)
    alu_env env;
    function new(string name = "alu_base_test", uvm_component parent = null);
      super.new(name, parent);
    endfunction
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      env = alu_env::type_id::create("env", this);
    endfunction
    function void end_of_elaboration_phase(uvm_phase phase);
      super.end_of_elaboration_phase(phase);
      uvm_top.print_topology();
    endfunction
    virtual task run_seq(uvm_phase phase);
      `uvm_fatal("TEST", "Use alu_random_test or alu_full_test")
    endtask
    task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      run_seq(phase);
      #50; // drain time for last transaction to reach the scoreboard
      phase.drop_objection(this);
    endtask
    function void report_phase(uvm_phase phase);
      uvm_report_server rs;
      super.report_phase(phase);
      rs = uvm_report_server::get_server();
      if ((rs.get_severity_count(UVM_ERROR) + rs.get_severity_count(UVM_FATAL) == 0)
          && env.scb.n_pass > 0)
        `uvm_info("RESULT", "*** TEST PASSED ***", UVM_NONE)
      else
        `uvm_info("RESULT", "*** TEST FAILED ***", UVM_NONE)
    endfunction
  endclass

  class alu_random_test extends alu_base_test;
    `uvm_component_utils(alu_random_test)
    function new(string name = "alu_random_test", uvm_component parent = null);
      super.new(name, parent);
    endfunction
    virtual task run_seq(uvm_phase phase);
      alu_rand_seq seq;
      seq = alu_rand_seq::type_id::create("seq");
      seq.n = 200;
      seq.start(env.agt.sqr);
    endtask
  endclass

  // Extension L5: two independent sequences start on the same sequencer.
  class alu_parallel_test extends alu_base_test;
    `uvm_component_utils(alu_parallel_test)
    function new(string name = "alu_parallel_test", uvm_component parent = null);
      super.new(name, parent);
    endfunction
    virtual task run_seq(uvm_phase phase);
      alu_rand_seq s1, s2;
      s1 = alu_rand_seq::type_id::create("s1");
      s2 = alu_rand_seq::type_id::create("s2");
      s1.n = 50;
      s2.n = 50;
      fork
        s1.start(env.agt.sqr);
        s2.start(env.agt.sqr);
      join
    endtask
  endclass

  class alu_full_test extends alu_base_test;
    `uvm_component_utils(alu_full_test)
    function new(string name = "alu_full_test", uvm_component parent = null);
      super.new(name, parent);
    endfunction
    virtual task run_seq(uvm_phase phase);
      alu_rand_seq rs;
      alu_corner_seq cs;
      rs = alu_rand_seq::type_id::create("rs");
      cs = alu_corner_seq::type_id::create("cs");
      rs.n = 100;
      rs.start(env.agt.sqr);
      cs.start(env.agt.sqr);
    endtask
  endclass
endpackage
