# -*- coding: utf-8 -*-
"""共享工具：读取课程内容、校验、生成全部语音清单。"""
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CONTENT_PATH = os.path.join(ROOT, "scripts", "content.json")
VOICE_DIR = os.path.join(ROOT, "Resources", "Audio", "voice")
SFX_DIR = os.path.join(ROOT, "Resources", "Audio", "sfx")

DISPLAY_MODES = ("char", "equation", "none")
SUBJECTS = ("chinese", "math")
BOOKS = ("1a", "1b")
ASCII_ALNUM = re.compile(r"[A-Za-z0-9]")
PINYIN_TEXT = re.compile(r"^[A-Za-züÜ]+$")

# 语音朗读时的语速设置（edge-tts 格式）
RATE_NARRATION = "-5%"
RATE_PRAISE = "-2%"
PITCH = "+3Hz"

GLOBAL_CLIPS = [
    ("praise_1", "答对啦，真棒！"),
    ("praise_2", "太厉害了！"),
    ("praise_3", "完全正确！"),
    ("praise_4", "真聪明，又对啦！"),
    ("comfort_1", "没关系，再听一遍就记住啦。"),
    ("comfort_2", "差一点点，我们一起看一看。"),
    ("result_1", "完成本关！多练一次，会更熟练哦。"),
    ("result_2", "闯关成功！只差一道题就全对啦，真厉害！"),
    ("result_3", "闯关成功！全部正确，三颗星，太棒啦！"),
]


def load_content():
    with open(CONTENT_PATH, "r", encoding="utf-8") as f:
        return json.load(f)


def slug(text):
    """把拼音字母转成安全的 ASCII 文件名片段：ü -> v。"""
    out = []
    for ch in text:
        if ch == "ü":
            out.append("v")
        elif ch == "Ü":
            out.append("v")
        else:
            out.append(ch)
    return "".join(out).lower()


def item_audio_key(level_id, item_text, position=None):
    """跟读卡音频 key：拼音卡沿用 s_关卡_拼音（ü→v），汉字/数学卡用 s_关卡_k序号。"""
    if PINYIN_TEXT.match(item_text or ""):
        return "s_%s_%s" % (level_id, slug(item_text))
    if position is None:
        raise ValueError("非拼音卡片需要 position: %s %r" % (level_id, item_text))
    return "s_%s_k%d" % (level_id, position)


