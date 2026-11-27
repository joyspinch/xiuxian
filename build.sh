#!/usr/bin/env bash
# 编译《云墨宗》。用法：./build.sh [额外 zanc 参数...]   输出：build/xiuxian（可用 OUT= 覆盖）
set -euo pipefail
cd "$(dirname "$0")"
ZAN_HOME="${ZAN_HOME:-$HOME/Desktop/zan-lang}"
OUT="${OUT:-build/xiuxian}"
mkdir -p "$(dirname "$OUT")"
"$ZAN_HOME/build/zanc" src --auto-stdlib --package-project "$ZAN_HOME" "$@" -o "$OUT" 2>&1 \
  | grep -v -E "debug info with an invalid version|duplicate libraries|nounwind|^Optimization report|^  (Escape|ARC|DCE|Devirt):|ZANPKG_MISSING" || true
test -x "$OUT"
