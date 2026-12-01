# DSD Multicycle MIPS - Terasic DE2 (Cyclone II) conversion

This package is adapted from `DSD_Lab_MultiCycle_code.zip` and the separate
`DE2-115_board_files_v3.zip` for the ORIGINAL **DE2 with Cyclone II** FPGA.
The two original board-specific Verilog wrappers were renamed and parameterized;
all peripheral locations below were derived from the uploaded
`DE2_pin_assignments_Cyclone_II(2).csv` (saved in `fpga/de2_cyclone_ii_pin_reference.csv`).

**Target device:** Cyclone II **EP2C35F672C6**, NOT Cyclone IV EP4CE115.
**Recommended legacy software:** Quartus II 13.0 SP1 **with Cyclone II device support** (download: https://www.altera.com/downloads/fpga-development-tools/quartus-ii-web-edition-design-software-version-13-0sp1-windows), not modern Quartus Prime Lite releases that have dropped Cyclone II.
**Caution:** This package is statically verified but NOT yet synthesized on a
Cyclone II nor programmed on a physical DE2 board. See `TEST_REPORT.md`.

## Open projects in Quartus II (Windows)

1. Unzip into a short folder path WITHOUT spaces (for example `D:\DSD_DE2_Lab6\`);
   do not move `src/`, `fpga/`, or `quartus/` relative to one another.
2. Quartus II -> File -> Open Project:
   - `quartus/DE2_CycloneII_Lab/DE2_CycloneII_Lab.qpf` (Lab Exercises 0-5, 9)
   - `quartus/DE2_CycloneII_CPU/DE2_CycloneII_CPU.qpf` (Lab Exercise 11)
3. Confirm `Assignments -> Device` reports **EP2C35F672C6**, not EP4CE115.
4. For `DE2_CycloneII_Lab` only: edit the **first line containing parameter LAB**
   in `fpga/top_de2_cyclone_ii_lab.v` to select 0, 1, 2, 3, 4, 5, or 9.
   Keep `DB=19` on hardware for the 50 MHz clock.
5. Processing -> Start Compilation. Review `Compilation Report` and warnings.
   Synthesis and pin fit MUST succeed. No `.sof` is bundled because Quartus
   is not installed in the creation environment.
6. Connect USB-Blaster, set `RUN/PROG` on RUN (if present), Tools -> Programmer,
   Hardware Setup -> USB-Blaster; add `output_files/<project>.sof`, Start.
7. If the build complains about missing `memfile.dat`, verify that it is in
   the **same directory as the respective `.qpf`**. Lab project uses the
   `prog/main/` image, CPU project uses `prog/fpga/` image.

## Physical controls

- `CLOCK_50` = PIN_N2, oscillator 50 MHz.
- `KEY[0]` = reset, `KEY[1]` = step; both active-low.
- `SW[9:0]` = Lab demonstration inputs. LEDs are `LEDR[9:0]`.
- Lab project: `HEX3..HEX0` show a 16-bit value; `HEX7..HEX4` OFF.
- CPU project: `SW[9]` run mode, `SW[7:5]` debug selector,
  `SW[4:0]` register/word address. `HEX7..HEX0` show full 32-bit value.
  `LEDR[3:0]` state, LEDR7 CPU clock, LEDR8 memory write, LEDR9 done.
- CPU debug selections: 000 PC; 001 IR; 010 ALUOut; 011 R[address];
  100 Mem[4*address]; 101 cycles; 110 Adr; 111 WriteData.

## Quick board checks

- **LAB 0:** Set SW[9:0]=`10 1010 0101` -> HEX3..0=`02A5`, LEDR9,7,5,2,0 on.
- **LAB 1:** Set SW[7:0]=`11 10 01 00`, SW[9:8]=`10` -> HEX0=`2`.
- **LAB 2:** Enable `SW8=1`, SW7..0=`01010110` (0x56), press KEY1;
  HEX1..0=`56`. Set SW8=0 and change data; another press should hold 0x56.
- **LAB 9:** Set SW[5:0] to ADDI opcode 0x08, press KEY0 for reset,
  then press KEY1 repeatedly; LEDR[3:0] states S0->S1->S9->S10->S0.
- **CPU:** Press KEY0 to reset; with SW9=0, four presses on KEY1 execute
  first ADDI. Set SW7:5=3 and SW4:0=2 -> HEX7..0=00000005.
  Set SW9=1 for RUN; when done LEDR9=1, select SW7:5=4 and SW4:0=21;
  HEX7..0 should show 00000007 (Mem[84]).

## Simulation before hardware

In WSL/Ubuntu, inside this extracted package:

```bash
sudo apt update && sudo apt install -y iverilog gtkwave
chmod +x run_lab.sh scripts/run_de2_smoke.sh
./run_lab.sh 6              # Exercise 6 (Fetch Path), no FPGA needed
./run_lab.sh all            # original testbenches
./scripts/run_de2_smoke.sh   # new DE2 wrapper smoke tests
```

Open VCD in GTKWave from `sim/`, for example `gtkwave sim/dp_fetch.vcd`.
The DE2 smoke test uses shortened debounce parameters **only in testbench**.
Do not use the simulation settings DB=2 or DIV=2 on hardware.

## Scope and restrictions

The PDF/DOCX lab manual refers to Lab Exercise 6 (fetch path) as simulation
only. FPGA hardware is requested for Lab Exercises 0-5, 9, and 11.
Exercise 12 may optionally need the board. These projects are **board wrappers**,
not an alteration of the MIPS instruction logic or of the Lab 6 testbench.
The original DE10-Lite/Basys3 files are retained for reference but are NOT
included in the new DE2 Quartus projects; do not select those as the top entity.

The CPU uses a slow/generated clock for this teaching demo; switching RUN
and STEP while active can cause an extra clock edge. Reset before testing.
The asynchronous memory reads can use logic elements rather than inferred
block RAM on Cyclone II; inspect resource reports and timing warnings.
