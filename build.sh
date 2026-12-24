#!/usr/bin/env bash
# 编译《云墨宗》。用法：./build.sh [额外 zanc 参数...]   输出：build/xiuxian（可用 OUT= 覆盖）
set -euo pipefail
cd "$(dirname "$0")"
ZAN_HOME="${ZAN_HOME:-$(cd "$(dirname "$0")" && while [ "$PWD" != "/" ] && [ ! -d "$PWD/zan-lang" ]; do cd ..; done; [ -d "$PWD/zan-lang" ] && echo "$PWD/zan-lang" || echo "$HOME/Desktop/zan-lang")}"
ZAN_PKG_ARGS=()
if [ ! -d "$ZAN_HOME/packages" ]; then
  ZAN_PACKAGES_DIR="${ZAN_PACKAGES_DIR:-$(dirname "$ZAN_HOME")/zan-packages-split}"
  [ -d "$ZAN_PACKAGES_DIR" ] && ZAN_PKG_ARGS=(--pkg-dir "$ZAN_PACKAGES_DIR")
fi
OUT="${OUT:-build/xiuxian}"
mkdir -p "$(dirname "$OUT")"
# 共享层（只读引用）：common/platform/src（存档/设置/显示/本地化）；手柄与 Steam 统一走官方包 Zan.Gamepad / Zan.Sdk.Steam。
COMMON="${COMMON:-../common}"
if [ "$(uname)" = Darwin ]; then
  if [ -z "${ZAN_LIB_PATH:-}" ] && command -v xcrun >/dev/null; then
    export ZAN_LIB_PATH="$(xcrun --show-sdk-path)/usr/lib"
  fi
  if [ -z "${DYLD_LIBRARY_PATH:-}" ]; then
    for d in "$HOME/.homebrew/opt/llvm/lib" "$(dirname "$(dirname "$ZAN_HOME")")/.homebrew/opt/llvm/lib" /opt/homebrew/opt/llvm/lib /usr/local/opt/llvm/lib; do
      if [ -d "$d" ]; then export DYLD_LIBRARY_PATH="$d"; break; fi
    done
  fi
fi
rm -f "${OUT:?}"
"$ZAN_HOME/build/zanc" src "$COMMON/platform/src" --embed lang=lang --auto-stdlib --package-project "$ZAN_HOME" ${ZAN_PKG_ARGS[@]+"${ZAN_PKG_ARGS[@]}"} "$@" -o "$OUT" 2>&1 \
  | grep -v -E "debug info with an invalid version|duplicate libraries|nounwind|^Optimization report|^  (Escape|ARC|DCE|Devirt):|ZANPKG_MISSING" || true
test -x "$OUT"
