"""Type specimen of the candidate faces: python -I specimen.py <fontdir> <out.png>"""
import os
import sys
from PIL import Image, ImageDraw, ImageFont

FD, OUT = sys.argv[1], sys.argv[2]
cands = [
    ("Unbounded[wght].ttf", {"Weight": 900}, "Unbounded 900"),
    ("Unbounded[wght].ttf", {"Weight": 600}, "Unbounded 600"),
    ("Syne[wght].ttf", {"Weight": 800}, "Syne 800"),
    ("BricolageGrotesque[opsz,wdth,wght].ttf", {"Optical Size": 96, "Width": 75, "Weight": 800}, "Bricolage 96/75/800"),
    ("BricolageGrotesque[opsz,wdth,wght].ttf", {"Optical Size": 96, "Width": 100, "Weight": 700}, "Bricolage 96/100/700"),
    ("Archivo[wdth,wght].ttf", {"Width": 125, "Weight": 900}, "Archivo 125/900"),
    ("Archivo[wdth,wght].ttf", {"Width": 62, "Weight": 800}, "Archivo 62/800"),
    ("SpaceGrotesk[wght].ttf", {"Weight": 700}, "Space Grotesk 700"),
    ("Sora[wght].ttf", {"Weight": 700}, "Sora 700"),
    ("Manrope[wght].ttf", {"Weight": 600}, "Manrope 600"),
    ("InstrumentSans[wdth,wght].ttf", {"Width": 100, "Weight": 500}, "Instrument Sans 500"),
    ("JetBrainsMono[wght].ttf", {"Weight": 500}, "JetBrains Mono 500"),
    ("GeistMono[wght].ttf", {"Weight": 500}, "Geist Mono 500"),
]
W, ROW = 2000, 150
img = Image.new("RGB", (W, ROW * len(cands) + 20), (10, 9, 16))
d = ImageDraw.Draw(img)
for i, (fn, axes, label) in enumerate(cands):
    f = ImageFont.truetype(os.path.join(FD, fn), 72)
    try:
        names = [a["name"] if isinstance(a["name"], str) else a["name"].decode() for a in f.get_variation_axes()]
        vals = []
        for a in f.get_variation_axes():
            n = a["name"] if isinstance(a["name"], str) else a["name"].decode()
            vals.append(axes.get(n, a["default"]))
        f.set_variation_by_axes(vals)
    except Exception as e:
        print(fn, e, f.get_variation_axes() if hasattr(f, "get_variation_axes") else "")
    small = ImageFont.truetype(os.path.join(FD, "JetBrainsMono[wght].ttf"), 18)
    y = 10 + i * ROW
    d.text((20, y), label, font=small, fill=(150, 145, 170))
    d.text((20, y + 30), "MULTIPLAYER  Servers 0123 Hub", font=f, fill=(242, 237, 228))
img.save(OUT)
print("wrote", OUT)
