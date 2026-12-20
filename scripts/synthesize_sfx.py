# -*- coding: utf-8 -*-
"""用 numpy 合成原创高品质音效（不依赖任何版权素材），再编码为 m4a。

生成 5 个音效：
    sfx_tap      轻触反馈
    sfx_correct  答对：C 大调钢片琴上行琶音
    sfx_wrong    答错：柔和的马林巴下行两音（不刺耳、不惊吓）
    sfx_star     得星：高音闪光
    sfx_complete 通关：钢片琴琶音 + 暖色铺底 + 星光
"""
import os
import subprocess
import sys
import wave

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import SFX_DIR  # noqa: E402

SR = 44100


def np_dur(sec):
    return np.arange(int(sec * SR), dtype=np.float64) / SR


def celesta(freq, dur, amp=1.0, tau=0.40, attack=0.004, detune=0.0016):
    """钢片琴/八音盒质感：基音 + 少量泛音，轻微失谐做出宽度。"""
    tt = np_dur(dur)
    out = np.zeros_like(tt)
    partials = [(1.0, 1.00, 1.00), (2.0, 0.26, 0.55), (3.0, 0.10, 0.32),
                (4.2, 0.055, 0.22), (5.4, 0.030, 0.14)]
    for ratio, a, dk in partials:
        f = freq * ratio
        if f > 0.45 * SR:
            continue
        env = np.exp(-tt / (tau * dk))
        out += a * env * (0.62 * np.sin(2 * np.pi * f * (1 - detune) * tt)
                          + 0.38 * np.sin(2 * np.pi * f * (1 + detune) * tt + 0.6))
    att = 1.0 - np.exp(-tt / attack)
    tail = np.clip((dur - tt) / 0.04, 0.0, 1.0)
    return amp * out * att * tail


def mallet(freq, dur, amp=1.0, tau=0.22, attack=0.0025):
    """马林巴/木琴质感：基音 + 四倍、九倍泛音，敲击感更软。"""
    tt = np_dur(dur)
    out = np.zeros_like(tt)
    for ratio, a, dk in [(1.0, 1.0, 1.0), (3.9, 0.28, 0.22), (9.2, 0.09, 0.09)]:
        f = freq * ratio
        if f > 0.45 * SR:
            continue
        out += a * np.exp(-tt / (tau * dk)) * np.sin(2 * np.pi * f * tt)
    att = 1.0 - np.exp(-tt / attack)
    tail = np.clip((dur - tt) / 0.03, 0.0, 1.0)
    return amp * out * att * tail


def pad(freq, dur, amp=1.0, attack=0.35, release=0.7):
    """温暖的长音铺底，用于通关和弦。"""
    tt = np_dur(dur)
    env = np.clip(tt / attack, 0.0, 1.0) * np.clip((dur - tt) / release, 0.0, 1.0)
    env = env * env * (3 - 2 * env)
    vib = 1.0 + 0.0015 * np.sin(2 * np.pi * 4.8 * tt)
    phase = 2 * np.pi * np.cumsum(freq * vib) / SR
    sig = np.sin(phase) + 0.22 * np.sin(2 * phase + 0.4) + 0.07 * np.sin(3 * phase + 1.1)
    return amp * sig * env


def add(buf, sig, start, gain=1.0, pan=0.0):
    i = int(round(start * SR))
    n = len(sig)
    if i >= buf.shape[1]:
        return
    j = min(buf.shape[1], i + n)
    seg = sig[: j - i] * gain
    th = (pan + 1.0) * np.pi / 4.0
    buf[0, i:j] += seg * np.cos(th)
    buf[1, i:j] += seg * np.sin(th)


def make_ir(seconds, decay, seed, cutoff=6500.0):
    """合成指数衰减噪声脉冲响应，用于 FFT 卷积混响。"""
    rng = np.random.default_rng(seed)
    n = int(seconds * SR)
    tt = np.arange(n) / SR
    noise = rng.normal(0, 1, n)
    spec = np.fft.rfft(noise)
    freqs = np.fft.rfftfreq(n, 1.0 / SR)
    spec *= np.exp(-0.5 * (freqs / cutoff) ** 2)
    noise = np.fft.irfft(spec, n)
    ir = noise * np.exp(-decay * tt)
    pre = int(0.012 * SR)
    ir = np.concatenate([np.zeros(pre), ir])
    k = int(0.008 * SR)
    ir[pre:pre + k] *= np.linspace(0, 1, k)
    ir /= np.sqrt(np.sum(ir ** 2))
    return ir


