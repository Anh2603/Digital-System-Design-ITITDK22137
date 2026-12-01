DSD HOMEWORK 4B - F05 QUARTUS PROJECTS
Student: Nguyen Trung Anh | ITITDK22137

Contents:
Binary/washer_bin.qpf        - Open in Quartus for binary FSM
Binary/washer_bin.qsf        - Cyclone II EP2C35F672C6; includes washer_bin.v
Binary/washer_bin.v          - RTL (unchanged from Homework 4B)
OneHot/washer_onehot.qpf     - Open in Quartus for one-hot FSM
OneHot/washer_onehot.qsf     - Cyclone II EP2C35F672C6; includes washer_onehot.v
OneHot/washer_onehot.v       - RTL (unchanged from Homework 4B)

Instructions:
1. Extract the whole ZIP into a regular local folder (not in the ZIP preview).
2. Quartus II > File > Open Project > Binary/washer_bin.qpf.
3. Verify project files: Assignments > Settings > Files includes washer_bin.v.
4. Processing > Start > Start Analysis & Synthesis.
5. Capture the report for Figure F05.4; record actual register and combinational resource counts.
6. File > Open Project > OneHot/washer_onehot.qpf.
7. Repeat synthesis for Figure F05.5, using the same device and Quartus version.

Note: No FPGA board is required for F05. Do not add the testbench to synthesis projects.
Quartus may automatically re-encode FSMs: inspect the State Machines section to confirm the
implemented encoding before claiming a binary-vs-one-hot resource comparison.
No synthesis results are prefilled or claimed by this ZIP.
