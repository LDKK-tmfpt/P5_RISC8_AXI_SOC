#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p sim
iverilog -g2005 -Wall -o sim/rtl_sim.out tb/tb_soc.v tb/amba_checker.v src/*.v
cd sim && vvp -n rtl_sim.out
