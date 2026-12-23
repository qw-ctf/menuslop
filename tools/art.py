"""Every picture of the neo menu but the glyph atlases.

python art.py <build dir> <game dir>

All pictures are white (or neutral) where they are tinted at draw time, with
their shape in alpha, so one picture serves every colour. Thin-line pictures
come in one version per standard scale (720p, 1080p, 1440p, 2160p heights) so
they are drawn 1:1; soft pictures come once and are stretched.
Writes <game>/gfx/neo/... and <build>/qc/artdata.qc.
"""
import math
import os
import sys

import numpy as np
from PIL import Image, ImageChops, ImageDraw, ImageFilter

BUILD, GAME = sys.argv[1], sys.argv[2]
OUT = os.path.join(GAME, "gfx", "neo")
SCALES = [2 / 3, 1.0, 4 / 3, 2.0]  # 720p, 1080p, 1440p, 2160p
SCALE_TAGS = ["s", "m", "l", "x"]
rng = np.random.default_rng(1996)


def save(img, rel):
    path = os.path.join(OUT, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path, optimize=True)
    return "gfx/neo/" + rel.replace("\\", "/")


def white_alpha(a):
    """an RGBA picture, white, alpha from a float array 0..1"""
    a8 = np.clip(np.round(a * 255), 0, 255).astype(np.uint8)
    h, w = a8.shape
    rgba = np.empty((h, w, 4), np.uint8)
    rgba[..., :3] = 255
    rgba[..., 3] = a8
    return Image.fromarray(rgba, "RGBA")


def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)


# ---------------------------------------------------------------- background

def base():
    w, h = 960, 540
    y = (np.arange(h) + 0.5)[:, None] / h
    x = (np.arange(w) + 0.5)[None, :] / w
    top = np.array([16, 12, 26], float)
    bot = np.array([7, 6, 11], float)
    t = smoothstep(0.0, 1.0, y) * np.ones_like(x)
    col = top[None, None, :] * (1 - t[..., None]) + bot[None, None, :] * t[..., None]
    # a faint warm lift low on the left, cool high on the right
    d1 = np.sqrt(((x - 0.18) / 0.55) ** 2 + ((y - 0.95) / 0.45) ** 2)
    d2 = np.sqrt(((x - 0.85) / 0.5) ** 2 + ((y - 0.1) / 0.4) ** 2)
    col += np.exp(-d1 ** 2 * 2)[..., None] * np.array([10, 4, 6])
    col += np.exp(-d2 ** 2 * 2)[..., None] * np.array([2, 5, 10])
    col += rng.triangular(-1, 0, 1, col.shape)  # dither against banding
    img = Image.fromarray(np.clip(np.round(col), 0, 255).astype(np.uint8), "RGB")
    return save(img, "bg/base.png")


def orb():
    n = 512
    c = (np.arange(n) + 0.5) / n * 2 - 1
    r = np.sqrt(c[None, :] ** 2 + c[:, None] ** 2)
    a = np.exp(-3.2 * r ** 2) * (1 - smoothstep(0.78, 1.0, r))
    a += rng.triangular(-0.5, 0, 0.5, a.shape) / 255
    return save(white_alpha(a), "bg/orb.png")


def field(w, h):
    """the height field the contour lines are cut from: a summit right of centre"""
    y, x = np.mgrid[0:h, 0:w].astype(np.float64)
    x = (x + 0.5) / h  # height-normalised coordinates
    y = (y + 0.5) / h
    f = np.zeros_like(x)
    bumps = [(1.28, 0.56, 0.30, 1.0), (1.05, 0.30, 0.20, 0.45), (1.55, 0.85, 0.22, 0.5),
             (0.35, 0.80, 0.35, 0.55), (0.55, 0.15, 0.25, 0.35), (1.70, 0.25, 0.18, 0.3),
             (0.15, 0.40, 0.20, 0.25), (0.95, 0.95, 0.25, 0.3)]
    for bx, by, s, a in bumps:
        f += a * np.exp(-(((x - bx) ** 2 + (y - by) ** 2) / (2 * s * s)))
    f += 0.06 * np.sin(x * 7.1 + np.sin(y * 5.3) * 1.3) * np.cos(y * 6.2 - x * 2.1)
    f += 0.03 * np.sin(x * 17.0 + y * 11.0)
    return f


def contours():
    names = []
    for k, tag in zip(SCALES, SCALE_TAGS):
        h = round(1080 * k)
        w = round(h * 16 / 9)
        f = field(w, h)
        gy, gx = np.gradient(f)
        g = np.sqrt(gx ** 2 + gy ** 2) + 1e-9
        step = 0.045
        v = f / step
        d = (v - np.round(v)) * step / g  # pixel distance to the nearest level
        lw = 0.55 * max(1.0, k)  # half line width in pixels
        a = np.clip(lw + 0.5 - np.abs(d), 0, 1)
        major = (np.round(v).astype(int) % 5) == 0
        a = np.where(major, a, a * 0.55)
        # fade at the edges so wider screens end softly
        yy, xx = np.mgrid[0:h, 0:w]
        ex = smoothstep(0, 0.12, xx / w) * smoothstep(0, 0.12, 1 - xx / w)
        ey = smoothstep(0, 0.08, yy / h) * smoothstep(0, 0.2, 1 - yy / h)
        a *= ex * ey
        names.append(save(white_alpha(a), "bg/contour_%s.png" % tag))
    return names


def _mono(px):
    from PIL import ImageFont
    return ImageFont.truetype(os.path.join(BUILD, "fonts", "inst", "M.ttf"), px)


