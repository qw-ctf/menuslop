"""Contact sheet of chosen atlases on a dark ground (diagnostic).
python atlas_sheet.py <game dir> <out.png> name...
"""
import os
import sys
from PIL import Image

game, out, names = sys.argv[1], sys.argv[2], sys.argv[3:]
ims = [Image.open(os.path.join(game, "gfx", "neo", "f", n + ".png")) for n in names]
W = max(i.width for i in ims) + 20
H = sum(i.height + 10 for i in ims) + 10
sheet = Image.new("RGBA", (W, H), (12, 10, 18, 255))
y = 10
for im in ims:
    sheet.alpha_composite(im, (10, y))
    y += im.height + 10
sheet.convert("RGB").save(out)
