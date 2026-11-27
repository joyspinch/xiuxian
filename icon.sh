#!/usr/bin/env bash
# 渲染 1024×1024 应用图标 → assets/icon-1024.png（需要屏幕未锁定：窗口截图）
set -euo pipefail
cd "$(dirname "$0")"
./build.sh >/dev/null
mkdir -p assets
T=$(mktemp -d)
XIUXIAN_MUTE=1 XIUXIAN_ICON="$T/full.png" ./build/xiuxian >/dev/null 2>&1
sips -f vertical "$T/full.png" >/dev/null
W=$(sips -g pixelWidth "$T/full.png" | awk '/pixelWidth/{print $2}')
K=$(python3 -c "print($W/1280)")
S=$(python3 -c "print(int(512*$K))"); X=$(python3 -c "print(int(384*$K))"); Y=$(python3 -c "print(int(104*$K))")
H=$(sips -g pixelHeight "$T/full.png" | awk '/pixelHeight/{print $2}')
# 舞台可能比 720 高（标题栏）：按设计稿居中偏移
OY=$(python3 -c "print(int(($H - 720*$K)/2))")
sips -c "$S" "$S" --cropOffset $((Y + OY)) "$X" "$T/full.png" --out "$T/crop.png" >/dev/null
sips -z 1024 1024 "$T/crop.png" --out assets/icon-1024.png >/dev/null
rm -rf "$T"
echo "assets/icon-1024.png"
