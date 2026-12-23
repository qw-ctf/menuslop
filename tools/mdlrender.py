"""A small software renderer for Quake .mdl models, for the mock-ups only.

render(pak, "progs/player.mdl", frame, top, bottom, yaw, height_px) -> RGBA image
"""
import math
import struct

import numpy as np
from PIL import Image


def pak_file(pak, name):
    with open(pak, "rb") as f:
        data = f.read()
    dirofs, dirlen = struct.unpack_from("<ii", data, 4)
    for i in range(dirlen // 64):
        n, ofs, ln = struct.unpack_from("<56sii", data, dirofs + i * 64)
        if n.split(b"\0")[0].decode() == name:
            return data[ofs:ofs + ln]
    raise KeyError(name)


def load_mdl(b):
    (ident, ver) = struct.unpack_from("<4si", b, 0)
    scale = struct.unpack_from("<3f", b, 8)
    trans = struct.unpack_from("<3f", b, 20)
    (numskins, sw, sh, numverts, numtris, numframes) = struct.unpack_from("<6i", b, 48)
    p = 84
    skins = []
    for _ in range(numskins):
        (group,) = struct.unpack_from("<i", b, p)
        p += 4
        if group == 0:
            skins.append(np.frombuffer(b, np.uint8, sw * sh, p).reshape(sh, sw))
            p += sw * sh
        else:
            (nb,) = struct.unpack_from("<i", b, p)
            p += 4 + 4 * nb
            skins.append(np.frombuffer(b, np.uint8, sw * sh, p).reshape(sh, sw))
            p += sw * sh * nb
    st = np.frombuffer(b, np.int32, numverts * 3, p).reshape(numverts, 3)
    p += numverts * 12
    tris = np.frombuffer(b, np.int32, numtris * 4, p).reshape(numtris, 4)
    p += numtris * 16
    frames = []
    for _ in range(numframes):
        (ftype,) = struct.unpack_from("<i", b, p)
        p += 4
        if ftype == 0:
            p += 8
            name = b[p:p + 16].split(b"\0")[0].decode()
            p += 16
            v = np.frombuffer(b, np.uint8, numverts * 4, p).reshape(numverts, 4)
            p += numverts * 4
            frames.append((name, v))
        else:
            (nb,) = struct.unpack_from("<i", b, p)
            p += 4 + 8 + 4 * nb
            for _ in range(nb):
                p += 8
                name = b[p:p + 16].split(b"\0")[0].decode()
                p += 16
                v = np.frombuffer(b, np.uint8, numverts * 4, p).reshape(numverts, 4)
                p += numverts * 4
                frames.append((name, v))
    return dict(scale=np.array(scale), trans=np.array(trans), skins=skins, sw=sw, sh=sh, st=st, tris=tris,
                frames=frames)


def render(pak, name, frame, top, bottom, yaw, height_px, pitch=8.0, key=(0.55, -0.35, 0.75)):
    mdl = load_mdl(pak_file(pak, name))
    pal = np.frombuffer(pak_file(pak, "gfx/palette.lmp"), np.uint8).reshape(256, 3).astype(float)
    # player colour translation (top 16..31, bottom 96..111)
    tr = np.arange(256)
    for i in range(16):
        tr[16 + i] = top * 16 + (i if top < 8 else 15 - i)
        tr[96 + i] = bottom * 16 + (i if bottom < 8 else 15 - i)
    skin = tr[mdl["skins"][0]]
    fname, v = mdl["frames"][frame]
    pos = v[:, :3].astype(float) * mdl["scale"] + mdl["trans"]
    a = math.radians(yaw)
    ca, sa = math.cos(a), math.sin(a)
    x = pos[:, 0] * ca - pos[:, 1] * sa
    y = pos[:, 0] * sa + pos[:, 1] * ca
    z = pos[:, 2]
    pr = math.radians(pitch)
    # camera looks along +x (model forward faces the camera at yaw 180), up z
    depth = x * math.cos(pr) + z * math.sin(pr)
    sy = -x * math.sin(pr) + z * math.cos(pr)
    sx = y
    zmin, zmax = sy.min(), sy.max()
    s = height_px / (zmax - zmin) * 0.92
    W = int((sx.max() - sx.min()) * s + 40)
    H = int(height_px)
    px = (sx - sx.min()) * s + 20
    py = (zmax - sy) * s + height_px * 0.04
    zb = np.full((H, W), -1e9)
    col = np.zeros((H, W, 3))
    alpha = np.zeros((H, W))
    st, sw, sh = mdl["st"], mdl["sw"], mdl["sh"]
    kx, ky, kz = key
    kl = math.sqrt(kx * kx + ky * ky + kz * kz)
    for t in mdl["tris"]:
        front, i0, i1, i2 = t
        idx = [i0, i1, i2]
        P = np.array([[px[i], py[i]] for i in idx])
        Z = np.array([depth[i] for i in idx])
        # world-space normal for light
        A = np.array([[x[i], y[i], z[i]] for i in idx])
        n = np.cross(A[1] - A[0], A[2] - A[0])
        nl = np.linalg.norm(n) + 1e-9
        n /= nl
        lam = max(0.0, -(n[0] * kx + n[1] * ky + n[2] * kz) / kl)
        rim = max(0.0, n[1] * 0.9) ** 2
        S = []
        for k, i in enumerate(idx):
            s_, t_ = st[i, 1], st[i, 2]
            if not front and st[i, 0]:
                s_ += sw // 2
            S.append((s_ + 0.5, t_ + 0.5))
        S = np.array(S, float)
        x0, y0 = np.floor(P.min(0)).astype(int)
        x1, y1 = np.ceil(P.max(0)).astype(int)
        x0, y0 = max(x0, 0), max(y0, 0)
        x1, y1 = min(x1, W - 1), min(y1, H - 1)
        if x1 < x0 or y1 < y0:
            continue
        gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        d = (P[1, 1] - P[2, 1]) * (P[0, 0] - P[2, 0]) + (P[2, 0] - P[1, 0]) * (P[0, 1] - P[2, 1])
        if abs(d) < 1e-9:
            continue
        w0 = ((P[1, 1] - P[2, 1]) * (gx - P[2, 0]) + (P[2, 0] - P[1, 0]) * (gy - P[2, 1])) / d
        w1 = ((P[2, 1] - P[0, 1]) * (gx - P[2, 0]) + (P[0, 0] - P[2, 0]) * (gy - P[2, 1])) / d
        w2 = 1 - w0 - w1
        inside = (w0 >= -1e-6) & (w1 >= -1e-6) & (w2 >= -1e-6)
        if not inside.any():
            continue
        zz = w0 * Z[0] + w1 * Z[1] + w2 * Z[2]
        sub = zb[y0:y1 + 1, x0:x1 + 1]
        m = inside & (zz > sub)
        if not m.any():
            continue
        u = (w0 * S[0, 0] + w1 * S[1, 0] + w2 * S[2, 0]).astype(int) % sw
        vv = (w0 * S[0, 1] + w1 * S[1, 1] + w2 * S[2, 1]).astype(int) % sh
        ci = skin[vv, u]
        c = pal[ci]
        light = 0.30 + 0.85 * lam
        lit = c * light + np.array([90, 200, 255]) * rim * 0.25
        lit = np.where((ci >= 224)[..., None], c, lit)
        sub[m] = zz[m]
        col[y0:y1 + 1, x0:x1 + 1][m] = lit[m]
        alpha[y0:y1 + 1, x0:x1 + 1][m] = 1
    img = np.dstack([np.clip(col, 0, 255), alpha * 255]).astype(np.uint8)
    im = Image.fromarray(img, "RGBA")
    return im, fname
