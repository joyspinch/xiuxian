#!/usr/bin/env python3
"""zh-Hans → zh-Hant：按本作用字的逐字映射表转换（覆盖 lang/zh-Hans.json 里出现的全部简体字），再套少量词级修正。
新增简体字时补表；loc check 的「残留简体」需人工复查。用法：python3 -I tools/to_hant.py"""
import json, os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
M = dict(zip(
 "与东两个为乐书于云会传伤体侧兴关兽冲减击势动务单发叶后图圆块坚坏声处备复够头宁寝寻导寿将尔尽层属岚帧并库开张径恸悬惊懒战护择损换撑敌断无时旧显暂术杀杂来标树档桩楼气汇浓温游满灵炉点炼独疗痴确碍种稳筑粮约纪练经结给绝继绪续罴职肠脉脚苏获营萧蓝袭见觉计认让许设试详语请读谢谴贪资跃辘边达过运这进远选钟锋键长门闭问间闹阵陆陨随静韩顶顾领颈颐额风饥饭饱饿鸣内别戏斩矿砚砺荡荣药败还霁里采托干斗凝争划",
 "與東兩個為樂書於雲會傳傷體側興關獸衝減擊勢動務單發葉後圖圓塊堅壞聲處備復夠頭寧寢尋導壽將爾盡層屬嵐幀並庫開張徑慟懸驚懶戰護擇損換撐敵斷無時舊顯暫術殺雜來標樹檔樁樓氣匯濃溫遊滿靈爐點煉獨療癡確礙種穩築糧約紀練經結給絕繼緒續羆職腸脈腳蘇獲營蕭藍襲見覺計認讓許設試詳語請讀謝譴貪資躍轆邊達過運這進遠選鐘鋒鍵長門閉問間鬧陣陸隕隨靜韓頂顧領頸頤額風饑飯飽餓鳴內別戲斬礦硯礪蕩榮藥敗還霽裡採託幹鬥凝爭劃"))
WORDS = {"後期": "後期", "時辰": "時辰", "鬥志": "鬥志", "幹活": "幹活", "托管": "託管"}
def conv(s):
    return "".join(M.get(c, c) for c in s)
src = json.load(open(os.path.join(ROOT, "lang/zh-Hans.json"), encoding="utf-8"))
out = {k: conv(v) for k, v in src.items()}
# 繁体界面的少量用语
for k, v in list(out.items()):
    v = v.replace("設置", "設定").replace("“", "「").replace("”", "」")
    out[k] = v
json.dump(out, open(os.path.join(ROOT, "lang/zh-Hant.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("zh-Hant.json:", len(out))
