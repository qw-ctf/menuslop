"""Glyph atlases and their QuakeC tables for the neo menu.

python fonts.py <build dir> <game dir>

Every atlas is a uniform grid of cells, one glyph per cell, white with the
glyph's coverage in alpha. The cell grid is the same in normalised texture
coordinates whatever the size, so QuakeC needs per atlas only its grid and the
glyph origin in the cell, and per face one table of advances and a kerning
class matrix. Writes <game>/gfx/neo/f/*.png and <build>/qc/fontdata.qc.
"""
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

BUILD, GAME = sys.argv[1], sys.argv[2]
FONTS = os.path.join(BUILD, "fonts")
OUTDIR = os.path.join(GAME, "gfx", "neo", "f")
TMP = os.path.join(BUILD, "fonts", "inst")
os.makedirs(OUTDIR, exist_ok=True)
os.makedirs(TMP, exist_ok=True)

# private codes in the menu's own strings (no tab, newline or return)
PRIVATE = {1: "\u2192", 2: "\u2190", 3: "\u2191", 4: "\u2193", 5: "\u00b7", 6: "\u2022", 7: "\u2014",
           8: "\u2026", 11: "\u00d7", 12: "\u00b0", 14: "\u25b2", 15: "\u25bc", 17: "\u2013"}
FULL = [chr(c) for c in range(32, 127)] + [PRIVATE[k] for k in sorted(PRIVATE)]
CAPS = list(" ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.,-'!?&/:+#") + [PRIVATE[k] for k in (1, 2, 3, 4, 5, 7)]

# faces: metrics and kerning are per face; atlas families draw a face
FACES = [
    # id, file, axes, kerned
    ("D", "unbounded/Unbounded[wght].ttf", {"wght": 800}, True),
    ("U6", "manrope/Manrope[wght].ttf", {"wght": 600}, True),
    ("U7", "manrope/Manrope[wght].ttf", {"wght": 750}, True),
    ("M", "jetbrainsmono/JetBrainsMono[wght].ttf", {"wght": 500}, False),
]
FALLBACK = "M"  # symbols a face lacks come from this face

STD_SCALES = [2 / 3, 5 / 6, 1.0, 10 / 9, 4 / 3, 1.5, 2.0]
MINPX = 10


def ladder(sizes_du, extra=()):
    want = sorted(set(max(MINPX, round(s * k)) for s in sizes_du for k in STD_SCALES) | set(extra))
    out = []
    for v in want:
        if out and v <= out[-1] * 1.035:
            continue
        out.append(v)
    return out


# families: name, face, kind, sizes (nominal px), charset
FAMILIES = [
    ("d", "D", "fill", ladder([56, 48, 40, 22])),
    ("h", "D", "hollow", ladder([48])),
    ("g", "D", "glow", ladder([48])),
    ("u", "U6", "fill", ladder([18, 15])),
    ("b", "U7", "fill", ladder([16, 18, 26])),
    ("m", "M", "fill", ladder([13, 15])),
]
CAPS_FROM = 100  # nominal px from which display atlases hold capitals only

KC = 40  # kerning classes per side at most


SLANT = {"D": 12.0}  # degrees: the display cut leans forward like a jump arc
CUT_NAME = {"D": "NeoArc Display"}


def slant(font, deg, family):
    """a modified, renamed cut (OFL 1.1 permits it): every outline sheared"""
    from fontTools.pens.transformPen import TransformPen
    from fontTools.pens.ttGlyphPen import TTGlyphPen
    t = math.tan(math.radians(deg))
    gs = font.getGlyphSet()
    glyf = font["glyf"]
    new = {}
    for name in font.getGlyphOrder():
        pen = TTGlyphPen(gs)
        gs[name].draw(TransformPen(pen, (1, 0, t, 1, 0, 0)))
        new[name] = pen.glyph()
    hmtx = font["hmtx"]
    for name, g in new.items():
        glyf[name] = g
        glyf[name].recalcBounds(glyf)
        # FreeType places the outline by the lsb: it must be the new xMin
        if hasattr(glyf[name], "xMin"):
            hmtx[name] = (hmtx[name][0], glyf[name].xMin)
    font["post"].italicAngle = -deg
    for rec in font["name"].names:
        if rec.nameID in (1, 4, 16, 21):
            rec.string = family
        elif rec.nameID in (3, 6):
            rec.string = family.replace(" ", "") + "-Regular"
    if "STAT" in font:
        del font["STAT"]


def instance(fid, rel, axes):
    path = os.path.join(TMP, "%s.ttf" % fid)
    if not os.path.exists(path):
        f = TTFont(os.path.join(FONTS, rel))
        inst = instancer.instantiateVariableFont(f, axes)
        if fid in SLANT:
            slant(inst, SLANT[fid], CUT_NAME[fid])
        inst.save(path)
    return path


