# DSD Homework 6 - SystemVerilog for Verification (10A_sv_oop)

This is a **newly authored study/practice source pack** made to match the exercises and folder names in `Homework_6_SystemVerilog_for_Verification(1).docx`. It is **not** the lecturer's original source archive and is **not** the same project as `solutions_guides_2_3(1).zip` (which contains other SVA/UVM guides). Source organization, examples, experiment switches, and bug-injection behavior are mapped to the homework, but terminal output and random values may differ from the lecturer's unseen reference logs.

**Hardware:** NO DE2 / DE2-Cyclone II FPGA board, Quartus project, `.qsf` or `.sof` is needed for this homework. This is simulation-only SystemVerilog verification (includes testbench-only classes, mailboxes, covergroups).

## What you need on Windows 11

Recommended: **WSL2 + Ubuntu**. Inside Ubuntu terminal:

```bash
sudo apt update
sudo apt install -y verilator iverilog z3 make g++
verilator --version
iverilog -V
z3 --version
```

Use a recent Verilator 5.x release. Some distributions provide older versions missing support for the constrained randomization or covergroups required by these exercises; **Verilator 5.048 or newer** is preferable when available. Z3 needs to be found on the `PATH` for E06, E08, E10, E11, E12. An optional online alternative is EDA Playground with a commercial simulator, where multi-file ordering may need adjustment.

If the ZIP is on Windows at `D:\\Downloads\\HW6_SystemVerilog_Source_10A_sv_oop.zip`, open WSL and unzip from `/mnt/d/Downloads/`, or unzip with Windows Explorer and open an Ubuntu terminal in the extracted `10A_sv_oop` directory. When unzipping with Windows Explorer, Unix executable permission bits may be lost: run `chmod +x scripts/*.sh */run.sh run_all.sh` in WSL before the first run. You can also run `bash run.sh` without needing executable permission.

## Quick start - Part B (the first three exercises)

Start at `10A_sv_oop/`:

```bash
cd 01_data_types
./run.sh          # E01.1
./run.sh swap     # E01.2: swap struct fields
cd ../01b_four_state_x
./run.sh          # E01b.1: Icarus 4-state X/Z behavior
./run.sh verilator   # E01b.2: optional/comparison run
cd ../02_arrays_queues
./run.sh          # E02.1
./run.sh experiment  # E02.2
```

Take screenshots from your **real terminal** (include the shell prompt/command, local user or date, and output). `run.sh` prints the username/date and command before the log. Never use simulation screenshots from somebody else's run; the grading rubric requires your own evidence.

## Example / experiment map (matches the prepared report)

| Example / folder | Baseline: first figure | Experiment: next figure |
|---|---|---|
| E01 `01_data_types` | `./run.sh` (E01.1) | `./run.sh swap` (E01.2) |
| E01b `01b_four_state_x` | `./run.sh` (Icarus, E01b.1) | `./run.sh verilator` (E01b.2) |
| E02 `02_arrays_queues` | `./run.sh` (E02.1) | `./run.sh experiment` (E02.2) |
| E03 `03_procedural` | `./run.sh` (E03.1) | `./run.sh w3` (E03.2) |
| E04 `04_interface_clocking` | `./run.sh` (E04.1) | `./run.sh skew0`, `./run.sh early` and compare (E04.3). Optional `./run.sh modport` demonstrates Analysis Q5. E04.2 is the **pre-drawn timing diagram** in the report |
| E05 `05_class_basics` | `./run.sh` (E05.1) | `./run.sh shallow` (E05.3). E05.2 is the **handle schematic** in the report |
| E06 `06_inheritance_polymorphism` | `./run.sh` (E06.1) | `./run.sh nonvirtual` (E06.2) |
| E07 `07_static_param_classes` | `./run.sh` (E07.1) | `./run.sh private` (E07.2, **intentional compiler error**) |
| E08 `08_randomization` | `./run.sh` (E08.1) | `./run.sh 1`, `./run.sh 2`, `./run.sh 3` (E08.2) |
| E09 `09_threads_ipc` | `./run.sh` (E09.1) | `./run.sh experiment` (E09.2) |
| E10 `10_functional_coverage` | `./run.sh` (E10.1) | `./run.sh weighted` (E10.2) |
| E11 `11_layered_tb_alu` | `./run.sh` (E11.1) | `./run.sh small` (E11.2); `./run.sh bug` (E11.3); `./run.sh bug_nocorner` (E11.4) |
| E12 `12_layered_tb_fifo` | `./run.sh` (E12.1) | `./run.sh bug_count` (E12.2); `./run.sh bug_full` (E12.3) |

