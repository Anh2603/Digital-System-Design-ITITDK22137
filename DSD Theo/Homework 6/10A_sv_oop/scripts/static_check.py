#!/usr/bin/env python3
"""Non-execution checks. Does NOT replace compilation or simulation."""
from pathlib import Path
import re

root = Path(__file__).resolve().parent.parent
expected = {
  '01_data_types':['tb.sv','run.sh'],
  '01b_four_state_x':['tb.sv','run.sh'],
  '02_arrays_queues':['tb.sv','run.sh'],
  '03_procedural':['counter.sv','tb.sv','run.sh'],
  '04_interface_clocking':['add_if.sv','adder.sv','adder_modport.sv','tb.sv','run.sh'],
  '05_class_basics':['tb.sv','run.sh'],
  '06_inheritance_polymorphism':['tb.sv','run.sh'],
  '07_static_param_classes':['tb.sv','run.sh'],
  '08_randomization':['tb.sv','run.sh'],
  '09_threads_ipc':['tb.sv','run.sh'],
  '10_functional_coverage':['tb.sv','run.sh'],
  '11_layered_tb_alu':['alu_if.sv','alu_pkg.sv','alu.sv','tb_top.sv','run.sh'],
  '12_layered_tb_fifo':['fifo_if.sv','fifo_pkg.sv','fifo.sv','tb_top.sv','run.sh']}
errors=[]
for d, files in expected.items():
  for f in files:
    p=root/d/f
    if not p.is_file() or p.stat().st_size<10:
      errors.append(f'Missing or empty file: {p.relative_to(root)}')
for p in root.rglob('*.sv'):
  s=p.read_text(encoding='utf-8')
  for opener,closer in [('module','endmodule'),('class','endclass'),('package','endpackage'),('interface','endinterface'),('covergroup','endgroup')]:
    a=len(re.findall(r'(?<!\w)'+opener+r'(?!\w)',re.sub(r'//[^\n]*','',s)))
    b=len(re.findall(r'(?<!\w)'+closer+r'(?!\w)',re.sub(r'//[^\n]*','',s)))
    if a!=b: errors.append(f'{p.relative_to(root)}: {opener}/{closer} count {a}/{b}')
  stack=[]
  for i,line in enumerate(s.splitlines(),1):
    m=re.match(r'\s*`(ifdef|ifndef|endif)\b',line)
    if m:
      if m.group(1) in ('ifdef','ifndef'): stack.append(i)
      elif stack:stack.pop()
      else:errors.append(f'{p.relative_to(root)}:{i} unexpected `endif')
  if stack: errors.append(f'{p.relative_to(root)} unterminated `ifdef at {stack}')
for err in errors: print('ERROR:',err)
print(f'Checked {len(expected)} exercises, {len(list(root.rglob("*.sv")))} .sv files; {len(errors)} static issues.')
if errors:raise SystemExit(1)