def cmap_of(path):
    f = TTFont(path)
    return f, f.getBestCmap()


def kerning(tt, cmap, chars):
    """the 'kern' feature's pair adjustments between chars, in font units"""
    gname = {ch: cmap.get(ord(ch)) for ch in chars}
    kern = {}
    if "GPOS" not in tt:
        return kern
    gpos = tt["GPOS"].table
    lookups = set()
    for fr in gpos.FeatureList.FeatureRecord:
        if fr.FeatureTag == "kern":
            lookups.update(fr.Feature.LookupListIndex)
    pairs = {}
    for li in sorted(lookups):
        lk = gpos.LookupList.Lookup[li]
        for st in lk.SubTable:
            if lk.LookupType == 9:
                st = st.ExtSubTable
            if getattr(st, "LookupType", 2) != 2 and lk.LookupType not in (2, 9):
                continue
            cov = st.Coverage.glyphs
            if st.Format == 1:
                for gi, g1 in enumerate(cov):
                    for pvr in st.PairSet[gi].PairValueRecord:
                        v = pvr.Value1.XAdvance if pvr.Value1 and hasattr(pvr.Value1, "XAdvance") else 0
                        if v and (g1, pvr.SecondGlyph) not in pairs:
                            pairs[(g1, pvr.SecondGlyph)] = v
            elif st.Format == 2:
                cd1 = st.ClassDef1.classDefs if st.ClassDef1 else {}
                cd2 = st.ClassDef2.classDefs if st.ClassDef2 else {}
                covset = set(cov)
                for a in chars:
                    g1 = gname[a]
                    if g1 not in covset:
                        continue
                    c1 = cd1.get(g1, 0)
                    rec = st.Class1Record[c1]
                    for b in chars:
                        g2 = gname[b]
                        if g2 is None:
                            continue
                        c2 = cd2.get(g2, 0)
                        v1 = rec.Class2Record[c2].Value1
                        v = v1.XAdvance if v1 and hasattr(v1, "XAdvance") else 0
                        if v and (g1, g2) not in pairs:
                            pairs[(g1, g2)] = v
    for a in chars:
        for b in chars:
            g1, g2 = gname[a], gname[b]
            if g1 and g2 and (g1, g2) in pairs:
                kern[(a, b)] = pairs[(g1, g2)]
    return kern


def classes(vectors, n):
    """greedy merge of rows into at most n classes; returns member lists"""
    groups = {}
    for i, v in enumerate(vectors):
        groups.setdefault(tuple(v), []).append(i)
    cls = [(list(k), m) for k, m in groups.items()]
    while len(cls) > n:
        best = None
        for i in range(len(cls)):
            for j in range(i + 1, len(cls)):
                a, b = cls[i], cls[j]
                d = sum(abs(x - y) for x, y in zip(a[0], b[0])) * min(len(a[1]), len(b[1]))
                if best is None or d < best[0]:
                    best = (d, i, j)
        _, i, j = best
        a, b = cls[i], cls[j]
        na, nb = len(a[1]), len(b[1])
        merged = ([(x * na + y * nb) / (na + nb) for x, y in zip(a[0], b[0])], a[1] + b[1])
        cls = [c for k, c in enumerate(cls) if k not in (i, j)] + [merged]
    # the class of no kerning first, so class 0 is "none"
    cls.sort(key=lambda c: (any(c[0]), min(c[1])))
    return [c[1] for c in cls]


faces = {}
for fid, rel, axes, kerned in FACES:
    path = instance(fid, rel, axes)
    tt, cmap = cmap_of(path)
    upm = tt["head"].unitsPerEm
    hmtx = tt["hmtx"]
    os2 = tt["OS/2"]
    face = {"id": fid, "path": path, "cmap": cmap, "upm": upm,
            "asc": os2.sTypoAscender / upm, "desc": -os2.sTypoDescender / upm,
            "cap": getattr(os2, "sCapHeight", 0.7 * upm) / upm, "xh": getattr(os2, "sxHeight", 0.5 * upm) / upm}
    adv = {}
    for ch in FULL:
        g = cmap.get(ord(ch))
        if g is None:
            adv[ch] = None
        else:
            adv[ch] = hmtx[g][0] / upm
    face["adv"] = adv
    face["kern"] = kerning(tt, cmap, [c for c in FULL if adv[c] is not None]) if kerned else {}
    faces[fid] = face
    print(fid, "upm", upm, "cap %.3f" % face["cap"], "kern pairs", len(face["kern"]),
          "missing", [hex(ord(c)) for c in FULL if adv[c] is None])

# symbols a face lacks: drawn from the fallback face, its advance taken too
for fid, face in faces.items():
    fb = faces[FALLBACK]
    face["from"] = {}
    for ch in FULL:
        if face["adv"][ch] is None:
            face["adv"][ch] = fb["adv"][ch] if fb["adv"][ch] is not None else 0.5
            face["from"][ch] = FALLBACK