def plan():
    """a faint floor plan of an arena that is on no real map, one per scale"""
    names = []
    prng = np.random.default_rng(27500)
    # rooms in 1920x1080 design units: x, y, w, h
    rooms = [(180, 150, 380, 260), (620, 90, 300, 200), (980, 130, 420, 330), (1460, 200, 300, 260),
             (240, 520, 300, 360), (600, 380, 520, 300), (1180, 560, 360, 280), (1600, 520, 260, 400),
             (700, 760, 380, 230), (1150, 900, 420, 160)]
    halls = [(560, 250, 60, 40), (920, 170, 60, 36), (1400, 260, 60, 40), (380, 410, 40, 110),
             (540, 560, 60, 40), (1120, 600, 60, 40), (1540, 640, 60, 40), (860, 680, 40, 80),
             (1300, 840, 40, 60), (1080, 840, 70, 36)]
    for k, tag in zip(SCALES, SCALE_TAGS):
        h = round(1080 * k)
        w = round(1920 * k)
        ss = 3
        big = Image.new("L", (w * ss, h * ss), 0)
        d = ImageDraw.Draw(big)
        S = k * ss
        lw = max(1, round(1.0 * k * ss))
        for x, y, rw, rh in rooms:
            d.rectangle([x * S, y * S, (x + rw) * S, (y + rh) * S], outline=170, width=lw)
            # stairs hatching in some rooms
            if prng.random() < 0.5:
                sx = x + rw * (0.15 + 0.5 * prng.random())
                sy = y + rh * (0.15 + 0.5 * prng.random())
                for i in range(7):
                    d.line([(sx + i * 9) * S, sy * S, (sx + i * 9) * S, (sy + 46) * S], fill=110, width=lw)
            # a pillar or two
            for _ in range(prng.integers(0, 3)):
                px_ = x + 30 + prng.random() * (rw - 60)
                py_ = y + 30 + prng.random() * (rh - 60)
                d.rectangle([px_ * S, py_ * S, (px_ + 18) * S, (py_ + 18) * S], outline=140, width=lw)
        for x, y, rw, rh in halls:
            d.rectangle([x * S, y * S, (x + rw) * S, (y + rh) * S], fill=0)
            d.line([x * S, y * S, (x + rw) * S, y * S], fill=120, width=lw)
            d.line([x * S, (y + rh) * S, (x + rw) * S, (y + rh) * S], fill=120, width=lw)
        # a fine measuring grid
        for gx in range(0, 1920, 96):
            d.line([gx * S, 0, gx * S, h * ss], fill=34, width=lw)
        for gy in range(0, 1080, 96):
            d.line([0, gy * S, w * ss, gy * S], fill=34, width=lw)
        img = big.resize((w, h), Image.LANCZOS)
        a = np.asarray(img).astype(float) / 255
        yy, xx = np.mgrid[0:h, 0:w]
        a *= smoothstep(0, 0.10, xx / w) * smoothstep(0, 0.10, 1 - xx / w)
        a *= smoothstep(0, 0.10, yy / h) * smoothstep(0, 0.16, 1 - yy / h)
        names.append(save(white_alpha(a), "bg/plan_%s.png" % tag))
    return names


ARCS = [  # launch x, y, apex x, apex y, land x (design units); jump arcs over the plan
    (260, 820, 470, 470, 700),
    (760, 600, 980, 260, 1240),
    (1250, 760, 1450, 420, 1700),
    (420, 330, 560, 170, 760),
]


def arcs():
    """dotted trajectory traces with launch, apex and landing marks"""
    names = []
    for k, tag in zip(SCALES, SCALE_TAGS):
        h = round(1080 * k)
        w = round(1920 * k)
        ss = 3
        big = Image.new("L", (w * ss, h * ss), 0)
        d = ImageDraw.Draw(big)
        S = k * ss
        f = _mono(max(8, round(11 * k * ss)))
        for n, (x0, y0, ax, ay, x1) in enumerate(ARCS):
            # y = ay + c (x - ax)^2 through the launch point
            c = (y0 - ay) / (x0 - ax) ** 2
            pts = []
            x = x0
            while x <= x1:
                pts.append((x, ay + c * (x - ax) ** 2))
                x += 1
            # dots every 10 units of arc length
            acc = 0
            last = pts[0]
            for p in pts[1:]:
                acc += math.hypot(p[0] - last[0], p[1] - last[1])
                last = p
                if acc >= 10:
                    acc = 0
                    r = 1.25 * S
                    d.ellipse([p[0] * S - r, p[1] * S - r, p[0] * S + r, p[1] * S + r], fill=200)
            # launch ring, apex tick, landing cross
            r = 6 * S
            d.ellipse([x0 * S - r, y0 * S - r, x0 * S + r, y0 * S + r], outline=255, width=max(1, round(1.2 * S)))
            d.line([ax * S, (ay - 14) * S, ax * S, (ay - 4) * S], fill=255, width=max(1, round(1.2 * S)))
            ly = ay + c * (x1 - ax) ** 2
            for sgn in (-1, 1):
                d.line([(x1 - 6) * S, (ly - 6 * sgn) * S, (x1 + 6) * S, (ly + 6 * sgn) * S], fill=255,
                       width=max(1, round(1.2 * S)))
            d.text(((ax + 8) * S, (ay - 26) * S), "H%d" % round((y0 - ay) * 0.6), font=f, fill=210)
            d.text(((x0 + 12) * S, (y0 + 6) * S), "T+0.%02d" % (40 + n * 7), font=f, fill=160)
        img = big.resize((w, h), Image.LANCZOS)
        names.append(save(white_alpha(np.asarray(img).astype(float) / 255), "bg/arcs_%s.png" % tag))
    return names


