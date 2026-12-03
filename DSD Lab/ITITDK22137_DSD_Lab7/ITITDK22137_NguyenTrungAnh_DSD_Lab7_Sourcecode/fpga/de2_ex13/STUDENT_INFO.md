# Digital System Design Laboratory - Lab 7

Student: Nguyen Trung Anh
Student ID: ITITDK22137
Lab: Lab 7 - Design of a Pipelined MIPS Processor on an FPGA Kit
FPGA kit used for this course: Terasic DE2-Cyclone II (EP2C35F672C6)

## Source package

This archive is organized for student submission and local lab execution.
The original Verilog source code, testbenches, MIPS assembly programs,
Python scripts, shell scripts, reference logs, and provided FPGA files
are kept byte-for-byte unchanged. Only the outer folder has been renamed,
and this student information file has been added.

## Run simulations using WSL Ubuntu

1. Extract this ZIP to a folder on drive D (or another writable location).
2. Open WSL Ubuntu and change to the extracted folder.
3. Verify tools: iverilog -V; vvp -V; python3 --version; gtkwave --version
4. Run the exercises as needed, for example:

   bash run_lab.sh 1
   bash run_lab.sh 2
   bash run_lab.sh 13
   bash run_lab.sh all

The reference README.txt documents each exercise and the scripts.
Generated simulation files will be placed in sim/ during execution.

## FPGA board compatibility warning

The ORIGINAL source pack includes DE10-Lite and Basys 3 FPGA wrappers
and constraints. It does NOT include a tested DE2-Cyclone II Quartus
project or confirmed EP2C35F672C6 pin assignments. Do not program the
DE2-Cyclone II with the supplied DE10-Lite/Basys 3 constraints.
Hardware implementation for Exercises 1-4 and 13 will require a
board-specific verified DE2-Cyclone II top-level, pin assignments,
and a successful Quartus compile before testing on the actual kit.

## Submission

Suggested report file: ITITDK22137_NguyenTrungAnh_DSD_Lab7_Prepared_Report_v3.docx
Suggested ZIP file: ITITDK22137_NguyenTrungAnh_DSD_Lab7_Source.zip
Include actual simulation screenshots and FPGA photographs in the report
only after running the corresponding tests yourself.


## Native DE2 Cyclone II release
Five Quartus projects for E01-E04 and E13 are in `fpga/de2_exXX/`. Board target EP2C35F672C6. See README_START_HERE.md.
