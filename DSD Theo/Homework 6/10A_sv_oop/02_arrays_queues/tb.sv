`timescale 1ns/1ps
module tb;
  int fixed_a[4] = '{5,3,9,1};
  int dyn[];
  int q[$];
  int assoc[string];
  int mm[$], found[$];
  int popped_front, popped_back;
  string key;
  function automatic string s(input int a[$]);
    string result="{";
    foreach(a[i]) result={result, (i ? "," : ""), $sformatf("%0d",a[i])};
    return {result,"}"};
  endfunction
  initial begin
    $display("E02 ARRAYS AND QUEUES");
    mm = fixed_a.min();
    $display("fixed min=%0d", mm[0]);
    fixed_a.sort();
    foreach (fixed_a[i]) $display("fixed sorted[%0d]=%0d",i,fixed_a[i]);
    found = fixed_a.find(x) with (x>4);
    $display("fixed >4: %s",s(found));
    dyn=new[3]; dyn[0]=10; dyn[1]=20; dyn[2]=30;
    dyn=new[5](dyn);
    $display("dynamic after new[5](dyn): %0d,%0d,%0d,%0d,%0d",dyn[0],dyn[1],dyn[2],dyn[3],dyn[4]);
    q.push_back(1);
    q.push_front(2);
    q.push_back(3);
    $display("queue before insert=%s",s(q));
    q.insert(1,99);
    $display("queue after insert(1,99)=%s",s(q));
`ifdef SORT_EXPERIMENT
    q.push_front(-5);
    q.sort();
    $display("EXPERIMENT push_front(-5) and sort=%s",s(q));
`endif
    popped_front=q.pop_front(); popped_back=q.pop_back();
    $display("pops: front=%0d back=%0d",popped_front,popped_back);
    $display("final queue=%s",s(q));
    assoc["add"]=0; assoc["sub"]=1; assoc["and"]=2;
    $display("exists(mul)=%0d",assoc.exists("mul"));
    if (assoc.first(key)) begin
      do begin
        $display("associative key=%s value=%0d",key,assoc[key]);
      end while (assoc.next(key));
    end
    $finish;
  end
endmodule
