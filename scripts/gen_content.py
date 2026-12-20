# -*- coding: utf-8 -*-
"""根据 scripts/content.json 校验课程内容并生成 Sources/CurriculumData.swift。"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import ROOT, load_content, validate_content, item_audio_key  # noqa: E402


def s(text):
    """Swift 字符串字面量（与 JSON 转义兼容）。"""
    return json.dumps(text, ensure_ascii=False)


def indent(lines, spaces):
    pad = " " * spaces
    return [pad + line if line.strip() else line for line in lines]


def question_lines(q):
    lines = [
        "Question(",
        "    id: %s," % s(q["id"]),
        "    prompt: %s," % s(q["prompt"]),
        "    display: %s," % s(q.get("display", "")),
        "    displayMode: .%s," % q["displayMode"],
        "    promptAudio: %s," % s("q_" + q["id"]),
        "    options: [%s]," % ", ".join(s(o) for o in q["options"]),
        "    correct: %s," % s(q["correct"]),
        "    explanation: %s," % s(q["explanation"]),
        "    explanationAudio: %s" % s("e_" + q["id"]),
        ")",
    ]
    return ["    " + line for line in lines]


def level_lines(level):
    lid = level["id"]
    book_case = "upper" if level["book"] == "1a" else "lower"
    lines = [
        "Level(",
        "    id: %s," % s(lid),
        "    index: %d," % level["index"],
        "    subject: .%s," % level["subject"],
        "    book: .%s," % book_case,
        "    unit: %s," % s(level["unit"]),
        "    title: %s," % s(level["title"]),
        "    subtitle: %s," % s(level["subtitle"]),
        "    symbol: %s," % s(level["symbol"]),
        "    palette: %s," % s(level["palette"]),
    ]
    items = level["items"]
    if items:
        lines.append("    items: [")
        for pos, item in enumerate(items, 1):
            lines.append(
                "        SyllableItem(text: %s, word: %s, audio: %s),"
                % (s(item["text"]), s(item["word"]), s(item_audio_key(lid, item["text"], pos)))
            )
        lines.append("    ],")
    else:
        lines.append("    items: [],")
    lines.append("    introAudio: %s," % s("intro_" + lid))
    lines.append("    tip: %s," % s(level["tip"]))
    lines.append("    questions: [")
    for qi, q in enumerate(level["questions"]):
        q_lines = question_lines(q)
        lines.extend(["    " + x for x in q_lines])
        if qi < len(level["questions"]) - 1:
            lines[-1] = lines[-1] + ","
    lines.append("    ]")
    lines.append(")")
    return ["    " + line for line in lines]


def main():
    content = load_content()
    errors = validate_content(content)
    if errors:
        print("内容校验失败：")
        for e in errors:
            print(" - " + e)
        sys.exit(1)

    out = [
        "// 本文件由 scripts/gen_content.py 根据 scripts/content.json 自动生成，请勿手改。",
        "// 修改课程内容请编辑 scripts/curriculum/ 下的内容文件，运行 python scripts/curriculum/build.py 后，再运行 python scripts/gen_content.py。",
        "import Foundation",
        "",
        "enum Curriculum {",
        "    static let levels: [Level] = [",
    ]
    for li, level in enumerate(content["levels"]):
        block = level_lines(level)
        out.extend(["    " + x for x in block])
        if li < len(content["levels"]) - 1:
            out[-1] = out[-1] + ","
    out += [
        "    ]",
        "}",
        "",
    ]
    path = os.path.join(ROOT, "Sources", "CurriculumData.swift")
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(out))

    n_levels = len(content["levels"])
    n_questions = sum(len(l["questions"]) for l in content["levels"])
    n_items = sum(len(l["items"]) for l in content["levels"])
    print("已生成 Sources/CurriculumData.swift：%d 关 / %d 题 / %d 个跟读卡片" % (n_levels, n_questions, n_items))


if __name__ == "__main__":
    main()
