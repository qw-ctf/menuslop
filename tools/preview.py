"""Composites pictures on a dark ground (diagnostic).
python preview.py <out.png> <scale> pic...   (pics relative to the game dir)
"""
import sys
from PIL import Image

out, scale, pics = sys.argv[1], float(sys.argv[2]), sys.argv[3:]
ims = []
for p in pics:
    im = Image.open(p).convert("RGBA")
    if scale != 1:
        im = im.resize((max(1, round(im.width * scale)), max(1, round(im.height * scale))), Image.LANCZOS)
    ims.append(im)
W = max(i.width for i in ims) + 20
H = sum(i.height + 10 for i in ims) + 10
sheet = Image.new("RGBA", (W, H), (14, 11, 22, 255))
y = 10
for im in ims:
    sheet.alpha_composite(im, (10, y))
    y += im.height + 10
sheet.convert("RGB").save(out)
