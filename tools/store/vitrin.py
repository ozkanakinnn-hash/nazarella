#!/usr/bin/env python3
"""App Store görselleri (1320×2868): vitrin.py <ham klasör: tr/ en/> <çıktı klasörü> [patlama karesi tr] [en]
Ham ekranlar: play.gd "vitrin" kipi, 1100×2380. Başlıklar burada."""
import os, sys
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__)); W, H, BAND = 1320, 2868, 400
SHOTS = [  # ham ad, Türkçe, İngilizce
    ("v_6_1_{p}", "Eşleştir, patlat,\nrenkleri geri getir", "Match, blast,\nbring back the color"),
    ("v_h9", "100 bölüm,\n10 diyar", "100 levels,\n10 lands"),
    ("v_35_1", "Her diyarda\nyeni bir engel", "A new twist\nin every land"),
    ("v_97_5", "Kem Göz çalıyor,\nsen geri al", "Grim Eye steals,\nyou take it back"),
    ("v_s7", "Her diyarın sonunda\nbir kahkaha", "Every land ends\nwith a laugh"),
    ("v_64_2", "Bekleme yok,\ninternet gerekmez", "No waiting,\nno internet needed"),
]


def font(size):
    f = ImageFont.truetype(os.path.join(HERE, "../../assets/fonts/Grandstander.ttf"), size); f.set_variation_by_axes([800]); return f


def kare(src, title):
    ham = Image.open(src).convert("RGB")
    im = ham.crop((0, 0, ham.width, int(ham.height * 0.3))).resize((W, H), Image.LANCZOS).filter(ImageFilter.GaussianBlur(120))
    im = Image.blend(ImageEnhance.Color(im).enhance(1.5), Image.new("RGB", (W, H), "white"), 0.45)
    h = H - BAND - 56; w = round(ham.width * h / ham.height); x, y = (W - w) // 2, BAND
    m = Image.new("L", (w * 2, h * 2)); ImageDraw.Draw(m).rounded_rectangle((0, 0, w * 2 - 1, h * 2 - 1), 160, fill=255); m = m.resize((w, h), Image.LANCZOS)
    g = Image.new("L", (W, H)); g.paste(m, (x, y + 18)); g = g.filter(ImageFilter.GaussianBlur(34)).point(lambda v: v * 0.35)
    im.paste((22, 32, 74), (0, 0), g)
    ImageDraw.Draw(im).rounded_rectangle((x - 12, y - 12, x + w + 11, y + h + 11), 92, fill="white")
    im.paste(ham.resize((w, h), Image.LANCZOS), (x, y), m)
    ls = title.split("\n"); s = 124
    while max(font(s).getlength(l) for l in ls) > W - 150: s -= 2
    for i, l in enumerate(ls):
        ImageDraw.Draw(im).text((W // 2, BAND // 2 + 20 + (i - (len(ls) - 1) / 2) * s * 1.12), l, font=font(s), fill=(22, 32, 74), anchor="mm")
    return im


raw, out = sys.argv[1:3]; kareler = (sys.argv[3:] + ["13", "13"])[:2]
for i, (loc, d) in enumerate((("tr", "tr"), ("en-US", "en"))):
    os.makedirs(f"{out}/{loc}", exist_ok=True)
    for n, sh in enumerate(SHOTS, 1):
        kare(f"{raw}/{d}/{sh[0].format(p=kareler[i])}.png", sh[1 + i]).save(f"{out}/{loc}/{n}.jpg", quality=93, subsampling=0)
