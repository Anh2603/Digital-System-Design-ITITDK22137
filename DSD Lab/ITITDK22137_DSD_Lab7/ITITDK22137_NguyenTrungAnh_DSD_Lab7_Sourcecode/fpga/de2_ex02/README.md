# Lab 7 Exercise 2 - DE2 Cyclone II Quartus project

This project targets the ORIGINAL DE2 board (EP2C35F672C6), **not** the DE2-115, DE10-Lite or Basys 3.

## Compile on Windows
1. Launch **Quartus II 13.0 SP1** with Cyclone II device support installed.
2. Open `DE2_Ex02.qpf` in this folder.
3. Confirm Device `EP2C35F672C6` under Assignments > Device.
4. Choose Processing > Start Compilation. Inspect the Fitter and pin-assignment reports.
5. Only after successful compilation, use Tools > Programmer > USB-Blaster (JTAG), then load `output_files/DE2_Ex02.sof` and click Start.
6. If Windows or Quartus reports programming errors, stop and investigate; do not substitute a board-incompatible .sof.

KEY[0] is RESET and KEY[1] is STEP, both active-low; hold each button for more than 11 ms and then release.
Unused switches 10..17 and unused HEX digits are ignored or switched off.

## Exercises / expected behavior
SW[3:0] = A; SW[7:4] = B; SW[9:8] selects mux3 (00 A, 01 B, 10/11 A+B).
E02.3a: A=3 B=5 sel=00 -> HEX3..0=5303, LEDR9=0.
E02.3b: A=3 B=5 sel=01 -> 5305, LEDR9=0.
E02.3c: A=3 B=5 sel=10 -> 5308, LEDR9=0.
E02.3d: A=9 B=9 sel=10 -> 9912, LEDR9=1.
E02.3e: A=F B=F sel=11 -> FF1E, LEDR9=1.

## Verification status
- 95 I/O assignments checked against student-supplied DE2 CSV by an offline validator.
- QSF files reference real, bundled RTL files; no Verilog design modules were renamed.
- NOT compiled by Quartus in the preparation environment (no Quartus installed).
- NOT tested on physical DE2 and no .sof binary is provided.
- Simulate the original source with `bash run_lab.sh 2` from the Lab 7 root before using the kit.
