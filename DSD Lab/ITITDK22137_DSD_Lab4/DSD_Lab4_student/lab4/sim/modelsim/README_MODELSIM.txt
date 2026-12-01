DSD Lab 4 - ModelSim scripts

1. Start ModelSim and change to the lab4 root directory (the directory that contains rtl, tb, board, prog and sim).
2. Run one experiment with, for example:

   do sim/modelsim/E1.do

3. Each script compiles the required files, loads the correct testbench, adds the important signals, runs to completion and zooms the waveform.
4. Expected final transcript result: 0 errors -> PASS.
5. Experiment 6 has two testbenches. Run both scripts separately:

   do sim/modelsim/E6_mux.do
   do sim/modelsim/E6_signext.do

   Both runs must end with PASS. E6.do is an alias for the first (mux) run and prints a reminder for the second.
6. For E4/E5 the script copies prog/lab4_prog.dat to the simulation working directory. E8 similarly copies tb/alu.tv.

Scripts: E1.do through E10.do.
