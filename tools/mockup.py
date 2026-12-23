"""Still mock-ups of the neo menu, composed from the menu's own pictures and faces.

python mockup.py <build dir> <game dir> <pak0> <out dir>
"""
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mdlrender  # noqa: E402

BUILD, GAME, PAK, OUTD = sys.argv[1:5]
NEO = os.path.join(GAME, "gfx", "neo")
INST = os.path.join(BUILD, "fonts", "inst")
os.makedirs(OUTD, exist_ok=True)

VOID = (8, 7, 13)
BONE = (243, 238, 230)
ASH = (179, 173, 192)
SMOKE = (119, 113, 138)
SIGNAL = (200, 245, 60)
INK = (12, 14, 5)
EMBER = (255, 90, 60)
ORCHID = (138, 91, 255)
TIDE = (63, 208, 255)
AMBER = (255, 181, 71)
ICONS = ["play", "search", "user", "globe", "film", "hub", "sliders", "power",
         "arrow_l", "arrow_r", "chev_l", "chev_r", "chev_u", "chev_d", "check", "plus",
         "close", "refresh", "keyboard", "mouse", "volume", "monitor", "people", "pin",
         "clock", "download", "eye", "filter", "info", "warn", "trophy", "mark",
         "folder", "disk", "lock", "star", "broadcast", "dot", "flag", "back"]
QCOL = [(187, 187, 187), (115, 87, 31), (115, 115, 163), (83, 83, 11), (103, 0, 0), (139, 91, 19),
        (207, 143, 43), (183, 135, 107), (127, 91, 111), (139, 79, 107), (163, 135, 123), (79, 99, 87),
        (187, 167, 15), (35, 35, 191)]

_pics = {}
_fonts = {}


def pic(path):
    if path not in _pics:
        _pics[path] = Image.open(os.path.join(NEO, path)).convert("RGBA")
    return _pics[path]


def font(face, px):
    key = (face, px)
    if key not in _fonts:
        _fonts[key] = ImageFont.truetype(os.path.join(INST, face + ".ttf"), px)
    return _fonts[key]