**Caution for E04:** The testbench compares data sampled through a clocking block. Simulator differences in event-region scheduling may change error count in the `early` experiment. The purpose is to examine an **early check** rather than enforce a hardcoded output.

**Caution for E05:** The assignment `p3 = new p1` creates a shallow copy of the class object. Dynamic arrays (of values) are copied, whereas nested class-object handles remain shared if present. Compare with your actual simulator's behavior.

**Caution for E06/E08/E10/E11/E12:** These examples use solver-assisted class randomization and/or functional coverage. They may fail on tools with partial SV support. Using a compatible commercial simulator in EDA Playground is an alternative, but compile commands will differ. This pack targets Verilator's recent syntax, not Icarus (except E01b).

**Caution for E07:** `./run.sh private` is supposed to **FAIL at compile time** because `balance` is declared `local`. The error diagnostic is your correct screenshot for the experiment.

**Caution for E11/E12:** The `BUG` build intentionally reports mismatches and `TEST FAILED`; those are correct for the injected-bug evidence, not an instruction to fix the bug. The FIFO test includes eight explicit drain/read cycles after the required three 100/200/100 traffic phases, so final accepted writes equal accepted reads. State that detail if you discuss exact transaction totals.

## Script behavior

- `scripts/vrun.sh` compiles sources using `verilator --binary --timing --coverage-user -Wno-fatal -j 2`; compiler output is saved to `build_tb.log` or `build_tb_top.log`.
- The executable is generated in `obj_dir_tb/` or `obj_dir_tb_top/`, and the terminal output is saved to `sim.log` while also printed on screen.
- The script accepts compiler flags after `--` and runtime arguments after `++`, e.g.:

```bash
cd 11_layered_tb_alu
../../scripts/vrun.sh tb_top alu_if.sv alu_pkg.sv alu.sv tb_top.sv ++ +NUM=20
../../scripts/vrun.sh tb_top alu_if.sv alu_pkg.sv alu.sv tb_top.sv -- +define+BUG ++ +NUM=300
```

- For E08 to rerun three **different seeds without recompiling**, execute these from its folder **after one successful `./run.sh`**:

```bash
./obj_dir_tb/Vtb +verilator+seed+1 | tee sim_seed1.log
./obj_dir_tb/Vtb +verilator+seed+2 | tee sim_seed2.log
./obj_dir_tb/Vtb +verilator+seed+3 | tee sim_seed3.log
```

Each recompile with another `+define+` reuses the build path, so don't run build commands in parallel. Each `run.sh` rebuilds the binary for its selected mode.

## Run the baseline examples in sequence

```bash
./run_all.sh
```

The script stops at the first compile/simulation failure rather than printing misleading PASS results.

## Source and evidence checklist

This pack includes `tb.sv` for E01-E10, `counter.sv`, `add_if.sv`, `adder.sv`, `alu_if.sv`, `alu_pkg.sv`, `alu.sv`, `fifo_if.sv`, `fifo_pkg.sv`, `fifo.sv`, two `tb_top.sv` files, and example-specific `run.sh` files.

**Before submission:** Run each exercise on your own computer; confirm the observed log and recorded numbers; update any report answers that depend on random outcomes or actual bugs; insert only authentic screenshots. No `sim.log` or FPGA bitstream is pre-included or fabricated.

## Attribution

This is an independently authored educational implementation organized around the **homework outline** the student supplied. It does not claim to be the original instructor code or reproduce the instructor's `logs/` directory.
