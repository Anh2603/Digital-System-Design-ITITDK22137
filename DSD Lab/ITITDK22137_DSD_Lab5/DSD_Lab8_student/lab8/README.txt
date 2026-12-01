DIGITAL SYSTEM DESIGN LAB 5 - DE2/CYCLONE II READY PACKAGE
Student ID: ITITDK22137
Source folder lab8 is the original lab's internal naming (do not rename it).

WHAT HAS BEEN COMPLETED
- 11 previously incomplete student Verilog files were replaced with the matching instructor solutions.
- Quartus symbol files (.bsf) were prepared for 18 modules.
- Report-only Figure E1.1 schematic: quartus/E1_1_Block_Symbols.bdf
- Quartus project for symbol work: quartus/lab5_blocks.qpf (top-level alu)
- Quartus project for hardware Experiment 5: quartus/lab8.qpf (top-level lab8_top)
- Quartus project for hardware Experiment 6: quartus/lab8_exp6.qpf (top-level lab8_top)
- Physical pin map reused from your original DE2/Cyclone II Lab4 project (not DE2-115).
- Prepared simulation data (.dat and *_trace.tv) in lab8 root for ModelSim $readmemh.
- ModelSim scripts sim/ex1.do through sim/ex6.do.

FIRST THING TO OPEN IN QUARTUS
1. Unzip the folder (do NOT open the ZIP directly).
2. Quartus II 9.0 or 13.0 SP1 -> File -> Open Project...
3. Browse to lab8/quartus/lab5_blocks.qpf
4. File -> Open... -> lab8/quartus/E1_1_Block_Symbols.bdf
5. Figure E1.1 has nine visible unconnected block symbols. Screenshot only; do NOT compile the BDF.
6. If your Quartus version rejects any pre-generated .bsf, open the matching rtl/xyz.v
   and File -> Create/Update -> Create Symbol Files for Current File,
   then re-open the BDF. The original Verilog remains unchanged.

FIRST THING TO RUN IN MODELSIM
1. Open ModelSim 6.4a.
2. File -> Change Directory... -> browse to the extracted lab8 root.
3. Transcript: do sim/ex1.do
4. Capture the PASS transcript as Figure E1.2 and ALU waveform as Figure E1.3.
5. For E2-E6, use do sim/ex2.do through ex6.do.
6. If you see no waveform, inspect the Transcript, particularly $readmemh/path errors.

FPGA EXPERIMENT 5 / 6
- Use lab8.qpf (E5), lab8_exp6.qpf (E6), and correct DE2 Cyclone II device EP2C35F672C6.
- Lab8 output: quartus/output_files/lab8.sof
- Lab8_exp6 output: quartus/output_files/lab8_exp6.sof
- Only program a .sof compiled by YOUR Quartus for EP2C35F672C6.
- Original KEY[0]/KEY[1], SW[17:0], HEX[0:7], LEDR, LEDG ports are assigned.
- Verify compilation, pin planner, programmer auto-detect and board behavior before taking photos.
- The E6 board top file uses PROG1=test_ext.dat without editing the E5 board code.

LIMITS OF OFFLINE VERIFICATION
- Source differences and ZIP integrity are verified; the .bsf and .bdf formats were generated
  from documented Quartus S-expression examples but not opened in Quartus here.
- Actual ModelSim PASS, Quartus device fitting, timing Fmax and board operation
  have NOT been tested in this environment: they require your Windows tools and DE2.
- Physical pin source is the Lab4 DE2 QSF that you used before, rather than a DE2-115 CSV.
