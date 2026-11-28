#!/usr/bin/env python3
"""把译者写的 TSV（键<TAB>译文，\\n 表示换行）合成 lang/<code>.json，并按语言注入人名字表 / 数字（name.* num.*）。
用法：python3 -I tools/merge_tr.py <code> <tsv>"""
import json, os, sys
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
code, tsv = sys.argv[1], sys.argv[2]
SUR_PY = "Lin Shen Su Lu Gu Ye Jiang Qin Bai Wen Chu Xie Liu Yun Xiao Ning Fang Pei Han Ji Jiang Meng Xu Cheng".split()
GIV_PY = "Qing Yuan Yan Zhu Lan Zhou Wei Cheng Mo Chuan Zhao Mian Heng Wan Zhi Li Ruo An Xun Ji Tang Bai Ming Heng Shu Jing Li".split()
SUR_RU = "Линь Шэнь Су Лу Гу Е Цзян Цинь Бай Вэнь Чу Се Лю Юнь Сяо Нин Фан Пэй Хань Цзи Цзян Мэн Сюй Чэн".split()
GIV_RU = "Цин Юань Янь Чжу Лань Чжоу Вэй Чэн Мо Чуань Чжао Мянь Хэн Вань Чжи Ли Жо Ань Сюнь Цзи Тан Бай Мин Хэн Шу Цзин Ли".split()
GIV_RU_LOW = "цин юань янь чжу лань чжоу вэй чэн мо чуань чжао мянь хэн вань чжи ли жо ань сюнь цзи тан бай мин хэн шу цзин ли".split()
SUR_KO = "임 심 소 육 고 엽 강 진 백 온 초 사 류 운 소 녕 방 배 한 계 강 맹 허 정".split()
GIV_KO = "청 원 연 죽 람 주 미 징 묵 천 조 면 형 만 지 려 약 안 심 제 당 백 명 형 소 경 리".split()
SUR_JA = list("林沈蘇陸顧葉江秦白温楚謝柳雲蕭寧方裴韓季姜孟許程")
GIV_JA = list("清遠硯竹嵐舟微澄墨川照眠衡晩知礪若安尋霽棠白鳴珩疏驚璃")
NUM_JA = list("零一二三四五六七八九十")
out = {}
for line in open(tsv, encoding="utf-8"):
    line = line.rstrip("\n")
    if not line.strip() or line.startswith("#"): continue
    k, _, v = line.partition("\t")
    out[k.strip()] = v.replace("\\n", "\n")
def names(sur, giv, giv2, fmt):
    for i, s in enumerate(sur): out[f"name.s.{i}"] = s
    for i, g in enumerate(giv): out[f"name.g.{i}"] = g
    for i, g in enumerate(giv2): out[f"name.g2.{i}"] = g
    out["name.fmt"] = fmt
if code == "ja":
    names(SUR_JA, GIV_JA, GIV_JA, "{0}{1}")
    for i, c in enumerate(NUM_JA): out[f"num.{i}"] = c
elif code == "ko":
    names(SUR_KO, GIV_KO, GIV_KO, "{0}{1}")
    for i in range(11): out[f"num.{i}"] = str(i)
elif code == "ru":
    names(SUR_RU, GIV_RU, GIV_RU_LOW, "{0} {1}")
    for i in range(11): out[f"num.{i}"] = str(i)
else:
    names(SUR_PY, GIV_PY, [g.lower() for g in GIV_PY], "{0} {1}")
    for i in range(11): out[f"num.{i}"] = str(i)
src = json.load(open(os.path.join(ROOT, "lang/zh-Hans.json"), encoding="utf-8"))
missing = [k for k in src if k not in out]
extra = [k for k in out if k not in src]
ordered = {k: out[k] for k in src if k in out}
json.dump(ordered, open(os.path.join(ROOT, f"lang/{code}.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print(f"{code}: {len(ordered)} 键；缺 {len(missing)} {missing[:8]}；多余 {len(extra)} {extra[:5]}")
