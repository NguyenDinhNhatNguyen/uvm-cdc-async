# async_fifo test plan

Rule IDs refer to [spec.md](spec.md). The test is run with 4 clock configurations (period of `wr_clk`, period of `rd_clk`, offset of `rd_clk`, in ns):

| Configuration | wr_clk | rd_clk | offset | Purpose |
|---|---|---|---|---|
| fast write, slow read | 10 | 25 | 0 | the FIFO fills up |
| slow write, fast read | 25 | 10 | 0 | the FIFO is mostly empty |
| equal frequency | 10 | 10 | 3 | same frequency, different phase |
| odd ratio | 13 | 17 | 0 | no simple ratio between the clocks |

| ID | Rule | Check | Stimulus | Checker | Coverage | Priority | Status | Remark |
|---|---|---|---|---|---|---|---|---|
| A1 | Q1 | State during and after reset | reset of both domains at the start | `af_sb`, SVA `A_EMPTY_KNOWN`, `A_FULL_KNOWN` | none | P0 | Done | PASS in regression 2026-12-16 |
| A2 | Q2, Q3, Q4 | Order and integrity of the data | phases of write-heavy, read-heavy and balanced traffic | `af_sb` queue model | `cp_occ` | P0 | Done | PASS in regression 2026-12-16 |
| A3 | Q5 | No overflow, no underflow | writes while `full`, reads while `empty` | `af_sb` flag check at every sample | `cp_event` dropped write, ignored read | P0 | Done | PASS in regression 2026-12-16 |
| A4 | Q6 | Flags do not stay wrong | traffic with idle phases so that the flags must fall | `af_sb` stuck counters | `cp_occ` | P0 | Done | PASS in regression 2026-12-16 |
| A5 | Q7 | Gray pointers change by one bit | all traffic | assertions inside `dut/async_fifo.sv` | none | P0 | Done | PASS in regression 2026-12-16 |
| A6 | Q8 | The whole depth is usable | write-only phase until `full` | `af_sb` (occupancy must reach `DEPTH` before `full`) | `cp_occ` full | P0 | Done | PASS in regression 2026-12-16 |
| A7 | Q2, Q3 | Writes and reads at 100% probability, and idle phases | all phases | `af_sb` | `cp_event` | P0 | Done | PASS in regression 2026-12-16 |
| A8 | all | Four clock configurations | the table above | all | `cg_ratio` | P0 | Done | PASS in regression 2026-12-16 |

Bug injection:

| File | Bug | Expected failure |
|---|---|---|
| `dut/bugs/async_fifo_bug_full.sv` | the `full` compare does not invert the 2 MSBs of the synchronized read pointer | A4, A6 |
| `dut/bugs/async_fifo_bug_empty.sv` | `empty` is compared using the current read pointer instead of the next one | A3 |

Limit: a zero-delay RTL simulation does not show metastability or glitches on the pointer buses, so this testbench does not prove clock domain crossing safety. It checks the function of the FIFO and the conservative behavior of the flags.

## Open items

| ID | Item | Note | Priority | Status | Remark |
|---|---|---|---|---|---|
| O1 | Reset in the middle of an operation, then normal operation again | step "None" of `af_reset_test` | P1 | Done | PASS in regression 2026-12-22. Mutant check: `rbin` without reset is caught in this step. |
| O2 | Second depth: `ADDR_W` 3 (`DEPTH` 8), write clock slower than read clock | `af_demo_test`, `af_reset_test` with `+define+AF_ADDR_W=3 +WR_PERIOD=25 +RD_PERIOD=10` | P2 | Done | PASS in regression 2026-12-22 |

Priority: P0 must, P1 should, P2 could (reset, data path and protocol rules P0, random mix P1, extra measurements P2).

Totals: 10 Done, 0 In progress, 0 Not started.
