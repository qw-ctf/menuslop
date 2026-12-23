"""Reads gfx/palette.lmp from a Quake pak and prints the 14 player colour rows.
python qpalette.py <PAK0.PAK> <out.json>"""
import json
import struct
import sys

pak, out = sys.argv[1], sys.argv[2]
with open(pak, "rb") as f:
    data = f.read()
assert data[:4] == b"PACK"
dirofs, dirlen = struct.unpack_from("<ii", data, 4)
pal = None
for i in range(dirlen // 64):
    name, ofs, ln = struct.unpack_from("<56sii", data, dirofs + i * 64)
    if name.split(b"\0")[0] == b"gfx/palette.lmp":
        pal = data[ofs:ofs + ln]
assert pal and len(pal) == 768
rows = []
for c in range(14):
    row = [tuple(pal[(c * 16 + k) * 3:(c * 16 + k) * 3 + 3]) for k in range(16)]
    rows.append(row)
json.dump(rows, open(out, "w"))
for c, row in enumerate(rows):
    print(c, row[0], row[4], row[8], row[12], row[15])
