# -*- coding: utf-8 -*-
"""工程自检：课程内容、音频资源、Swift 源码、图标、plist、YAML 一次校验。

只使用 Python 标准库；PyYAML 与 ffprobe 存在时会做更完整的检查。
在 GitHub Actions 构建前会自动运行。
"""
import glob
import json
import os
import plistlib
import re
import shutil
import struct
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import (  # noqa: E402
    ROOT, VOICE_DIR, SFX_DIR, load_content, validate_content, narration_clips,
)

ERRORS = []
WARNINGS = []


def err(msg):
    ERRORS.append(msg)


def warn(msg):
    WARNINGS.append(msg)


def check(condition, msg):
    if not condition:
        err(msg)
    return condition


# ---------------- 1. 课程内容 ----------------
def check_content():
    content = load_content()
    for e in validate_content(content):
        err("内容: " + e)

    clips = narration_clips(content)
    expected_keys = set(c["key"] for c in clips)
    voice_files = set(os.path.basename(p) for p in glob.glob(os.path.join(VOICE_DIR, "*.mp3")))
    expected_voice = set(k + ".mp3" for k in expected_keys)

    missing = sorted(expected_voice - voice_files)
    extra = sorted(voice_files - expected_voice)
    for name in missing:
        err("缺少语音文件: Resources/Audio/voice/%s" % name)
    for name in extra:
        warn("多余的语音文件（可删除）: %s" % name)

    for name in sorted(voice_files & expected_voice):
        path = os.path.join(VOICE_DIR, name)
        if os.path.getsize(path) < 1500:
            err("语音文件过小，可能损坏: %s" % name)

    # Swift 代码中的数据与 JSON 保持同步
    data_swift = open(os.path.join(ROOT, "Sources", "CurriculumData.swift"), encoding="utf-8").read()
    n_questions = 0
    for level in content["levels"]:
        lid = level["id"]
        check(('id: "%s"' % lid) in data_swift, "CurriculumData.swift 缺少关卡 %s" % lid)
        for item in level["items"]:
            key = "s_%s_%s" % (lid, "".join("v" if ch in "üÜ" else ch for ch in item["text"]).lower())
            check(('"%s"' % key) in data_swift, "CurriculumData.swift 缺少跟读音频 key %s" % key)
        check(('intro_%s' % lid) in data_swift, "CurriculumData.swift 缺少 intro_%s" % lid)
        for q in level["questions"]:
            n_questions += 1
            qid = q["id"]
            check(('id: "%s"' % qid) in data_swift, "CurriculumData.swift 缺少题目 %s" % qid)
            check(('"q_%s"' % qid) in data_swift, "CurriculumData.swift 缺少 promptAudio q_%s" % qid)
            check(('"e_%s"' % qid) in data_swift, "CurriculumData.swift 缺少 explanationAudio e_%s" % qid)

    check(data_swift.count("Question(") == n_questions,
          "CurriculumData.swift 题目数量不一致: %d != %d" % (data_swift.count("Question("), n_questions))
    check(data_swift.count("Level(") == len(content["levels"]),
          "CurriculumData.swift 关卡数量不一致")

    # 语音 key 在 Swift 控制器里的引用
    controllers = ""
    for p in glob.glob(os.path.join(ROOT, "Sources", "*.swift")):
        controllers += open(p, encoding="utf-8").read()
    for key in (r"praise_\(", r"comfort_\(", r"result_\(", "sfx_tap", "sfx_correct", "sfx_wrong", "sfx_star", "sfx_complete"):
        check(key in controllers, "Swift 源码缺少对 %s 的引用" % key)

    return content, clips


# ---------------- 2. 音效 ----------------
def check_sfx():
    expected = ["sfx_tap", "sfx_correct", "sfx_wrong", "sfx_star", "sfx_complete"]
    for name in expected:
        path = os.path.join(SFX_DIR, name + ".m4a")
        if not check(os.path.isfile(path), "缺少音效: Resources/Audio/sfx/%s.m4a" % name):
            continue
        size = os.path.getsize(path)
        check(size > 4000, "音效文件过小: %s (%d bytes)" % (name, size))
    stray = glob.glob(os.path.join(SFX_DIR, "*.wav"))
    for p in stray:
        warn("存在临时 wav 文件: %s" % p)
    stray_mp3 = glob.glob(os.path.join(SFX_DIR, "*.mp3"))
    for p in stray_mp3:
        warn("音效目录里存在多余 mp3: %s" % p)


