# Homework 7 (Lecture 10B) - SystemVerilog Assertions

## Important: reconstructed source, NOT lecturer-supplied files

The lecturer provided only `Homework_7(2).docx`. This package was independently
reconstructed from the assignment's descriptions, code snippets, scenarios and
run commands. It is NOT a recovered official `10B_sva` distribution. Results,
random seeds, logs, and a few clock labels may differ from the original sources.
Never claim these are the lecturer's exact original logs. Record the actual
cycle/time shown when you run the simulation.

## Requirements
- WSL2 Ubuntu on Windows 11
- Verilator 5.x (`verilator --version`)
- g++, make (`sudo apt install -y verilator build-essential`)
- bash

## Install/unzip
1. Extract `10B_sva.zip` to `D:\UNIVERSITY\DSD Theo\Homework 7\`.
2. Verify the folder is `D:\UNIVERSITY\DSD Theo\Homework 7\10B_sva\`, with 11 numbered subfolders and `scripts/`.
3. Open Ubuntu and enter:

```bash
cd '/mnt/d/UNIVERSITY/DSD Theo/Homework 7/10B_sva/01_immediate_assertions'
chmod +x ./run.sh ../../scripts/vrun.sh
./run.sh
```

Every example folder also accepts `bash run.sh` (works even if Windows removes
Unix executable permissions). Once the scripts are executable, `./run.sh` works.

## Workflow
- Run correct: `cd 10B_sva/<example>` then `./run.sh`.
- For bug variants, use the commands listed in the table below.
- Copy `sim.log` (full simulation output) / terminal screenshot to Evidence.
- Each example generates `compile.log` with compiler warnings and `wave.vcd`
  (if the testbench enables dumping). Open the VCD in GTKWave if needed.
- Build artifacts `obj_dir/` are produced by the run and are not shipped.
- Some experiments from the Word file require editing source lines and re-running;
  they are intentionally NOT pre-solved in this ZIP.

| Example | Folder | Default run | Additional run |
|---|---|---|---|
| 01 | `01_immediate_assertions` | `./run.sh` | `../../scripts/vrun.sh tb designs.sv tb.sv -- +define+BUG` |
| 02 | `02_concurrent_basics` | `./run.sh` | - |
| 03 | `03_implication` | `./run.sh` | - |
| 04 | `04_delays_repetition` | `./run.sh` | - |
| 05 | `05_sampled_value_functions` | `./run.sh` | `../../scripts/vrun.sh tb fsm.sv tb.sv -- +define+BUG` |
| 06 | `06_disable_iff_reset` | `./run.sh` | - |
| 07 | `07_sequence_operators` | `./run.sh` | - |
| 08 | `08_local_variables` | `./run.sh` | `../../scripts/vrun.sh tb pipe.sv tb.sv -- +define+BUG` |
| 09 | `09_fifo_checker_bind` | `./run.sh` | `../../scripts/vrun.sh tb fifo.sv fifo_sva.sv tb.sv -- +define+BUG_FULL`; `../../scripts/vrun.sh tb fifo.sv fifo_sva.sv tb.sv -- +define+BUG_COUNT` |
| 10 | `10_valid_ready_protocol` | `./run.sh` | `../../scripts/vrun.sh tb tb.sv ++ +BAD` |
| 11 | `11_cover_assume_control` | `./run.sh` | `../../scripts/vrun.sh tb tb.sv -- +define+BUG_BOTH` (extra experiment) |

An optional `12_partF_practice` directory contains an editable practice scaffold
for P1-P6. The Word file requires you to write **your own** passing/failing
scenarios; do not submit the scaffold as independent work without adapting and
running your actual tests.

## Troubleshooting
- `Permission denied`: `bash run.sh`, or `chmod +x run.sh ../../scripts/vrun.sh`.
- `verilator: command not found`: check the Ubuntu installation.
- Compile errors: inspect the local `compile.log` and share it for diagnosis.
- Assertion failures in buggy variants are intentional; a nonzero exit may be normal.
- If GTKWave is unavailable: `sudo apt install -y gtkwave`.

## Source basis
Assignment: `Homework 2 - SystemVerilog Assertions`, Lecture 10B, 23 pages.
This package provides simulation files; it does not fill the assignment report.
