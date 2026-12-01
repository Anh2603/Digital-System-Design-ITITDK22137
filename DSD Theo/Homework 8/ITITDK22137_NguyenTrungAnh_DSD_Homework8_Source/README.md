# DSD Homework 8 - Lecture 10C UVM (reconstructed source kit, checked revision)

This ZIP is an implementation recreated from the 19-page homework; it is **not** the lecturer's original `10C_uvm` repository. Real UVM logs, timings and counts must be captured on the student's own Ubuntu/WSL machine.

## Known requirements / important fixes

- **Verilator >= 5.052 strongly recommended** for UVM 2020.3.2 (5.032 may fail inside the UVM package).
- Install `git`, `make`, `g++`, `z3`, and Bash. `z3` is required for constrained randomization.
- **All `.sh` files in this ZIP have Linux executable permissions (`755`)**. If Windows extraction loses permissions, `bash run.sh` works; or run `chmod +x scripts/*.sh 10C_uvm/*/run.sh` from the source root.
- If running from `D:` in Windows, prefer copying the folder into the Ubuntu native home directory for compatibility/performance.
- UVM library is not bundled and must be cloned once; `setup_uvm.sh` does that.
- Source and shell syntax have been statically checked. No real Verilator/UVM simulation was possible in the packaging environment; do not claim tests have passed before checking your own `sim.log`.

## Exact local folder from the screenshot

Windows Explorer folder:

`D:\UNIVERSITY\DSD Theo\Homework 8\DSD_Homework_8_Source`

Ubuntu/WSL commands:

```bash
mkdir -p ~/HW8
cp -a "/mnt/d/UNIVERSITY/DSD Theo/Homework 8/DSD_Homework_8_Source/." ~/HW8/
cd ~/HW8
bash scripts/doctor.sh
bash scripts/setup_uvm.sh
bash scripts/doctor.sh
```

To install missing prerequisites:

```bash
sudo apt update
sudo apt install -y git g++ make z3 autoconf flex bison libfl-dev help2man perl python3
```

**If Verilator is still 5.032:** do not assume `sudo apt install verilator` upgrades it enough. The official [Verilator installation guide](https://verilator.org/guide/latest/install.html) documents source builds. For example, building v5.052 from its official tagged source:

```bash
cd ~
git clone --depth 1 --branch v5.052 https://github.com/verilator/verilator.git verilator-5.052
cd verilator-5.052
autoconf
./configure
make -j2
sudo make install
hash -r
verilator --version
```

Inspect the reported version before returning to HW8. If an old executable remains first in PATH, check `type -a verilator`. Verilator's latest stable release may be newer than 5.052.

## Run examples one by one

```bash
cd ~/HW8/10C_uvm/01_hello_uvm
./run.sh
# If Permission denied, use: bash run.sh
```

| Part | Folder | Default test |
| --- | --- | --- |
| B / E01 | `10C_uvm/01_hello_uvm` | `hello_test` |
| B / E02 | `10C_uvm/02_sequence_item` | `item_test` |
| C / E03 | `10C_uvm/03_factory_override` | `normal_test` |
| C / E04 | `10C_uvm/04_phases_hierarchy` | `phase_test` |
| D / E05 | `10C_uvm/05_config_db_tlm` | `cfg_test` |
| E / E06 | `10C_uvm/06_alu_uvm_env` | `alu_full_test` |

The runner uses `--binary --timing --assert`, includes `uvm_pkg.sv` with `+define+UVM_NO_DPI`, saves compiler output as `build.log` and simulation output as `sim.log`. It overwrites these logs on each run; save copies between experiments.

If the build uses too much memory (e.g. on an 8GB machine), rerun with `JOBS=1 bash run.sh`.

## Alternative tests and experiments

```bash
cd ~/HW8/10C_uvm/01_hello_uvm
./obj_dir_tb/Vtb +UVM_NO_RELNOTES +UVM_VERBOSITY=UVM_HIGH

cd ~/HW8/10C_uvm/03_factory_override
./run.sh
./obj_dir_tb/Vtb +UVM_NO_RELNOTES +UVM_TESTNAME=error_test

cd ~/HW8/10C_uvm/06_alu_uvm_env
./run.sh                          # normal full test: 100 random + 64 corner
./obj_dir_tb_top/Vtb_top +UVM_NO_RELNOTES +UVM_TESTNAME=alu_random_test

# Injected BUG: recompile the DUT, then run the full test
bash ../../scripts/vrun_uvm.sh tb_top alu_if.sv alu.sv alu_pkg.sv tb_top.sv -- +define+BUG +UVM_TESTNAME=alu_full_test

# Rebuild baseline (without BUG)
./run.sh
```

### If compiler errors point to virtual clocking access

Some Verilator releases have incomplete data propagation through clocking blocks accessed via virtual interfaces. An optional compatibility mode is included. It preserves the ALU transaction/scoreboard test but uses negedge drive + posedge sample **instead of clocking blocks**. Only use this mode when needed and describe the change in the report:

```bash
cd ~/HW8/10C_uvm/06_alu_uvm_env
bash ../../scripts/vrun_uvm.sh tb_top alu_if.sv alu.sv alu_pkg.sv tb_top.sv -- +define+PLAIN_VIF +UVM_TESTNAME=alu_full_test
```

Build with no compile defines to restore the default clocking-block version.

## Part F1 - selected extensions L3, L4, L5

Extensions are optional and **compile-time** for this reconstructed source; the exercise report should show modified code and real results.

```bash
cd ~/HW8/10C_uvm/06_alu_uvm_env

# L3: assertions in alu_if
bash ../../scripts/vrun_uvm.sh tb_top alu_if.sv alu.sv alu_pkg.sv tb_top.sv -- +define+ENABLE_SVA +UVM_TESTNAME=alu_full_test

# L4: passive second agent + second scoreboard
bash ../../scripts/vrun_uvm.sh tb_top alu_if.sv alu.sv alu_pkg.sv tb_top.sv -- +define+EXT_L4 +UVM_TESTNAME=alu_full_test

# L5: 2 x 50 randomized items started in parallel on one sequencer
./run.sh
./obj_dir_tb_top/Vtb_top +UVM_NO_RELNOTES +UVM_TESTNAME=alu_parallel_test
```

Caveat: Verilator is primarily 2-state, so the `$isunknown` SVA check cannot reliably demonstrate real X/Z propagation; use a 4-state simulator when necessary.

## Coverage and log interpretation

A small manual coverage tracker is included because Verilator 5.032 previously lacked the required native covergroup support. It reports `cp_op`, `cp_a`, `cp_b`, `op_x_a`, covered bins, and the average of four group percentages. It is **not native UVM covergroup coverage** and may differ from the instructor's reference value.

Most examples include experimental changes requested in the report that are to be made by hand; use separate builds/logs for the baseline and the modified code. Example 03's *move override after super.build_phase* requires care: under UVM top-down phase traversal the child `env.build_phase` can be deferred, so inspect the actual topology rather than assuming an override must fail.

Source ZIP contains no FPGA/Quartus or DE2 hardware project. This homework is simulation-only.
