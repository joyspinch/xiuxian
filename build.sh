#!/usr/bin/env bash
# 编译《云墨宗》。用法：./build.sh [额外 zanc 参数...]   输出：build/xiuxian（可用 OUT= 覆盖）
set -euo pipefail
cd "$(dirname "$0")"
ZAN_HOME="${ZAN_HOME:-$HOME/Desktop/zan-lang}"
OUT="${OUT:-build/xiuxian}"
mkdir -p "$(dirname "$OUT")"
# 共享层（只读引用）：common/platform/src（存档/设置/显示/本地化）、common/steam/src、common/input/src（手柄）。
COMMON="${COMMON:-../common}"
"$ZAN_HOME/build/zanc" src "$COMMON/platform/src" "$COMMON/steam/src" "$COMMON/input/src" --embed lang=lang --auto-stdlib --package-project "$ZAN_HOME" "$@" -o "$OUT" 2>&1 \
  | grep -v -E "debug info with an invalid version|duplicate libraries|nounwind|^Optimization report|^  (Escape|ARC|DCE|Devirt):|ZANPKG_MISSING" || true
test -x "$OUT"