def grain():
    n = 512
    g = rng.normal(0, 1, (n, n))
    g = np.clip(128 + g * 48, 0, 255).astype(np.uint8)
    rgba = np.stack([g, g, g, np.full_like(g, 255)], -1)
    return save(Image.fromarray(rgba, "RGBA"), "bg/grain.png")


def vignette():
    w, h = 640, 360
    y, x = np.mgrid[0:h, 0:w]
    x = (x + 0.5) / w * 2 - 1
    y = (y + 0.5) / h * 2 - 1
    r = np.sqrt((x * 0.92) ** 2 + (y * 1.08) ** 2)
    a = smoothstep(0.55, 1.45, r) * 0.95
    a += rng.triangular(-0.5, 0, 0.5, a.shape) / 255
    rgba = np.zeros((h, w, 4), np.uint8)
    rgba[..., 3] = np.clip(np.round(a * 255), 0, 255)
    return save(Image.fromarray(rgba, "RGBA"), "bg/vignette.png")


# ---------------------------------------------------------------- shapes

RADII = [2, 3, 4, 5, 6, 7, 8, 10, 12, 14, 16, 18, 20, 24, 28, 32, 40, 48, 56, 64]


def discs():
    for r in RADII:
        n = 2 * r
        c = np.arange(n) + 0.5 - r
        d = np.sqrt(c[None, :] ** 2 + c[:, None] ** 2)
        fill = np.clip(r - d + 0.5, 0, 1)
        save(white_alpha(fill), "c/f%d.png" % r)
        ring = np.clip(r - d + 0.5, 0, 1) - np.clip((r - 1) - d + 0.5, 0, 1)
        save(white_alpha(ring), "c/s%d.png" % r)
    # small dots drawn 1:1 on whole pixels, one per diameter, 4x4 supersampled
    for n in range(2, 8):
        s = (np.arange(n * 4) + 0.5) / 4 - n / 2
        d = np.sqrt(s[None, :] ** 2 + s[:, None] ** 2)
        cov = (d <= n / 2 - 0.15).astype(float).reshape(n, 4, n, 4).mean(axis=(1, 3))
        save(white_alpha(cov), "c/d%d.png" % n)
    return RADII


def shadow():
    n, box, rad, blur = 192, 64, 16, 22
    img = Image.new("L", (n, n), 0)
    o = (n - box) // 2
    ImageDraw.Draw(img).rounded_rectangle([o, o, o + box - 1, o + box - 1], rad, fill=255)
    img = img.filter(ImageFilter.GaussianBlur(blur))
    a = np.asarray(img).astype(float) / 255
    rgba = np.zeros((n, n, 4), np.uint8)
    rgba[..., 3] = np.clip(np.round(a * 255), 0, 255)
    # the same falloff in white, for coloured glows
    white = rgba.copy()
    white[..., :3] = 255
    save(Image.fromarray(white, "RGBA"), "fx/halo.png")
    return save(Image.fromarray(rgba, "RGBA"), "fx/shadow.png")


def glow():
    n = 256
    c = (np.arange(n) + 0.5) / n * 2 - 1
    r = np.sqrt(c[None, :] ** 2 + c[:, None] ** 2)
    a = np.exp(-4.0 * r ** 2) * (1 - smoothstep(0.8, 1.0, r))
    save(white_alpha(a), "fx/glow.png")
    # a hot core for sparks and the orbit's comet
    a2 = np.exp(-18.0 * r ** 2) + 0.35 * np.exp(-4.0 * r ** 2)
    a2 = np.clip(a2, 0, 1) * (1 - smoothstep(0.8, 1.0, r))
    save(white_alpha(a2), "fx/spark.png")


def ramps():
    x = (np.arange(256) + 0.5) / 256
    hump = np.sin(np.pi * x) ** 1.5
    save(white_alpha(np.tile(hump[None, :], (4, 1))), "fx/hgrad.png")
    save(white_alpha(np.tile(x[None, :], (4, 1))), "fx/hramp.png")
    # opaque on the left: the text-safe side of a banner
    save(white_alpha(np.tile(x[None, ::-1], (4, 1))), "fx/hrampl.png")
    save(white_alpha(np.tile(x[:, None], (1, 4))), "fx/vramp.png")
    # opaque at the top, eased: light falling from a card's top edge
    save(white_alpha(np.tile(((1 - x) ** 1.6)[:, None], (1, 4))), "fx/vrampt.png")
    save(white_alpha(np.tile(hump[:, None], (1, 4))), "fx/vgrad.png")
    # the sheen that crosses a button: a soft band leaning 12 degrees forward,
    # drawn 120 du wide over a 52 du button (0.2126 * 52 / 120 = 0.092)
    n = 128
    y, xx = np.mgrid[0:n, 0:n]
    t = ((xx + 0.5) / n + (y + 0.5) / n * 0.092)
    band = np.exp(-((t - 0.45) / 0.09) ** 2)
    save(white_alpha(band * 0.9), "fx/sheen.png")


# ---------------------------------------------------------------- the orbit

