#!/usr/bin/env bash
# 自动仿真：自动掌门经营若干种子若干年，统计宗门存活/发展指标。
# 用法：./sim.sh [种子数=12] [年数=3]
set -euo pipefail
cd "$(dirname "$0")"
ZAN_HOME="${ZAN_HOME:-$HOME/Desktop/zan-lang}"
mkdir -p build
"$ZAN_HOME/build/zanc" tests/sim.zan src/sim --auto-stdlib --package-project "$ZAN_HOME" -o build/sim 2>&1 \
  | grep -v -E "debug info with an invalid version|duplicate libraries|nounwind|^Optimization report|^  (Escape|ARC|DCE|Devirt):|ZANPKG_MISSING" || true
test -x build/sim
XX_SIM_SEEDS="${1:-12}" XX_SIM_YEARS="${2:-3}" ./build/sim
