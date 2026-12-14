"""Convert a raw RV32I little-endian image to a 16 KiB Verilog RAM image."""
import sys
from pathlib import Path
from rv32asm import save_hex

data = Path(sys.argv[1]).read_bytes()
data += bytes((-len(data)) % 4)
save_hex([int.from_bytes(data[i:i+4],'little') for i in range(0,len(data),4)],sys.argv[2])
