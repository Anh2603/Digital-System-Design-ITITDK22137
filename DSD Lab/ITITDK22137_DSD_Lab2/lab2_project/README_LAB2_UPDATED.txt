DSD Lab 2 - Quartus II 13.0 SP1, DE2 Cyclone II EP2C35F672C6
Student ID: ITITDK22137; decimal last four digits 2137, embedded as hex 16'h2137 in Ex1, Ex4, Ex6.

Changes:
- Completed TODO logic in Ex3, Ex4, Ex5, Ex6 and bcd_counter_vhd.vhd.
- Preserved finished Ex1/Ex2 logic; changed Ex1 LEDG port width from 9 to 8 to match DE2.
- All top-level LEDG ports are now [7:0] (DE2 has 8 green LEDs).
- Ex3 manual clock indicator moved from LEDG8 (DE2-115-only) to LEDG7.
- Quartus project source paths corrected from ../lab2/ to local files.
- DE2 location assignments pared down to only the 105 pins used by these labs and checked against DE2_pin_assignments_Cyclone_II(1).csv.
- Existing quartus .qpf and revision lab2_ex1.qsf retained. Top-level currently lab2_ex2, as in uploaded ZIP. Switch top-level in Assignments > Settings > General for each experiment, then recompile.
- Timing file lab2.sdc added to project for CLOCK_50.
- The included tb_lab2.v is a simulator testbench and should not be compiled into FPGA.
- The source and pin mapping were statically inspected, but hardware compilation and board tests were NOT executed here. You must compile each top-level and confirm behavior on your own DE2 kit.
- A deliberate inferred latch warning in Ex3 is expected because d_latch is the goal of that experiment.
- Output programming files (*.sof) from the old build were removed: recompile after extracting.

Use this ZIP to REPLACE your previous lab2_project folder, or extract beside it, not over an open Quartus instance.
