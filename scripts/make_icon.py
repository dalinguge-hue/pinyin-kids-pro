# -*- coding: utf-8 -*-
"""生成 App 图标（1024×1024，无透明通道）与颜色资源。"""
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import ROOT  # noqa: E402

ASSETS = os.path.join(ROOT, "Resources", "Assets.xcassets")
ICON_DIR = os.path.join(ASSETS, "AppIcon.appiconset")
SS = 2048  # 超采样尺寸
FONT_BOLD = "C:/Windows/Fonts/msyhbd.ttc"


def lerp(a, b, t):
    return a + (b - a) * t


def build_icon():
    h = w = SS
    # ---- 1. 三色斜向渐变背景 ----
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    t = np.clip((xx / w) * 0.42 + (yy / h) * 0.58, 0, 1)
    c0 = np.array([255, 196, 92], dtype=np.float32)   # #FFC45C 顶部暖黄
    c1 = np.array([255, 138, 61], dtype=np.float32)   # #FF8A3D 中部橙
    c2 = np.array([255, 92, 46], dtype=np.float32)    # #FF5C2E 底部橙红
    rgb = np.zeros((h, w, 3), dtype=np.float32)
    m1 = t < 0.5
    tt = np.where(m1, t / 0.5, (t - 0.5) / 0.5)
    for i in range(3):
        rgb[..., i] = np.where(m1, lerp(c0[i], c1[i], tt), lerp(c1[i], c2[i], tt))
    # 左上角柔光
    d = np.sqrt(((xx / w - 0.18) ** 2 + (yy / h - 0.10) ** 2))
    glow = np.clip(1 - d / 0.75, 0, 1) ** 2
    rgb += glow[..., None] * np.array([255, 240, 200], dtype=np.float32) * 0.16
    base = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8), "RGB").convert("RGBA")

    # ---- 2. 半透明装饰圆 ----
    deco = Image.new("RGBA", (SS, SS), (0, 0, 0, 0))
    dd = ImageDraw.Draw(deco)
    dd.ellipse([1250, -560, 2520, 700], fill=(255, 255, 255, 26))
    dd.ellipse([-560, 1250, 620, 2450], fill=(255, 255, 255, 20))
    dd.ellipse([1420, 1380, 2260, 2220], fill=(255, 255, 255, 16))
    base = Image.alpha_composite(base, deco)

    # ---- 3. 大「拼」字（带柔和投影 + 白到奶白渐变）----
    font = ImageFont.truetype(FONT_BOLD, 640)
    glyph = "拼"
    tmp = Image.new("L", (SS, SS), 0)
    td = ImageDraw.Draw(tmp)
    bbox = td.textbbox((0, 0), glyph, font=font)
    gw = bbox[2] - bbox[0]
    gh = bbox[3] - bbox[1]
    gx = (SS - gw) / 2 - bbox[0]
    gy = 930 - gh / 2 - bbox[1]
    td.text((gx, gy), glyph, font=font, fill=255)

    # 投影
    shadow_a = tmp.filter(ImageFilter.GaussianBlur(34))
    shadow = Image.new("RGBA", (SS, SS), (0, 0, 0, 0))
    sh_alpha = shadow_a.point(lambda p: int(p * 0.45))
    dark = Image.new("RGBA", (SS, SS), (118, 34, 6, 255))
    dark.putalpha(sh_alpha)
    shadow.paste(dark, (0, 40), dark)
    base = Image.alpha_composite(base, shadow)

    # 渐变字面
    grad = np.zeros((SS, SS, 4), dtype=np.uint8)
    gy_arr = np.linspace(0, 1, SS, dtype=np.float32)[:, None]
    top = np.array([255, 255, 255], dtype=np.float32)
    bot = np.array([255, 238, 214], dtype=np.float32)
    for i in range(3):
        grad[..., i] = (top[i] + (bot[i] - top[i]) * gy_arr).astype(np.uint8)
    grad[..., 3] = np.array(tmp)
    glyph_img = Image.fromarray(grad, "RGBA")
    base = Image.alpha_composite(base, glyph_img)

    # ---- 4. 四个声调符号（ˉ ˊ ˇ ˋ）----
    tones = Image.new("RGBA", (SS, SS), (0, 0, 0, 0))
    td2 = ImageDraw.Draw(tones)
    c = (255, 250, 240, 235)
    sw = 22
    y0 = 1580
    centers = [SS / 2 - 255, SS / 2 - 85, SS / 2 + 85, SS / 2 + 255]

    def stroke(points, fill=c, width=sw):
        for a, b in zip(points[:-1], points[1:]):
            td2.line([a, b], fill=fill, width=width)
        for p in points:
            r = width / 2
            td2.ellipse([p[0] - r, p[1] - r, p[0] + r, p[1] + r], fill=fill)

    cx = centers[0]
    stroke([(cx - 54, y0), (cx + 54, y0)])                      # 第一声
    cx = centers[1]
    stroke([(cx - 50, y0 + 26), (cx + 50, y0 - 26)])            # 第二声
    cx = centers[2]
    stroke([(cx - 54, y0 - 20), (cx, y0 + 24), (cx + 54, y0 - 20)])  # 第三声
    cx = centers[3]
    stroke([(cx - 50, y0 - 26), (cx + 50, y0 + 26)])            # 第四声
    base = Image.alpha_composite(base, tones)

    # ---- 5. 小星光点缀，增加精致感 ----
    spark = Image.new("RGBA", (SS, SS), (0, 0, 0, 0))
    sd = ImageDraw.Draw(spark)

    def star(cx, cy, r, alpha=200):
        pts = []
        for i in range(8):
            ang = -np.pi / 2 + i * np.pi / 4
            rad = r if i % 2 == 0 else r * 0.28
            pts.append((cx + rad * np.cos(ang), cy + rad * np.sin(ang)))
        sd.polygon(pts, fill=(255, 250, 235, alpha))

    star(1560, 470, 92, 225)
    star(1690, 640, 40, 180)
    star(470, 420, 34, 150)
    base = Image.alpha_composite(base, spark)

    # ---- 6. 缩小并保存为无透明 PNG ----
    out = base.convert("RGB").resize((1024, 1024), Image.LANCZOS)
    os.makedirs(ICON_DIR, exist_ok=True)
    path = os.path.join(ICON_DIR, "AppIcon-1024.png")
    out.save(path, "PNG", optimize=True)
    print("图标已生成:", path, out.size, out.mode)
    return out


