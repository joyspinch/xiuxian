# 云墨宗（xiuxian）

原创水墨修仙宗门经营（殖民地模拟）垂直切片。设计见 [DESIGN.md](DESIGN.md)。
全部美术与音效程序化生成，零外部素材。

## 玩法

你是新开山门的掌门。五名弟子各有灵根、性格、需求，自己吃饭睡觉干活修炼；你负责：

- **分配职司**：采集 / 建造 / 炼丹 / 炼器 / 修炼（工作时辰 6–18 干本职，晚间自修，夜里睡）
- **布局建筑**：灵田、寝舍、静室、丹房、器坊、聚灵阵、库房
- **看风水**：`Q` 风水图显示灵气浓淡与每格主五行；弟子灵根与脚下五行相生 ×1.3，相克 ×0.75
- **应对事件**：季初招新、兽潮（冬季加倍、第二年起有妖王）、冲关、天劫（至交会来护法分担雷击）

目标：三年内让一名弟子结成金丹。界面左下角"要务"条给出下一步。

操作（键位可在 设置 → 按键 里改）：左键选弟子/建筑/放置，右键取消 · 空格暂停 · `1 2 3` 速度 · `Q` 风水图 · `R` 鸣钟御敌 · `B` 建造 · `Tab` 切面板 · `T` 托管（自动掌门）· `M` 静音 · `F11` 全屏 · `Esc` 暂停菜单

手柄：十字键/左摇杆 移动选格光标 · A 选择/放置 · B 取消 · X 进右侧面板（十字键在按钮间移动，A 按下，B 回地图）· LB/RB 切面板 · Y 风水图 · LT/RT 减/加速 · R3 下一名弟子 · Back 鸣钟 · Start 暂停菜单。

存档：每个游戏日自动存档，回主菜单/退出时也存；主菜单「继续经营」读档。位置由 `common/platform` 的 AppPaths 决定（macOS `~/Library/Application Support/Yunmozong/saves/sect.sav`，原子写 + `.bak`）。成就与累计统计在同目录 `profile.sav`。

## 构建与测试

```bash
./build.sh            # → build/xiuxian
./smoke.sh            # 无头逻辑冒烟（不变量/确定性/天劫）+ 窗口版 120 帧自动驾驶
./sim.sh 40 3         # 自动掌门经营 40 个种子 × 3 年，统计存活/发展指标
XX_SIM_IDLE=1 ./sim.sh 40 2   # 对照组：掌门什么都不做
XIUXIAN_PADTEST=1 ./build/xiuxian   # 虚拟 Xbox 手柄走完整操作链，输出 PAD-CHECK 行
./icon.sh             # 渲染 assets/icon-1024.png
./package-mac.sh 0.1.0 --dmg  # 经 tools/release 打 .app/zip/dmg 并 --smoke
```

公共层（只读引用，见 build.sh）：`common/platform/src`（AppPaths/SafeSave/Settings/Display/KeyRebind/Loc）、`common/steam/src`（Steamworks，找不到库自动空操作）、`common/input/src`（手柄）。与它们的接缝集中在 `src/view/Plat.zan`。
窗口类测试（冒烟第②③段、手柄自测、图标、打包 --smoke）需要屏幕未锁定：锁屏时宿主不推进窗口。

| 环境变量 | 作用 |
|---|---|
| `XIUXIAN_SMOKE=1 XIUXIAN_FRAMES=N` | 窗口冒烟：托管 + 快进 N 帧后输出 `XIUXIAN_SMOKE_OK` 并退出（与 `tools/smoke-all` 约定一致） |
| `XIUXIAN_SHOT=<png>` | 冒烟结束时截图 |
| `XIUXIAN_TOUR=<目录>` | 自动巡演各界面并截图（截图上下颠倒，`sips -f vertical` 翻正） |
| `XIUXIAN_MUTE=1` | 静音 |
| `XIUXIAN_PADTEST=1` | 虚拟手柄自测 |
| `XIUXIAN_ICON=<png>` | 渲染图标后退出 |
| `ZAN_DATA_DIR=<目录>` | 覆盖存档/设置目录（自动化默认用临时目录，不碰玩家数据） |

## 结构

```
src/sim/   纯逻辑（无界面，可无头跑）：Defs 常量与随机数、World 地图/灵气/风水/寻路、
           Disciple 弟子、Sect 宗门主循环与弟子 AI/兽潮/突破/天劫、Bot 自动掌门
src/view/  G 绘图门面、Art 程序化水墨、Game 界面与输入、Sound 合成音效
src/main.zan  入口 + 冒烟 + 巡演
tests/     smoke.zan 无头冒烟、sim.zan 多种子仿真
```
