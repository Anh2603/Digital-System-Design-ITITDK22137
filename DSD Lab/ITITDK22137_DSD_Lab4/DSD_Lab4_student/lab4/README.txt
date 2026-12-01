DSD Lab 4: ORIGINAL ALTERA DE2 / Cyclone II EP2C35F672C6
==========================================================
Open the project in QUARTUS II 9.0 (or a version supporting Cyclone II).
FILE: quartus/lab4.qpf; TOP: lab4_e1_top.
Target device: EP2C35F672C6; board: original DE2 (NOT DE2-115).

Folders:
 rtl/   : processor building blocks, E1-E10 Verilog modules
 board/ : board helper modules and 10 lab4_eN_top, 106 DE2 physical pin map
 tb/    : testbenches
 prog/  : 64 x 32-bit MIPS instruction ROM data and assembler
 sim/   : ModelSim .do files and Icarus scripts
 quartus/: lab4 project with all required HDL and DE2 pin assignments

Quick start: HUONG_DAN_QUARTUS_KIT.txt
Build E1 first. Recompile after selecting each new experiment top.
For E4/E5, run prepare_rom.bat to copy ROM then FULL COMPILE.
ROM .dat is incorporated into the .sof during compilation; no separate .dat upload.
Program the freshly compiled EP2C35 .sof in JTAG with RUN/PROG set to RUN.

No .sof included (requires Quartus compile on your Windows PC).
The file is not hardware verified; see VERIFICATION_STATUS.txt.