def ring():
    out = []
    for k, tag in zip(SCALES, SCALE_TAGS):
        w = round(760 * k)
        h = round(w * 0.27)
        pad = round(18 * k)
        W, H = w + 2 * pad, h + 2 * pad
        ss = 4
        big = Image.new("L", (W * ss, H * ss), 0)
        dr = ImageDraw.Draw(big)
        cx, cy = W * ss / 2, H * ss / 2
        rx, ry = w * ss / 2, h * ss / 2
        lw = max(1.2, 1.4 * k) * ss
        dr.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], outline=255, width=round(lw))
        # ticks on a ring a little outside: every 5 degrees, every 30th long
        for i in range(72):
            ang = math.radians(i * 5)
            ln = (10 if i % 6 == 0 else 4) * k * ss
            ex, ey = math.cos(ang), math.sin(ang)
            r1x, r1y = rx + 7 * k * ss, ry + 7 * k * ss * 0.27 * 3.7
            x0, y0 = cx + ex * r1x, cy + ey * (ry + 7 * k * ss)
            x1, y1 = cx + ex * (r1x + ln), cy + ey * (ry + 7 * k * ss + ln * 0.5)
            dr.line([x0, y0, x1, y1], fill=150 if i % 6 else 255, width=max(1, round(1.0 * k * ss)))
        img = big.resize((W, H), Image.LANCZOS)
        a = np.asarray(img).astype(float) / 255
        # brighter in front (the lower half), the back half dimmer
        yy = (np.arange(H) + 0.5)[:, None] / H
        a = a * (0.45 + 0.55 * smoothstep(0.25, 0.75, yy))
        soft = np.asarray(Image.fromarray((a * 255).astype(np.uint8)).filter(
            ImageFilter.GaussianBlur(4 * k))).astype(float) / 255
        a = np.clip(a + soft * 0.6, 0, 1)
        out.append(save(white_alpha(a), "fx/ring_%s.png" % tag))
    return out


# ---------------------------------------------------------------- icons

ICONS = ["play", "search", "user", "globe", "film", "hub", "sliders", "power",
         "arrow_l", "arrow_r", "chev_l", "chev_r", "chev_u", "chev_d", "check", "plus",
         "close", "refresh", "keyboard", "mouse", "volume", "monitor", "people", "pin",
         "clock", "download", "eye", "filter", "info", "warn", "trophy", "mark",
         "folder", "disk", "lock", "star", "broadcast", "dot", "flag", "back", "arc"]


