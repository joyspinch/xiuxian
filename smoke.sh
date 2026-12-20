#!/usr/bin/env bash
# 冒烟测试：① 无头纯逻辑（不变量/确定性/天劫/存档往返/成就）② 窗口版自动驾驶 N 帧 ③ 巡演模拟点击 ④ 虚拟手柄。②③④ 需屏幕未锁定。
# 用法：./smoke.sh [帧数=120]      只跑无头：HEADLESS_ONLY=1 ./smoke.sh
set -euo pipefail
cd "$(dirname "$0")"
ZAN_HOME="${ZAN_HOME:-$(cd "$(dirname "$0")" && while [ "$PWD" != "/" ] && [ ! -d "$PWD/zan-lang" ]; do cd ..; done; [ -d "$PWD/zan-lang" ] && echo "$PWD/zan-lang" || echo "$HOME/Desktop/zan-lang")}"
ZAN_PACKAGES_DIR="${ZAN_PACKAGES_DIR:-$(dirname "$ZAN_HOME")/zan-packages-split}"
ZAN_PKG_ARGS=()
[ -d "$ZAN_PACKAGES_DIR" ] && ZAN_PKG_ARGS=(--pkg-dir "$ZAN_PACKAGES_DIR")
FILTER="debug info with an invalid version|duplicate libraries|nounwind|^Optimization report|^  (Escape|ARC|DCE|Devirt):|ZANPKG_MISSING|^Compiled"
mkdir -p build
"$ZAN_HOME/build/zanc" tests/smoke.zan src/sim --auto-stdlib --package-project "$ZAN_HOME" "${ZAN_PKG_ARGS[@]}" -o build/smoke 2>&1 | grep -v -E "$FILTER" || true
./build/smoke
# ⓪ 语言包检查：10 种语言缺键/多余键/占位符/空译文/残留汉字（超长只警告）
python3 -I ../common/platform/tools/loc.py check lang --quiet
if [ "${HEADLESS_ONLY:-0}" = "1" ]; then exit 0; fi
./build.sh >/dev/null
XIUXIAN_MUTE=1 XIUXIAN_SMOKE=1 XIUXIAN_FRAMES="${1:-120}" ./build/xiuxian | grep XIUXIAN_SMOKE_OK
# ③ 巡演 + 模拟点击（建造页/选建筑/放置/改职司）
T=$(mktemp -d)
OUT=$(XIUXIAN_MUTE=1 XIUXIAN_NOSHOT=1 XIUXIAN_TOUR="$T" ./build/xiuxian | grep UI-CHECK)
echo "$OUT"
rm -rf "$T"
if echo "$OUT" | grep -q FAIL; then echo "UI-CHECK FAILED"; exit 1; fi
# ④ 虚拟手柄自测（开局/切面板/进面板/选建筑/回地图/放置/暂停/设置/跳弟子）
POUT=$(XIUXIAN_MUTE=1 XIUXIAN_PADTEST=1 ./build/xiuxian | grep -E "PAD-CHECK|XIUXIAN_PADTEST")
echo "$POUT"
echo "$POUT" | grep -q XIUXIAN_PADTEST_OK
