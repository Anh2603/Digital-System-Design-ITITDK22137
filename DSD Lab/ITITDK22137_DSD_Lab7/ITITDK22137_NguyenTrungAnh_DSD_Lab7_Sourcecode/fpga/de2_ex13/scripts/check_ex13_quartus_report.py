#!/usr/bin/env python3
"""Validate the new Ex13 Quartus synthesis report, including the RAM issue."""
from pathlib import Path
import re
import sys
root = Path(__file__).resolve().parent.parent
out = root / 'fpga/de2_ex13/output_files'
mp = out / 'DE2_Ex13.map.rpt'
flow = out / 'DE2_Ex13.flow.rpt'
if not mp.exists() or not flow.exists():
    sys.exit('FAIL: Recompile DE2_Ex13.qpf before checking this new build.')
maptext = mp.read_text(errors='replace')
flowtext = flow.read_text(errors='replace')
if not re.search(r'Flow Status\s*;\s*Successful', flowtext, re.I):
    sys.exit('FAIL: Quartus reports that the new compilation was not successful.')
if 'Warning (276027)' in maptext:
    sys.exit('FAIL: Warning 276027 remains: unsafe dual-clock inferred RAM.')
start = maptext.find('; Analysis & Synthesis RAM Summary')
if start < 0:
    sys.exit('FAIL: RAM summary was not found; inspect the Quartus report manually.')
end = maptext.find('; Registers Removed During Synthesis',start)
summary = maptext[start:end if end > 0 else start+10000]
if re.search(r'\b(regfile_dbg|dmem_dbg)\b.*\bALTSYNCRAM\b',summary,re.I):
    sys.exit('FAIL: Register file or data memory was still inferred as a block RAM.')
print('PASS: Quartus full compilation succeeded.')
print('PASS: No dual-clock RAM warning 276027.')
print('PASS: regfile_dbg and dmem_dbg are not ALTSYNCRAM in synthesis summary.')
print('NEXT: Also run python3 verify_de2_package.py --compiled 13 to validate 95 pins.')
