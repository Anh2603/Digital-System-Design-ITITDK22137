"""Encode the fixed RV32I assembly syntax used by the included fallback firmware."""
import re
from pathlib import Path
from ast import literal_eval

aliases = {**{f'x{i}': i for i in range(32)}, 'zero': 0, 'ra': 1, 'sp': 2, 'gp': 3,
           **{f'a{i}': i+10 for i in range(8)}, **{f't{i}': n for i,n in enumerate([5,6,7,28,29,30,31])},
           **{f's{i}': n for i,n in enumerate([8,9,*range(18,28)])}}
fun = dict(add=0, sub=0, sll=1, slt=2, sltu=3, xor=4, srl=5, sra=5, OR=6, AND=7)
immfun = dict(addi=0, slli=1, slti=2, sltiu=3, xori=4, srli=5, srai=5, ori=6, andi=7)
loads = dict(lb=0, lh=1, lw=2, lbu=4, lhu=5, jalr=0)
stores = dict(sb=0, sh=1, sw=2)
branches = dict(beq=0, bne=1, blt=4, bge=5, bltu=6, bgeu=7)
R = aliases.__getitem__

def field(value, n, aligned=1):
    if value % aligned or not -(1<<(n-1)) <= value < 1<<(n-1):
        raise ValueError(f'immediate {value} does not fit {n} signed bits with alignment {aligned}')
    return value & ((1<<n)-1)

def assemble(text):
    labels, records, pc = {}, [], 0
    for line in text.splitlines():
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        if line.endswith(':'):
            assert line[:-1] not in labels
            labels[line[:-1]] = pc
            continue
        op, *arg = line.split(maxsplit=1)
        if op == '.asciz':
            data = (literal_eval(arg[0])+'\0').encode('ascii')
            data += bytes((-len(data)) % 4)
            pc += len(data)
            records.append((op,data))
        elif op == '.word':
            values = [int(x,0) for x in arg[0].split(',')]
            pc += 4*len(values)
            records.append((op,values))
        else:
            args = re.findall(r'[^\s,()]+', arg[0]) if arg else []
            pc += 8 if op in ('li','la') else 4
            records.append((op,args))

    out = []
    def emit(n): out.append(n & 0xffffffff)
    for op,args in records:
        pc = len(out)*4
        if op == '.asciz':
            for i in range(0,len(args),4): emit(int.from_bytes(args[i:i+4],'little'))
        elif op == '.word':
            for n in args: emit(n)
        elif op in ('li','la'):
            dst, val = args
            val = (labels[val] if op=='la' else int(val,0)) & 0xffffffff
            hi, lo = (val + 2048) >> 12, val & 4095
            emit(hi<<12 | R(dst)<<7 | 0x37)
            emit(lo<<20 | R(dst)<<15 | R(dst)<<7 | 0x13)
        elif op in fun or op in ('or','and'):
            rd,a,b = map(R,args)
            f = fun[op.upper() if op in ('or','and') else op]
            emit((0x40000000 if op in ('sub','sra') else 0)|b<<20|a<<15|f<<12|rd<<7|0x33)
        elif op in immfun or op == 'mv':
            dst,src,v = (*args, '0') if op=='mv' else args
            op = 'addi' if op=='mv' else op
            value = int(v,0)
            imm = field(value,12)
            if op in ('slli','srli','srai'):
                assert 0 <= value < 32
                imm |= 0x400 if op=='srai' else 0
            emit(imm<<20|R(src)<<15|immfun[op]<<12|R(dst)<<7|0x13)
        elif op in ('lui','auipc'):
            dst,v = args
            emit((int(v,0)&0xfffff)<<12|R(dst)<<7|(0x37 if op=='lui' else 0x17))
        elif op in loads or op=='ret':
            dst,val,src = ('zero','0','ra') if op=='ret' else args
            op = 'jalr' if op=='ret' else op
            emit(field(int(val,0),12)<<20|R(src)<<15|loads[op]<<12|R(dst)<<7|(0x67 if op=='jalr' else 3))
        elif op in stores:
            src,val,base = args
            imm = field(int(val,0),12)
            emit((imm>>5)<<25|R(src)<<20|R(base)<<15|stores[op]<<12|(imm&31)<<7|0x23)
        elif op in branches:
            a,b,target = args
            u = field(labels[target]-pc,13,2)
            emit((u>>12)<<31|(u>>5&63)<<25|R(b)<<20|R(a)<<15|branches[op]<<12|(u>>1&15)<<8|(u>>11&1)<<7|0x63)
        elif op in ('jal','j','call'):
            dst,target = (('zero' if op=='j' else 'ra'),args[0]) if op!='jal' else args
            u = field(labels[target]-pc,21,2)
            emit((u>>20)<<31|(u>>1&1023)<<21|(u>>11&1)<<20|(u>>12&255)<<12|R(dst)<<7|0x6f)
        elif op in ('nop','fence','ecall','ebreak'):
            emit({'nop':0x13,'fence':0x0000000f,'ecall':0x00000073,'ebreak':0x00100073}[op])
        else:
            raise ValueError((op,args))
    return out

def save_hex(words, path, fill=4096):
    assert len(words) <= fill
    path = Path(path)
    path.parent.mkdir(parents=True,exist_ok=True)
    path.write_text(''.join(f'{w:08x}\n' for w in [*words,*([0]*(fill-len(words)))]),encoding='ascii')
