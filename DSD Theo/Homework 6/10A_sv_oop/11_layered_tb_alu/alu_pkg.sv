`timescale 1ns/1ps
package alu_pkg;
  typedef enum bit [1:0] {ADD,SUB,AND_OP,OR_OP} op_t;
  typedef struct packed {logic [8:0] value;} alu_result_t;
  typedef struct packed {
    logic [8:0] value;
    op_t op;
    logic [7:0] a,b;
  } alu_expected_t;

  class alu_txn;
    rand bit [7:0] a,b;
    rand op_t op;
`ifndef NO_CORNER
    constraint c_corner {
      a dist {0 := 1, 255 := 1, [1:254] :/ 8};
      b dist {0 := 1, 255 := 1, [1:254] :/ 8};
    }
`endif
    function string describe();
      return $sformatf("op=%s a=%0d b=%0d",op.name(),a,b);
    endfunction
  endclass

  class generator;
    mailbox #(alu_txn) gen2drv;
    bit completed=0;
    function new(mailbox #(alu_txn) mbx); gen2drv=mbx; endfunction
    task run(int n);
      alu_txn t;
      for(int i=0;i<n;i++) begin
        t=new();
        if(!t.randomize()) $fatal(1,"ALU generator: randomize failed");
        gen2drv.put(t);
      end
      completed=1;
      $display("generator: created %0d transactions",n);
    endtask
  endclass

  class driver;
    virtual alu_if vif;
    mailbox #(alu_txn) gen2drv;
    int count=0;
    function new(virtual alu_if vif,mailbox #(alu_txn) mbx);
      this.vif=vif; gen2drv=mbx;
    endfunction
    task run(int n);
      alu_txn t;
      vif.rst_n=0;
      vif.valid_in=0; vif.a=0; vif.b=0; vif.op=0;
      repeat(3) @(negedge vif.clk);
      vif.rst_n=1;
      for(int k=0;k<n;k++) begin
        gen2drv.get(t);
        @(vif.drv_cb);
        vif.drv_cb.a <= t.a;
        vif.drv_cb.b <= t.b;
        vif.drv_cb.op <= t.op;
        vif.drv_cb.valid_in <= 1'b1;
        @(vif.drv_cb);
        vif.drv_cb.valid_in <= 1'b0;
        count++;
      end
      $display("driver: applied %0d transactions",count);
    endtask
  endclass

  class monitor;
    virtual alu_if vif;
    mailbox #(alu_txn) mon2scb_in;
    mailbox #(alu_result_t) mon2scb_out;
    function new(virtual alu_if vif, mailbox #(alu_txn) in_mbx,
                 mailbox #(alu_result_t) out_mbx);
      this.vif=vif; mon2scb_in=in_mbx; mon2scb_out=out_mbx;
    endfunction
    task run();
      alu_txn t;
      alu_result_t obs;
      forever begin
        @(vif.mon_cb);
        if(vif.rst_n) begin
          if(vif.mon_cb.valid_in) begin
            t=new();
            t.a=vif.mon_cb.a;
            t.b=vif.mon_cb.b;
            t.op=op_t'(vif.mon_cb.op);
            mon2scb_in.put(t);
          end
          if(vif.mon_cb.valid_out) begin
            obs.value=vif.mon_cb.result;
            mon2scb_out.put(obs);
          end
        end
      end
    endtask
  endclass

  class alu_coverage;
    bit [7:0] sampled_a,sampled_b;
    op_t sampled_op;
    covergroup cg;
      option.per_instance=1;
      cp_op: coverpoint sampled_op;
      cp_a: coverpoint sampled_a {
        bins zero={0}; bins mid={[1:254]}; bins max={255};
      }
      cp_b: coverpoint sampled_b {
        bins zero={0}; bins mid={[1:254]}; bins max={255};
      }
      op_x_a: cross cp_op,cp_a;
    endgroup
    function new(); cg=new(); endfunction
    function void sample(alu_txn t);
      sampled_a=t.a;sampled_b=t.b;sampled_op=t.op;
      cg.sample();
    endfunction
  endclass

  class scoreboard;
    mailbox #(alu_txn) mon2scb_in;
    mailbox #(alu_result_t) mon2scb_out;
    alu_expected_t expected_q[$];
    alu_coverage cov;
    int received=0,passed=0,failed=0;
    function new(mailbox #(alu_txn) in_mbx,mailbox #(alu_result_t) out_mbx);
      mon2scb_in=in_mbx; mon2scb_out=out_mbx;cov=new();
    endfunction
    function automatic logic [8:0] predict(alu_txn t);
      case(t.op)
        ADD: return {1'b0,t.a}+{1'b0,t.b};
        SUB: return {1'b0,t.a}-{1'b0,t.b};
        AND_OP: return {1'b0,(t.a&t.b)};
        OR_OP: return {1'b0,(t.a|t.b)};
        default: return 'x;
      endcase
    endfunction
    task collect_in();
      alu_txn t;
      alu_expected_t x;
      forever begin
        mon2scb_in.get(t);
        x.value=predict(t); x.op=t.op; x.a=t.a; x.b=t.b;
        expected_q.push_back(x);
        cov.sample(t);
      end
    endtask
    task collect_out();
      alu_result_t result_obs;
      alu_expected_t exp;
      forever begin
        mon2scb_out.get(result_obs);
        wait(expected_q.size()>0);
        exp=expected_q.pop_front();
        received++;
        if(result_obs.value !== exp.value) begin
          failed++;
          $display("MISMATCH #%0d op=%s a=%0d b=%0d DUT gave=%0d expected=%0d",
             received,exp.op.name(),exp.a,exp.b,result_obs.value,exp.value);
        end else passed++;
      end
    endtask
    function void report(int target);
      $display("ALU SCOREBOARD: checked=%0d passed=%0d failed=%0d target=%0d",
               received,passed,failed,target);
      $display("ALU COVERAGE: total=%0.2f%% op=%0.2f%% a=%0.2f%% b=%0.2f%% op_x_a=%0.2f%%",
               cov.cg.get_inst_coverage(),cov.cg.cp_op.get_inst_coverage(),
               cov.cg.cp_a.get_inst_coverage(),cov.cg.cp_b.get_inst_coverage(),
               cov.cg.op_x_a.get_inst_coverage());
      if(failed==0 && passed>0 && received==target) $display("TEST PASSED");
      else $display("TEST FAILED");
    endfunction
  endclass

  class environment;
    virtual alu_if vif;
    mailbox #(alu_txn) gen2drv;
    mailbox #(alu_txn) mon2scb_in;
    mailbox #(alu_result_t) mon2scb_out;
    generator gen;
    driver drv;
    monitor mon;
    scoreboard scb;
    function new(virtual alu_if vif);
      this.vif=vif;
      gen2drv=new(); mon2scb_in=new(); mon2scb_out=new();
      gen=new(gen2drv);
      drv=new(vif,gen2drv);
      mon=new(vif,mon2scb_in,mon2scb_out);
      scb=new(mon2scb_in,mon2scb_out);
    endfunction
    task run(int num_txns);
      fork
        gen.run(num_txns);
        drv.run(num_txns);
        mon.run();
        scb.collect_in();
        scb.collect_out();
      join_none
      wait(gen.completed && drv.count==num_txns);
      repeat(3) @(posedge vif.clk);
      #2;
      scb.report(num_txns);
    endtask
  endclass
endpackage
