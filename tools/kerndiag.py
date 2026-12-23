"""prints the true and the class kerning of pairs in a face, from the
instance and from qc/fontdata.qc: kerndiag.py <face index> <face file> PAIRS"""
import os
import re
import sys

from fontTools.ttLib import TTFont

_src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "fonts.py")).read()
exec(_src[_src.index("def kerning"):_src.index("def classes")])

BUILD = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
fi = int(sys.argv[1])
path = sys.argv[2]
pairs = sys.argv[3:]
src = open(os.path.join(BUILD, "qc", "fontdata.qc")).read()


def arr(name):
    m = re.search(r"float\s+%s\[\d+\]\s*=\s*\{([^}]*)\}" % name, src)
    return [float(x) for x in m.group(1).split(",") if x.strip()]


adv = arr("face_adv")
lcl = arr("face_lcl")
rcl = arr("face_rcl")
km = arr("face_kern")
KC = int(re.search(r"#define\tKC\t(\d+)", src).group(1))
tt = TTFont(path)
cmap = tt.getBestCmap()
upm = tt["head"].unitsPerEm
chars = sorted(set("".join(pairs)))
true = kerning(tt, cmap, chars)
hm = tt["hmtx"]
for p in pairs:
    a, b = p[0], p[1]
    k = km[(fi * KC + int(lcl[fi * 128 + ord(a)])) * KC + int(rcl[fi * 128 + ord(b)])]
    print("%s%s true %.4f class %.4f  adv %s %.4f (font %.4f)  lsb %s %d" % (
        a, b, true.get((a, b), 0) / upm, k, a, adv[fi * 128 + ord(a)], hm[cmap[ord(a)]][0] / upm, b, hm[cmap[ord(b)]][1]))
