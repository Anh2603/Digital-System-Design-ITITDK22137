li s0,0x10000000
li s1,0x10001000
li s2,0x10002000
li s3,0x2000
li s4,0x2400
li s5,0x2800
li s6,0x10004000
addi t0,zero,256
mv t1,s3
li t2,0xa5000000
init_vectors:
sw t2,0(t1)
addi t2,t2,7
addi t1,t1,4
addi t0,t0,-1
bne t0,zero,init_vectors
addi t0,zero,256
mv t1,s3
mv t2,s4
lw s7,0(s1)
cpu_copy:
lw t3,0(t1)
sw t3,0(t2)
addi t1,t1,4
addi t2,t2,4
addi t0,t0,-1
bne t0,zero,cpu_copy
lw s8,0(s1)
sub s7,s8,s7
sw s3,0(s6)
sw s5,4(s6)
addi t0,zero,256
sw t0,8(s6)
addi t0,zero,1
sw t0,12(s6)
dma_wait:
lw t0,12(s6)
andi t0,t0,2
beq t0,zero,dma_wait
lw t0,0(s1)
sub s8,t0,s8
addi s9,zero,0
addi t0,zero,256
cmp:
lw t1,0(s3)
lw t2,0(s4)
lw t3,0(s5)
bne t1,t2,dma_bad
beq t1,t3,dma_next
dma_bad:
addi s9,s9,1
dma_next:
addi s3,s3,4
addi s4,s4,4
addi s5,s5,4
addi t0,t0,-1
bne t0,zero,cmp
la a0,string_0
call puts
mv a0,s7
call dec
la a0,string_2
call puts
mv a0,s8
call dec
la a0,string_4
call puts
mv a0,s9
call dec
addi a0,zero,10
call putc
call flush
li t0,0x1000f000
sw s9,0(t0)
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
.asciz "copy of 256 words\nprocessor: cycles = "
string_2:
.asciz "\nDMA:       cycles = "
string_4:
.asciz "\nerrors = "
