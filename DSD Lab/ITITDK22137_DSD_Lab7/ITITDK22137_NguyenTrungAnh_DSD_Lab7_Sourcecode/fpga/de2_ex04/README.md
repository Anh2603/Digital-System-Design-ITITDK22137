# Lab 7 Exercise 4 - DE2 Cyclone II Quartus project

This project targets the ORIGINAL DE2 board (EP2C35F672C6), **not** the DE2-115, DE10-Lite or Basys 3.

## Compile on Windows
1. Launch **Quartus II 13.0 SP1** with Cyclone II device support installed.
2. Open `DE2_Ex04.qpf` in this folder.
3. Confirm Device `EP2C35F672C6` under Assignments > Device.
4. Choose Processing > Start Compilation. Inspect the Fitter and pin-assignment reports.
5. Only after successful compilation, use Tools > Programmer > USB-Blaster (JTAG), then load `output_files/DE2_Ex04.sof` and click Start.
6. If Windows or Quartus reports programming errors, stop and investigate; do not substitute a board-incompatible .sof.

KEY[0] is RESET and KEY[1] is STEP, both active-low; hold each button for more than 11 ms and then release.
Unused switches 10..17 and unused HEX digits are ignored or switched off.

## Exercises / expected behavior
SW[3:0] chooses 0 ADD, 1 SUB, 2 AND, 3 OR, 4 SLT, 5 LW, 6 SW, 7 BEQ, 8 ADDI, 9 JUMP.
LEDR[9:0] = RegWrite,RegDst,ALUSrc,Branch,MemWrite,MemtoReg,Jump,ALUControl[2:0].
Expected LEDR[9:0] by select: 0=1100000010; 1=1100000110; 2=1100000000; 3=1100000001; 4=1100000111; 5=1010010010; 6=0010100010; 7=0001000110; 8=1010000010; 9=0000001010.

## Verification status
- 95 I/O assignments checked against student-supplied DE2 CSV by an offline validator.
- QSF files reference real, bundled RTL files; no Verilog design modules were renamed.
- NOT compiled by Quartus in the preparation environment (no Quartus installed).
- NOT tested on physical DE2 and no .sof binary is provided.
- Simulate the original source with `bash run_lab.sh 4` from the Lab 7 root before using the kit.
