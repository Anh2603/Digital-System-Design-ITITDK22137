# DE2-Cyclone II PIN-MAP FIX (2026-12-01)

Source: user-uploaded Lab 7 Full Project ZIP, including the user's Quartus II 13 SP1 compilation output.

## Confirmed bug
The old QSF used `-to {SW[0]}`, `-to {KEY[0]}`, etc. Quartus II 13 treated the braces as part of the signal name and reported Warning (15706) `Node "{SW[0]}" is assigned to location or region, but does not exist in design`. This caused automatic assignment of all bus pins.

The old project's generated `DE2_Ex01.pin` showed 94/95 incorrect physical port locations. Only `CLOCK_50` was correctly constrained. Examples:

| Port | DE2 correct | Old actual generated |
|---|---|---|
| SW[0] | N25 | D18 |
| KEY[0] | G26 | D14 |
| LEDR[0] | AE23 | G16 |
| HEX0[0] | AF10 | F18 |

## Fix
- Changed ALL 5 Quartus QSF project files to use `-to SW[0]` (etc.) without the erroneous braces, in both physical location and I/O standard assignments.
- Upgraded `verify_de2_package.py` to catch syntactically incorrect destinations, compare exact board pins, and optionally compare Quartus-generated .pin AFTER compilation.
- Deleted all stale `db/`, `incremental_db/` and `output_files/` artifacts from the ZIP, including the unsafe old `.sof` and `.pof`.
- Kept original lab RTL, simulation tests, source scripts and ROM intact.

## BEFORE programming kit
1. Unzip the fixed ZIP to a NEW folder; do not merge with the old project.
2. Open `fpga/de2_ex01/DE2_Ex01.qpf` in Quartus II 13 SP1.
3. `Processing > Start Compilation`.
4. In Ubuntu WSL, cd to the FIXED project root and run:
   `python3 verify_de2_package.py --compiled 1`
5. Only program `fpga/de2_ex01/output_files/DE2_Ex01.sof` if it prints `PASS: Quartus pin-out ... 95/95`.
6. Repeat `--compiled 2`/`3`/`4`/`13` after compiling their respective project(s).

**Important:** We could not rerun Quartus or test a physical board in this environment, so the fixed QSF must still be validated using your local Quartus-generated pin report. A successful compilation status alone is NOT sufficient.
