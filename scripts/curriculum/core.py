# -*- coding: utf-8 -*-
"""课程内容公共工具：汉字数字、题目构造器、数学题模板。"""
from itertools import permutations

CN_DIGITS = "零一二三四五六七八九"


# ---------------------------------------------------------------- 基础
def cn(n):
    """0~100 转成朗读用的中文数字。"""
    n = int(n)
    if n < 0 or n > 100:
        raise ValueError("cn() 只支持 0~100: %r" % n)
    if n < 10:
        return CN_DIGITS[n]
    if n == 10:
        return "十"
    if n < 20:
        return "十" + CN_DIGITS[n - 10]
    if n < 100:
        t, o = divmod(n, 10)
        return CN_DIGITS[t] + "十" + (CN_DIGITS[o] if o else "")
    return "一百"


def item(text, word, say):
    return {"text": text, "word": word, "say": say}


def Q(mode, display, prompt, say, options, correct, why, explanation):
    return {
        "displayMode": mode,
        "display": display,
        "prompt": prompt,
        "say": say,
        "options": list(options),
        "correct": correct,
        "whySay": why,
        "explanation": explanation,
    }


def num_options(correct, hi=20, lo=0, extra=None):
    """正确答案 + 3 个互不相同的干扰项（字符串）。"""
    deltas = [1, -1, 2, -2, 3, -3, 10, -10, 5, -5]
    cands = []
    if extra:
        cands.extend(extra)
    cands.extend(correct + d for d in deltas)
    cands.extend(range(lo, min(hi, lo + 40) + 1))
    wrong = []
    for v in cands:
        if not isinstance(v, int):
            v = int(v)
        if lo <= v <= hi and v != correct and v not in wrong:
            wrong.append(v)
        if len(wrong) == 3:
            break
    if len(wrong) < 3:
        raise ValueError("无法为 %d 生成 3 个干扰项" % correct)
    return [str(correct)] + [str(v) for v in wrong]


def choice_options(correct, wrongs):
    """人工指定的选项（3 个或 4 个）。"""
    opts = [correct] + list(wrongs)
    if len(set(opts)) != len(opts):
        raise ValueError("选项重复: %r" % opts)
    return opts


# ---------------------------------------------------------------- 口算题
def _plain(a, b, c, op):
    if op == "+":
        return "%d + %d = %d" % (a, b, c)
    return "%d - %d = %d" % (a, b, c)


def add_q(a, b, hi=20, lo=0):
    """20 以内加法（不进位用“合起来”，进位用凑十法讲解）。"""
    c = a + b
    display = "%d ＋ %d ＝ ？" % (a, b)
    prompt = "算一算：%d + %d = ？" % (a, b)
    say = "%s加%s等于几？" % (cn(a), cn(b))
    if b == 0 or a == 0:
        n = max(a, b)
        why = "%s加零还等于%s，所以%s加%s等于%s。" % (cn(n), cn(n), cn(a), cn(b), cn(c))
        exp = _plain(a, b, c, "+") + "。任何数加 0 都得原数。"
    elif c <= 10:
        why = "%s和%s合起来是%s，所以%s加%s等于%s。" % (cn(a), cn(b), cn(c), cn(a), cn(b), cn(c))
        exp = _plain(a, b, c, "+") + "。%d 和 %d 合起来是 %d。" % (a, b, c)
    elif a >= 10 or b >= 10:
        two = a if a >= 10 else b
        one = b if a >= 10 else a
        t, o = divmod(two, 10)
        s = o + one
        if s >= 10:
            raise ValueError("add_q 不处理两位数进位: %d + %d" % (a, b))
        why = ("个位上%s加%s等于%s，十位上的%s个十不变，所以%s加%s等于%s。"
               % (cn(o), cn(one), cn(s), cn(t), cn(a), cn(b), cn(c)))
        exp = _plain(a, b, c, "+") + "。个位 %d + %d = %d，十位不变。" % (o, one, s)
    else:
        big, small = (a, b) if a >= b else (b, a)
        need = 10 - big
        rest = small - need
        why = ("%s和%s凑成十，把%s分成%s和%s，十加%s等于%s，所以%s加%s等于%s。"
               % (cn(big), cn(need), cn(small), cn(need), cn(rest), cn(rest), cn(c), cn(a), cn(b), cn(c)))
        exp = ("%s。用凑十法：%d 和 %d 凑成 10，把 %d 分成 %d 和 %d，10 加 %d 得 %d。"
               % (_plain(a, b, c, "+"), big, need, small, need, rest, rest, c))
    return Q("equation", display, prompt, say, num_options(c, hi=hi, lo=lo), str(c), why, exp)


