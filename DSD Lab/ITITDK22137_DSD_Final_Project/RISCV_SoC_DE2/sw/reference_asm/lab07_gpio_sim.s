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
addi s5,s5,-1
bne s5,zero,running
li t0,0x1000f000
sw zero,0(t0)
finished:
j finished
gpio_delay:
addi t0,zero,20
delay_loop:
addi t0,t0,-1
bne t0,zero,delay_loop
ret