# ---------------- 3. Swift 源码 ----------------
def check_swift():
    files = sorted(glob.glob(os.path.join(ROOT, "Sources", "*.swift")))
    check(len(files) >= 12, "Swift 源码文件数量异常: %d" % len(files))
    joined = ""
    symbols = set()
    for path in files:
        text = open(path, encoding="utf-8").read()
        joined += "\n" + text
        check(len(text.strip()) > 0, "空 Swift 文件: %s" % path)
        for m in re.finditer(r'(?:systemName|systemImage):\s*"([^"]+)"', text):
            symbols.add(m.group(1))
        for m in re.finditer(r'Image\(systemName:\s*"([^"]+)"\)', text):
            symbols.add(m.group(1))

    allowed_symbols = {
        "star.fill", "speaker.wave.2.fill", "chart.bar.fill", "flame.fill", "eye.fill",
        "play.fill", "checkmark.seal.fill", "play.circle.fill", "chevron.left", "arrow.right",
        "lightbulb.fill", "checkmark.circle.fill", "xmark.circle.fill", "arrow.counterclockwise",
        "house.fill", "book.fill", "xmark", "clock.fill", "trash.fill", "lock.fill", "music.note",
    }
    unknown = sorted(symbols - allowed_symbols)
    check(not unknown, "发现未在白名单中的 SF Symbols（请确认 iOS 15 可用）: %s" % unknown)

    banned = ["NavigationStack", "NavigationSplitView", "ShareLink", "LabeledContent",
              "ViewThatFits", "AnyLayout", "GridRow", "ContentUnavailableView",
              "scrollBounceBehavior", "containerRelativeFrame", "fontWeight("]
    for token in banned:
        if token in joined:
            err("Swift 源码使用了 iOS 16+ API: %s" % token)

    check("import UIKit" in joined and "import SwiftUI" in joined, "缺少 SwiftUI/UIKit 导入")
    check("TODO" not in joined and "FIXME" not in joined, "Swift 源码里还有 TODO/FIXME")
    for need in ["AudioEngine", "AppModel", "QuizController", "HomeView", "PreviewView",
                 "QuizView", "ResultView", "ParentView", "ConfettiView", "Curriculum"]:
        check(need in joined, "Swift 源码缺少 %s" % need)

    return sorted(symbols)


# ---------------- 4. 资源目录 ----------------
def check_assets():
    assets = os.path.join(ROOT, "Resources", "Assets.xcassets")
    for name in ("Contents.json", "AppIcon.appiconset/Contents.json",
                 "AccentColor.colorset/Contents.json", "LaunchBackground.colorset/Contents.json"):
        p = os.path.join(assets, name)
        if not check(os.path.isfile(p), "缺少资源文件: %s" % name):
            continue
        try:
            json.load(open(p, encoding="utf-8"))
        except Exception as exc:
            err("资源 JSON 无法解析: %s (%s)" % (name, exc))

    icon = os.path.join(assets, "AppIcon.appiconset", "AppIcon-1024.png")
    if check(os.path.isfile(icon), "缺少 App 图标 AppIcon-1024.png"):
        data = open(icon, "rb").read(32)
        check(data[:8] == b"\x89PNG\r\n\x1a\n", "图标不是合法 PNG")
        if len(data) >= 26:
            w, h = struct.unpack(">II", data[16:24])
            color_type = data[25]
            check((w, h) == (1024, 1024), "图标尺寸不是 1024×1024: %dx%d" % (w, h))
            check(color_type == 2, "图标必须是无透明通道的 RGB PNG（当前 color type=%d）" % color_type)
        check(os.path.getsize(icon) > 20000, "图标文件过小，可能损坏")

    icon_json = json.load(open(os.path.join(assets, "AppIcon.appiconset", "Contents.json"), encoding="utf-8"))
    images = icon_json.get("images", [])
    check(len(images) == 1 and images[0].get("filename") == "AppIcon-1024.png",
          "AppIcon Contents.json 应只包含 AppIcon-1024.png")


# ---------------- 5. Info.plist ----------------
def check_plist():
    path = os.path.join(ROOT, "Resources", "Info.plist")
    try:
        pl = plistlib.load(open(path, "rb"))
    except Exception as exc:
        err("Info.plist 无法解析: %s" % exc)
        return
    check(pl.get("CFBundleDisplayName") == "拼音闯关", "Info.plist 显示名不是 拼音闯关")
    check(pl.get("UIUserInterfaceStyle") == "Light", "Info.plist 应强制浅色界面")
    launch = pl.get("UILaunchScreen", {})
    check(isinstance(launch, dict) and launch.get("UIColorName") == "LaunchBackground",
          "Info.plist 的 UILaunchScreen 应使用 LaunchBackground 颜色")
    check(pl.get("UIRequiresFullScreen") is False, "Info.plist 应允许 iPad 分屏")
    ipad = pl.get("UISupportedInterfaceOrientations~ipad", [])
    check(len(ipad) == 4, "iPad 应支持四个方向")
    check("CFBundleShortVersionString" in pl and "CFBundleVersion" in pl, "缺少版本号变量")


