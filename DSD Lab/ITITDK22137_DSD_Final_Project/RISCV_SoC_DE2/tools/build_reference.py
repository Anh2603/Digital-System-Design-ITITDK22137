"""Build the bundled assembly reference firmware. The course C build is separate."""
import json
from pathlib import Path
from rv32asm import assemble, save_hex

APPS = {6:'lab06_sum',7:'lab07_gpio',8:'lab08_timer',9:'lab09_uart',
        10:'lab10_accel',11:'lab11_main',13:'lab13_dma'}

class Image:
    def __init__(self):
        self.code = []
        self.data = []
    def emit(self, block):
        self.code.extend(line.strip() for line in block.strip().splitlines() if line.strip())
    def puts(self, value):
        label = f'string_{len(self.data)}'
        self.data.extend((label+':','.asciz '+json.dumps(value)))
        self.emit(f'la a0,{label}\ncall puts')
    def finish(self, sim, result='zero'):
        self.emit('call flush')
        if sim:
            self.emit(f'li t0,0x1000f000\nsw {result},0(t0)')
        self.emit('finished:\nj finished')

UART = '''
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
'''

def lab6(m):
    m.emit("""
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
    """)
    m.data.extend(['values:', '.word 17,4,99,23,8,61,42,5,76,30'])

def lab7(m,sim):
    m.emit("""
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
    """)
    if sim:
        m.emit('addi s5,s5,-1\nbne s5,zero,running\nli t0,0x1000f000\nsw zero,0(t0)\nfinished:\nj finished')
    else:
        m.emit('j running')
    m.emit('gpio_delay:')
    if sim:
        m.emit('addi t0,zero,20')
    else:
        m.emit("""
        li t0,100000
        li t1,50000
        lw t2,4(s0)
        andi t2,t2,15
        delay_scale:
        beq t2,zero,delay_loop
        add t0,t0,t1
        addi t2,t2,-1
        j delay_scale
        """)
    m.emit('delay_loop:\naddi t0,t0,-1\nbne t0,zero,delay_loop\nret')

def lab8(m,sim):
    m.emit(f"""
    li s3,{500 if sim else 25_000_000}
    addi s4,zero,0
    addi s5,zero,1
    addi s6,zero,8
    lw t0,0(s1)
    addi t1,zero,100
    measurement:
    addi t1,t1,-1
    bne t1,zero,measurement
    lw t1,0(s1)
    sub t0,t1,t0
    li t2,0x3000
    sw t0,0(t2)
    sw s5,8(s1)
    lw t0,0(s1)
    add s7,t0,s3
    sw s7,4(s1)
    wait_timer:
    lw t0,8(s1)
    andi t0,t0,1
    beq t0,zero,wait_timer
    sw s5,8(s1)
    add s7,s7,s3
    sw s7,4(s1)
    xori s4,s4,1
    lw t0,4(s0)
    andi t0,t0,-2
    or t0,t0,s4
    sw t0,0(s0)
    """)
    if sim:
        m.emit("""
        addi s6,s6,-1
        bne s6,zero,wait_timer
        lw t0,0(s1)
        li t1,0x3004
        sw t0,0(t1)
        li t0,0x1000f000
        sw zero,0(t0)
        finished:
        j finished
        """)
    else:
        m.emit('j wait_timer')

def lab9(m,sim):
    m.puts('RISC-V SoC lab 9: UART transmitter\n')
    m.puts('switches = 0x')
    m.emit('lw a0,4(s0)\ncall hex')
    m.puts('\n' + ''.join(f'{i} squared = {i*i}\n' for i in range(1,6)) + 'done\n')
    if sim:
        m.finish(True)
    else:
        m.emit('call flush\nmirror:\nlw t0,4(s0)\nsw t0,0(s0)\nj mirror')

def popcount(m,lab,sim):
    if lab == 10:
        m.puts('popcount of 64 words\n')
    else:
        m.puts('Hello from the SoC\nswitches = 0x')
        m.emit('lw a0,4(s0)\nsw a0,0(s0)\ncall hex')
        m.puts('\n')
        m.emit('addi t0,zero,1\nsw t0,0(s0)\nslli t0,t0,1\nsw t0,0(s0)\nslli t0,t0,1\nsw t0,0(s0)\nslli t0,t0,1\nsw t0,0(s0)')
    n=64 if lab==10 else 8
    m.emit(f"""
    la s3,pop_vectors
    addi s4,zero,{n}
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
    addi s4,zero,{n}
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
    """)
    if lab == 10:
        m.emit(f'''
        la s3,pop_vectors
        addi s4,zero,{n}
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
        ''')
    m.puts('software: sum = ' if lab==10 else 'popcount sw: sum = ')
    m.emit('mv a0,s5\ncall dec')
    m.puts(', cycles = ')
    m.emit('mv a0,s7\ncall dec')
    m.puts('\nhardware: sum = ' if lab==10 else '\npopcount hw: sum = ')
    m.emit('mv a0,s6\ncall dec')
    m.puts(', cycles = ')
    m.emit('mv a0,s8\ncall dec')
    if lab==10:
        m.puts('\nmismatches = ')
        m.emit('mv a0,s9\ncall dec\naddi a0,zero,10\ncall putc')
    else:
        m.emit("""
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
        """)
        m.puts('\ntimer match after 2000 cycles\n')
        m.emit('bne s9,zero,soc_error\naddi t0,zero,255\nsw t0,0(s0)')
        m.puts('RESULT OK\n')
        m.emit('j soc_end\nsoc_error:\nli t0,0xff00\nsw t0,0(s0)')
        m.puts('RESULT ERROR\n')
        m.emit('soc_end:')
    if lab==11 and not sim:
        m.emit('call flush\nmirror:\nlw t0,4(s0)\nsw t0,0(s0)\nj mirror')
    else:
        m.finish(sim,'s9')
    if lab==10:
        words=[]; lfsr=0xace1
        for _ in range(n):
            lfsr=(lfsr>>1)^((-(lfsr&1))&0x80200003)
            words.append(lfsr)
        words[:3]=[0,0xffffffff,0x80000001]
    else:
        words=[0xffffffff,0x12345678,0x80000001,0x0f0f0f0f,0xdeadbeef,0,0xaaaaaaaa,0x7fffffff]
    m.data.extend(['pop_vectors:', '.word '+','.join(map(str,words))])