def icon(name, d, S):
    """draws icon name into ImageDraw d on a 24-unit box of S pixels a unit"""
    lw = round(1.9 * S)

    def P(x, y):
        return (x * S, y * S)

    def line(*pts, w=None):
        w = lw if w is None else w
        pp = [P(*p) for p in pts]
        d.line(pp, fill=255, width=w, joint="curve")
        for p in (pp[0], pp[-1]):
            d.ellipse([p[0] - w / 2, p[1] - w / 2, p[0] + w / 2, p[1] + w / 2], fill=255)

    def circ(x, y, r, fill=False, w=None):
        w = lw if w is None else w
        if fill:
            d.ellipse([P(x - r, y - r), P(x + r, y + r)], fill=255)
        else:
            d.ellipse([P(x - r, y - r), P(x + r, y + r)], outline=255, width=w)

    def arc(x, y, r, a0, a1, w=None):
        w = lw if w is None else w
        d.arc([P(x - r, y - r), P(x + r, y + r)], a0, a1, fill=255, width=w)

    def poly(*pts):
        d.polygon([P(*p) for p in pts], fill=255)

    def rrect(x0, y0, x1, y1, r, fill=False, w=None):
        w = lw if w is None else w
        if fill:
            d.rounded_rectangle([P(x0, y0), P(x1, y1)], r * S, fill=255)
        else:
            d.rounded_rectangle([P(x0, y0), P(x1, y1)], r * S, outline=255, width=w)

    if name == "play":
        # an outline, as the line icons
        line((8.5, 6), (18.5, 12), (8.5, 18), (8.5, 6))
    elif name == "search":
        circ(10.5, 10.5, 6.2)
        line((15.2, 15.2), (20, 20))
    elif name == "user":
        circ(12, 8, 3.8)
        arc(12, 22, 8, 200, 340)
    elif name == "globe":
        circ(12, 12, 8.5)
        d.ellipse([P(8, 3.5), P(16, 20.5)], outline=255, width=lw)
        line((3.8, 12), (20.2, 12))
    elif name == "film":
        rrect(3.5, 5, 20.5, 19, 2.5)
        line((8, 5.5), (8, 18.5))
        line((16, 5.5), (16, 18.5))
        line((3.5, 12), (8, 12))
        line((16, 12), (20.5, 12))
    elif name == "hub":
        line((6, 17), (12, 6.5))
        line((12, 6.5), (18, 17))
        line((6, 17), (18, 17))
        circ(12, 6.5, 2.8, True)
        circ(6, 17, 2.8, True)
        circ(18, 17, 2.8, True)
    elif name == "sliders":
        line((4, 7), (20, 7))
        line((4, 12), (20, 12))
        line((4, 17), (20, 17))
        circ(9, 7, 2.3, True)
        circ(15.5, 12, 2.3, True)
        circ(7, 17, 2.3, True)
    elif name == "power":
        arc(12, 13, 7.5, -50 + 360, 230 + 360)
        arc(12, 13, 7.5, 310, 360 + 230)
        line((12, 3.5), (12, 11))
    elif name in ("arrow_l", "back"):
        line((19.5, 12), (5, 12))
        line((10.5, 6.5), (5, 12), (10.5, 17.5))
    elif name == "arrow_r":
        line((4.5, 12), (19, 12))
        line((13.5, 6.5), (19, 12), (13.5, 17.5))
    elif name == "chev_l":
        line((14.5, 6), (8.5, 12), (14.5, 18))
    elif name == "chev_r":
        line((9.5, 6), (15.5, 12), (9.5, 18))
    elif name == "chev_u":
        line((6, 14.5), (12, 8.5), (18, 14.5))
    elif name == "chev_d":
        line((6, 9.5), (12, 15.5), (18, 9.5))
    elif name == "check":
        line((5, 12.5), (10, 17.5), (19.5, 7))
    elif name == "plus":
        line((12, 5), (12, 19))
        line((5, 12), (19, 12))
    elif name == "close":
        line((6, 6), (18, 18))
        line((18, 6), (6, 18))
    elif name == "refresh":
        arc(12, 12, 7.5, 300, 360 + 220)
        poly((15.5, 2.8), (20.5, 6.5), (15.0, 9.6))
    elif name == "keyboard":
        rrect(2.5, 6, 21.5, 18, 2.5)
        for yy in (9.5, 12.5):
            for xx in (6, 9.3, 12.6, 15.9, 19.2 - 1.2):
                circ(xx, yy, 0.95, True)
        line((8, 15.3), (16, 15.3), w=round(1.5 * S))
    elif name == "mouse":
        rrect(6.5, 3, 17.5, 21, 5.5)
        line((12, 6.5), (12, 10))
    elif name == "volume":
        poly((4, 9), (8, 9), (13, 4.5), (13, 19.5), (8, 15), (4, 15))
        arc(13, 12, 4, -45, 45)
        arc(13, 12, 7.5, -50, 50)
    elif name == "monitor":
        rrect(2.5, 4, 21.5, 16.5, 2)
        line((12, 16.5), (12, 20))
        line((8, 20), (16, 20))
    elif name == "people":
        circ(9, 8.5, 3.3)
        arc(9, 21.5, 7, 205, 335)
        circ(16.5, 9, 2.7)
        arc(17, 20.5, 5.5, 225, 330)
    elif name == "pin":
        d.pieslice([P(5.5, 3), P(18.5, 16)], 140, 400, fill=255)
        poly((6.3, 12.5), (12, 21.5), (17.7, 12.5))
        circ(12, 9.5, 2.5, True)  # punched out below
    elif name == "clock":
        circ(12, 12, 8.5)
        line((12, 7), (12, 12), (15.5, 14))
    elif name == "download":
        line((12, 3.5), (12, 14.5))
        line((7.5, 10), (12, 14.5), (16.5, 10))
        line((4.5, 15.5), (4.5, 19.5), (19.5, 19.5), (19.5, 15.5))
    elif name == "eye":
        # an almond: two lids meeting at the corners, a solid pupil
        d.arc([P(1.5, 4.5), P(22.5, 26.5)], 207, 333, fill=255, width=lw)
        d.arc([P(1.5, -2.5), P(22.5, 19.5)], 27, 153, fill=255, width=lw)
        # at 16 px and under a smaller pupil keeps two pixels clear of the lids
        # (the atlas draws at 8 times the size, so S * 3 is the pixel size)
        circ(12, 12, 2.5 if S * 3 <= 16 else 3.4, True)
    elif name == "filter":
        poly((3.5, 5), (20.5, 5), (14, 12.5), (14, 19), (10, 21), (10, 12.5))
    elif name == "info":
        circ(12, 12, 8.5)
        line((12, 11), (12, 16.5))
        circ(12, 7.8, 1.25, True)
    elif name == "warn":
        d.polygon([P(12, 3.5), P(21, 19.5), P(3, 19.5)], outline=255, width=lw)
        line((12, 9.5), (12, 13.5))
        circ(12, 16.5, 1.2, True)
    elif name == "trophy":
        d.chord([P(7, -2), P(17, 14)], 0, 180, fill=255)
        arc(7, 8, 3, 90, 270)
        arc(17, 8, 3, 270, 450)
        line((12, 14), (12, 17))
        line((8, 19.5), (16, 19.5))
    elif name == "mark":
        # a jump landing in a flat ring: the launch dot, the arc over the top,
        # in front of the ring's far rim, down to the ring's centre
        mw = round(2.4 * S)
        rw = round(2.0 * S)
        g = round(1.3 * S)
        d.ellipse([P(11.0, 16.4), P(23.0, 21.6)], outline=255, width=rw)

        def curve(x0, x1):
            return [P(x / 4, 3.5 + 0.2949 * (x / 4 - 9.75) ** 2) for x in range(round(x0 * 4), round(x1 * 4) + 1)]
        d.line(curve(15.25, 17.0), fill=0, width=mw + 2 * g, joint="curve")
        d.line(curve(2.5, 17.0), fill=255, width=mw, joint="curve")
        circ(17.0, 19.0, 1.3, True)
        circ(2.5, 3.5 + 0.2949 * 7.25 ** 2, 1.8, True)
    elif name == "arc":
        pts = [(x / 4, 7 + 0.2 * (x / 4 - 12) ** 2) for x in range(16, 81)]
        d.line([P(*p) for p in pts], fill=255, width=lw, joint="curve")
        circ(20, 7 + 0.2 * 64, 2.4, True)
    elif name == "folder":
        d.polygon([P(3, 6), P(9.5, 6), P(11.5, 8.5), P(21, 8.5), P(21, 19), P(3, 19)], outline=255, width=lw)
    elif name == "disk":
        rrect(4, 4, 20, 20, 2.5)
        line((8, 4.5), (8, 9), (15, 9), (15, 4.5))
        circ(12, 14.5, 2.2, True)
    elif name == "lock":
        rrect(5, 10.5, 19, 20, 2, True)
        arc(12, 10.5, 4.5, 180, 360)
        line((7.5, 10.5), (7.5, 10.5))
        line((16.5, 10.5), (16.5, 10.5))
    elif name == "star":
        pts = []
        for i in range(10):
            a = math.radians(-90 + i * 36)
            r = 9 if i % 2 == 0 else 3.9
            pts.append((12 + r * math.cos(a), 12.5 + r * math.sin(a)))
        poly(*pts)
    elif name == "broadcast":
        circ(12, 12, 2.4, True)
        arc(12, 12, 6, 135, 225)
        arc(12, 12, 6, -45, 45)
        arc(12, 12, 9.5, 140, 220)
        arc(12, 12, 9.5, -40, 40)
    elif name == "dot":
        circ(12, 12, 4, True)
    elif name == "flag":
        line((5.5, 3.5), (5.5, 21))
        poly((6, 4), (19, 4), (15.5, 8.5), (19, 13), (6, 13))


