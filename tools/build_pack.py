#!/usr/bin/env python3
"""从源码收集 键→中文 写进 lang/zh-Hans.json（保留已有键），并补动态键（人名字表、成就、数字）。
扫描形如 CALL("a.b", "中文…") 的调用；同键不同中文报冲突并退出 1。纯标准库。"""
import json, os, re, sys, glob

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PAIR = re.compile(r'"([a-z][a-z0-9]*(?:\.[A-Za-z0-9_]+)+)"\s*,\s*"((?:[^"\\\n]|\\.)*)"')
TERN = re.compile(r'\?\s*"([a-z][a-z0-9]*(?:\.[A-Za-z0-9_]+)+)"\s*:\s*"([a-z][a-z0-9]*(?:\.[A-Za-z0-9_]+)+)"\s*,\s*[^?]*\?\s*"((?:[^"\\\n]|\\.)*)"\s*:\s*"((?:[^"\\\n]|\\.)*)"')
def unesc(s): return s.encode().decode('unicode_escape').encode('latin1').decode('utf-8') if '\\' in s else s

def main():
    path = os.path.join(ROOT, "lang", "zh-Hans.json")
    pack = json.load(open(path, encoding="utf-8")) if os.path.exists(path) else {}
    found, conflicts = {}, []
    for f in sorted(glob.glob(os.path.join(ROOT, "src", "**", "*.zan"), recursive=True)):
        text = open(f, encoding="utf-8").read()
        for m in PAIR.finditer(text):
            k, v = m.group(1), unesc(m.group(2))
            if re.fullmatch(r'[a-z][a-z0-9]*(?:\.[A-Za-z0-9_]+)+', v): continue   # 键数组，不是 键/中文 对
            if k in found and found[k] != v: conflicts.append((k, found[k], v, f))
            found.setdefault(k, v)
        for m in TERN.finditer(text):
            for k, v in ((m.group(1), m.group(3)), (m.group(2), m.group(4))):
                found.setdefault(k, unesc(v))
    # 动态键
    defs = open(os.path.join(ROOT, "src/sim/Defs.zan"), encoding="utf-8").read()
    surn = re.findall(r'"(.)"', re.search(r'surn = new string\[\] \{([^}]*)\}', defs).group(1))
    given = re.findall(r'"(.)"', re.search(r'given = new string\[\] \{([^}]*)\}', defs).group(1))
    for i, c in enumerate(surn): found.setdefault(f"name.s.{i}", c)
    for i, c in enumerate(given): found.setdefault(f"name.g.{i}", c); found.setdefault(f"name.g2.{i}", c)
    nums = ["零", "一", "二", "三", "四", "五", "六", "七", "八", "九", "十"]
    for i, c in enumerate(nums): found.setdefault(f"num.{i}", c)
    ach = open(os.path.join(ROOT, "src/sim/Ach.zan"), encoding="utf-8").read()
    arrs = re.findall(r'string\[\] n = new string\[\] \{(.*?)\};', ach, re.S)
    names = re.findall(r'"((?:[^"\\]|\\.)*)"', arrs[0]); descs = re.findall(r'"((?:[^"\\]|\\.)*)"', arrs[1])
    for i, (n, d) in enumerate(zip(names, descs)):
        found.setdefault(f"ach.{i}.name", n); found.setdefault(f"ach.{i}.desc", d)
    for k, v in found.items():
        if k in pack and pack[k] != v and not k.startswith(("menu.", "pause.", "set.", "ach.", "act.", "pad.")):
            conflicts.append((k, pack[k], v, "pack"))
        pack[k] = v if k not in pack else pack[k]
    if conflicts:
        for c in conflicts: print("CONFLICT", c)
        sys.exit(1)
    out = dict(sorted(pack.items()))
    json.dump(out, open(path, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    open(path, "a", encoding="utf-8").write("\n")
    print(f"zh-Hans.json: {len(out)} 键（代码里扫到 {len(found)}）")
main()