def write_json(path, obj):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        json.dump(obj, f, ensure_ascii=False, indent=2)
        f.write("\n")


def write_assets():
    write_json(os.path.join(ASSETS, "Contents.json"), {
        "info": {"author": "xcode", "version": 1}
    })
    write_json(os.path.join(ICON_DIR, "Contents.json"), {
        "images": [
            {
                "filename": "AppIcon-1024.png",
                "idiom": "universal",
                "platform": "ios",
                "size": "1024x1024"
            }
        ],
        "info": {"author": "xcode", "version": 1}
    })

    def color_set(name, hex_rgb):
        comps = {"red": "%.3f" % (hex_rgb[0] / 255.0),
                 "green": "%.3f" % (hex_rgb[1] / 255.0),
                 "blue": "%.3f" % (hex_rgb[2] / 255.0),
                 "alpha": "1.000"}
        write_json(os.path.join(ASSETS, name + ".colorset", "Contents.json"), {
            "colors": [
                {"idiom": "universal", "color": {"color-space": "srgb", "components": comps}}
            ],
            "info": {"author": "xcode", "version": 1}
        })

    color_set("AccentColor", (255, 122, 61))
    color_set("LaunchBackground", (255, 248, 239))


if __name__ == "__main__":
    build_icon()
    write_assets()
    print("资源目录完成:", ASSETS)
