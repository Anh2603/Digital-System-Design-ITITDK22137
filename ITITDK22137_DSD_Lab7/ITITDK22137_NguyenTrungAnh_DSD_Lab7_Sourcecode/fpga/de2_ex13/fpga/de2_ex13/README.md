# Lab 7 Exercise 13 - DE2 Cyclone II Quartus project

This project targets the ORIGINAL DE2 board (EP2C35F672C6), **not** the DE2-115, DE10-Lite or Basys 3.

## Compile on Windows
1. Launch **Quartus II 13.0 SP1** with Cyclone II device support installed.
2. Open `DE2_Ex13.qpf` in this folder.
3. Confirm Device `EP2C35F672C6` under Assignments > Device.
4. Choose Processing > Start Compilation. Inspect the Fitter and pin-assignment reports.
5. Only after successful compilation, use Tools > Programmer > USB-Blaster (JTAG), then load `output_files/DE2_Ex13.sof` and click Start.
6. If Windows or Quartus reports programming errors, stop and investigate; do not substitute a board-incompatible .sof.

KEY[0] is RESET and KEY[1] is STEP, both active-low; hold each button for more than 11 ms and then release.
Unused switches 10..17 and unused HEX digits are ignored or switched off.

## Exercises / expected behavior
SW9 RUN mode (0=STEP via KEY1, 1=slow automatic). KEY0 reset.
SW8 selects lower/upper 16-bit value. SW7..5: 0=PCF, 1=InstrD, 2=ALUOutM, 3=Reg[addr], 4=Mem[addr], 5=cycle counter, 6=address, 7=store data.
SW4..0 chooses debug register or memory WORD address. HEX3..0 displays 16-bit half.
After 26 manual steps: done LEDR9=1; Mem[84] word index 21 -> 0007; Mem[80] index 20 -> 0007; R2=0007, R7=0007.
For the exact seven STEP evidence cases, see report E13.3a-g and E13.4a-f.
The program ROM image fpga/de2_ex13/mipstest.hex MUST be present when compiling; Quartus may emit ROM inference warnings.

## Verification status
- 95 I/O assignments checked against student-supplied DE2 CSV by an offline validator.
- QSF files reference real, bundled RTL files; no Verilog design modules were renamed.
- NOT compiled by Quartus in the preparation environment (no Quartus installed).
- NOT tested on physical DE2 and no .sof binary is provided.
- Simulate the original source with `bash run_lab.sh 13` from the Lab 7 root before using the kit.