def lab13(m,sim):
    m.emit("""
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
    """)
    m.puts('copy of 256 words\nprocessor: cycles = ')
    m.emit('mv a0,s7\ncall dec')
    m.puts('\nDMA:       cycles = ')
    m.emit('mv a0,s8\ncall dec')
    m.puts('\nerrors = ')
    m.emit('mv a0,s9\ncall dec\naddi a0,zero,10\ncall putc')
    m.finish(sim,'s9')

def start(lab,sim):
    m=Image()
    if lab >= 7:
        m.emit('li s0,0x10000000\nli s1,0x10001000\nli s2,0x10002000')
    if lab==6: lab6(m)
    elif lab==7: lab7(m,sim)
    elif lab==8: lab8(m,sim)
    elif lab==9: lab9(m,sim)
    elif lab in (10,11): popcount(m,lab,sim)
    else: lab13(m,sim)
    if lab >= 9: m.emit(UART)
    return '\n'.join(m.code+m.data)+'\n'

def isa_body():
    m=Image()
    m.emit('lui a1,0x12345\naddi a1,a1,1656\naddi a2,zero,-7')
    case=0
    def check(cmd,val,reg='t0'):
        nonlocal case
        case+=1
        m.emit(f'{cmd}\naddi gp,zero,{case}\nli t6,{val}\nbne {reg},t6,isa_fail')
    for cmd,value in [
        ('add t0,a1,a2',0x12345671),('sub t0,a1,a2',0x1234567f),('addi t0,a2,-9',-16),
        ('and t0,a1,a2',0x12345678 & -7),('or t0,a1,a2',0x12345678 | -7),
        ('xor t0,a1,a2',0x12345678 ^ -7),('andi t0,a1,240',0x70),
        ('ori t0,a1,-256',0xffffff78),('xori t0,a1,1',0x12345679),
        ('slt t0,a2,a1',1),('sltu t0,a2,a1',0),('slti t0,a2,-6',1),('sltiu t0,a1,-1',1),
        ('addi t1,zero,4\nsll t0,a1,t1',0x23456780),('srl t0,a2,t1',0xfffffff),('sra t0,a2,t1',-1),
        ('slli t0,a1,8',0x34567800),('srli t0,a1,28',1),('srai t0,a2,1',-4),
        ('lui t0,0xabcde',0xabcde000),('li s0,0x3400\nsw a1,0(s0)\nlw t0,0(s0)',0x12345678),
        ('sb a2,1(s0)\nlb t0,1(s0)',-7),('lbu t0,1(s0)',249),
        ('sh a2,2(s0)\nlh t0,2(s0)',-7),('lhu t0,2(s0)',65529),
        ('auipc t0,0\nmv t1,t0',0),
    ]:
        if cmd.startswith('auipc'):
            case+=1
            m.emit(f'addi gp,zero,{case}\nauipc t0,0\npc_next:\naddi t0,t0,4\nla t6,pc_next\nbne t0,t6,isa_fail')
        else:
            check(cmd,value)
    for op,a,b in [('beq','a1','a1'),('bne','a1','a2'),('blt','a2','a1'),('bge','a1','a2'),('bltu','a1','a2'),('bgeu','a2','a1')]:
        case+=1
        m.emit(f'addi gp,zero,{case}\n{op} {a},{b},branch_{case}\nj isa_fail\nbranch_{case}:')
    m.emit('addi gp,zero,33\njal ra,callee\nisa_return:\nla t6,isa_return\nbne t6,ra,isa_fail\nfence\necall\nebreak\naddi gp,zero,0\nisa_fail:\nli t0,0x1000f000\nsw gp,0(t0)\nfinished:\nj finished\ncallee:\nret')
    return '\n'.join(m.code)+'\n'

if __name__=='__main__':
    out=Path('sw/reference_asm')
    out.mkdir(parents=True,exist_ok=True)
    isa=isa_body()
    (out/'isa_test.s').write_text(isa)
    save_hex(assemble(isa),'sw/build/isa_test.hex')
    for lab,name in APPS.items():
        for sim in (True,False):
            if lab==6 and not sim:
                continue
            text=start(lab,sim)
            stem=name+('_sim' if sim else '')
            (out/(stem+'.s')).write_text(text)
            machine=assemble(text)
            save_hex(machine,'sw/build/'+stem+'.hex')
            if not sim: save_hex(machine,'fpga/de2/firmware/'+stem+'.hex')
    print('Reference firmware built for simulation and DE2.')
