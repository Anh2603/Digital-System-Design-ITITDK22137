li s0,0x3000
la s1,values
addi t0,zero,10
addi t1,zero,0
addi t2,zero,127
addi t3,zero,0
scan:
lw t4,0(s1)
add t1,t1,t4
bgeu t4,t2,no_min
mv t2,t4
no_min:
bgeu t3,t4,no_max
mv t3,t4
no_max:
addi s1,s1,4
addi t0,t0,-1
bne t0,zero,scan
sw t1,0(s0)
sw t2,8(s0)
sw t3,12(s0)
addi t0,zero,20
addi t1,zero,0
addi t2,zero,1
fib:
add t3,t1,t2
mv t1,t2
mv t2,t3
addi t0,t0,-1
bne t0,zero,fib
sw t1,4(s0)
addi t0,zero,-5
sb t0,24(s0)
lb t1,24(s0)
sw t1,16(s0)
addi t0,zero,17
sb t0,20(s0)
addi t0,zero,34
sb t0,21(s0)
addi t0,zero,51
sb t0,22(s0)
addi t0,zero,68
sb t0,23(s0)
li t0,0x1000f000
sw zero,0(t0)
finished:
j finished
values:
.word 17,4,99,23,8,61,42,5,76,30
