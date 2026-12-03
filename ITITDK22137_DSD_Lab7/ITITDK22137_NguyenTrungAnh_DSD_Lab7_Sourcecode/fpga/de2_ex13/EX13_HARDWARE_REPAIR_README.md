# DSD Lab 7 / EX13 - DE2 Cyclone II hardware repair

Student: ITITDK22137 - Nguyen Trung Anh
Target: original Terasic DE2 Cyclone II, EP2C35F672C6

## Confirmed observations from the uploaded project
- Quartus compilation of the ORIGINAL uploaded EX13 project succeeded.
- Quartus 13.0 inferred 2 dual-clock RAMs from `fpga/regfile_dbg.v`.
- It warned (276027) that read-during-write behavior was undefined and might
  differ from the RTL simulation.
- `fpga/dmem_dbg.v` was also compiled into clocked-address block RAM, although
  the Verilog code has an asynchronous read port.
- On the physical board, at step 22, the user measured:
  `MemWrite=1`, `ALUOutM=0x54`, `WriteDataM=5`, when `WriteDataM=7` was expected.
  Reg $2 eventually became 7, but `Mem[84]` remained 5 and Done remained 0.

## Hardware-specific fixes
1. `fpga/regfile_dbg.v`: explicitly use one flip-flop bank per register;
   write on falling edge, asynchronously read 3 ports; hardwired zero $0.
   Prevents dual-clock M4K synthesis and undefined read-during-write timing.
2. `fpga/dmem_dbg.v`: explicitly use one flip-flop bank per data-memory word;
   write on rising edge, asynchronously read CPU/debug ports. This prevents
   block RAM read-address latency from breaking the pipeline load stage.
3. Padded the two `mipstest.hex` copies to 64 words with zero-valued NOPs.
   The 19 program instructions remain bit-for-bit unchanged.
4. Preserved all original MIPS datapath, hazard and controller modules.
   No alteration was made to your board pin assignments or switch mappings.

## How to compile and test on Windows
1. Extract this whole package to a NEW folder; keep your old folder as backup.
2. Open `fpga/de2_ex13/DE2_Ex13.qpf` using Quartus II 13.0 SP1.
3. Processing -> Start Compilation (do NOT reuse old .sof).
4. The new Analysis & Synthesis RAM Summary should NOT include `regfile_dbg`
   or `dmem_dbg` as `altsyncram`. Warning 276027 should be absent.
5. Run `python3 scripts/check_ex13_quartus_report.py` in the package root.
   It must PASS the no-dual-clock-RAM checks.
6. The pin assignments remain as in your uploaded DE2_Ex13.qsf; check
   the actual output_files/DE2_Ex13.pin and the compilation warnings.
   Run `python3 verify_de2_package.py --compiled 13` after compilation.
7. Only after a clean compile and pin verification, open Programmer,
   select USB-Blaster / JTAG, add the NEW output_files/DE2_Ex13.sof,
   and program the board.

## How to test on Ubuntu WSL
From the root of this extracted package:

    mkdir -p sim Report_Evidence/Ex13
    bash scripts/test_ex13_repair.sh | tee Report_Evidence/Ex13/E13_repair_simulation.log

`iverilog` and `vvp` must be installed. This tests behavioral RTL, not post-
Quartus timing. The physical-board test is still required.

## Focused FPGA test for the previously failing case
- SW9=0; set display select SW7:5=101 (cycle counter).
- Press KEY0 (RESET); HEX5..HEX0 should show 500000.
- Press KEY1 exactly 22 times; counter should show 500016 and LEDR8 should be 1.
- Without stepping, select SW7:5=111: HEX5..HEX0 should be 700007.
- Select SW7:5=110: HEX5..HEX0 should be 600054.
- Press KEY1 one more time (step 23); LEDR9 (Done) should become 1.
- Select SW7:5=100 and SW4:0=10101 (21): Mem[84] should be 400007.
- Select SW7:5=100 and SW4:0=10100 (20): Mem[80] should be 400007.
- Select SW7:5=011 and SW4:0=00010 (2): R[2] should be 300007.

## Validation limits
The repair has been structurally checked and the source-level behavior
reviewed. In the current environment Icarus Verilog and Quartus are not
installed, so the new build has NOT yet been recompiled or tested on hardware.
Do not claim the hardware fix is verified until the actual board passes.

## Stale build outputs
Quartus `db/`, `incremental_db/` and old `.sof` / `.pof` are NOT included.
A newly compiled SOF is required; never use the previous output_files SOF.
