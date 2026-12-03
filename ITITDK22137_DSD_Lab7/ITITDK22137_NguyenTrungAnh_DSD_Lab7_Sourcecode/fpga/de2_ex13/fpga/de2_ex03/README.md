# Lab 7 Exercise 3 - DE2 Cyclone II Quartus project

This project targets the ORIGINAL DE2 board (EP2C35F672C6), **not** the DE2-115, DE10-Lite or Basys 3.

## Compile on Windows
1. Launch **Quartus II 13.0 SP1** with Cyclone II device support installed.
2. Open `DE2_Ex03.qpf` in this folder.
3. Confirm Device `EP2C35F672C6` under Assignments > Device.
4. Choose Processing > Start Compilation. Inspect the Fitter and pin-assignment reports.
5. Only after successful compilation, use Tools > Programmer > USB-Blaster (JTAG), then load `output_files/DE2_Ex03.sof` and click Start.
6. If Windows or Quartus reports programming errors, stop and investigate; do not substitute a board-incompatible .sof.

KEY[0] is RESET and KEY[1] is STEP, both active-low; hold each button for more than 11 ms and then release.
Unused switches 10..17 and unused HEX digits are ignored or switched off.

## Exercises / expected behavior
SW[3:0] = signed 4-bit A; SW[7:4] = signed 4-bit B; SW[9:8] = operation 00 ADD, 01 SUB, 10 AND, 11 SLT.
E03.3a A=3 B=2 op=00 -> HEX3..0=0005 LEDR9=0.
E03.3b A=3 B=3 op=01 -> 0000 LEDR9=1.
E03.3c A=2 B=D (-3) op=01 -> 0005 LEDR9=0.
E03.3d A=8 (-8) B=1 op=11 -> 0001 LEDR9=0.
E03.3e A=6 B=3 op=10 -> 0002 LEDR9=0.

## Verification status
- 95 I/O assignments checked against student-supplied DE2 CSV by an offline validator.
- QSF files reference real, bundled RTL files; no Verilog design modules were renamed.
- NOT compiled by Quartus in the preparation environment (no Quartus installed).
- NOT tested on physical DE2 and no .sof binary is provided.
- Simulate the original source with `bash run_lab.sh 3` from the Lab 7 root before using the kit.
