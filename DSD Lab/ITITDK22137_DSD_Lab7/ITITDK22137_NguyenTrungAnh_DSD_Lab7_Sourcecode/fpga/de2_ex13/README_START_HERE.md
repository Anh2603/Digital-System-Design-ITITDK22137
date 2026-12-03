**EX13 HARDWARE REPAIR NOTICE (December 2026):** For the uploaded DE2 Ex13
project, read `EX13_HARDWARE_REPAIR_README.md` first. Its FPGA
Register File and Data Memory were repaired to avoid unsafe block-RAM
inference. You must recompile Ex13 and DO NOT use an older `.sof`.

**IMPORTANT - PIN MAP FIX:** This is the FIXED project. Before programming, read `DE2_PIN_FIX_README.md` and verify the Quartus-generated pins with `python3 verify_de2_package.py --compiled 1`. Do not reuse `.sof` files from the old ZIP.

# DSD Lab 7 - Full DE2-Cyclone II package

**Student:** Nguyen Trung Anh | **ID:** ITITDK22137

**Board:** Original Terasic **DE2, Cyclone II EP2C35F672C6** (NOT DE2-115/Cyclone IV, DE10-Lite/MAX10 or Basys 3).

This is a **STANDALONE, COMPLETE SOURCE ZIP**. Extract the ZIP to its own folder; you do not need to merge the earlier Ex01 patch. The original Lab 7 project tree (`src/`, `tb/`, `steps/`, `prog/`, `run_lab.sh`, and `fpga/`) remains included. To keep old screenshots, copy your existing `Report_Evidence/` images into the matching directories in this new folder.

## 1 - Simulation in Ubuntu WSL
Open Ubuntu in the extracted project root (directory containing `run_lab.sh`). Run:

```bash
bash scripts/run_evidence.sh 1
bash scripts/run_evidence.sh 2
bash scripts/run_evidence.sh 13
bash run_lab.sh all
```

Log files are saved in `Report_Evidence/ExXX/`. Actual PNG screenshots need to be taken and saved manually; see the individual ExXX/README.txt files.

**Ex0 and Ex5-12** require no FPGA programming in this manual; they are simulation/verification. **Ex1-4 and Ex13** have FPGA hardware evidence. Do NOT use Quartus to run Ex5-12.

## 2 - Quartus for DE2 Cyclone II

| Lab | Project to open in Quartus II 13.0 SP1 | Evidence |
|-----|---------------------------------------|----------|
| E01.3a-d | `fpga/de2_ex01/DE2_Ex01.qpf` | pipeline register load/stall/flush |
| E02.3a-e | `fpga/de2_ex02/DE2_Ex02.qpf` | mux/adder/comparator |
| E03.3a-e | `fpga/de2_ex03/DE2_Ex03.qpf` | ALU arithmetic/logic |
| E04.3a-j | `fpga/de2_ex04/DE2_Ex04.qpf` | pipelined control decoding |
| E13.2-4 | `fpga/de2_ex13/DE2_Ex13.qpf` | full pipelined MIPS CPU |

Open one `.qpf` at a time. Check device **EP2C35F672C6** under Assignments > Device; Processing > Start Compilation; then Programmer > USB-Blaster JTAG; select the generated `output_files/DE2_ExNN.sof`. Do not try to load `.sof` files for other board types.

**E13 ROM file:** `fpga/de2_ex13/mipstest.hex`. It is included next to the `.qpf` and referenced by `cpu_board` through `$readmemh`. If synthesis reports an initialization file error, ensure this file exists in the Quartus project working directory. Quartus may report timing warnings for internally generated manual/slow CPU clocks; read its Timing Analyzer report rather than interpreting a successful fit as timing closure.

## 3 - Controls

All projects use **KEY0 = RESET**, **KEY1 = STEP** (both active-low). The onboard `CLOCK_50` drives debounce and the CPU divider. Hold/release the key long enough for debounce (~11 ms). Unused switches 10-17 are ignored.

**E01:** SW7..0 data, SW8 enable, SW9 clear; HEX1..0/LEDR7..0 output. Reset/load AA; stall 55 leaves AA; flush 77 gives 00; reload 3C, stall+clear retains 3C.

**E02:** SW3..0 A; SW7..4 B; SW9..8 selector; HEX3..0 output; LEDR9 equality. See `fpga/de2_ex02/README.md`.

**E03:** SW3..0 signed A; SW7..4 signed B; SW9..8 ALU op; HEX3..0 ALU result; LEDR9 zero. See Ex03 README.

**E04:** SW3..0 instruction index 0..9; LEDR9..0 control bits. See Ex04 README.

**E13:** SW9 RUN; SW8 upper/lower half; SW7..5 debug field select; SW4..0 address. HEX3..0 debug value, LEDR9 done, LEDR8 memory write, LEDR0..3 hazard indicators; see Ex13 README.

## 4 - Validation and limits

- DE2 pin assignments verified **statically** against the student-provided DE2 CSV (95 exact I/O assignments per project, no repeated FPGA pins).
- Five separate Quartus project paths and their Verilog dependencies are checked.
- Existing original RTL, tests and scripts are preserved without modifications; see `ORIGINAL_SOURCE_SHA256.txt`.
- **No Quartus compilation, physical FPGA test, or `.sof` generation** was possible in the file-preparation environment. Quartus/DE2 confirmation must be performed on the user's Windows machine.
- The project's pre-existing `logs/` contain original reference logs, not actual new execution evidence.

**Important:** If Quartus fails to compile E13 or a hardware case disagrees with the report, record the error and fix it using the observed diagnostics. Do not claim a PASS from source-level static validation alone.
