"""Kerning class approximation quality for a few class counts (diagnostic)."""
import os
import sys

sys.argv = [sys.argv[0], sys.argv[1], os.path.join(os.environ.get("TEMP", "."), "neo_kc_game")]
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "fonts.py"), encoding="utf-8").read()
cut = src.index("pil_cache = {}")
ns = {"__name__": "kc"}
exec(compile(src[:cut], "fonts_head", "exec"), ns)
faces, FULL, classes = ns["faces"], ns["FULL"], ns["classes"]
for fid in ("D", "U6"):
    face = faces[fid]
    upm = face["upm"]
    chars = FULL
    for kc in (24, 32, 40):
        rowsv = [[round(face["kern"].get((a, b), 0) / upm * 1000 / 4) for b in chars] for a in chars]
        lc = classes(rowsv, kc)
        colsv = [[round(face["kern"].get((a, b), 0) / upm * 1000 / 4) for a in chars] for b in chars]
        rc = classes(colsv, kc)
        lmap = {chars[i]: k for k, m in enumerate(lc) for i in m}
        rmap = {chars[i]: k for k, m in enumerate(rc) for i in m}
        mat = {}
        for li, lm in enumerate(lc):
            for ri, rm in enumerate(rc):
                vals = [face["kern"].get((chars[a], chars[b]), 0) for a in lm for b in rm]
                mat[(li, ri)] = sum(vals) / len(vals) / upm
        errs = []
        for a in chars:
            for b in chars:
                e = mat[(lmap[a], rmap[b])] - face["kern"].get((a, b), 0) / upm
                errs.append((abs(e), a + b, e))
        errs.sort(reverse=True)
        big = [x for x in errs if x[0] > 0.02]
        print(fid, kc, "pairs >0.02em:", len(big), "worst:", [(p, round(e, 3)) for _, p, e in errs[:8]])