# hand-set small rungs: 1 px strokes on whole pixels, a 4 px head 1 px clear of
# the shoulders, a 2 px arrow head. Coordinates in pixels of a px-pixel box
HINTED = ("user", "arrow_r", "arrow_l", "back", "play", "film")


def hinted(name, px, ss):
    big = Image.new("L", (px * ss, px * ss), 0)
    d = ImageDraw.Draw(big)
    c = px // 2
    m = (px - 12) // 2

    def L(pts, w):
        pp = [(x * ss, y * ss) for x, y in pts]
        d.line(pp, fill=255, width=w * ss, joint="curve")

    def R(x0, y0, x1, y1):
        d.rectangle([(x0 + m) * ss, (y0 + m) * ss, (x1 + 1 + m) * ss - 1, (y1 + 1 + m) * ss - 1], fill=255)

    if name == "play":
        # a 1 px outline, its upright on a whole column, the apex on a pixel centre
        L([(3.5 + m, 2.5 + m), (10.5 + m, 6.5 + m), (3.5 + m, 10.5 + m), (3.5 + m, 2.5 + m)], 1)
    elif name == "film":
        # the frame, the two uprights and the stubs between: 1 px on whole pixels
        R(1, 2, 10, 2)
        R(1, 10, 10, 10)
        R(1, 2, 1, 10)
        R(10, 2, 10, 10)
        R(3, 2, 3, 10)
        R(8, 2, 8, 10)
        R(1, 6, 3, 6)
        R(8, 6, 10, 6)
    elif name == "user":
        d.ellipse([(c - 2) * ss, (1 + m) * ss, (c + 2) * ss - 1, (5 + m) * ss - 1], outline=255, width=ss)
        d.arc([(c - 4.5) * ss, (6 + m) * ss, (c + 4.5) * ss, (15 + m) * ss], 200, 340, fill=255, width=ss)
    else:
        y = c - 0.5
        if name == "arrow_r":
            d.rectangle([(1 + m) * ss, (c - 1) * ss, (px - 2 - m) * ss - 1, c * ss - 1], fill=255)
            L([(px - 6.2 - m, y - 3.2), (px - 2.6 - m, y), (px - 6.2 - m, y + 3.2)], 2)
        else:
            d.rectangle([(2 + m) * ss, (c - 1) * ss, (px - 1 - m) * ss - 1, c * ss - 1], fill=255)
            L([(6.2 + m, y - 3.2), (2.6 + m, y), (6.2 + m, y + 3.2)], 2)
    return big.resize((px, px), Image.BOX)


