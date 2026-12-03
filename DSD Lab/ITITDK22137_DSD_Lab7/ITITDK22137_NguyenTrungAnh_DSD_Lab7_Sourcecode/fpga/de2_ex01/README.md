# Lab 7 Exercise 1 - DE2 Cyclone II Quartus project

This project targets the ORIGINAL DE2 board (EP2C35F672C6), **not** the DE2-115, DE10-Lite or Basys 3.

## Compile on Windows
1. Launch **Quartus II 13.0 SP1** with Cyclone II device support installed.
2. Open `DE2_Ex01.qpf` in this folder.
3. Confirm Device `EP2C35F672C6` under Assignments > Device.
4. Choose Processing > Start Compilation. Inspect the Fitter and pin-assignment reports.
5. Only after successful compilation, use Tools > Programmer > USB-Blaster (JTAG), then load `output_files/DE2_Ex01.sof` and click Start.
6. If Windows or Quartus reports programming errors, stop and investigate; do not substitute a board-incompatible .sof.

KEY[0] is RESET and KEY[1] is STEP, both active-low; hold each button for more than 11 ms and then release.
Unused switches 10..17 and unused HEX digits are ignored or switched off.

## Exercises / expected behavior
E01.3a Reset/load: SW9=0 SW8=1 SW[7:0]=AA; reset KEY0; STEP KEY1 -> HEX1:HEX0=AA.
E01.3b Stall: SW9=0 SW8=0 input=55; STEP -> AA.
E01.3c Flush: SW9=1 SW8=1 input=77; STEP -> 00.
E01.3d First load 3C (SW9=0 SW8=1), STEP -> 3C; then SW9=1 SW8=0 input=99, STEP -> 3C.

## Verification status
- 95 I/O assignments checked against student-supplied DE2 CSV by an offline validator.
- QSF files reference real, bundled RTL files; no Verilog design modules were renamed.
- NOT compiled by Quartus in the preparation environment (no Quartus installed).
- NOT tested on physical DE2 and no .sof binary is provided.
- Simulate the original source with `bash run_lab.sh 1` from the Lab 7 root before using the kit.
