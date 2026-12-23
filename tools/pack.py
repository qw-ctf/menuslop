"""Packs menu.dat, gfx/ and sound/ of a game directory into a pk3.

pack.py <game dir> <out.pk3>

Names are sorted and times fixed, so the same files give the same archive.
"""
import os
import sys
import zipfile

game, out = sys.argv[1], sys.argv[2]
names = ["menu.dat"]
for top in ("gfx", "sound"):
    for where, dirs, files in os.walk(os.path.join(game, top)):
        rel = os.path.relpath(where, game).replace(os.sep, "/")
        names += [rel + "/" + f for f in files if not f.startswith(".")]
names.sort()

tmp = out + ".tmp"
with zipfile.ZipFile(tmp, "w") as z:
    for name in names:
        info = zipfile.ZipInfo(name, (1980, 1, 1, 0, 0, 0))
        info.create_system = 3  # the same on every platform
        info.external_attr = 0o100644 << 16
        info.compress_type = zipfile.ZIP_DEFLATED
        with open(os.path.join(game, name), "rb") as f:
            z.writestr(info, f.read())
os.replace(tmp, out)
print("%d files" % len(names))
