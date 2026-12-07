#!/usr/bin/env bash
# 界面巡演截图：./tour.sh <输出目录> [语言代码|qps]
# 游戏写请求文件 <目录>/.req，本脚本用 screencapture -l <窗口号> 截窗口（需终端有「屏幕录制」权限、屏幕未锁定）。
# 同时输出运行期缺键报告 <目录>/loc-missing.json（必须为空）。
set -euo pipefail
cd "$(dirname "$0")"
OUT="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"; LANGC="${2:-}"
rm -rf "$OUT"; mkdir -p "$OUT"
ENVS=(XIUXIAN_MUTE=1 XIUXIAN_TOUR="$OUT" XIUXIAN_LOCREPORT="$OUT/loc-missing.json")
if [ "$LANGC" = "qps" ]; then
  mkdir -p /tmp/xiuxian-qps; python3 -I ../common/platform/tools/loc.py pseudo lang --out /tmp/xiuxian-qps/qps.json >/dev/null
  ENVS+=(ZAN_LANG_DIR=/tmp/xiuxian-qps ZAN_LANG=qps)
elif [ -n "$LANGC" ]; then ENVS+=(ZAN_LANG="$LANGC"); fi
env "${ENVS[@]}" ./build/xiuxian >"$OUT/run.log" 2>&1 &
PID=$!
WIN=""
for i in $(seq 1 600); do
  kill -0 $PID 2>/dev/null || break
  if [ -z "$WIN" ]; then W=$(swift ../tools/release/lib/winprobe.swift $PID 2>/dev/null | head -1 || true); WIN="${W%% *}"; fi
  if [ -f "$OUT/.req" ] && [ -n "$WIN" ]; then
    N=$(cat "$OUT/.req"); sleep 0.3
    screencapture -x -o -l "$WIN" "$OUT/$N.png" 2>/dev/null || true
    rm -f "$OUT/.req"
  fi
  sleep 0.2
done
wait $PID || true
echo "$(ls "$OUT"/*.png 2>/dev/null | wc -l | tr -d ' ') 张截图 → $OUT"
