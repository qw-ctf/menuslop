"""counts the kerning pairs per face above thresholds: kerncount.py"""
import os
import sys

from fontTools.ttLib import TTFont

_src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "fonts.py")).read()
exec(_src[_src.index("def kerning"):_src.index("def classes")])

BUILD = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
INST = os.path.join(BUILD, "fonts", "inst")
chars = [chr(c) for c in range(32, 127)]
for name in sorted(os.listdir(INST)):
    if not name.endswith(".ttf"):
        continue
    tt = TTFont(os.path.join(INST, name))
    cmap = tt.getBestCmap()
    upm = tt["head"].unitsPerEm
    k = kerning(tt, cmap, chars)
    vals = [abs(v) / upm for v in k.values()]
    out = [name, "pairs", len(vals)]
    for t in (0.002, 0.005, 0.01, 0.02):
        out += [">=%g" % t, sum(1 for v in vals if v >= t)]
    sp = [(a, b, v / upm) for (a, b), v in k.items() if " " in (a, b) and v]
    out += ["space pairs", len(sp)]
    print(*out)
    for p in ("lt", "il", "cl", "fi", "l ", " t", "s ", " p"):
        print("   %r %.4f" % (p, k.get((p[0], p[1]), 0) / upm))