def reverb(buf, wet=0.25, length=1.2, decay=4.5, seed=7):
    n = buf.shape[1]
    send = 0.5 * (buf[0] + buf[1])
    ir_l = make_ir(length, decay, seed)
    ir_r = make_ir(length, decay, seed + 101)

    def conv(sig, ir):
        m = len(sig) + len(ir) - 1
        nfft = 1 << (m - 1).bit_length()
        return np.fft.irfft(np.fft.rfft(sig, nfft) * np.fft.rfft(ir, nfft), nfft)[:m]

    wl = conv(send, ir_l)
    wr = conv(send, ir_r)
    out = np.zeros((2, n + max(len(ir_l), len(ir_r))))
    out[0, :n] += buf[0]
    out[1, :n] += buf[1]
    out[0, :len(wl)] += wet * wl
    out[1, :len(wr)] += wet * wr
    return out


def trim(buf, floor=0.0025, pad=0.07):
    peak = np.max(np.abs(buf))
    if peak <= 0:
        return buf
    idx = np.where(np.max(np.abs(buf), axis=0) > peak * floor)[0]
    if len(idx) == 0:
        return buf
    end = min(buf.shape[1], idx[-1] + int(pad * SR))
    return buf[:, :end]


def finalize(name, buf, peak=0.88):
    buf = trim(buf).copy()
    k = min(int(0.035 * SR), buf.shape[1])
    buf[:, -k:] *= np.linspace(1, 0, k)
    buf -= buf.mean(axis=1, keepdims=True)
    p = np.max(np.abs(buf))
    if p > 0:
        buf *= peak / p
    # 极轻微的软饱和，让高音更圆润，不产生数字削波
    drive = 1.05
    buf = np.tanh(buf * drive) / np.tanh(drive)
    p = np.max(np.abs(buf))
    if p > 0:
        buf *= peak / p

    os.makedirs(SFX_DIR, exist_ok=True)
    wav_path = os.path.join(SFX_DIR, name + ".wav")
    m4a_path = os.path.join(SFX_DIR, name + ".m4a")
    pcm = np.int16(np.clip(buf.T, -1.0, 1.0) * 32767.0)
    with wave.open(wav_path, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    subprocess.run(
        ["ffmpeg", "-y", "-loglevel", "error", "-i", wav_path,
         "-c:a", "aac", "-b:a", "160k", "-ar", str(SR), "-ac", "2",
         "-movflags", "+faststart", m4a_path],
        check=True,
    )
    os.remove(wav_path)
    rms = float(np.sqrt(np.mean(buf ** 2)))
    print("%-14s %5.2fs  peak %.2f  rms %.3f  %3d KB" % (
        name, buf.shape[1] / SR, float(np.max(np.abs(buf))), rms, os.path.getsize(m4a_path) // 1024))


def build_tap():
    buf = np.zeros((2, int(0.25 * SR)))
    add(buf, mallet(880.0, 0.20, 0.9, tau=0.024), 0.0, 0.55, 0.0)
    add(buf, mallet(1320.0, 0.16, 0.6, tau=0.018), 0.0, 0.20, 0.22)
    add(buf, pad(196.0, 0.12, 1.0, attack=0.003, release=0.09), 0.0, 0.35, -0.1)
    out = reverb(buf, wet=0.05, length=0.35, decay=9.0, seed=11)
    finalize("sfx_tap", out, peak=0.62)


def build_correct():
    buf = np.zeros((2, int(1.9 * SR)))
    notes = [(0.00, 1046.50, 0.50, 0.42, -0.28),   # C6
             (0.075, 1318.51, 0.46, 0.40, 0.06),   # E6
             (0.150, 1567.98, 0.46, 0.40, -0.06),  # G6
             (0.225, 2093.00, 0.40, 0.38, 0.28),   # C7
             (0.315, 2637.02, 0.12, 0.26, 0.0)]    # E7 点缀
    for start, f, a, tau, pan in notes:
        add(buf, celesta(f, 1.5, a, tau=tau), start, 1.0, pan)
    add(buf, celesta(523.25, 1.2, 0.16, tau=0.5), 0.0, 1.0, 0.0)  # C5 垫音
    out = reverb(buf, wet=0.28, length=1.25, decay=4.5, seed=21)
    finalize("sfx_correct", out, peak=0.86)


def build_wrong():
    buf = np.zeros((2, int(1.2 * SR)))
    add(buf, mallet(392.00, 0.7, 0.55, tau=0.20), 0.00, 1.0, -0.12)   # G4
    add(buf, mallet(311.13, 0.8, 0.50, tau=0.22), 0.14, 1.0, 0.12)    # Eb4
    add(buf, pad(130.81, 0.45, 1.0, attack=0.005, release=0.3), 0.02, 0.22, 0.0)
    out = reverb(buf, wet=0.16, length=0.8, decay=6.0, seed=31)
    finalize("sfx_wrong", out, peak=0.78)


def build_star():
    buf = np.zeros((2, int(1.3 * SR)))
    notes = [(0.000, 2637.02, 0.34, 0.30, -0.3),   # E7
             (0.050, 3135.96, 0.30, 0.28, 0.15),   # G7
             (0.100, 3951.07, 0.26, 0.26, -0.1),   # B7
             (0.155, 5274.04, 0.20, 0.24, 0.3)]    # E8
    for start, f, a, tau, pan in notes:
        add(buf, celesta(f, 1.0, a, tau=tau, attack=0.002), start, 1.0, pan)
    out = reverb(buf, wet=0.34, length=1.1, decay=4.2, seed=41)
    finalize("sfx_star", out, peak=0.76)


def build_complete():
    buf = np.zeros((2, int(3.3 * SR)))
    # 1) 钢片琴上行琶音
    arp = [(0.00, 392.00, 0.34, 0.55),    # G4
           (0.11, 523.25, 0.36, 0.55),    # C5
           (0.22, 659.25, 0.36, 0.52),    # E5
           (0.33, 783.99, 0.34, 0.50),    # G5
           (0.44, 1046.50, 0.34, 0.48),   # C6
           (0.56, 1318.51, 0.28, 0.46),   # E6
           (0.68, 1567.98, 0.26, 0.44),   # G6
           (0.80, 2093.00, 0.24, 0.42)]   # C7
    for i, (start, f, a, tau) in enumerate(arp):
        pan = -0.3 + 0.6 * (i / (len(arp) - 1))
        add(buf, celesta(f, 2.0, a, tau=tau), start, 1.0, pan)
    # 2) 暖色和弦铺底（C 大调）
    chord = [(261.63, 0.11), (329.63, 0.10), (392.00, 0.10), (523.25, 0.09)]
    for i, (f, a) in enumerate(chord):
        add(buf, pad(f * 1.002, 2.5, a, attack=0.45, release=0.9), 0.55, 1.0, -0.25 + 0.5 * i / 3)
        add(buf, pad(f * 0.998, 2.5, a, attack=0.45, release=0.9), 0.55, 1.0, 0.25 - 0.5 * i / 3)
    add(buf, pad(65.41, 2.6, 0.14, attack=0.6, release=1.0), 0.55, 1.0, 0.0)  # 低音 C2
    # 3) 高音钟琴点缀
    twinkles = [(1.02, 1046.50, 0.20), (1.14, 1567.98, 0.18), (1.26, 2093.00, 0.16),
                (1.40, 2637.02, 0.12), (1.56, 3135.96, 0.10), (1.74, 4186.01, 0.08)]
    for i, (start, f, a) in enumerate(twinkles):
        add(buf, celesta(f, 1.5, a, tau=0.5), start, 1.0, 0.35 if i % 2 else -0.35)
    out = reverb(buf, wet=0.30, length=1.6, decay=3.4, seed=51)
    finalize("sfx_complete", out, peak=0.90)


def main():
    os.makedirs(SFX_DIR, exist_ok=True)
    build_tap()
    build_correct()
    build_wrong()
    build_star()
    build_complete()
    print("音效生成完成：%s" % SFX_DIR)


if __name__ == "__main__":
    main()
