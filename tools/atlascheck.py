"""checks every atlas image against its cell grid in qc/fontdata.qc:
atlascheck.py [<game dir>]   (default: build)"""
import os
import re
import sys

from PIL import Image

BUILD = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GAME = sys.argv[1] if len(sys.argv) > 1 else os.path.join(BUILD, "build")
src = open(os.path.join(BUILD, "qc", "fontdata.qc")).read()


def arr(name, conv=float):
    m = re.search(r"(?:float|string)\s+%s\[\d+\]\s*=\s*\{([^}]*)\}" % name, src)
    return [conv(x.strip().strip('"')) for x in m.group(1).split(",") if x.strip()]


pics = arr("atl_pic", str)
cols, rows, cw, ch, px = arr("atl_cols"), arr("atl_rows"), arr("atl_cw"), arr("atl_ch"), arr("atl_px")
bad = 0
for i, p in enumerate(pics):
    im = Image.open(os.path.join(GAME, p))
    glow = "/g" in p
    k = (round(px[i] / 2) / px[i]) if glow else 1
    exp = (round(cols[i] * cw[i] * k), round(rows[i] * ch[i] * k))
    if im.size != exp:
        bad += 1
        print(p, im.size, "expected", exp)
print("mismatches", bad, "of", len(pics))
