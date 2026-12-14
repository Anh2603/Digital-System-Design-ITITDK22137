li s0,0x10000000
li s1,0x10001000
li s2,0x10002000
la a0,string_0
call puts
la a0,string_2
call puts
lw a0,4(s0)
call hex
la a0,string_4
call puts
call flush
li t0,0x1000f000
sw zero,0(t0)
finished:
j finished
putc:
lw t0,4(s2)
andi t0,t0,1
bne t0,zero,putc
sw a0,0(s2)
ret
flush:
lw t0,4(s2)
andi t0,t0,1
bne t0,zero,flush
ret
puts:
mv t1,a0
mv t3,ra
puts_loop:
lbu a0,0(t1)
beq a0,zero,puts_done
call putc
addi t1,t1,1
j puts_loop
puts_done:
jalr zero,0(t3)
hex:
mv t3,ra
mv t1,a0
addi t2,zero,28
hex_loop:
srl a0,t1,t2
andi a0,a0,15
sltiu t4,a0,10
bne t4,zero,hex_digit
addi a0,a0,7
hex_digit:
addi a0,a0,48
call putc
addi t2,t2,-4
bge t2,zero,hex_loop
jalr zero,0(t3)
dec:
mv t3,ra
mv t4,a0
la t1,powers10
addi t2,zero,10
addi t6,zero,0
dec_loop:
lw t5,0(t1)
addi a0,zero,0
dec_sub:
bltu t4,t5,dec_emit
sub t4,t4,t5
addi a0,a0,1
j dec_sub
dec_emit:
bne a0,zero,dec_print
bne t6,zero,dec_print
addi t0,zero,1
bne t2,t0,dec_next
dec_print:
addi t6,zero,1
addi a0,a0,48
call putc
dec_next:
addi t1,t1,4
addi t2,t2,-1
bne t2,zero,dec_loop
jalr zero,0(t3)
powers10:
.word 1000000000,100000000,10000000,1000000,100000,10000,1000,100,10,1
string_0:
.asciz "RISC-V SoC lab 9: UART transmitter\n"
string_2:
.asciz "switches = 0x"
string_4:
.asciz "\n1 squared = 1\n2 squared = 4\n3 squared = 9\n4 squared = 16\n5 squared = 25\ndone\n"