def sub_q(a, b, hi=20, lo=0):
    """20 以内减法（退位用破十法讲解）。"""
    c = a - b
    display = "%d － %d ＝ ？" % (a, b)
    prompt = "算一算：%d - %d = ？" % (a, b)
    say = "%s减%s等于几？" % (cn(a), cn(b))
    if b == 0:
        why = "%s减零还等于%s，所以%s减零等于%s。" % (cn(a), cn(a), cn(a), cn(a))
        exp = _plain(a, b, c, "-") + "。任何数减 0 都得原数。"
    elif a == b:
        why = "两个一样的数相减得零，所以%s减%s等于零。" % (cn(a), cn(b))
        exp = _plain(a, b, c, "-") + "。两个相同的数相减得 0。"
    elif a <= 10:
        why = "%s去掉%s，还剩%s，所以%s减%s等于%s。" % (cn(a), cn(b), cn(c), cn(a), cn(b), cn(c))
        exp = _plain(a, b, c, "-") + "。%d 里面去掉 %d，还剩 %d。" % (a, b, c)
    elif b <= a - 10:
        ones = a - 10
        why = ("%s减%s，个位上的%s够减，十位不变，所以%s减%s等于%s。"
               % (cn(a), cn(b), cn(ones), cn(a), cn(b), cn(c)))
        exp = _plain(a, b, c, "-") + "。个位 %d 减 %d 够减，十位不变。" % (ones, b)
    else:
        ones = a - 10
        left = 10 - b
        why = ("把%s分成十和%s，十减%s等于%s，%s加%s等于%s，所以%s减%s等于%s。"
               % (cn(a), cn(ones), cn(b), cn(left), cn(left), cn(ones), cn(c), cn(a), cn(b), cn(c)))
        exp = ("%s。用破十法：把 %d 分成 10 和 %d，10 减 %d 得 %d，%d 加 %d 得 %d。"
               % (_plain(a, b, c, "-"), a, ones, b, left, left, ones, c))
    return Q("equation", display, prompt, say, num_options(c, hi=hi, lo=lo), str(c), why, exp)


def chain_q(nums, subs):
    """连加 / 连减 / 加减混合。nums 为数字序列；subs[i] 表示第 i+1 个数是否做减法。"""
    parts = ["%d" % nums[0]]
    for n, is_sub in zip(nums[1:], subs):
        parts.append((" － " if is_sub else " ＋ ") + str(n))
    display = "".join(parts) + " ＝ ？"
    prompt = "算一算：" + "".join(parts).replace(" ＋ ", " + ").replace(" － ", " - ") + " = ？"
    speak = cn(nums[0])
    steps = []
    cur = nums[0]
    for n, is_sub in zip(nums[1:], subs):
        if is_sub:
            speak += "减" + cn(n)
            cur -= n
            steps.append("%s减%s等于%s" % (cn(nums[0]) if not steps else cn(prev), cn(n), cn(cur)))
        else:
            speak += "加" + cn(n)
            cur += n
            steps.append("%s加%s等于%s" % (cn(nums[0]) if not steps else cn(prev), cn(n), cn(cur)))
        prev = cur
    say = speak + "等于几？"
    if len(steps) == 2:
        why = "先算%s，再算%s，所以结果是%s。" % (steps[0], steps[1], cn(cur))
    else:
        why = "从左往右一步一步算：%s，所以结果是%s。" % ("，".join(steps), cn(cur))
    exp = prompt.replace("算一算：", "").replace("？", str(cur)) + "。按从左到右的顺序分步计算。"
    return Q("equation", display, prompt, say, num_options(cur, hi=max(cur + 3, 20), lo=0), str(cur), why, exp)


def add2_1(a, b):
    """两位数加一位数（含进位）。a 为两位数，b 为 1~9。"""
    c = a + b
    t, o = divmod(a, 10)
    s = o + b
    display = "%d ＋ %d ＝ ？" % (a, b)
    prompt = "算一算：%d + %d = ？" % (a, b)
    say = "%s加%s等于几？" % (cn(a), cn(b))
    if s < 10:
        why = ("先算个位：%s加%s等于%s，十位上的%s个十不变，所以%s加%s等于%s。"
               % (cn(o), cn(b), cn(s), cn(t), cn(a), cn(b), cn(c)))
    else:
        why = ("先算个位：%s加%s等于%s，个位满十向十位进一，十位变成%s个十，个位写%s，所以%s加%s等于%s。"
               % (cn(o), cn(b), cn(s), cn(t + 1), cn(s - 10), cn(a), cn(b), cn(c)))
    exp = _plain(a, b, c, "+") + ("。先算 %d + %d = %d，再和十位合起来。" % (o, b, s))
    return Q("equation", display, prompt, say, num_options(c, hi=99, lo=1), str(c), why, exp)


