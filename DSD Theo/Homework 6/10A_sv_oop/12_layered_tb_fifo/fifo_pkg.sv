`timescale 1ns/1ps
package fifo_pkg;
  typedef struct packed {
    bit wr,rd;
    bit [7:0] din,dout;
    bit full,empty;
    bit [2:0] count;
  } fifo_obs;
  class fifo_txn;
    rand bit wr,rd;
    rand bit [7:0] data;
    int wr_pct=50,rd_pct=50;
    constraint c_bias {
      wr dist {1 := wr_pct, 0 := 100-wr_pct};
      rd dist {1 := rd_pct, 0 := 100-rd_pct};
    }
  endclass

  class generator;
    mailbox #(fifo_txn) gen2drv;
    int generated=0;
    function new(mailbox #(fifo_txn) mbx);gen2drv=mbx;endfunction
    task run(int n,int wr_pct,int rd_pct);
      fifo_txn t;
      for(int k=0;k<n;k++) begin
        t=new();t.wr_pct=wr_pct;t.rd_pct=rd_pct;
        if(!t.randomize()) $fatal(1,"FIFO generator randomize failed");
        gen2drv.put(t);
        generated++;
      end
      $display("generator phase: n=%0d WR=%0d%% RD=%0d%%",n,wr_pct,rd_pct);
    endtask
  endclass

  class driver;
    virtual fifo_if vif;
    mailbox #(fifo_txn) gen2drv;
    int count=0;
    function new(virtual fifo_if vif,mailbox #(fifo_txn) gen2drv);
      this.vif=vif;this.gen2drv=gen2drv;
    endfunction
    task run(int n);
      fifo_txn t;
      vif.rst_n=0;
      vif.wr_en=0;vif.rd_en=0;vif.din=0;
      repeat(3) @(negedge vif.clk);
      vif.rst_n=1;
      for(int k=0;k<n;k++) begin
        gen2drv.get(t);
        @(vif.cb);
        vif.cb.wr_en<=t.wr;
        vif.cb.rd_en<=t.rd;
        vif.cb.din<=t.data;
        count++;
      end
      @(vif.cb);
      vif.cb.wr_en<=0;
      vif.cb.rd_en<=0;
      $display("driver: sent %0d cycles of traffic",count);
    endtask
  endclass

  class monitor;
    virtual fifo_if vif;
    mailbox #(fifo_obs) mon2scb;
    function new(virtual fifo_if vif,mailbox #(fifo_obs) mon2scb);
      this.vif=vif;this.mon2scb=mon2scb;
    endfunction
    task run();
      fifo_obs o;
      forever begin
        @(vif.mon_cb);
        if(vif.rst_n) begin
          o.wr=vif.mon_cb.wr_en;
          o.rd=vif.mon_cb.rd_en;
          o.din=vif.mon_cb.din;
          o.dout=vif.mon_cb.dout;
          o.full=vif.mon_cb.full;
          o.empty=vif.mon_cb.empty;
          o.count=vif.mon_cb.count;
          mon2scb.put(o);
        end
      end
    endtask
  endclass

  class scoreboard;
    mailbox #(fifo_obs) mon2scb;
    bit [7:0] model[$];
    int cycles=0,accepted_writes=0,accepted_reads=0,errors=0;
    function new(mailbox #(fifo_obs) mon2scb);this.mon2scb=mon2scb;endfunction
    function void error_message(string reason,fifo_obs o);
      errors++;
      if(errors<=20)
        $display("ERROR #%0d cycle=%0d model_size=%0d DUT_count=%0d wr=%b rd=%b full=%b empty=%b: %s",
          errors,cycles,model.size(),o.count,o.wr,o.rd,o.full,o.empty,reason);
    endfunction
    task run();
      fifo_obs o;
      bit wr_ok,rd_ok;
      bit [7:0] expected_value;
      forever begin
        mon2scb.get(o);
        cycles++;
        if(o.full !== (model.size()==4)) error_message("FULL flag mismatch",o);
        if(o.empty !== (model.size()==0)) error_message("EMPTY flag mismatch",o);
        // Determine write permission BEFORE popping the read entry.
        wr_ok=o.wr && (model.size()<4);
        rd_ok=o.rd && (model.size()>0);
        if(rd_ok) begin
          expected_value=model.pop_front();
          if(o.dout !== expected_value)
            error_message($sformatf("DATA mismatch: DUT=%02h expected=%02h",o.dout,expected_value),o);
          accepted_reads++;
        end
        if(wr_ok) begin
          model.push_back(o.din);
          accepted_writes++;
        end
      end
    endtask
    function void report();
      $display("FIFO SCOREBOARD: cycles=%0d writes=%0d reads=%0d remaining=%0d errors=%0d",
               cycles,accepted_writes,accepted_reads,model.size(),errors);
      if(errors==0 && accepted_writes>0 && accepted_writes==accepted_reads && model.size()==0)
        $display("TEST PASSED");
      else $display("TEST FAILED");
    endfunction
  endclass

  class environment;
    virtual fifo_if vif;
    mailbox #(fifo_txn) gen2drv;
    mailbox #(fifo_obs) mon2scb;
    generator gen;
    driver drv;
    monitor mon;
    scoreboard scb;
    function new(virtual fifo_if vif);
      this.vif=vif;
      gen2drv=new();mon2scb=new();
      gen=new(gen2drv);drv=new(vif,gen2drv);
      mon=new(vif,mon2scb);scb=new(mon2scb);
    endfunction
    task run();
      // Required traffic: 100 fill-biased + 200 random + 100 drain-biased.
      // Eight directed reads follow, to guarantee the scoreboard ends empty.
      fork
        begin
          gen.run(100,80,20);
          gen.run(200,50,50);
          gen.run(100,20,80);
          gen.run(8,0,100);
        end
        drv.run(408);
        mon.run();
        scb.run();
      join_none
      wait(drv.count==408);
      repeat(4) @(posedge vif.clk);
      #2;
      scb.report();
    endtask
  endclass
endpackage