# ---------------- 6. YAML ----------------
def check_yaml():
    try:
        import yaml
    except Exception:
        warn("未安装 PyYAML，跳过 YAML 解析（CI 中仅做文本检查）")
        yaml = None

    proj_path = os.path.join(ROOT, "project.yml")
    wf_path = os.path.join(ROOT, ".github", "workflows", "build-ipa.yml")
    proj_text = open(proj_path, encoding="utf-8").read()
    wf_text = open(wf_path, encoding="utf-8").read()

    for token in ("PinyinKids:", "deploymentTarget:", "INFOPLIST_FILE: Resources/Info.plist",
                  "path: Resources/Audio/voice", "path: Resources/Audio/sfx",
                  "ASSETCATALOG_COMPILER_APPICON_NAME: AppIcon"):
        check(token in proj_text, "project.yml 缺少: %s" % token)
    for token in ("runs-on: macos-15", "Select Xcode", "xcodebuild -version", "verify_project.py",
                  "xcodegen generate", "CODE_SIGNING_ALLOWED=NO", "PinyinKids-unsigned.ipa"):
        check(token in wf_text, "workflow 缺少: %s" % token)

    if yaml is not None:
        try:
            proj = yaml.safe_load(proj_text)
            check("targets" in proj and "PinyinKids" in proj["targets"], "project.yml 缺少 PinyinKids target")
            srcs = proj["targets"]["PinyinKids"]["sources"]
            for s in srcs:
                p = s["path"] if isinstance(s, dict) else s
                check(os.path.exists(os.path.join(ROOT, p)), "project.yml 引用的路径不存在: %s" % p)
        except Exception as exc:
            err("project.yml 解析失败: %s" % exc)
        try:
            wf = yaml.safe_load(wf_text)
            check("jobs" in wf and "build" in wf["jobs"], "workflow 缺少 build job")
        except Exception as exc:
            err("workflow 解析失败: %s" % exc)


# ---------------- 7. 音频时长（可选 ffprobe） ----------------
def check_durations(clips):
    ffprobe = shutil.which("ffprobe")
    if not ffprobe:
        warn("未找到 ffprobe，跳过音频时长检查")
        return
    total = 0.0
    bad = 0
    for clip in clips:
        path = os.path.join(VOICE_DIR, clip["key"] + ".mp3")
        if not os.path.isfile(path):
            continue
        try:
            out = subprocess.check_output(
                [ffprobe, "-v", "error", "-show_entries", "format=duration",
                 "-of", "default=nw=1:nk=1", path],
                stderr=subprocess.DEVNULL,
            ).decode().strip()
            dur = float(out)
            total += dur
            if dur < 0.25 or dur > 25:
                bad += 1
                if bad <= 5:
                    err("语音时长异常: %s = %.2fs" % (clip["key"], dur))
        except Exception:
            err("ffprobe 读取失败: %s" % clip["key"])
    print("语音总时长：%.1f 分钟，共 %d 段" % (total / 60.0, len(clips)))


# ---------------- main ----------------
def main():
    if not os.path.isfile(os.path.join(ROOT, "scripts", "content.json")):
        print("请在项目根目录运行本脚本")
        sys.exit(1)

    content, clips = check_content()
    check_sfx()
    symbols = check_swift()
    check_assets()
    check_plist()
    check_yaml()
    check_durations(clips)

    n_q = sum(len(l["questions"]) for l in content["levels"])
    n_items = sum(len(l["items"]) for l in content["levels"])
    voice_size = sum(os.path.getsize(p) for p in glob.glob(os.path.join(VOICE_DIR, "*.mp3")))
    sfx_size = sum(os.path.getsize(p) for p in glob.glob(os.path.join(SFX_DIR, "*.m4a")))
    print("课程：%d 关 / %d 题 / %d 个跟读卡片" % (len(content["levels"]), n_q, n_items))
    print("语音：%d 段，共 %.2f MB；音效：5 个，共 %.0f KB" % (len(clips), voice_size / 1048576.0, sfx_size / 1024.0))
    print("SF Symbols：%s" % ", ".join(symbols))
    for w in WARNINGS:
        print("提醒: " + w)
    if ERRORS:
        print("\n自检失败，发现 %d 个问题：" % len(ERRORS))
        for e in ERRORS:
            print(" - " + e)
        sys.exit(1)
    print("\n全部自检通过。")


if __name__ == "__main__":
    main()
