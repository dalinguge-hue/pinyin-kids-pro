# -*- coding: utf-8 -*-
"""用微软 Edge 神经网络语音预生成全部旁白音频（运行后 App 完全离线）。

用法：
    python scripts/generate_audio.py          # 只补缺失的文件
    python scripts/generate_audio.py --force  # 全部重新生成
"""
import asyncio
import os
import sys

import edge_tts

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import ROOT, VOICE_DIR, load_content, narration_clips  # noqa: E402

CONCURRENCY = 5


async def synth_one(clip, voice, sem, force):
    out = os.path.join(VOICE_DIR, clip["key"] + ".mp3")
    if not force and os.path.exists(out) and os.path.getsize(out) > 1500:
        return True, clip["key"], "skip"
    async with sem:
        for attempt in range(4):
            try:
                comm = edge_tts.Communicate(
                    clip["text"], voice, rate=clip["rate"], pitch=clip["pitch"]
                )
                await comm.save(out)
                if os.path.exists(out) and os.path.getsize(out) > 1500:
                    return True, clip["key"], "ok"
            except Exception as exc:  # 网络抖动时重试
                last = repr(exc)
                await asyncio.sleep(1.2 * (attempt + 1))
        try:
            if os.path.exists(out):
                os.remove(out)
        except OSError:
            pass
        return False, clip["key"], locals().get("last", "unknown error")


async def main():
    force = "--force" in sys.argv
    content = load_content()
    voice = content["voice"]
    clips = narration_clips(content)
    os.makedirs(VOICE_DIR, exist_ok=True)
    sem = asyncio.Semaphore(CONCURRENCY)
    tasks = [synth_one(c, voice, sem, force) for c in clips]
    results = await asyncio.gather(*tasks)

    failed = [(k, why) for ok, k, why in results if not ok]
    skipped = sum(1 for ok, k, why in results if ok and why == "skip")
    made = sum(1 for ok, k, why in results if ok and why == "ok")
    print("语音音色: %s" % voice)
    print("片段总数: %d，新生成: %d，已存在跳过: %d，失败: %d" % (len(clips), made, skipped, len(failed)))
    for k, why in failed:
        print("  失败 %s: %s" % (k, why))
    if failed:
        sys.exit(1)


if __name__ == "__main__":
    asyncio.run(main())