pil_cache = {}


def pilfont(fid, px):
    key = (fid, px)
    if key not in pil_cache:
        pil_cache[key] = ImageFont.truetype(faces[fid]["path"], px, layout_engine=ImageFont.Layout.BASIC)
    return pil_cache[key]


SS = 4  # glyphs are drawn this much larger and reduced: no hinting moves them


def glyph_fill(f, ch, size, m, stroke=0):
    img = Image.new("L", (size[0] * SS, size[1] * SS), 0)
    ImageDraw.Draw(img).text((m * SS, m * SS), ch, font=f, fill=255, anchor="ls", stroke_width=stroke * SS,
                             stroke_fill=255)
    return img.reduce(SS)


def build_atlas(name, fid, kind, px, charset):
    # glow is rendered at half the nominal size and drawn twice as big
    rpx = max(6, round(px / 2)) if kind == "glow" else px
    scale = px / rpx
    pad = 2 if kind != "glow" else 3
    masks = []
    minx = miny = 10 ** 9
    maxx = maxy = -10 ** 9
    for ch in charset:
        img, m, bb = glyph_mask(fid, ch, rpx, kind)
        masks.append((img, m, bb))
        if bb:
            minx, miny = min(minx, bb[0] - m), min(miny, bb[1] - m)
            maxx, maxy = max(maxx, bb[2] - m), max(maxy, bb[3] - m)
    cw = (maxx - minx) + 2 * pad
    ch_ = (maxy - miny) + 2 * pad
    ox, oy = pad - minx, pad - miny
    n = len(charset)
    cols = max(1, round(math.sqrt(n * ch_ / cw)))
    rows = math.ceil(n / cols)
    atlas = Image.new("L", (cols * cw, rows * ch_), 0)
    for i, (img, m, bb) in enumerate(masks):
        if not bb:
            continue
        cx, cy = (i % cols) * cw, (i // cols) * ch_
        crop = img.crop(bb)
        atlas.paste(crop, (cx + ox + bb[0] - m, cy + oy + bb[1] - m))
    if kind == "glow":
        hi = max(atlas.getextrema()[1], 1)
        atlas = atlas.point(lambda v: min(255, v * 255 // hi))
    elif px <= 20:
        # light text on dark: a touch more coverage keeps small sizes from thinning
        atlas = atlas.point(lambda v: round(255 * (v / 255) ** 0.85))
    white = Image.new("L", atlas.size, 255)
    rgba = Image.merge("RGBA", (white, white, white, atlas))
    fn = "%s%d.png" % (name, px)
    rgba.save(os.path.join(OUTDIR, fn), optimize=True)
    return {"pic": "gfx/neo/f/" + fn, "px": px, "cols": cols, "rows": rows, "cw": cw * scale, "ch": ch_ * scale,
            "ox": ox * scale, "oy": oy * scale, "caps": charset is CAPS, "w": atlas.size[0], "h": atlas.size[1]}


def glyph_mask(fid, ch, px, kind):
    """coverage of ch at px with its pen origin at (m, m): (image, m, bbox)"""
    from PIL import ImageChops
    src = faces[fid]["from"].get(ch, fid)
    f = pilfont(src, px * SS)
    stroke = max(1, round(px * 0.028)) if kind == "hollow" else 0
    blur = px * 0.10 if kind == "glow" else 0
    m = int(px * 1.6) + stroke * 2 + int(blur * 3) + 8
    size = (m * 2, m * 2)
    a = glyph_fill(f, ch, size, m)
    if kind == "hollow":
        b = glyph_fill(f, ch, size, m, stroke)
        a = ImageChops.subtract(b, a)
    elif kind == "glow":
        a = a.filter(ImageFilter.GaussianBlur(blur))
    return a, m, a.getbbox()


atlases = []
for name, fid, kind, sizes in FAMILIES:
    for px in sizes:
        cs = CAPS if (kind in ("hollow", "glow") or px >= CAPS_FROM) else FULL
        a = build_atlas(name, fid, kind, px, cs)
        a["fam"] = name
        a["face"] = [f[0] for f in FACES].index(fid)
        atlases.append(a)
        print("  %-10s %4d px  %dx%d cells %gx%g  tex %dx%d" % (a["pic"][9:], px, a["cols"], a["rows"], a["cw"],
                                                               a["ch"], a["w"], a["h"]))

# ---- QuakeC tables ----
fam_names = [f[0] for f in FAMILIES]
out = []
w = out.append
w("// fontdata.qc -- generated by tools/fonts.py; do not edit\n")
w("// families: " + ", ".join("%d %s (%s %s)" % (i, f[0], f[1], f[2]) for i, f in enumerate(FAMILIES)) + "\n")
for i, f in enumerate(FAMILIES):
    w("#define\tFAM_%s\t%d\n" % (f[0].upper(), i))
for i, f in enumerate(FACES):
    w("#define\tFACE_%s\t%d\n" % (f[0], i))
w("#define\tFAM_COUNT\t%d\n#define\tFACE_COUNT\t%d\n#define\tATL_COUNT\t%d\n\n" % (
    len(FAMILIES), len(FACES), len(atlases)))


def farr(name, vals, fmt="%g"):
    w("float\t%s[%d] = {" % (name, len(vals)))
    for i, v in enumerate(vals):
        if i % 16 == 0:
            w("\n\t")
        w((fmt % v) + ("," if i < len(vals) - 1 else ""))
    w("\n};\n")


def sarr(name, vals):
    w("string\t%s[%d] = {" % (name, len(vals)))
    for i, v in enumerate(vals):
        w("\n\t\"%s\"%s" % (v, "," if i < len(vals) - 1 else ""))
    w("\n};\n")


# atlases sorted by family then size
farr("atl_fam", [fam_names.index(a["fam"]) for a in atlases])
farr("atl_face", [a["face"] for a in atlases])
farr("atl_px", [a["px"] for a in atlases])
farr("atl_cols", [a["cols"] for a in atlases])
farr("atl_rows", [a["rows"] for a in atlases])
farr("atl_cw", [a["cw"] for a in atlases])
farr("atl_ch", [a["ch"] for a in atlases])
farr("atl_ox", [a["ox"] for a in atlases])
farr("atl_oy", [a["oy"] for a in atlases])
farr("atl_caps", [1 if a["caps"] else 0 for a in atlases])
sarr("atl_pic", [a["pic"] for a in atlases])
first = []
count = []
for fn in fam_names:
    idx = [i for i, a in enumerate(atlases) if a["fam"] == fn]
    first.append(idx[0])
    count.append(len(idx))
farr("fam_first", first)
farr("fam_count", count)
farr("fam_face", [[f[0] for f in FACES].index(f[1]) for f in FAMILIES])

# glyph slots: code 0..127 -> slot, -1 none; full and capitals
slot_full = [-1] * 128
slot_caps = [-1] * 128
for code in range(128):
    ch = PRIVATE.get(code) if code < 32 else (chr(code) if code < 127 else None)
    if ch is None:
        continue
    if ch in FULL:
        slot_full[code] = FULL.index(ch)
    up = ch.upper() if code >= 32 else ch
    if up in CAPS:
        slot_caps[code] = CAPS.index(up)
farr("slot_full", slot_full)
farr("slot_caps", slot_caps)

# per face: advance (em) by code, metrics, and the exact kerning pairs: for
# face f and left code l, kern_pair[kern_start[f * 128 + l] ..
# kern_start[f * 128 + l + 1]) holds (k * 2000 + 1024) * 128 + right code,
# sorted by the right code; pairs with a space are left out
KMIN = 0.004
advs = []
kstart = []
kpairs = []


def code_char(code):
    return PRIVATE.get(code) if code < 32 else (chr(code) if code < 127 else None)


for fi, (fid, _, _, kerned) in enumerate(FACES):
    face = faces[fid]
    upm = face["upm"]
    for code in range(128):
        ch = code_char(code)
        advs.append(round(face["adv"].get(ch, 0) or 0, 4) if ch else 0)
    n0 = len(kpairs)
    for lc in range(128):
        kstart.append(len(kpairs))
        a = code_char(lc)
        if not kerned or not face["kern"] or a is None or a == " ":
            continue
        for rc in range(128):
            b = code_char(rc)
            if b is None or b == " ":
                continue
            k = face["kern"].get((a, b), 0) / upm
            if abs(k) < KMIN:
                continue
            kv = max(-1000, min(1000, round(k * 2000)))
            kpairs.append((kv + 1024) * 128 + rc)
    print(fid, "kerning pairs", len(kpairs) - n0)
kstart.append(len(kpairs))
farr("face_adv", advs)
farr("kern_start", kstart)
farr("kern_pair", kpairs, "%d")
farr("face_asc", [round(faces[f[0]]["asc"], 4) for f in FACES])
farr("face_desc", [round(faces[f[0]]["desc"], 4) for f in FACES])
farr("face_cap", [round(faces[f[0]]["cap"], 4) for f in FACES])
farr("face_xh", [round(faces[f[0]]["xh"], 4) for f in FACES])

qcdir = os.path.join(BUILD, "qc")
os.makedirs(qcdir, exist_ok=True)
with open(os.path.join(qcdir, "fontdata.qc"), "w", newline="\n") as f:
    f.write("".join(out))
print("atlases", len(atlases), "total texels %.1f M" % (sum(a["w"] * a["h"] for a in atlases) / 1e6))
