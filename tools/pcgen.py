import json, sys
rows = json.load(open("qpalette.json"))
up, lo = [], []
for r in range(14):
    row = rows[r]
    if r < 8:
        a, b = row[13], row[9]
    else:
        a, b = row[2], row[6]
    up.append("'%.3f %.3f %.3f'" % tuple(v / 255 for v in a))
    lo.append("'%.3f %.3f %.3f'" % tuple(v / 255 for v in b))
print("vector\tpc_up[14] = {" + ", ".join(up) + "};")
print("vector\tpc_lo[14] = {" + ", ".join(lo) + "};")
