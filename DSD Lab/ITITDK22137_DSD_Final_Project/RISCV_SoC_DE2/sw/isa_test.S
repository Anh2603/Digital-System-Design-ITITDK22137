.section .text.start
.globl _start
_start:
lui a1,0x12345
addi a1,a1,1656
addi a2,zero,-7
add t0,a1,a2
addi gp,zero,1
li t6,305419889
bne t0,t6,isa_fail
sub t0,a1,a2
addi gp,zero,2
li t6,305419903
bne t0,t6,isa_fail
addi t0,a2,-9
addi gp,zero,3
li t6,-16
bne t0,t6,isa_fail
and t0,a1,a2
addi gp,zero,4
li t6,305419896
bne t0,t6,isa_fail
or t0,a1,a2
addi gp,zero,5
li t6,-7
bne t0,t6,isa_fail
xor t0,a1,a2
addi gp,zero,6
li t6,-305419903
bne t0,t6,isa_fail
andi t0,a1,240
addi gp,zero,7
li t6,112
bne t0,t6,isa_fail
ori t0,a1,-256
addi gp,zero,8
li t6,4294967160
bne t0,t6,isa_fail
xori t0,a1,1
addi gp,zero,9
li t6,305419897
bne t0,t6,isa_fail
slt t0,a2,a1
addi gp,zero,10
li t6,1
bne t0,t6,isa_fail
sltu t0,a2,a1
addi gp,zero,11
li t6,0
bne t0,t6,isa_fail
slti t0,a2,-6
addi gp,zero,12
li t6,1
bne t0,t6,isa_fail
sltiu t0,a1,-1
addi gp,zero,13
li t6,1
bne t0,t6,isa_fail
addi t1,zero,4
sll t0,a1,t1
addi gp,zero,14
li t6,591751040
bne t0,t6,isa_fail
srl t0,a2,t1
addi gp,zero,15
li t6,268435455
bne t0,t6,isa_fail
sra t0,a2,t1
addi gp,zero,16
li t6,-1
bne t0,t6,isa_fail
slli t0,a1,8
addi gp,zero,17
li t6,878082048
bne t0,t6,isa_fail
srli t0,a1,28
addi gp,zero,18
li t6,1
bne t0,t6,isa_fail
srai t0,a2,1
addi gp,zero,19
li t6,-4
bne t0,t6,isa_fail
lui t0,0xabcde
addi gp,zero,20
li t6,2882396160
bne t0,t6,isa_fail
li s0,0x3400
sw a1,0(s0)
lw t0,0(s0)
addi gp,zero,21
li t6,305419896
bne t0,t6,isa_fail
sb a2,1(s0)
lb t0,1(s0)
addi gp,zero,22
li t6,-7
bne t0,t6,isa_fail
lbu t0,1(s0)
addi gp,zero,23
li t6,249
bne t0,t6,isa_fail
sh a2,2(s0)
lh t0,2(s0)
addi gp,zero,24
li t6,-7
bne t0,t6,isa_fail
lhu t0,2(s0)
addi gp,zero,25
li t6,65529
bne t0,t6,isa_fail
addi gp,zero,26
auipc t0,0
pc_next:
addi t0,t0,4
la t6,pc_next
bne t0,t6,isa_fail
addi gp,zero,27
beq a1,a1,branch_27
j isa_fail
branch_27:
addi gp,zero,28
bne a1,a2,branch_28
j isa_fail
branch_28:
addi gp,zero,29
blt a2,a1,branch_29
j isa_fail
branch_29:
addi gp,zero,30
bge a1,a2,branch_30
j isa_fail
branch_30:
addi gp,zero,31
bltu a1,a2,branch_31
j isa_fail
branch_31:
addi gp,zero,32
bgeu a2,a1,branch_32
j isa_fail
branch_32:
addi gp,zero,33
jal ra,callee
isa_return:
la t6,isa_return
bne t6,ra,isa_fail
fence
ecall
ebreak
addi gp,zero,0
isa_fail:
li t0,0x1000f000
sw gp,0(t0)
finished:
j finished
callee:
ret
