"""simulates text.qc's T_Draw with fontdata.qc and the atlases:
textsim.py <family index> <size px> <text> <out.png> [<game dir>]   (default: build)"""
import os
import re
import sys

from PIL import Image

BUILD = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = open(os.path.join(BUILD, "qc", "fontdata.qc")).read()


def arr(name, conv=float):
    m = re.search(r"(?:float|string)\s+%s\[\d+\]\s*=\s*\{([^}]*)\}" % name, src)
    return [conv(x.strip().strip('"')) for x in m.group(1).split(",") if x.strip()]


fam = int(sys.argv[1])
sp = float(sys.argv[2])
text = sys.argv[3]
out = sys.argv[4]
GAME = sys.argv[5] if len(sys.argv) > 5 else os.path.join(BUILD, "build")
KC = int(re.search(r"#define\tKC\t(\d+)", src).group(1))
fam_face = arr("fam_face")
fam_first = arr("fam_first")
fam_count = arr("fam_count")
pics = arr("atl_pic", str)
apx = arr("atl_px")
cols_ = arr("atl_cols")
rows_ = arr("atl_rows")
acw = arr("atl_cw")
ach = arr("atl_ch")
aox = arr("atl_ox")
aoy = arr("atl_oy")
caps_ = arr("atl_caps")
adv = arr("face_adv")
lcl = arr("face_lcl")
rcl = arr("face_rcl")
km = arr("face_kern")
sf = arr("slot_full")
sc_ = arr("slot_caps")
face = int(fam_face[fam])
first, count = int(fam_first[fam]), int(fam_count[fam])
best = min(range(first, first + count), key=lambda i: abs(apx[i] - sp) + (0 if apx[i] >= sp else 0.5))
scale = sp / apx[best]
print("atlas", pics[best], "scale", scale)
atlas = Image.open(os.path.join(GAME, pics[best]))
cols, rows = int(cols_[best]), int(rows_[best])
tw, th = atlas.size
cw, ch = tw / cols, th / rows
canvas = Image.new("RGBA", (int(sp * len(text) + 100), int(sp * 3)), (20, 17, 32, 255))
pen = 20.0
base = round(sp * 2)
p = -1
for ch_ in text:
    c = ord(ch_)
    if caps_[best] and 97 <= c <= 122:
        c -= 32
    if p >= 0:
        k = km[(face * KC + int(lcl[face * 128 + p])) * KC + int(rcl[face * 128 + c])]
        pen += (adv[face * 128 + p] + k) * sp
    slot = int(sc_[c] if caps_[best] else sf[c])
    if slot >= 0 and c != 32:
        row, col = divmod(slot, cols)
        cell = atlas.crop((int(col * cw), int(row * ch), int(col * cw + cw), int(row * ch + ch)))
        if scale != 1:
            cell = cell.resize((round(cw * scale), round(ch * scale)), Image.BILINEAR)
        gx = round(pen) - aox[best] * scale
        gy = base - aoy[best] * scale
        canvas.alpha_composite(cell, (int(round(gx)), int(round(gy))))
    p = c
canvas.save(out)