def add2_t(a, t):
    """两位数加整十数。t 为整十数（20、30…）。"""
    c = a + t
    at = a // 10
    tt = t // 10
    display = "%d ＋ %d ＝ ？" % (a, t)
    prompt = "算一算：%d + %d = ？" % (a, t)
    say = "%s加%s等于几？" % (cn(a), cn(t))
    why = ("%s个十加%s个十是%s个十，个位不变，所以%s加%s等于%s。"
           % (cn(at), cn(tt), cn(at + tt), cn(a), cn(t), cn(c)))
    exp = _plain(a, t, c, "+") + "。十位相加：%d 个十加 %d 个十得 %d 个十。" % (at, tt, at + tt)
    return Q("equation", display, prompt, say, num_options(c, hi=99, lo=1), str(c), why, exp)


def sub2_1(a, b):
    """两位数减一位数（含退位）。"""
    c = a - b
    t, o = divmod(a, 10)
    display = "%d － %d ＝ ？" % (a, b)
    prompt = "算一算：%d - %d = ？" % (a, b)
    say = "%s减%s等于几？" % (cn(a), cn(b))
    if o >= b:
        why = ("先算个位：%s减%s等于%s，十位上的%s个十不变，所以%s减%s等于%s。"
               % (cn(o), cn(b), cn(o - b), cn(t), cn(a), cn(b), cn(c)))
    else:
        why = ("个位%s不够减%s，从十位借一个十，%s减%s等于%s，十位还剩%s个十，所以%s减%s等于%s。"
               % (cn(o), cn(b), cn(o + 10), cn(b), cn(o + 10 - b), cn(t - 1), cn(a), cn(b), cn(c)))
    exp = _plain(a, b, c, "-") + ("。先算个位 %d - %d。" % (o, b))
    return Q("equation", display, prompt, say, num_options(c, hi=99, lo=1), str(c), why, exp)


def sub2_t(a, t):
    """两位数减整十数。"""
    c = a - t
    at = a // 10
    tt = t // 10
    display = "%d － %d ＝ ？" % (a, t)
    prompt = "算一算：%d - %d = ？" % (a, t)
    say = "%s减%s等于几？" % (cn(a), cn(t))
    why = ("%s个十减%s个十是%s个十，个位不变，所以%s减%s等于%s。"
           % (cn(at), cn(tt), cn(at - tt), cn(a), cn(t), cn(c)))
    exp = _plain(a, t, c, "-") + "。十位相减：%d 个十减 %d 个十得 %d 个十。" % (at, tt, at - tt)
    return Q("equation", display, prompt, say, num_options(c, hi=99, lo=1), str(c), why, exp)


# ---------------------------------------------------------------- 笔算 / 综合算式
def eq2(a, op, b, why, exp, hi=100):
    """任意 100 以内加减算式（讲解文字人工给出）。"""
    c = a + b if op == "+" else a - b
    sign = " ＋ " if op == "+" else " － "
    word = "加" if op == "+" else "减"
    display = "%d%s%d ＝ ？" % (a, sign, b)
    prompt = "算一算：%d %s %d = ？" % (a, op, b)
    say = "%s%s%s等于几？" % (cn(a), word, cn(b))
    return Q("equation", display, prompt, say, num_options(c, hi=hi, lo=1), str(c), why, exp)


# ---------------------------------------------------------------- 概念 / 应用题
def concept_q(prompt, say, options, correct, why, exp, wrongs=None, display="", display_mode="none"):
    """概念题 / 判断题 / 看图说理题（选项人工给出）。"""
    return Q(display_mode, display, prompt, say, options, correct, why, exp)


def word_q(prompt, say, correct, unit, why, exp, wrongs=None, hi=None, lo=0, opts=None):
    """应用题 / 填空题：correct 为数字，自动配干扰项（或人工给出 opts）。"""
    if opts is None:
        options = num_options(correct, hi=hi if hi is not None else max(20, correct + 12), lo=lo, extra=wrongs)
    else:
        options = list(opts)
    return Q("none", "", prompt, say, options, str(correct), why, exp)
