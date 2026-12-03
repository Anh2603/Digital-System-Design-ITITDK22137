#!/usr/bin/env python3
"""Verify DE2 QSF constraints, original source hashes, and optional post-Fit .pin output.

Usage:
  python3 verify_de2_package.py                 # static check, all five QSF files
  python3 verify_de2_package.py --compiled 1    # ALSO check actual Quartus Ex01 pinout
  python3 verify_de2_package.py --compiled 13   # check Ex13 pinout after local compile
"""
from pathlib import Path
import csv, re, hashlib, sys

ROOT=Path(__file__).resolve().parent
VALID_EX={1,2,3,4,13}
PORTS=(['CLOCK_50'] + [f'KEY[{i}]' for i in range(2)]
       + [f'SW[{i}]' for i in range(18)] + [f'LEDR[{i}]' for i in range(18)]
       + [f'HEX{h}[{i}]' for h in range(8) for i in range(7)])
EXPECTED={}
with (ROOT/'fpga/de2_common/DE2_CycloneII_pin_reference.csv').open(newline='', encoding='utf-8-sig') as f:
    for row in csv.reader(f):
        if len(row)==2 and re.fullmatch(r'PIN_[A-Z0-9]+',row[1].strip()):
            EXPECTED[row[0].strip()]=row[1].strip()
errors=[]
for ex in sorted(VALID_EX):
    proj=ROOT/f'fpga/de2_ex{ex:02d}'
    base=f'DE2_Ex{ex:02d}'
    for ext in ('.qpf','.qsf','.sdc'):
        if not (proj/(base+ext)).is_file():errors.append(f'{base}: missing {base+ext}')
    qsfpath=proj/(base+'.qsf')
    if not qsfpath.exists():continue
    qsf=qsfpath.read_text(encoding='utf-8')
    if not re.search(r'(?m)^set_global_assignment -name DEVICE EP2C35F672C6$',qsf):
        errors.append(f'{base}: incorrect device')
    pins={}
    standards=set()
    for line in qsf.splitlines():
        m=re.match(r'^set_location_assignment\s+(PIN_[A-Z0-9]+)\s+-to\s+(\S+)',line)
        if m:
            pin,port=m.groups()
            if port in pins:errors.append(f'{base}: duplicate assignment to {port}')
            pins[port]=pin
            if port.startswith('{') or port.endswith('}'):
                errors.append(f'{base}: BAD QSF syntax -to {port} (must remove braces)')
        n=re.match(r'^set_global_assignment -name VERILOG_FILE\s+(\S+)',line)
        if n and not (proj/n.group(1)).exists():
            errors.append(f'{base}: missing RTL source {n.group(1)}')
        io=re.match(r'^set_instance_assignment -name IO_STANDARD "3.3-V LVTTL" -to (\S+)',line)
        if io:standards.add(io.group(1))
    if len(pins)!=len(PORTS) or set(pins)!=set(PORTS):
        errors.append(f'{base}: expected 95 EXACT named ports, found {len(pins)}; missing {set(PORTS)-set(pins)}; extras {set(pins)-set(PORTS)}')
    if len(set(pins.values()))!=len(pins):
        errors.append(f'{base}: repeated physical FPGA pins')
    if standards!=set(PORTS):
        errors.append(f'{base}: I/O standards missing or malformed: {set(PORTS)-standards}')
    for port in PORTS:
        if pins.get(port)!=EXPECTED[port]:
            errors.append(f'{base}: {port} = {pins.get(port)}, DE2 CSV requires {EXPECTED[port]}')
    if ex==13:
        rom=proj/'mipstest.hex'
        if not rom.exists():errors.append(f'{base}: missing ROM')
        elif rom.read_bytes()!=(ROOT/'fpga/mipstest.hex').read_bytes():
            errors.append(f'{base}: E13 ROM differs from original')
    print(f'{base}: {len(pins)}/95 QSF location assignments checked')
for line in (ROOT/'ORIGINAL_SOURCE_SHA256.txt').read_text().splitlines():
    if not line or line[0]=='#':continue
    h,f=line.split('  ',1)
    path=ROOT/f
    if not path.exists() or hashlib.sha256(path.read_bytes()).hexdigest()!=h:
        errors.append(f'original Lab 7 source changed or missing: {f}')

# Quartus generates a .pin file after Fitter. Compare ACTUAL compiled pin locations,
# not just the .qsf text. This is what caught the previous 94/95 mismatch.
if len(sys.argv)>1:
    if len(sys.argv)!=3 or sys.argv[1]!='--compiled' or not sys.argv[2].isdigit() or int(sys.argv[2]) not in VALID_EX:
        sys.exit('Usage: python3 verify_de2_package.py [--compiled 1|2|3|4|13]')
    ex=int(sys.argv[2])
    base=f'DE2_Ex{ex:02d}'
    proj=ROOT/f'fpga/de2_ex{ex:02d}'
    pinfile=proj/'output_files'/(base+'.pin')
    if not pinfile.is_file():
        errors.append(f'{base}: NO COMPILED PIN FILE at {pinfile.relative_to(ROOT)}. Recompile first in Quartus.')
    else:
        actual={}
        for line in pinfile.read_text(encoding='utf-8',errors='replace').splitlines():
            m=re.match(r'^\s*([A-Z0-9_]+(?:\[\d+\])?)\s*:\s*([A-Z]+\d+)\s*:',line)
            if m:actual[m.group(1)]='PIN_'+m.group(2)
        wrong=[]
        for port in PORTS:
            if actual.get(port)!=EXPECTED[port]:wrong.append((port,actual.get(port),EXPECTED[port]))
        if wrong:
            errors.append(f'{base}: compiled .pin WRONG {len(wrong)}/95 physical locations. Examples: '+str(wrong[:12]))
        else:
            print(f'PASS: Quartus pin-out {base}: 95/95 ACTUAL FPGA pins equal DE2 board CSV.')
        fit=proj/'output_files'/(base+'.fit.rpt')
        if fit.is_file() and re.search(r'Warning \(15706\)',fit.read_text(encoding='utf-8',errors='replace')):
            errors.append(f'{base}: fitter report still has Warning (15706) - ignored assignments.')

if errors:
    print('FAIL: '+str(len(errors))+' validation problem(s):')
    for err in errors:print('  - '+err)
    sys.exit(1)
print('PASS: All five DE2 QSF constraint files, HDL paths, and original-source checks.')
if len(sys.argv)==1:
    print('NEXT: After Quartus compilation run: python3 verify_de2_package.py --compiled 1')
