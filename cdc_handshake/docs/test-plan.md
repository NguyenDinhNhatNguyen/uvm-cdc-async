# cdc_handshake test plan

The rules C1 to C6 are in [spec.md](spec.md). One test, `ch_demo_test`, runs a directed part and then random transfers. The testbench is the source. The two clocks come from the interface and the sequence changes their periods during the run, so every ratio class is used. After an accept the testbench drives garbage on `src_data`. The scoreboard is event based: a queue of accepted words, and a count of destination clock edges.

## Checks

| Check | Where | Rules | Priority | Status | Remark |
|---|---|---|---|---|---|
| Every `dst_valid` matches the oldest accepted word, in order, none missing, none extra, nothing left at the end | scoreboard, `DELIVER` lines | C3, C6 | P0 | Done | PASS in regression 2026-12-16 |
| `dst_valid` is seen at the 4th destination edge after the accept edge | scoreboard (counts destination edges) | C4 | P0 | Done | PASS in regression 2026-12-16 |
| No accept before the previous word reached the destination (3 destination edges after its accept) | scoreboard | C2 | P0 | Done | PASS in regression 2026-12-16 |
| `src_ready` is 0 in the clock after an accept, back to 1 within 2000 ns, `dst_valid` is a one clock pulse | SVA `A_READY_DROPS`, `A_DST_PULSE`, scoreboard and driver timeout | C2, C3, C5 | P0 | Done | PASS in regression 2026-12-16 |
| The source holds `src_valid` and `src_data` until accepted (stimulus rule) | SVA `A_SRC_HOLD` | C2 | P0 | Done | PASS in regression 2026-12-16 |
| No X on `src_ready`, `dst_valid` after the reset | SVA `A_KNOWN` | C1 | P0 | Done | PASS in regression 2026-12-16 |

## Directed scenarios

| Id | Scenario | Rules | Priority | Status | Remark |
|---|---|---|---|---|---|
| C1 | Single words and corner data (0, all ones) at the first clock ratio | C3 | P0 | Done | PASS in regression 2026-12-16 |
| C2 | Source period 10 ns with destination period 2, 4, 10, 20 and 40 ns (destination much faster, faster, equal, slower, much slower), 12 words each, with gaps of 0, 1, 5 and 20 source clocks | C3, C4 | P0 | Done | PASS in regression 2026-12-16 |
| C3 | `src_valid` asserted while `src_ready` is 0 (the word waits) and asserted after a long idle | C2, C5 | P0 | Done | PASS in regression 2026-12-16 |
| C4 | Garbage on `src_data` right after the accept | C6 | P0 | Done | PASS in regression 2026-12-16 |
| C5 | Random ratios, gaps and data | all | P0 | Done | PASS in regression 2026-12-16 |

## Coverage

| Group | Content |
|---|---|
| `cg_ch` | clock ratio class (destination much faster, faster, equal, slower, much slower) crossed with the way of the accept (the word waited for `src_ready`, or `src_ready` was already 1), and the data class of the word (zero, all ones, other) |

## Bug injection

| BUG | File | Change | Expected to be caught by |
|---|---|---|---|
| 1 | `cdc_handshake_bug_sync.sv` | the second synchronizer flop of the request is bypassed: the word is delivered one destination edge early | latency check after C1 |
| 2 | `cdc_handshake_bug_hold.sv` | the data register follows `src_data` all the time, it is not held after the accept | data check after C4 |

## Pass criteria

Normal run: `UVM_ERROR` 0, simulator errors (assertion failures) 0, coverage 100 percent. Bug runs: `UVM_ERROR` above 0.

## Open items

| ID | Item | Note | Priority | Status | Remark |
|---|---|---|---|---|---|
| O1 | Reset in the middle of an operation, then normal operation again | step "O1: reset with a word in flight, in every phase of the handshake" of `ch_demo_test` | P1 | Done | PASS in regression 2026-12-22. Mutant check: `busy` without reset is caught in this step. The new SVA `A_RESET_READY` reports it. |

Priority: P0 must, P1 should, P2 could (reset, data path and protocol rules P0, random mix P1, extra measurements P2).

Totals: 12 Done, 0 In progress, 0 Not started.
