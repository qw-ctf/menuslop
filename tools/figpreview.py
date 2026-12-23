"""composites the stand-in figure, a numeral and the cursors on the menu's
dark: figpreview.py <game dir> <out.png>"""
import os
import sys

import numpy as np
from PIL import Image

GAME, OUT = sys.argv[1], sys.argv[2]
G = os.path.join(GAME, "gfx", "neo")


def tinted(path, rgb, a=1.0):
    im = np.asarray(Image.open(path).convert("RGBA")).astype(float) / 255
    im[..., :3] *= np.array(rgb)[None, None, :]
    im[..., 3] *= a
    return Image.fromarray(np.round(im * 255).astype(np.uint8), "RGBA")


bg = Image.new("RGBA", (1400, 1100), (16, 14, 24, 255))
fig = [("base", (1, 1, 1), 1), ("shirt", (0.25, 0.32, 0.95), 1), ("pants", (0.92, 0.8, 0.2), 1),
       ("rim", (0.6, 0.9, 1.0), 0.55)]
for nm, rgb, a in fig:
    bg.alpha_composite(tinted(os.path.join(G, "fig", "%s_l.png" % nm), rgb, a), (40, 40))
for nm, rgb, a in fig:
    bg.alpha_composite(tinted(os.path.join(G, "fig", "%s_s.png" % nm), rgb, a), (600, 300))
bg.alpha_composite(tinted(os.path.join(G, "num", "02_m.png"), (1, 1, 1), 0.5), (850, 40))
x = 900
for px in (32, 48, 64):
    bg.alpha_composite(Image.open(os.path.join(G, "cursorhot%d.png" % px)).convert("RGBA"), (x, 700))
    bg.alpha_composite(Image.open(os.path.join(G, "cursor%d.png" % px)).convert("RGBA"), (x, 800))
    x += 100
bg.save(OUT)
