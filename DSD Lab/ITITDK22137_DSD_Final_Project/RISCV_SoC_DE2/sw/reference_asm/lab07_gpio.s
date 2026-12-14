li s0,0x10000000
li s1,0x10001000
li s2,0x10002000
lw t0,4(s0)
sw t0,0(s0)
call gpio_delay
addi s3,zero,1
li s4,0x8000
addi s5,zero,6
running:
sw s3,0(s0)
call gpio_delay
beq s3,s4,wrap_led
slli s3,s3,1
j next_led
wrap_led:
addi s3,zero,1
next_led:
j running
gpio_delay:
li t0,100000
li t1,50000
lw t2,4(s0)
andi t2,t2,15
delay_scale:
beq t2,zero,delay_loop
add t0,t0,t1
addi t2,t2,-1
j delay_scale
delay_loop:
addi t0,t0,-1
bne t0,zero,delay_loop
ret
