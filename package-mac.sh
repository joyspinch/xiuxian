#!/usr/bin/env bash
# 打 macOS 发行包：调用共享的 tools/release/package-mac.sh（只读引用）。
# 用法：./package-mac.sh [版本=0.1.0] [额外参数，如 --dmg / --sign "..." / --steam-sdk <dir>]
# 产物：../tools/release/out/xiuxian/mac/云墨宗.app 及 zip
set -euo pipefail
cd "$(dirname "$0")"
VER="${1:-0.1.0}"; shift || true
ICON_ARGS=()
if [ -f assets/icon-1024.png ]; then ICON_ARGS=(--icon "$PWD/assets/icon-1024.png"); fi
export COMMON="${COMMON:-../common}"
# 交叉目标链接 libobjc（common/input、platform 的 DllImport("objc")）需要 SDK 里的 .tbd
export ZAN_LIB_PATH="${ZAN_LIB_PATH:-$(xcrun --show-sdk-path)/usr/lib}"
exec ../tools/release/package-mac.sh "$PWD" --name 云墨宗 --name-en "Yunmo Sect" \
  --bundle-id com.zangames.yunmozong --version "$VER" --exe xiuxian \
  --category public.app-category.simulation-games \
  --copyright "© 2026 ZanGames" "${ICON_ARGS[@]}" --smoke 8 --smoke-strict "$@"
