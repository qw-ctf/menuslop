"""contact sheet of captures: sheet.py <out.png> <columns> <width> <images...>"""
import sys

from PIL import Image, ImageDraw

out, cols, w = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
paths = sys.argv[4:]
ims = [Image.open(p).convert("RGB") for p in paths]
h = round(ims[0].height * w / ims[0].width)
rows = (len(ims) + cols - 1) // cols
sheet = Image.new("RGB", (cols * (w + 4), rows * (h + 18)), (60, 60, 60))
d = ImageDraw.Draw(sheet)
for i, (p, im) in enumerate(zip(paths, ims)):
    x, y = (i % cols) * (w + 4), (i // cols) * (h + 18)
    sheet.paste(im.resize((w, h), Image.LANCZOS), (x, y + 16))
    d.text((x + 2, y + 2), p.replace("\\", "/").split("/")[-1], fill=(255, 255, 255))
sheet.save(out)
