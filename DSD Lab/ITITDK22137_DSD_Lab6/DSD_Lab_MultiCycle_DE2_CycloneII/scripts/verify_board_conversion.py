#!/usr/bin/env python3
"""Static verification for converted original DE2 (Cyclone II) Quartus projects.

Run: python3 scripts/verify_board_conversion.py
Does not replace Quartus analysis, placement, timing, or physical hardware testing.
"""
from pathlib import Path
import csv, re, collections, sys

R=Path(__file__).resolve().parents[1]
F=R/'fpga'
CS=F/'de2_cyclone_ii_pin_reference.csv'
projects={
 'DE2_CycloneII_Lab': 'top_de2_cyclone_ii_lab',
 'DE2_CycloneII_CPU': 'top_de2_cyclone_ii',
}
required=['CLOCK_50']+[f'KEY[{i}]' for i in range(2)] + [f'SW[{i}]' for i in range(18)]+[f'LEDR[{i}]' for i in range(18)]+[f'HEX{n}[{j}]' for n in range(8) for j in range(7)]
checks=0
errors=[]

def check(ok, msg):
 global checks
 checks+=1
 print(('PASS' if ok else 'FAIL'),msg)
 if not ok: errors.append(msg)

with CS.open(newline='',encoding='utf-8-sig') as f:
 rows=[row for row in csv.reader(f) if len(row)==2 and row[0] and not row[0].startswith('#') and row[0]!='To']
original=dict(rows)
check(len(rows)==len(original),'Input CSV has no duplicated names')
check(all(n in original for n in required),f'All {len(required)} required GPIO names appear in original CSV')
check(len({original[n] for n in required})==len(required),'Required 95 GPIO names use 95 distinct physical pins')
check(original.get('CLOCK_50')=='PIN_N2' and original.get('KEY[0]')=='PIN_G26' and original.get('KEY[1]')=='PIN_N23','50 MHz oscillator and KEY0/1 match the source CSV')

for name,top in projects.items():
 d=R/'quartus'/name
 qsf=d/(name+'.qsf')
 qpf=d/(name+'.qpf')
 sdc=d/'de2_cyclone_ii.sdc'
 mem=d/'memfile.dat'
 check(all(f.exists() for f in [qsf,qpf,sdc,mem]),f'{name}: all Quartus project files, clock constraint and memory image present')
 if not qsf.exists(): continue
 txt=qsf.read_text(encoding='utf-8')
 check('set_global_assignment -name FAMILY "Cyclone II"' in txt and 'set_global_assignment -name DEVICE EP2C35F672C6' in txt,f'{name}: device is original DE2 EP2C35F672C6')
 check(f'set_global_assignment -name TOP_LEVEL_ENTITY {top}' in txt,f'{name}: top-level entity selected correctly')
 locs={name:pin for pin,name in re.findall(r'^set_location_assignment (PIN_[A-Z]+\d+) -to \{?([\w\[\]]+)\}?$',txt,re.M)}
 check(len(locs)==95 and set(locs)==set(required),f'{name}: exactly 95 assigned GPIO ports, no extras')
 check(all(locs.get(n)==original[n] for n in required),f'{name}: ALL 95 location assignments exactly match uploaded CSV')
 check(len(set(locs.values()))==len(locs),f'{name}: no physical pin conflicts')
 stds=re.findall(r'^set_instance_assignment -name IO_STANDARD "3.3-V LVTTL" -to \{?([\w\[\]]+)\}?$',txt,re.M)
 check(len(stds)==95 and set(stds)==set(required),f'{name}: 3.3-V LVTTL per GPIO')
 sources=re.findall(r'^set_global_assignment -name VERILOG_FILE (\S+)',txt,re.M)
 check(bool(sources) and all((d/p).exists() for p in sources),f'{name}: every referenced Verilog source exists at QSF relative path')
 modules=[]
 for p in sources:
  data=(d/p).read_text(encoding='utf-8')
  decl=re.findall(r'^\s*module\s+(\w+)',data,re.M)
  modules += decl
  check(data.count('endmodule')==len(decl),f'{name}: source {Path(p).name} module boundary matches')
 check(len(modules)==len(set(modules)),f'{name}: no duplicate Verilog module names')
 check(top in modules,f'{name}: requested top module is defined')
 check('create_clock -name CLOCK_50 -period 20.000 [get_ports {CLOCK_50}]' in sdc.read_text(),f'{name}: timing input clock defined as 50 MHz')
 check(mem.read_text().splitlines()[0].strip().lower()=='20020005',f'{name}: memory image begins with expected ADDI instruction 0x20020005')

lt=(F/'top_de2_cyclone_ii_lab.v').read_text()
ct=(F/'top_de2_cyclone_ii.v').read_text()
check('parameter LAB = 0' in lt and 'parameter DB = 19' in lt,'Board lab wrapper has configurable exercise and hardware debounce')
check('parameter DIV = 23' in ct and 'parameter DB = 19' in ct,'Board CPU wrapper has usable slow-clock and hardware debounce defaults')
check(all('~KEY['+str(i)+']' in lt and '~KEY['+str(i)+']' in ct for i in range(2)),'Both board wrappers correctly invert active-low buttons')
check(all(('HEX'+str(i)) in lt and ('HEX'+str(i)) in ct for i in range(8)),'Both board wrappers connect all eight 7-segment displays')
check('assign HEX7 = 7\'b1111111;' in lt,'Unused upper HEX digits are forced OFF (active low)')
check('SW[9], SW[7:5], SW[4:0]' in ct,'CPU run, debug select and address follow original board mapping')
check('LEDR[9:0], hex' in lt,'Lab demonstrations drive lower ten red LEDs')
check((R/'quartus/DE2_CycloneII_Lab/memfile.dat').read_bytes()==(R/'prog/main/memfile.dat').read_bytes(), 'Lab 5 memory preload is the MAIN program')
check((R/'quartus/DE2_CycloneII_CPU/memfile.dat').read_bytes()==(R/'prog/fpga/memfile.dat').read_bytes(), 'Lab 11 CPU memory preload is the FPGA program')
check((R/'tb/tb_de2_cyclone_ii_lab_top.v').is_file() and (R/'tb/tb_de2_cyclone_ii_cpu_top.v').is_file(), 'DE2 board wrapper testbenches are included')

print(f'\nSTATIC DE2 CONVERSION: {checks-len(errors)}/{checks} checks PASS')
if errors:
 for error in errors: print('FAILED:',error)
 sys.exit(1)
print('NOTE: No FPGA synthesis/fit/STA/board operation is asserted by this script.')
