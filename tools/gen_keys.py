#!/usr/bin/env python3
"""给全部语言包注入按键显示名 key.<ID>（Platform.KeyNames.Display 查这个键）。字母/数字/F 键原样，方向键用箭头，其余按语言翻译。"""
import json, os, glob
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
IDS = ["Backspace", "Tab", "Enter", "Shift", "Ctrl", "Alt", "CapsLock", "Escape", "Space", "PageUp", "PageDown", "End", "Home",
       "Left", "Up", "Right", "Down", "Insert", "Delete", "NumMultiply", "NumPlus", "NumMinus", "NumDecimal", "NumDivide",
       "Semicolon", "Equals", "Comma", "Minus", "Period", "Slash", "Backquote", "LeftBracket", "Backslash", "RightBracket", "Quote"]
IDS += [chr(c) for c in range(65, 91)] + [str(i) for i in range(10)] + [f"Num{i}" for i in range(10)] + [f"F{i}" for i in range(1, 25)]
SYM = {"Left": "←", "Up": "↑", "Right": "→", "Down": "↓", "Semicolon": ";", "Equals": "=", "Comma": ",", "Minus": "-", "Period": ".",
       "Slash": "/", "Backquote": "`", "LeftBracket": "[", "Backslash": "\\", "RightBracket": "]", "Quote": "'",
       "NumMultiply": "Num *", "NumPlus": "Num +", "NumMinus": "Num -", "NumDecimal": "Num .", "NumDivide": "Num /", "Escape": "Esc",
       "PageUp": "PgUp", "PageDown": "PgDn"}
WORDS = {  # Space Enter Backspace CapsLock Insert Delete Home End Num
 "zh-Hans": ["空格", "回车", "退格", "大写锁定", "Insert", "Delete", "Home", "End", "小键盘 {0}"],
 "zh-Hant": ["空白鍵", "Enter", "退格", "大寫鎖定", "Insert", "Delete", "Home", "End", "數字鍵 {0}"],
 "en": ["Space", "Enter", "Backspace", "Caps Lock", "Insert", "Delete", "Home", "End", "Num {0}"],
 "ja": ["スペース", "Enter", "BackSpace", "CapsLock", "Insert", "Delete", "Home", "End", "テンキー {0}"],
 "ko": ["스페이스", "엔터", "백스페이스", "캡스 록", "Insert", "Delete", "Home", "End", "숫자패드 {0}"],
 "ru": ["Пробел", "Enter", "Backspace", "Caps Lock", "Insert", "Delete", "Home", "End", "Num {0}"],
 "de": ["Leertaste", "Eingabe", "Rücktaste", "Feststell", "Einfg", "Entf", "Pos1", "Ende", "Num {0}"],
 "fr": ["Espace", "Entrée", "Retour", "Verr. Maj", "Inser", "Suppr", "Début", "Fin", "Pavé {0}"],
 "es": ["Espacio", "Intro", "Retroceso", "Bloq Mayús", "Insert", "Supr", "Inicio", "Fin", "Num {0}"],
 "pt-BR": ["Espaço", "Enter", "Backspace", "Caps Lock", "Insert", "Delete", "Home", "End", "Num {0}"],
}
for path in sorted(glob.glob(os.path.join(ROOT, "lang", "*.json"))):
    code = os.path.splitext(os.path.basename(path))[0]
    if code not in WORDS: continue
    w = WORDS[code]
    pack = json.load(open(path, encoding="utf-8"))
    for i in IDS:
        v = SYM.get(i, i)
        if i == "Space": v = w[0]
        elif i == "Enter": v = w[1]
        elif i == "Backspace": v = w[2]
        elif i == "CapsLock": v = w[3]
        elif i == "Insert": v = w[4]
        elif i == "Delete": v = w[5]
        elif i == "Home": v = w[6]
        elif i == "End": v = w[7]
        elif i.startswith("Num") and i[3:].isdigit(): v = w[8].replace("{0}", i[3:])
        pack["key." + i] = v
    json.dump(dict(sorted(pack.items())) if code == "zh-Hans" else pack, open(path, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(code, len(pack))
