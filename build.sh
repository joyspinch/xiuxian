#!/usr/bin/env bash
# 编译《云墨宗》。用法：./build.sh [额外 zanc 参数...]   输出：build/xiuxian（可用 OUT= 覆盖）
set -euo pipefail
cd "$(dirname "$0")"
ZAN_HOME="${ZAN_HOME:-$(cd "$(dirname "$0")" && while [ "$PWD" != "/" ] && [ ! -d "$PWD/zan-lang" ]; do cd ..; done; [ -d "$PWD/zan-lang" ] && echo "$PWD/zan-lang" || echo "$HOME/Desktop/zan-lang")}"
ZAN_PACKAGES_DIR="${ZAN_PACKAGES_DIR:-$(dirname "$ZAN_HOME")/zan-packages-split}"
ZAN_PKG_ARGS=()
[ -d "$ZAN_PACKAGES_DIR" ] && ZAN_PKG_ARGS=(--pkg-dir "$ZAN_PACKAGES_DIR")
OUT="${OUT:-build/xiuxian}"
mkdir -p "$(dirname "$OUT")"
# 共享层（只读引用）：common/platform/src（存档/设置/显示/本地化）、common/steam/src、common/input/src（手柄）。
COMMON="${COMMON:-../common}"
# common/input 与 common/platform 在 macOS 上 [DllImport("objc")]；交叉目标（tools/release 的 --target macos-*）的工具链不带 libobjc，用 SDK 里的
if [ "$(uname)" = Darwin ] && [ -z "${ZAN_LIB_PATH:-}" ] && command -v xcrun >/dev/null; then
  export ZAN_LIB_PATH="$(xcrun --show-sdk-path)/usr/lib"
fi
# 先删旧产物：编译失败时，末尾的 test -x 不会被上一次的可执行文件骗过
rm -f "${OUT:?}"
"$ZAN_HOME/build/zanc" src "$COMMON/platform/src" "$COMMON/steam/src" "$COMMON/input/src" --embed lang=lang --auto-stdlib --package-project "$ZAN_HOME" "${ZAN_PKG_ARGS[@]}" "$@" -o "$OUT" 2>&1 \
  | grep -v -E "debug info with an invalid version|duplicate libraries|nounwind|^Optimization report|^  (Escape|ARC|DCE|Devirt):|ZANPKG_MISSING" || true
test -x "$OUT"
