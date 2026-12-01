# Homework 7: Evidence checklist for the Word report

Use the **actual log from your own Verilator run**, not the estimates below.
Predictions and examples in the assignment depend on a testbench that was not supplied.

| Word box | Source directory | Run/evidence |
|---|---|---|
| E01-a/E01-b | 01 | correct / BUG |
| E01-X | 01 | edit threshold to 1000; replace an error with fatal |
| E02, E02-X | 02 | default; experiment changes to handshake task, `req`, or window |
| E03, E03-X | 03 | default; add pass action |
| E04, E04-X | 04 | default; add busy experiment; bonus on EDA Playground |
| E05-a/E05-b/E05-X | 05 | correct / BUG; add new red-fall check |
| E06, E06-X | 06 | default; change `disable iff` experiment |
| E07, E07-X | 07 | default; modify stimulus; bonus on EDA Playground |
| E08-a/E08-b/E08-X | 08 | correct / BUG; four stages, then delay 2 |
| E09-a/E09-b/E09-c/E09-X | 09 | correct / BUG_FULL / BUG_COUNT; directed fill, data checker |
| E10-a/E10-b/E10-X | 10 | correct / `+BAD`; modify sink busy limit |
| E11, E11-X | 11 | default; change random requests, implication, bug arbiter |
| Part F1 | 12 (optional) | adapt six properties and show PASS & FAIL per property |

## Capturing Evidence in Ubuntu

After each run, display `sim.log` or take a screenshot of the terminal. To copy
separate logs without overwriting them, run:

```bash
cp sim.log E01-a.log
# run the bug version, then:
cp sim.log E01-b.log
```

Include the command and the **full** output in Evidence boxes; record which
property failed, sampled signal values, and cycle/time. The source ZIP itself
is a study aid and does not contain invented run results.
