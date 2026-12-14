li s0,0x10000000
li s1,0x10001000
li s2,0x10002000
la a0,string_0
call puts
lw a0,4(s0)
sw a0,0(s0)
call hex
la a0,string_2
call puts
addi t0,zero,1
sw t0,0(s0)
slli t0,t0,1
sw t0,0(s0)
slli t0,t0,1
sw t0,0(s0)
slli t0,t0,1
sw t0,0(s0)
la s3,pop_vectors
addi s4,zero,8
addi s5,zero,0
addi s6,zero,0
lw s7,0(s1)
soft_next:
lw t0,0(s3)
soft_bit:
beq t0,zero,soft_done
andi t1,t0,1
add s5,s5,t1
srli t0,t0,1
j soft_bit
soft_done:
addi s3,s3,4
addi s4,s4,-1
bne s4,zero,soft_next
lw s8,0(s1)
sub s7,s8,s7
la s3,pop_vectors
addi s4,zero,8
li t2,0x10003000
hard_next:
lw t0,0(s3)
sw t0,0(t2)
lw t1,4(t2)
add s6,s6,t1
addi s3,s3,4
addi s4,s4,-1
bne s4,zero,hard_next
lw t0,0(s1)
sub s8,t0,s8
addi s9,zero,0
beq s5,s6,pop_match
addi s9,zero,1
pop_match:
la a0,string_4
call puts
mv a0,s5
call dec
la a0,string_6
call puts
mv a0,s7
call dec
la a0,string_8
call puts
mv a0,s6
call dec
la a0,string_10
call puts
mv a0,s8
call dec
addi t0,zero,1
sw t0,8(s1)
lw t1,0(s1)
addi t1,t1,2000
sw t1,4(s1)
soc_wait_timer:
lw t2,8(s1)
andi t2,t2,1
beq t2,zero,soc_wait_timer
sw t0,8(s1)
la a0,string_12
call puts
bne s9,zero,soc_error
addi t0,zero,255
sw t0,0(s0)
la a0,string_14
call puts
j soc_end
soc_error:
li t0,0xff00
sw t0,0(s0)
la a0,string_16
call puts
soc_end:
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
.asciz "Hello from the SoC\nswitches = 0x"
string_2:
.asciz "\n"
string_4:
.asciz "popcount sw: sum = "
string_6:
.asciz ", cycles = "
string_8:
.asciz "\npopcount hw: sum = "
string_10:
.asciz ", cycles = "
string_12:
.asciz "\ntimer match after 2000 cycles\n"
string_14:
.asciz "RESULT OK\n"
string_16:
.asciz "RESULT ERROR\n"
pop_vectors:
.word 4294967295,305419896,2147483649,252645135,3735928559,0,2863311530,2147483647