def validate_content(content):
    """返回错误列表；空列表表示通过。"""
    errors = []
    levels = content.get("levels")
    if not isinstance(levels, list) or len(levels) < 10:
        errors.append("levels 必须是关卡数组")
        return errors

    voice = content.get("voice", "")
    if not voice.startswith("zh-CN-"):
        errors.append("voice 必须是中文神经语音，当前为 %r" % voice)

    level_ids = set()
    question_ids = set()
    total_questions = 0
    counters = {}

    for li, level in enumerate(levels):
        lid = level.get("id", "")
        if not re.fullmatch(r"[a-z]\d+", lid):
            errors.append("关卡 id 非法: %r" % lid)
        if lid in level_ids:
            errors.append("关卡 id 重复: %s" % lid)
        level_ids.add(lid)

        subject = level.get("subject")
        book = level.get("book")
        if subject not in SUBJECTS:
            errors.append("%s 的 subject 非法: %r" % (lid, subject))
        if book not in BOOKS:
            errors.append("%s 的 book 非法: %r" % (lid, book))
        key = (subject, book)
        counters[key] = counters.get(key, 0) + 1
        if level.get("index") != counters[key]:
            errors.append("%s 的 index 应为 %d（按 subject+book 分组从 1 连续编号）" % (lid, counters[key]))

        for field in ("unit", "title", "subtitle", "symbol", "palette", "tip", "introSay"):
            if not str(level.get(field, "")).strip():
                errors.append("%s 缺少字段 %s" % (lid, field))

        intro_say = level.get("introSay", "")
        if not intro_say or ASCII_ALNUM.search(intro_say):
            errors.append("%s 的 introSay 必须为纯中文朗读文本且不含拉丁字母/数字: %r" % (lid, intro_say))

        items = level.get("items", [])
        if not isinstance(items, list):
            errors.append("%s 的 items 必须是数组" % lid)
            items = []
        if subject == "math" and len(items) < 3:
            errors.append("%s 是数学关卡，至少要有 3 张知识卡" % lid)
        seen_texts = set()
        for pos, item in enumerate(items, 1):
            text = item.get("text", "")
            if not text or text in seen_texts:
                errors.append("%s 的 item.text 为空或重复: %r" % (lid, text))
            seen_texts.add(text)
            if not item.get("word"):
                errors.append("%s 的 item(%s) 缺少 word" % (lid, text))
            say = item.get("say", "")
            if not say or ASCII_ALNUM.search(say):
                errors.append("%s 的 item(%s).say 必须为纯中文朗读文本: %r" % (lid, text, say))

        questions = level.get("questions", [])
        if len(questions) < 6:
            errors.append("%s 题目太少（%d），至少 6 题" % (lid, len(questions)))
        for qi, q in enumerate(questions):
            total_questions += 1
            qid = q.get("id", "")
            if not re.fullmatch(r"%s_\d+" % lid, qid):
                errors.append("题目 id 非法: %r（应为 %s_序号）" % (qid, lid))
            if qid in question_ids:
                errors.append("题目 id 重复: %s" % qid)
            question_ids.add(qid)

            prompt = q.get("prompt", "")
            if not prompt:
                errors.append("%s 缺少 prompt" % qid)

            mode = q.get("displayMode")
            if mode not in DISPLAY_MODES:
                errors.append("%s 的 displayMode 非法: %r" % (qid, mode))
            display = q.get("display", "")
            if mode in ("char", "equation") and len(display) < 1:
                errors.append("%s 是 %s 题但 display 为空" % (qid, mode))
            if mode == "none" and display:
                errors.append("%s 是 none 题，display 应为空" % qid)
            if "-" in display and mode == "equation":
                errors.append("%s 的算式 display 使用了半角减号，请改成全角 －" % qid)

            say = q.get("say", "")
            if not say or ASCII_ALNUM.search(say):
                errors.append("%s 的 say 必须为纯中文朗读文本且不含拉丁字母/数字: %r" % (qid, say))

            options = q.get("options", [])
            if len(options) not in (3, 4):
                errors.append("%s 必须有 3 或 4 个选项，当前 %d 个" % (qid, len(options)))
            if len(set(options)) != len(options):
                errors.append("%s 的选项有重复: %r" % (qid, options))
            correct = q.get("correct", "")
            if correct not in options:
                errors.append("%s 的正确答案 %r 不在选项里" % (qid, correct))
            if any(str(o).strip() == "" for o in options):
                errors.append("%s 存在空选项" % qid)

            explanation = q.get("explanation", "")
            if not explanation:
                errors.append("%s 缺少 explanation" % qid)
            why_say = q.get("whySay", "")
            if not why_say or ASCII_ALNUM.search(why_say):
                errors.append("%s 的 whySay 必须为纯中文朗读文本且不含拉丁字母/数字: %r" % (qid, why_say))

    if total_questions < 50:
        errors.append("题目总数过少: %d" % total_questions)

    return errors


def narration_clips(content):
    """返回全部需要生成的语音片段: [{key,text,kind,rate,pitch}]"""
    clips = []
    for level in content["levels"]:
        lid = level["id"]
        clips.append({
            "key": "intro_%s" % lid,
            "text": level["introSay"],
            "kind": "intro",
            "rate": RATE_NARRATION,
            "pitch": PITCH,
        })
        for pos, item in enumerate(level["items"], 1):
            clips.append({
                "key": item_audio_key(lid, item["text"], pos),
                "text": item["say"],
                "kind": "item",
                "rate": RATE_NARRATION,
                "pitch": PITCH,
            })
        for q in level["questions"]:
            clips.append({
                "key": "q_%s" % q["id"],
                "text": q["say"],
                "kind": "question",
                "rate": RATE_NARRATION,
                "pitch": PITCH,
            })
            clips.append({
                "key": "e_%s" % q["id"],
                "text": q["whySay"],
                "kind": "explanation",
                "rate": RATE_NARRATION,
                "pitch": PITCH,
            })
    for key, text in GLOBAL_CLIPS:
        clips.append({
            "key": key,
            "text": text,
            "kind": "praise",
            "rate": RATE_PRAISE,
            "pitch": PITCH,
        })

    keys = [c["key"] for c in clips]
    dup = sorted(set(k for k in keys if keys.count(k) > 1))
    if dup:
        raise ValueError("语音 key 重复: %s" % dup)
    return clips
