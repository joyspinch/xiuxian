#!/usr/bin/env bash
# 渲染 1024×1024 应用图标 → assets/icon-1024.png（需要屏幕未锁定：窗口截图）
# 截图里有标题栏、舞台可能缩放，所以按「非黑像素包围盒」裁切，不依赖几何换算。
set -euo pipefail
cd "$(dirname "$0")"
./build.sh >/dev/null || true
mkdir -p assets
T=$(mktemp -d)
XIUXIAN_MUTE=1 XIUXIAN_ICON="$T/full.png" ./build/xiuxian >/dev/null 2>&1
read X Y W H < <(python3 -I tools/png_bbox.py "$T/full.png")
S=$(( W > H ? W : H ))
sips -c "$S" "$S" --cropOffset "$Y" "$X" "$T/full.png" --out "$T/crop.png" >/dev/null
sips -z 1024 1024 "$T/crop.png" --out assets/icon-1024.png >/dev/null
rm -rf "$T"
echo "assets/icon-1024.png ($W×$H 源像素)"