def icons():
    sizes = sorted(set(max(10, round(s * k)) for s in (18, 24, 32) for k in (2 / 3, 5 / 6, 1, 10 / 9, 4 / 3, 1.5, 2)))
    merged = []
    for v in sizes:
        if merged and v <= merged[-1] * 1.04:
            continue
        merged.append(v)
    cols = 8
    rows = math.ceil(len(ICONS) / cols)
    names = []
    for px in merged:
        ss = 8
        S = px * ss / 24
        cell = px + 2
        atlas = Image.new("L", (cols * cell, rows * cell), 0)
        for i, nm in enumerate(ICONS):
            big = Image.new("L", (px * ss, px * ss), 0)
            icon(nm, ImageDraw.Draw(big), S)
            if nm == "pin":
                ImageDraw.Draw(big).ellipse([9.5 * S, 7 * S, 14.5 * S, 12 * S], fill=0)
            small = big.resize((px, px), Image.LANCZOS)
            if px <= 13 and nm in HINTED:
                small = hinted(nm, px, ss)
            atlas.paste(small, ((i % cols) * cell + 1, (i // cols) * cell + 1))
        white = Image.new("L", atlas.size, 255)
        names.append((px, save(Image.merge("RGBA", (white, white, white, atlas)), "ic/i%d.png" % px)))
    return merged, cols, rows


# ---------------------------------------------------------------- cursor

def pointer_layers(m, S, n, details=()):
    """a pointer from its silhouette mask m: a dark fill, a Bone line round it
    (2.2 units, centred on the edge), a 1-unit Void 60 % edge outside, a soft
    shadow; no colour"""
    def k(units):
        return max(3, int(round(units * S)) | 1)
    half = k(1.1)
    outer = m.filter(ImageFilter.MaxFilter(half))
    inner = m.filter(ImageFilter.MinFilter(half))
    edge = outer.filter(ImageFilter.MaxFilter(k(1.0)))
    img = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    sh = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    sh.putalpha(edge.point(lambda v: v * 120 // 255))
    sh = sh.transform(sh.size, Image.AFFINE, (1, 0, -1.2 * S, 0, 1, -1.6 * S)).filter(ImageFilter.GaussianBlur(1.4 * S))
    img.alpha_composite(sh)
    void = Image.new("RGBA", (n, n), (8, 7, 13, 255))
    void.putalpha(edge.point(lambda v: v * 153 // 255))
    img.alpha_composite(void)
    fill = Image.new("RGBA", (n, n), (14, 12, 22, 255))
    fill.putalpha(inner.point(lambda v: v * 235 // 255))
    img.alpha_composite(fill)
    line = ImageChops.subtract(outer, inner)
    dl = ImageDraw.Draw(line)
    for a, b in details:
        dl.line([(a[0] * S, a[1] * S), (b[0] * S, b[1] * S)], fill=255, width=int(round(1.6 * S)))
        for p in (a, b):
            r = 0.8 * S
            dl.ellipse([p[0] * S - r, p[1] * S - r, p[0] * S + r, p[1] * S + r], fill=255)
    bone = Image.new("RGBA", (n, n), (243, 238, 230, 255))
    bone.putalpha(line)
    img.alpha_composite(bone)
    return img


def cursor():
    outs = []
    for px in (32, 48, 64):
        ss = 8
        S = px * ss / 32
        n = px * ss
        m = Image.new("L", (n, n), 0)
        pts = [(3.5, 3), (3.5, 24), (8.8, 19.2), (12.6, 27.4), (16.0, 25.9), (12.4, 18.0), (19.6, 18.0)]
        ImageDraw.Draw(m).polygon([(x * S, y * S) for x, y in pts], fill=255)
        img = pointer_layers(m, S, n)
        outs.append(save(img.resize((px, px), Image.LANCZOS), "cursor%d.png" % px))
    return outs


def cursor_hot():
    """the pointer over something that acts: a hand drawn as the line icons
    are, the fingertip at (12, 2)"""
    outs = []
    for px in (32, 48, 64):
        ss = 8
        S = px * ss / 32
        n = px * ss
        m = Image.new("L", (n, n), 0)
        d = ImageDraw.Draw(m)

        def rr(x0, y0, x1, y1, r):
            d.rounded_rectangle([x0 * S, y0 * S, x1 * S, y1 * S], r * S, fill=255)

        rr(9.6, 2.2, 14.4, 17, 2.4)      # the pointing finger
        rr(14.0, 10.2, 18.4, 18, 2.2)    # three folded fingers
        rr(17.8, 11.4, 22.0, 19, 2.1)
        rr(21.4, 12.8, 25.2, 20, 1.9)
        rr(9.6, 14.5, 25.2, 26.5, 4.2)   # the palm
        d.polygon([(9.8 * S, 15.5 * S), (5.0 * S, 12.6 * S), (3.4 * S, 14.6 * S), (8.6 * S, 22.5 * S),
                   (11.5 * S, 22.5 * S)], fill=255)  # the thumb
        # the folded fingers' gaps as lines, ending above the palm
        img = pointer_layers(m, S, n, details=[((14.2, 11.6), (14.2, 15.4)), ((18.1, 12.8), (18.1, 16.2)),
                                               ((21.7, 14.2), (21.7, 17.2))])
        outs.append(save(img.resize((px, px), Image.LANCZOS), "cursorhot%d.png" % px))
    return outs

def white():
    return save(Image.new("RGBA", (512, 512), (255, 255, 255, 255)), "fx/white.png")


NUMERALS = ["01", "02", "03", "04", "05", "07"]


def numerals():
    """outline numerals behind the data screens' titles, one per scale"""
    from PIL import ImageFont
    sizes = []
    for k, tag in zip(SCALES, SCALE_TAGS):
        ss = 2
        f = ImageFont.truetype(os.path.join(BUILD, "fonts", "inst", "D.ttf"), round(220 * k * ss))
        sw = max(1, round(1.3 * k * ss))
        for nm in NUMERALS:
            l, t, r, b = f.getbbox(nm, stroke_width=sw)
            pad = 4 * ss
            w, h = r - l + 2 * pad, b - t + 2 * pad
            w += (-w) % ss
            h += (-h) % ss
            img = Image.new("L", (w, h), 0)
            ImageDraw.Draw(img).text((pad - l, pad - t), nm, font=f, fill=0, stroke_width=sw, stroke_fill=255)
            img = img.resize((w // ss, h // ss), Image.LANCZOS)
            save(white_alpha(np.asarray(img).astype(float) / 255), "num/%s_%s.png" % (nm, tag))
            sizes.append((w // ss, h // ss))
    return sizes


def figure():
    """a stand-in figure for clients without menu scenes: neutral parts, the
    shirt and the pants as separate shaded layers, and a rim light"""
    out = []
    for tag, hpx in (("s", 512), ("l", 1024)):
        ss = 3
        S = hpx * ss / 400.0
        W_, H_ = round(200 * S), round(400 * S)

        def layer():
            return Image.new("L", (W_, H_), 0)

        def cap(d, p0, p1, r):
            (x0, y0), (x1, y1) = p0, p1
            d.line([x0 * S, y0 * S, x1 * S, y1 * S], fill=255, width=round(2 * r * S))
            for x, y in (p0, p1):
                d.ellipse([(x - r) * S, (y - r) * S, (x + r) * S, (y + r) * S], fill=255)

        base, shirt, pants = layer(), layer(), layer()
        db, ds, dp = ImageDraw.Draw(base), ImageDraw.Draw(shirt), ImageDraw.Draw(pants)
        # head, neck, forearms, hands, boots
        db.ellipse([78 * S, 24 * S, 122 * S, 76 * S], fill=255)
        db.rectangle([92 * S, 70 * S, 108 * S, 90 * S], fill=255)
        cap(db, (46, 166), (40, 222), 9)
        cap(db, (155, 168), (162, 224), 9)
        db.ellipse([31 * S, 214 * S, 51 * S, 238 * S], fill=255)
        db.ellipse([151 * S, 216 * S, 171 * S, 240 * S], fill=255)
        db.rounded_rectangle([58 * S, 358 * S, 92 * S, 392 * S], 8 * S, fill=255)
        db.rounded_rectangle([110 * S, 358 * S, 146 * S, 392 * S], 8 * S, fill=255)
        # torso and upper arms
        ds.polygon([(56 * S, 92 * S), (144 * S, 92 * S), (132 * S, 196 * S), (68 * S, 196 * S)], fill=255)
        ds.rounded_rectangle([54 * S, 84 * S, 146 * S, 120 * S], 18 * S, fill=255)
        cap(ds, (60, 102), (47, 166), 12)
        cap(ds, (140, 102), (154, 168), 12)
        # hips and legs
        dp.rounded_rectangle([66 * S, 186 * S, 134 * S, 232 * S], 10 * S, fill=255)
        cap(dp, (84, 224), (78, 300), 15)
        cap(dp, (78, 300), (75, 364), 13)
        cap(dp, (116, 224), (124, 300), 15)
        cap(dp, (124, 300), (128, 364), 13)
        out_l = []
        union = np.zeros((H_, W_))
        for nm, m in (("base", base), ("shirt", shirt), ("pants", pants)):
            a = np.asarray(m).astype(float) / 255
            union = np.maximum(union, a)
            # soft forms: bright inside, darker toward the edges, lit from the upper left
            inner = np.asarray(m.filter(ImageFilter.GaussianBlur(9 * S))).astype(float) / 255
            yy, xx = np.mgrid[0:H_, 0:W_]
            light = 1.0 - 0.32 * (xx / W_) - 0.12 * (yy / H_)
            shade = np.clip((0.55 + 0.45 * inner) * light, 0, 1)
            if nm == "base":
                shade = shade * 0.42
                # a visor across the head
                vis = ((xx - 106 * S) / (17 * S)) ** 2 + ((yy - 49 * S) / (5.5 * S)) ** 2 < 1
                shade = np.where(vis, 0.78 - 0.25 * (xx - 89 * S) / (34 * S), shade)
            rgb = np.clip(np.round(shade * 255), 0, 255).astype(np.uint8)
            img = Image.fromarray(np.dstack([rgb, rgb, rgb, np.clip(np.round(a * 255), 0, 255).astype(np.uint8)]),
                                  "RGBA").resize((W_ // ss, H_ // ss), Image.LANCZOS)
            out_l.append(save(img, "fig/%s_%s.png" % (nm, tag)))
        # the rim: the union's right edges
        um = Image.fromarray(np.round(union * 255).astype(np.uint8))
        shifted = um.transform(um.size, Image.AFFINE, (1, 0, 3.5 * S, 0, 1, 1.5 * S))
        rim = np.clip(np.asarray(um).astype(float) - np.asarray(shifted).astype(float), 0, 255) / 255
        rim = np.asarray(Image.fromarray(np.round(rim * 255).astype(np.uint8)).filter(
            ImageFilter.GaussianBlur(0.8 * S))).astype(float) / 255
        out_l.append(save(white_alpha(rim).resize((W_ // ss, H_ // ss), Image.LANCZOS), "fig/rim_%s.png" % tag))
        out.append(out_l)
    return out


# ---------------------------------------------------------------- qc table

def write_qc(icon_sizes, icon_cols, icon_rows, num_sizes=()):
    lines = ["// artdata.qc -- generated by tools/art.py; do not edit\n"]
    lines.append("#define\tRADII_COUNT\t%d\n" % len(RADII))
    lines.append("float\tradii[%d] = {%s};\n" % (len(RADII), ", ".join(str(r) for r in RADII)))
    lines.append("#define\tICON_SIZES\t%d\n#define\tICON_COLS\t%d\n#define\tICON_ROWS\t%d\n" % (
        len(icon_sizes), icon_cols, icon_rows))
    lines.append("float\ticon_px[%d] = {%s};\n" % (len(icon_sizes), ", ".join(str(v) for v in icon_sizes)))
    for i, nm in enumerate(ICONS):
        lines.append("#define\tIC_%s\t%d\n" % (nm.upper(), i))
    lines.append("string\tscale_tag[4] = {%s};\n" % ", ".join('"%s"' % t for t in SCALE_TAGS))
    lines.append("float\tscale_k[4] = {%s};\n" % ", ".join("%g" % k for k in SCALES))
    if num_sizes:
        lines.append("#define\tNUM_COUNT\t%d\n" % len(NUMERALS))
        lines.append("string\tnum_name[%d] = {%s};\n" % (len(NUMERALS), ", ".join('"%s"' % n for n in NUMERALS)))
        lines.append("float\tnum_w[%d] = {%s};\n" % (len(num_sizes), ", ".join(str(s[0]) for s in num_sizes)))
        lines.append("float\tnum_h[%d] = {%s};\n" % (len(num_sizes), ", ".join(str(s[1]) for s in num_sizes)))
    path = os.path.join(BUILD, "qc", "artdata.qc")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", newline="\n") as f:
        f.write("".join(lines))


if __name__ == "__main__":
    print(base(), orb(), grain(), vignette())
    print(plan(), arcs())
    discs()
    print(shadow())
    glow()
    ramps()
    print(ring())
    isz, ic, ir = icons()
    print("icons", isz)
    print(cursor(), cursor_hot())
    print(white())
    nsz = numerals()
    print(figure())
    write_qc(isz, ic, ir, nsz)
