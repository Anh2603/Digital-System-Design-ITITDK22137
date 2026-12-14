li s0,0x10000000
li s1,0x10001000
li s2,0x10002000
la a0,string_0
call puts
la s3,pop_vectors
addi s4,zero,64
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
addi s4,zero,64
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
la s3,pop_vectors
addi s4,zero,64
addi s9,zero,0
li t2,0x10003000
verify_next:
lw t0,0(s3)
sw t0,0(t2)
lw t1,4(t2)
addi t3,zero,0
verify_bit:
beq t0,zero,verify_result
andi t4,t0,1
add t3,t3,t4
srli t0,t0,1
j verify_bit
verify_result:
beq t1,t3,verify_pass
addi s9,s9,1
verify_pass:
addi s3,s3,4
addi s4,s4,-1
bne s4,zero,verify_next
la a0,string_2
call puts
mv a0,s5
call dec
la a0,string_4
call puts
mv a0,s7
call dec
la a0,string_6
call puts
mv a0,s6
call dec
la a0,string_8
call puts
mv a0,s8
call dec
la a0,string_10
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
.asciz "popcount of 64 words\n"
string_2:
.asciz "software: sum = "
string_4:
.asciz ", cycles = "
string_6:
.asciz "\nhardware: sum = "
string_8:
.asciz ", cycles = "
string_10:
.asciz "\nmismatches = "
pop_vectors:
.word 0,4294967295,2147483649,2955676365,3627418981,3963290289,4131225947,4215193774,2107596887,3203379240,1601689620,800844810,400422405,2345597697,3318185347,3804479170,1902239585,3096506291,3697833946,1848916973,3074039285,3686600441,3992881023,4141827004,2070913502,1035456751,2667309172,1333654586,666827293,2482994445,3386883717,3838828353,4064800675,4177786834,2088893417,3194027511,3742400248,1871200124,935600062,467800031,2379286508,1189643254,594821627,2442797310,1221398655,2756085820,1378042910,689021455,2494091524,1247045762,623522881,2461342243,3380251922,1690125961,2994643783,3642708384,1821354192,910677096,455338548,227669274,113834637,2202303813,3246538401,3772850003