class Canvas:
    def __init__(self, w=1920, h=1080):
        self.W, self.H = w, h
        self.img = Image.new("RGBA", (w, h), VOID + (255,))

    def put(self, im, x, y, w, h, rgb=(255, 255, 255), a=1.0, src=None):
        if src:
            sx, sy, sw, sh = src
            im = im.crop((round(sx * im.width), round(sy * im.height), round((sx + sw) * im.width),
                          round((sy + sh) * im.height)))
        w, h = max(1, round(w)), max(1, round(h))
        if im.size != (w, h):
            im = im.resize((w, h), Image.BILINEAR if (w > im.width) else Image.LANCZOS)
        arr = np.asarray(im).astype(np.float32)
        arr[..., :3] *= np.array(rgb, np.float32) / 255
        arr[..., 3] *= a
        layer = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGBA")
        self.composite(layer, round(x), round(y))

    def composite(self, layer, x, y):
        big = Image.new("RGBA", self.img.size, (0, 0, 0, 0))
        big.paste(layer, (x, y))
        self.img.alpha_composite(big)

    def fill(self, x, y, w, h, rgb, a=1.0):
        layer = Image.new("RGBA", (max(1, round(w)), max(1, round(h))), rgb + (round(255 * a),))
        self.composite(layer, round(x), round(y))

    def rrect(self, x, y, w, h, r, rgb, a=1.0, stroke=0):
        layer = Image.new("RGBA", (round(w) + 2, round(h) + 2), (0, 0, 0, 0))
        d = ImageDraw.Draw(layer)
        ss = 4
        big = Image.new("L", (layer.width * ss, layer.height * ss), 0)
        db = ImageDraw.Draw(big)
        if stroke:
            db.rounded_rectangle([0, 0, round(w) * ss - 1, round(h) * ss - 1], r * ss, outline=255, width=stroke * ss)
        else:
            db.rounded_rectangle([0, 0, round(w) * ss - 1, round(h) * ss - 1], r * ss, fill=255)
        m = big.resize(layer.size, Image.LANCZOS)
        col = Image.new("RGBA", layer.size, rgb + (255,))
        col.putalpha(m.point(lambda v: round(v * a)))
        self.composite(col, round(x), round(y))

    def text(self, x, y, s, face, px, rgb, a=1.0, track=0.0, align="l"):
        f = font(face, px)
        w = self.measure(s, face, px, track)
        if align == "r":
            x -= w
        elif align == "c":
            x -= w / 2
        layer = Image.new("RGBA", (int(w + px * 2), int(px * 2.2)), (0, 0, 0, 0))
        d = ImageDraw.Draw(layer)
        pen = px * 0.5
        for ch in s:
            d.text((pen, px * 1.5), ch, font=f, fill=rgb + (round(255 * a),), anchor="ls")
            pen += f.getlength(ch) + track * px
        self.composite(layer, round(x - px * 0.5), round(y - px * 1.5))
        return w

    def measure(self, s, face, px, track=0.0):
        f = font(face, px)
        return sum(f.getlength(ch) for ch in s) + track * px * max(0, len(s) - 1)

    def icon(self, name, x, y, size, rgb, a=1.0):
        sizes = [12, 15, 16, 18, 20, 21, 24, 27, 32, 36, 43, 48, 64]
        px = min(sizes, key=lambda v: abs(v - size))
        im = pic("ic/i%d.png" % px)
        i = ICONS.index(name)
        cell = px + 2
        crop = im.crop(((i % 8) * cell + 1, (i // 8) * cell + 1, (i % 8) * cell + 1 + px, (i // 8) * cell + 1 + px))
        self.put(crop, x, y, size, size, rgb, a)

    def save(self, path):
        self.img.convert("RGB").save(path)


def backdrop(c, hero=(0.68, 0.58), mood=0):
    W, H = c.W, c.H
    c.put(pic("bg/base.png"), 0, 0, W, H)
    orbs = [((0.10, 0.98), 1500, EMBER, 0.50), ((0.42, 1.08), 1200, ORCHID, 0.40),
            ((0.92, 0.02), 1100, TIDE, 0.26), ((hero[0], hero[1]), 900, EMBER, 0.12)]
    if mood == 1:
        orbs = [((0.05, 0.90), 1300, ORCHID, 0.42), ((0.55, 1.10), 1300, TIDE, 0.22),
                ((0.95, 0.05), 1100, EMBER, 0.30), ((0.8, 0.6), 900, ORCHID, 0.10)]
    if mood == 2:
        orbs = [((0.95, 0.95), 1400, EMBER, 0.45), ((0.30, 1.05), 1200, ORCHID, 0.34),
                ((0.10, 0.05), 1000, TIDE, 0.22), ((0.78, 0.5), 900, EMBER, 0.10)]
    for (ox, oy), s, rgb, a in orbs:
        c.put(pic("bg/orb.png"), ox * W - s / 2, oy * H - s / 2, s, s, rgb, a)
    c.put(pic("bg/contour_m.png"), 0, 0, W, H, (255, 255, 255), 0.075)
    rng = np.random.default_rng(7)
    for i in range(46):
        px, py = rng.random() * W, rng.random() * H
        s = 3 + rng.random() * 7
        a = 0.15 + rng.random() * 0.45
        col = [BONE, AMBER, EMBER][i % 3]
        c.put(pic("fx/spark.png"), px - s, py - s, s * 2, s * 2, col, a * (0.4 + 0.6 * py / H))
    c.put(pic("bg/vignette.png"), 0, 0, W, H, (255, 255, 255), 0.9)


def finish(c):
    g = pic("bg/grain.png")
    for y in range(0, c.H, g.height):
        for x in range(0, c.W, g.width):
            c.put(g, x, y, g.width, g.height, (255, 255, 255), 0.03)


def topbar(c, state="OFFLINE", name="nano", top=4, bottom=11):
    W = c.W
    c.icon("mark", 112, 52, 28, BONE)
    c.text(150, 74, "QUAKEWORLD", "D", 20, BONE, 1, 0.06)
    c.text(150 + c.measure("QUAKEWORLD", "D", 20, 0.06) + 14, 73, "ARENA CLIENT", "M", 12, SMOKE, 1, 0.14)
    # status cluster, right aligned
    x = W - 112
    clock = "21:42"
    x -= c.text(x, 73, clock, "M", 15, ASH, 1, 0.04, "r")
    x -= 28
    # player chip
    w = c.measure(name, "U7", 16) + 56
    c.rrect(x - w, 50, w, 34, 17, (255, 255, 255), 0.06)
    c.rrect(x - w, 50, w, 34, 17, (255, 255, 255), 0.10, stroke=1)
    c.fill(x - w + 14, 59, 8, 8, QCOL[top])
    c.fill(x - w + 14, 67, 8, 8, QCOL[bottom])
    c.text(x - w + 32, 73, name, "U7", 16, BONE)
    x -= w + 12
    w = c.measure(state, "M", 12, 0.14) + 44
    c.rrect(x - w, 50, w, 34, 17, (255, 255, 255), 0.04)
    c.put(pic("fx/glow.png"), x - w + 10, 59, 16, 16, EMBER if state == "OFFLINE" else TIDE, 0.9)
    c.text(x - w + 28, 72, state, "M", 12, ASH, 1, 0.14)


def keyhints(c, hints, right="NEO 0.1 " + "\u00b7" + " MENUQC"):
    x = 112
    y = c.H - 60
    for key, label in hints:
        kw = max(28, c.measure(key, "M", 12, 0.1) + 18)
        c.rrect(x, y - 19, kw, 26, 6, (255, 255, 255), 0.16, stroke=1)
        c.text(x + kw / 2, y - 1, key, "M", 12, BONE, 0.9, 0.1, "c")
        x += kw + 10
        x += c.text(x, y, label, "U6", 15, ASH) + 28
    c.text(c.W - 112, y - 1, right, "M", 12, SMOKE, 1, 0.14, "r")


def hero(c, cx, cy, scale, top, bottom, yaw, comet=0.15, labels=True):
    W = c.W
    ring = pic("fx/ring_m.png")
    rw, rh = ring.width * scale, ring.height * scale
    # back half of the ring, the model, the front half
    c.put(pic("fx/glow.png"), cx - 380 * scale, cy - 90 * scale, 760 * scale, 180 * scale, SIGNAL, 0.10)
    c.put(ring, cx - rw / 2, cy - rh / 2, rw, rh / 2, BONE, 0.55, src=(0, 0, 1, 0.5))
    im, fname = mdlrender.render(PAK, "progs/player.mdl", 12, top, bottom, yaw, round(560 * scale))
    c.put(pic("fx/glow.png"), cx - 180 * scale, cy - 40 * scale, 360 * scale, 80 * scale, (0, 0, 0), 0.6)
    c.put(im, cx - im.width / 2, cy - im.height + 18 * scale, im.width, im.height)
    c.put(ring, cx - rw / 2, cy, rw, rh / 2, BONE, 0.75, src=(0, 0.5, 1, 0.5))
    # the comet on its orbit
    rx, ry = 380 * scale, 380 * 0.27 * scale
    for i in range(16):
        t = comet - i * 0.008
        ang = t * 2 * math.pi
        px, py = cx + math.cos(ang) * rx, cy + math.sin(ang) * ry
        s = (14 - i * 0.7) * scale
        c.put(pic("fx/spark.png"), px - s, py - s, 2 * s, 2 * s, SIGNAL, 0.9 * (1 - i / 16))
    if labels:
        # annotations on leader lines
        def note(px, py, tx, ty, k, v):
            c.fill(min(px, tx), py, abs(tx - px), 1, BONE, 0.25)
            c.put(pic("fx/glow.png"), px - 5, py - 5, 10, 10, SIGNAL, 1)
            c.text(tx + (8 if tx > px else -8), ty + 4, k, "M", 11, SMOKE, 1, 0.14, "l" if tx > px else "r")
            c.text(tx + (8 if tx > px else -8), ty + 24, v, "U7", 16, BONE, 1, 0, "l" if tx > px else "r")
        note(cx + 70 * scale, cy - 380 * scale, cx + 300 * scale, cy - 380 * scale, "SHIRT", "%02d  Rust" % top)
        note(cx + 60 * scale, cy - 140 * scale, cx + 300 * scale, cy - 140 * scale, "PANTS", "%02d  Moss" % bottom)


def main_screen():
    c = Canvas()
    backdrop(c)
    W, H = c.W, c.H
    # a giant soft word behind the hero, out of focus
    g = pic("f/g128.png")
    topbar(c)
    hero(c, W * 0.68, H * 0.68, 0.9, 4, 11, 330, comet=0.18)
    items = ["PLAY", "SERVERS", "DEMOS", "HUB", "SETTINGS", "QUIT"]
    descs = {"SERVERS": "Browse live servers, filter by ping and players, and drop straight into a match."}
    focus = 1
    y = 360
    for i, it in enumerate(items):
        f = i == focus
        c.text(112, y - 22, "%02d" % (i + 1), "M", 13, SIGNAL if f else SMOKE, 1, 0.1)
        if f:
            c.put(pic("f/g56.png"), 0, 0, 1, 1, (0, 0, 0), 0)  # loads only
            # glow behind
            gw = c.measure(it, "D", 56)
            c.put(pic("fx/glow.png"), 150 - 40, y - 70, gw + 80, 90, SIGNAL, 0.16)
            c.text(156, y, it, "D", 56, BONE)
            c.fill(156, y + 14, 64, 3, SIGNAL)
            c.text(156 + 64 + 14, y + 22, "\u2192", "U7", 16, SIGNAL)
            c.text(156, y + 50, descs[it], "U6", 17, ASH)
            y += 64 + 60
        else:
            # hollow: outline only
            ow = c.measure(it, "D", 56)
            layer = Image.new("RGBA", (int(ow + 140), 120), (0, 0, 0, 0))
            d = ImageDraw.Draw(layer)
            d.text((20, 90), it, font=font("D", 56), fill=(0, 0, 0, 0), anchor="ls", stroke_width=1,
                   stroke_fill=BONE + (110,))
            c.composite(layer, 136, y - 90)
            y += 64
    keyhints(c, [("\u2191\u2193", "Navigate"), ("ENTER", "Select"), ("ESC", "Close menu")])
    finish(c)
    c.save(os.path.join(OUTD, "mock_main.png"))


def ping_bars(c, x, y, ping):
    col = TIDE if ping < 50 else AMBER if ping < 100 else EMBER
    n = 3 if ping < 50 else 2 if ping < 100 else 1
    for i in range(3):
        h = 5 + i * 4
        c.fill(x + i * 6, y - h, 4, h, col if i < n else (255, 255, 255), 1 if i < n else 0.15)


def header(c, kicker, title, stat, tabs, active):
    c.text(112, 142, kicker, "M", 13, SMOKE, 1, 0.14)
    c.text(108, 214, title, "D", 64, BONE)
    tw = c.measure(title, "D", 64)
    c.text(108 + tw + 28, 212, stat, "M", 14, ASH, 1, 0.08)
    x = 112
    for i, t in enumerate(tabs):
        w = c.text(x, 272, t, "U7", 15, BONE if i == active else ASH, 1 if i == active else 0.7, 0.1)
        if i == active:
            c.fill(x, 286, w, 2, SIGNAL)
            c.put(pic("fx/glow.png"), x - 10, 278, w + 20, 18, SIGNAL, 0.25)
        x += w + 36
    c.fill(112, 288, c.W - 224, 1, (255, 255, 255), 0.08)


def panel(c, x, y, w, h, a=0.62):
    c.put(pic("fx/shadow.png"), x - 40, y - 24, w + 80, h + 80, (255, 255, 255), 0.55)
    c.rrect(x, y, w, h, 14, (18, 15, 28), a)
    c.rrect(x, y, w, h, 14, (255, 255, 255), 0.09, stroke=1)
    c.put(pic("fx/hgrad.png"), x + 24, y, w - 48, 1, (255, 255, 255), 0.22)


def servers_screen():
    c = Canvas()
    backdrop(c, mood=1)
    topbar(c)
    W, H = c.W, c.H
    header(c, "02 / MULTIPLAYER", "SERVERS", "128 SERVERS  \u00b7  412 PLAYING", ["SERVERS", "PLAYERS", "FILTERS"], 0)
    # search pill
    c.rrect(W - 112 - 340, 244, 340, 40, 20, (255, 255, 255), 0.05)
    c.rrect(W - 112 - 340, 244, 340, 40, 20, (255, 255, 255), 0.12, stroke=1)
    c.icon("search", W - 112 - 324, 254, 20, ASH)
    c.text(W - 112 - 296, 270, "Search servers", "U6", 16, SMOKE)
    c.text(W - 112 - 18, 269, "/", "M", 13, SMOKE, 1, 0, "r")
    # list panel
    lx, ly, lw, lh = 112, 320, W - 224 - 460 - 24, H - 320 - 112
    panel(c, lx, ly, lw, lh)
    cols = [("NAME", lx + 32), ("MAP", lx + lw - 430), ("PLAYERS", lx + lw - 300), ("PING", lx + lw - 120)]
    for nm, x in cols:
        c.text(x, ly + 40, nm, "M", 11, SMOKE if nm != "PING" else ASH, 1, 0.16)
    c.text(lx + lw - 120 + c.measure("PING", "M", 11, 0.16) + 6, ly + 40, "\u25b2", "M", 9, SIGNAL)
    c.fill(lx + 24, ly + 56, lw - 48, 1, (255, 255, 255), 0.07)
    rows = [("Bastion of the Cold \u00b7 Duel EU", "dm4", 2, 2, 12), ("quake.world #1  4on4 mix", "dm3", 7, 8, 18),
            ("Nordic Frag Hall", "e1m2", 6, 16, 24), ("berlin.qw.fortress  2on2", "aerowalk", 4, 4, 31),
            ("Proxy: qwfwd madrid", "ztndm3", 3, 12, 38), ("The Long Ladder \u00b7 KTX", "dm6", 8, 8, 44),
            ("CTF Classic", "ctf1", 9, 16, 57), ("Wipeout Arena", "schloss", 5, 10, 71),
            ("Low-ping Lounge", "dm2", 1, 12, 88), ("Deathmatch Diner", "e1m6", 0, 16, 112),
            ("Tokyo Tower DM", "dm6", 2, 8, 164), ("Overseas Outpost", "q1dm17", 0, 16, 212)]
    ry = ly + 64
    for i, (name, mp, pl, mx, ping) in enumerate(rows):
        sel = i == 1
        hov = i == 4
        if sel:
            c.rrect(lx + 16, ry, lw - 32, 44, 10, (255, 255, 255), 0.07)
            c.fill(lx + 16, ry + 10, 3, 24, SIGNAL)
        elif hov:
            c.rrect(lx + 16, ry, lw - 32, 44, 10, (255, 255, 255), 0.035)
        base = ry + 28
        c.text(lx + 32, base, name, "U6", 17, BONE if sel or hov else (222, 216, 228), 1)
        c.text(cols[1][1], base - 1, mp, "M", 14, ASH)
        c.text(cols[2][1], base - 1, "%d/%d" % (pl, mx), "M", 14, BONE if pl else SMOKE)
        bx = cols[2][1] + 56
        c.rrect(bx, base - 9, 64, 4, 2, (255, 255, 255), 0.10)
        if pl:
            c.rrect(bx, base - 9, max(4, 64 * pl / mx), 4, 2, SIGNAL if pl < mx else EMBER, 0.9)
        ping_bars(c, cols[3][1], base - 2, ping)
        c.text(cols[3][1] + 26, base - 1, str(ping), "M", 14, ASH)
        ry += 46
    # scroll indicator
    c.rrect(lx + lw - 10, ly + 72, 3, 140, 2, (255, 255, 255), 0.25)
    # detail panel
    dx, dy, dw, dh = W - 112 - 460, 320, 460, H - 320 - 112
    panel(c, dx, dy, dw, dh, 0.72)
    c.text(dx + 32, dy + 44, "SELECTED SERVER", "M", 11, SMOKE, 1, 0.16)
    c.text(dx + 32, dy + 82, "quake.world #1", "U7", 26, BONE)
    c.text(dx + 32, dy + 108, "4on4 mix", "U7", 26, BONE)
    c.text(dx + 32, dy + 138, "qw.quake.world:28501", "M", 13, SMOKE, 1, 0.04)
    # stat tiles
    tiles = [("MAP", "dm3"), ("MODE", "4on4"), ("PLAYERS", "7 / 8"), ("PING", "18 ms")]
    for i, (k, v) in enumerate(tiles):
        tx = dx + 32 + (i % 2) * 204
        ty = dy + 166 + (i // 2) * 80
        c.rrect(tx, ty, 192, 68, 10, (255, 255, 255), 0.045)
        c.text(tx + 16, ty + 26, k, "M", 11, SMOKE, 1, 0.16)
        c.text(tx + 16, ty + 54, v, "D", 22, BONE)
    c.text(dx + 32, dy + 362, "ROSTER", "M", 11, SMOKE, 1, 0.16)
    roster = [("ParadokS", 4, 4, 41), ("bps", 4, 4, 37), ("Milton", 4, 4, 33), ("xantom", 4, 4, 22),
              ("rikoll", 13, 13, 29), ("gor", 13, 13, 26), ("niw", 13, 13, 19)]
    ry = dy + 378
    c.text(dx + dw - 32, dy + 362, "FRAGS", "M", 11, SMOKE, 1, 0.16, "r")
    for nm, t, b, fr in roster[:5]:
        c.fill(dx + 32, ry + 8, 12, 7, QCOL[t])
        c.fill(dx + 32, ry + 15, 12, 7, QCOL[b])
        c.text(dx + 56, ry + 21, nm, "U6", 16, BONE)
        c.text(dx + dw - 32, ry + 21, str(fr), "M", 14, ASH, 1, 0, "r")
        ry += 30
    c.text(dx + 56, ry + 21, "+ 2 more", "U6", 15, SMOKE)
    # buttons
    by = dy + dh - 76
    c.rrect(dx + 32, by, 240, 48, 12, SIGNAL)
    c.text(dx + 32 + 120, by + 30, "JOIN MATCH", "U7", 16, INK, 1, 0.1, "c")
    c.text(dx + 32 + 120 + 70, by + 31, "\u2192", "U7", 16, INK)
    c.rrect(dx + 284, by, 144, 48, 12, (255, 255, 255), 0.18, stroke=1)
    c.icon("eye", dx + 304, by + 14, 20, BONE)
    c.text(dx + 334, by + 30, "WATCH", "U7", 15, BONE, 1, 0.1)
    keyhints(c, [("\u2191\u2193", "Select"), ("ENTER", "Join"), ("TAB", "Next tab"), ("SPACE", "Refresh"),
                 ("ESC", "Back")])
    finish(c)
    c.save(os.path.join(OUTD, "mock_servers.png"))


def player_screen():
    c = Canvas()
    backdrop(c, mood=2)
    topbar(c)
    W, H = c.W, c.H
    header(c, "05 / SETTINGS", "SETTINGS", "", ["VIDEO", "AUDIO", "CONTROLS", "PLAYER"], 3)
    lx, ly, lw = 112, 330, 820
    rows = [("NAME", "nano", True), ("TEAM", "red", False)]
    y = ly
    for i, (k, v, foc) in enumerate(rows):
        c.text(lx, y + 14, k, "M", 12, SMOKE, 1, 0.16)
        c.rrect(lx, y + 26, 520, 52, 12, (255, 255, 255), 0.05)
        c.rrect(lx, y + 26, 520, 52, 12, SIGNAL if foc else (255, 255, 255), 0.9 if foc else 0.12, stroke=1 + foc)
        c.text(lx + 20, y + 59, v, "U6", 19, BONE)
        if foc:
            c.fill(lx + 20 + c.measure(v, "U6", 19) + 2, y + 40, 2, 24, SIGNAL)
        y += 104
    for k, sel, nmn in (("SHIRT", 4, "Rust"), ("PANTS", 11, "Moss")):
        c.text(lx, y + 14, k, "M", 12, SMOKE, 1, 0.16)
        c.text(lx + 520, y + 14, "%02d  %s" % (sel, nmn), "M", 12, ASH, 1, 0.1, "r")
        sx = lx
        for i in range(14):
            s = 32
            c.rrect(sx, y + 30, s, s, 9, QCOL[i])
            c.rrect(sx, y + 30, s, s, 9, (255, 255, 255), 0.18, stroke=1)
            if i == sel:
                c.rrect(sx - 5, y + 25, s + 10, s + 10, 13, SIGNAL, 1, stroke=2)
            sx += 38
        y += 104
    c.text(lx, y + 30, "Colours show to everyone in the match. Teams in team modes", "U6", 16, ASH)
    c.text(lx, y + 54, "may override them.", "U6", 16, ASH)
    # model stage
    sx, sy, sw, sh = W - 112 - 640, 316, 640, H - 316 - 112
    panel(c, sx, sy, sw, sh, 0.5)
    c.text(sx + 32, sy + 44, "PREVIEW", "M", 11, SMOKE, 1, 0.16)
    c.text(sx + sw - 32, sy + 44, "DRAG TO TURN", "M", 11, SMOKE, 1, 0.16, "r")
    hero(c, sx + sw / 2, sy + sh - 120, 0.78, 4, 11, 20, comet=0.62, labels=False)
    keyhints(c, [("\u2191\u2193", "Field"), ("\u2190\u2192", "Colour"), ("TAB", "Next tab"), ("ESC", "Back")])
    finish(c)
    c.save(os.path.join(OUTD, "mock_player.png"))


if __name__ == "__main__":
    which = sys.argv[5:] or ["main", "servers", "player"]
    if "main" in which:
        main_screen()
    if "servers" in which:
        servers_screen()
    if "player" in which:
        player_screen()
    print("done")
