#!/usr/bin/env bash
# Compile and run one test with Questa (no make needed).
#   ./run_questa.sh [test_name] [extra vsim plusargs, e.g. +NUM_RAND=800]
#   BUG=1 ./run_questa.sh      dut/bugs/cdc_handshake_bug_sync.sv (one synchronizer flop is bypassed)
#   BUG=2 ./run_questa.sh      dut/bugs/cdc_handshake_bug_hold.sv (the data register is not held after the accept)
#   SEED=123 ./run_questa.sh   fixed seed (default: random)
set -u
HERE="$(cd "$(dirname "$0")" && { pwd -W 2>/dev/null || pwd; })"; R="$(cd "$HERE/.." && { pwd -W 2>/dev/null || pwd; })"; T="$R/tb"
TEST="${1:-ch_demo_test}"; shift || true
cd "$HERE" && rm -rf work && vlib work > /dev/null
: > compile.log
v() { vlog "$@" 2>&1 | tee -a compile.log | grep -E "^\*\* Error" ; true; }
DUT="$R/dut/cdc_handshake.sv"; [ "${BUG:-0}" = 1 ] && DUT="$R/dut/bugs/cdc_handshake_bug_sync.sv"; [ "${BUG:-0}" = 2 ] && DUT="$R/dut/bugs/cdc_handshake_bug_hold.sv"
v -sv "$DUT"
v "$R/inf/ch_if.sv"
v "+incdir+$T/tlm" "$T/tlm/ch_tlm_pkg.svh"
v "+incdir+$T/cfg" "$T/cfg/ch_cfg_pkg.svh"
v "+incdir+$T/seq" "$T/seq/ch_seq_pkg.svh"
v "+incdir+$T/agt" "$T/agt/ch_agent_pkg.svh"
v "+incdir+$T/chk" "$T/chk/ch_chk_pkg.svh"
v "+incdir+$T/env" "$T/env/ch_env_pkg.svh"
v "+incdir+$T/tst" "$T/tst/ch_test_pkg.svh"
v -sv "$T/env/top.sv"
grep -q "^\*\* Error" compile.log && { echo "COMPILE FAILED, see compile.log"; exit 1; }
vopt +acc top -o vopt_top > /dev/null 2>&1
DO="cov.do"; [ "${WAVE:-0}" = 1 ] && DO="wave.do"   # WAVE=1 logs all signals to vsim.wlf
rm -f top.ucdb
vsim -c -coverage -assertdebug -sv_seed "${SEED:-random}" vopt_top -do "assertion pass -log off -enable -r /*; do $DO" "+UVM_TESTNAME=$TEST" "$@" 2>&1 | tee run.log
echo "---- summary ($TEST)"
grep -E "summary|cg_ch=|UVM_(WARNING|ERROR|FATAL) :" run.log | sed 's|.*\] ||'
echo "simulator errors (assertion failures): $(grep -c "^# \*\* Error" run.log)"
vcover report -assert -details top.ucdb 2>/dev/null | awk '/^\//{a=$1} /\([0-9]+\) +[0-9]+ +[0-9]+ *$/{n++; if ($NF==0) {m++; z=z" "a}} END{printf "assertions: %d, never passed: %d%s\n", n, m, (m ? " (" substr(z,2) ")" : "")}'
