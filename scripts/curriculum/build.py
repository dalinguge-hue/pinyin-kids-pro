# -*- coding: utf-8 -*-
"""把拼音内容 + 语文/数学各册内容合并生成 scripts/content.json（唯一内容源）。

用法：  python scripts/curriculum/build.py
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SCRIPTS = os.path.dirname(HERE)
sys.path.insert(0, HERE)

import zh_1a  # noqa: E402
import zh_1b  # noqa: E402
import ma_1a  # noqa: E402
import ma_1b  # noqa: E402

PINYIN_UNITS = {
    "l1": "第二单元 · 汉语拼音",
    "l2": "第二单元 · 汉语拼音",
    "l3": "第二单元 · 汉语拼音",
    "l4": "第三单元 · 汉语拼音",
    "l5": "第三单元 · 汉语拼音",
    "l6": "第四单元 · 汉语拼音",
    "l7": "第四单元 · 汉语拼音",
    "l8": "第四单元 · 汉语拼音",
    "l9": "第三、四单元 · 汉语拼音",
    "l10": "第四单元 · 汉语拼音",
}


def load_pinyin():
    path = os.path.join(SCRIPTS, "content_pinyin.json")
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
    out = []
    for lv in data["levels"]:
        lv = dict(lv)
        lv["subject"] = "chinese"
        lv["book"] = "1a"
        lv["unit"] = PINYIN_UNITS[lv["id"]]
        out.append(lv)
    return out


def order_question(q, qid):
    return {
        "id": qid,
        "displayMode": q["displayMode"],
        "display": q["display"],
        "prompt": q["prompt"],
        "say": q["say"],
        "options": q["options"],
        "correct": q["correct"],
        "whySay": q["whySay"],
        "explanation": q["explanation"],
    }


def order_item(it):
    return {"text": it["text"], "word": it["word"], "say": it["say"]}


def main():
    groups = [
        ("1a", "chinese", load_pinyin() + zh_1a.levels()),
        ("1a", "math", ma_1a.levels()),
        ("1b", "chinese", zh_1b.levels()),
        ("1b", "math", ma_1b.levels()),
    ]

    final = []
    for book, subject, items in groups:
        for idx, lv in enumerate(items, 1):
            assert lv["book"] == book and lv["subject"] == subject, lv["id"]
            questions = [order_question(q, "%s_%d" % (lv["id"], i)) for i, q in enumerate(lv["questions"], 1)]
            final.append({
                "id": lv["id"],
                "index": idx,
                "subject": subject,
                "book": book,
                "unit": lv["unit"],
                "title": lv["title"],
                "subtitle": lv["subtitle"],
                "symbol": lv["symbol"],
                "palette": lv["palette"],
                "tip": lv["tip"],
                "introSay": lv["introSay"],
                "items": [order_item(x) for x in lv["items"]],
                "questions": questions,
            })

    content = {"version": "3.0", "voice": "zh-CN-XiaoxiaoNeural", "levels": final}
    out_path = os.path.join(SCRIPTS, "content.json")
    with open(out_path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(content, f, ensure_ascii=False, indent=2)
        f.write("\n")

    print("已写入 %s" % out_path)
    for book, subject, items in groups:
        qs = sum(len(x["questions"]) for x in items)
        cards = sum(len(x["items"]) for x in items)
        print("  %s %-7s %2d 关 / %3d 题 / %3d 张卡片" % (book, subject, len(items), qs, cards))
    total_q = sum(len(x["questions"]) for x in final)
    total_c = sum(len(x["items"]) for x in final)
    print("合计：%d 关 / %d 题 / %d 张卡片" % (len(final), total_q, total_c))


if __name__ == "__main__":
    main()
