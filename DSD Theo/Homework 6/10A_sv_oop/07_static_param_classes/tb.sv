`timescale 1ns/1ps
class Account;
  local int balance;
  protected string owner;
  static int num_accounts=0;
  function new(string owner, int balance);
    this.owner=owner; this.balance=balance;
    num_accounts++;
  endfunction
  function void deposit(int amount); if (amount>0) balance+=amount; endfunction
  function bit withdraw(int amount);
    if(amount<0 || amount>balance) return 0;
    balance-=amount; return 1;
  endfunction
  function int get_balance(); return balance; endfunction
  static function int total(); return num_accounts; endfunction
endclass
class Stack #(type T=int, int DEPTH=4);
  local T items[$];
  function bit push(T x);
    if (items.size()==DEPTH) return 0;
    items.push_back(x); return 1;
  endfunction
  function bit pop(output T result);
    if (items.size()==0) return 0;
    result=items.pop_back(); return 1;
  endfunction
  function int size(); return items.size(); endfunction
endclass
module tb;
  Account acc1,acc2;
  Stack #(int,4) si;
  Stack #(string,2) ss;
  int value;
  string word;
  initial begin
    $display("E07 STATIC / ENCAPSULATION / PARAMETERIZED CLASSES");
    acc1=new("Alice",100); acc2=new("Bob",80);
    acc1.deposit(50);
    $display("acc1 withdraw(30)=%0d",acc1.withdraw(30));
    $display("acc1 withdraw(1000)=%0d",acc1.withdraw(1000));
    $display("acc1 balance=%0d, Account::total()=%0d",acc1.get_balance(),Account::total());
`ifdef ACCESS_PRIVATE
    acc1.balance=1000; // EXPECTED COMPILE ERROR: local member is inaccessible
`endif
    si=new();
    void'(si.push(11)); void'(si.push(22)); void'(si.push(33)); void'(si.push(44));
    $display("push 5 -> %0d",si.push(55));
    if (si.pop(value)) $display("pop -> %0d; size=%0d",value,si.size());
    ss=new(); void'(ss.push("first")); void'(ss.push("second"));
    if(ss.pop(word)) $display("string pop -> %s",word);
    $finish;
  end
endmodule
