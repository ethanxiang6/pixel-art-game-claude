"""Cinematic parallax backdrops: five depth layers plus a foreground frame per region, at 960x540.

Depth is sold the way the references do it: every layer fades into the region's haze colour toward
its base, far layers are pale and low-contrast, near layers are dark and saturated, and a nearly
black foreground layer frames the shot.
"""
import math
import random

import numpy as np
from PIL import Image, ImageDraw

from px import C, mix, save

BW, BH = 960, 540
X = np.arange(BW, dtype=float)
Y = np.arange(BH, dtype=float)[:, None]


def rgb(c):
    return np.array(c[:3], dtype=float)


def tri(period, phase):
    u = (X / period + phase) % 1.0
    return 1.0 - np.abs(u * 2.0 - 1.0)


def peaks(rnd, base, spec, sharp=1.3):
    """Jagged seamless ridge. spec: (period in px dividing 960, amplitude)."""
    y = np.full(BW, float(base))
    for period, amp in spec:
        y -= amp * tri(period, rnd.random()) ** sharp
    return y


def rolls(rnd, base, spec):
    """Soft seamless ridge. spec: (cycles across the image, amplitude)."""
    y = np.full(BW, float(base))
    for k, amp in spec:
        y += amp * np.sin(2 * math.pi * k * X / BW + rnd.uniform(0, 2 * math.pi))
    return y


def grit(rnd, ys, amt):
    for k in (37, 61, 97):
        ys = ys + amt * np.sin(2 * math.pi * k * X / BW + rnd.uniform(0, 6.28))
    return ys


def smooth(ys, n):
    k = np.ones(n) / n
    return np.convolve(np.concatenate([ys[-n:], ys, ys[:n]]), k, mode="same")[n:-n]


def paint(mask, top, bottom, y0, depth):
    """Colour a boolean mask with a vertical gradient (top at y0, bottom at y0 + depth)."""
    t = np.clip((Y - y0) / depth, 0.0, 1.0)[..., None]
    col = (1.0 - t) * rgb(top) + t * rgb(bottom)
    out = np.zeros((BH, BW, 4), np.uint8)
    out[..., :3] = np.broadcast_to(col, (BH, BW, 3)).astype(np.uint8)
    out[..., 3] = mask.astype(np.uint8) * 255
    return Image.fromarray(out, "RGBA")


def shapes(fn):
    """Boolean mask from ImageDraw calls; fn(draw, dx) is called three times so shapes wrap seamlessly."""
    im = Image.new("L", (BW, BH), 0)
    d = ImageDraw.Draw(im)
    for dx in (0, -BW, BW):
        fn(d, dx)
    return np.asarray(im) > 0


def mountain(ys, col, haze, depth, lit=0.22, shade=0.2, snow_line=None, snow=C("f4f8ff"), k=0.9):
    """Faceted mountain range lit from the left, with optional snow caps, fading into haze."""
    mask = (Y - ys[None, :]) >= 0
    soft = smooth(ys, 25)  # shade from a smoothed ridge so faces are broad, not per-pixel streaks
    rel = np.maximum(Y - soft[None, :], 0.0)
    slope1 = np.gradient(soft)
    slope = slope1[((X[None, :] + rel * 0.55).astype(int)) % BW]
    face = np.clip(1.0 - rel / 90.0, 0.0, 1.0)[..., None]
    base = rgb(col)
    lit_face = (slope < 0)[..., None]
    tone = np.where(lit_face, base + (255 - base) * lit, base * (1.0 - shade))
    color = base + (tone - base) * face
    if snow_line is not None:
        jag = 4.0 * np.sin(X * 0.19) + 3.0 * np.sin(X * 0.071)
        cap = (soft[None, :] < snow_line) & (rel < (snow_line - soft[None, :]) * 0.55 + jag[None, :])
        snow_tone = np.where(lit_face, rgb(snow), rgb(mix(snow, col, 0.35)))
        color = np.where(cap[..., None], snow_tone, color)
    t = (np.clip(rel / depth, 0.0, 1.0) * k)[..., None]
    color = color * (1.0 - t) + rgb(haze) * t
    out = np.zeros((BH, BW, 4), np.uint8)
    out[..., :3] = np.clip(color, 0, 255).astype(np.uint8)
    out[..., 3] = mask.astype(np.uint8) * 255
    return Image.fromarray(out, "RGBA")


def over(*layers):
    im = Image.new("RGBA", (BW, BH))
    for l in layers:
        im.alpha_composite(l)
    return im


def castle(im, cx, by, col, scale=1.0, windows=True, ruined=False):
    """A many-towered keep. Drawn flat in `col` with a lit left edge so it reads as a distant silhouette."""
    d = ImageDraw.Draw(im)
    lit = mix(col, C("ffffff"), 0.22)
    dark = mix(col, C("10142a"), 0.25)
    roof = mix(col, C("2a3a78"), 0.35)
    s = scale
    towers = [(-62, 46, 16), (-40, 78, 18), (-16, 118, 22), (10, 150, 20), (34, 92, 20), (58, 60, 16), (-84, 30, 14), (78, 38, 14)]
    rnd = random.Random(int(cx) * 7 + int(by))
    d.rectangle([cx - 92 * s, by - 26 * s, cx + 96 * s, by + 60], fill=col)
    for x in range(int(cx - 92 * s), int(cx + 96 * s), max(3, int(6 * s))):
        d.rectangle([x, by - 30 * s, x + max(1, int(2 * s)), by - 26 * s], fill=col)
    for (ox, hgt, wd) in towers:
        if ruined and rnd.random() < 0.35:
            hgt *= rnd.uniform(0.45, 0.7)
        x0, top, w = cx + ox * s, by - hgt * s, wd * s
        d.rectangle([x0, top, x0 + w, by + 60], fill=col)
        d.rectangle([x0, top, x0 + max(1, w * 0.22), by + 60], fill=lit)
        d.rectangle([x0 + w * 0.8, top, x0 + w, by + 60], fill=dark)
        if ruined:
            d.polygon([(x0, top), (x0 + w * 0.4, top - 6 * s), (x0 + w, top + 3 * s)], fill=col)
        else:
            d.polygon([(x0 - 2 * s, top), (x0 + w + 2 * s, top), (x0 + w / 2, top - w * 1.5)], fill=roof)
            d.line([(x0 + w / 2, top - w * 1.5), (x0 + w / 2, top - w * 1.5 - 7 * s)], fill=dark)
            d.rectangle([x0 + w / 2, top - w * 1.5 - 7 * s, x0 + w / 2 + 5 * s, top - w * 1.5 - 4 * s], fill=mix(col, C("c8323c"), 0.5))
        if windows:
            for wy in range(int(top + 8 * s), int(by), max(6, int(14 * s))):
                if rnd.random() < 0.6:
                    d.rectangle([x0 + w * 0.45, wy, x0 + w * 0.45 + max(1, int(1.6 * s)), wy + max(1, int(3 * s))], fill=C("ffe9a8") if rnd.random() < 0.7 else dark)
    d.rectangle([cx - 8 * s, by + 4 * s, cx + 8 * s, by + 60], fill=dark)


def round_trees(d, dx, ys, rnd_seed, step, rmin, rmax, lift=0.6, shrink=0.0, off=(0, 0)):
    rnd = random.Random(rnd_seed)
    for x in range(0, BW, step):
        r = rnd.uniform(rmin, rmax)
        xx = x + rnd.randint(-step // 3, step // 3)
        y = ys[xx % BW] - r * lift
        rr = r * (1.0 - shrink)
        d.ellipse([xx + dx + off[0] - rr, y + off[1] - rr * 1.15, xx + dx + off[0] + rr, y + off[1] + rr * 0.9], fill=255)


def conifers(d, dx, ys, rnd_seed, step, hmin, hmax, light=False):
    rnd = random.Random(rnd_seed)
    for x in range(0, BW, step):
        hgt = rnd.uniform(hmin, hmax)
        xx = x + rnd.randint(-step // 3, step // 3)
        y = ys[xx % BW] + 4
        w = hgt * 0.28
        for i in range(3):
            ty = y - hgt * (0.25 + 0.25 * i)
            ww = w * (1.0 - i * 0.25)
            if light:
                d.polygon([(xx + dx - ww, ty), (xx + dx, ty), (xx + dx, ty - hgt * 0.42)], fill=255)
            else:
                d.polygon([(xx + dx - ww, ty), (xx + dx + ww, ty), (xx + dx, ty - hgt * 0.42)], fill=255)
        if not light:
            d.rectangle([xx + dx - 1, y - hgt * 0.25, xx + dx + 1, y], fill=255)


def forest(ys, seed, dark, lite, haze, depth, kind="round", step=14, size=(9, 17), k=0.8):
    """A wooded ridge: base silhouette plus a lit highlight pass on the upper-left of every crown."""
    y0 = float(ys.min()) - size[1] * 1.6
    if kind == "round":
        base = shapes(lambda d, dx: round_trees(d, dx, ys, seed, step, size[0], size[1])) | (Y >= ys[None, :])
        hi = shapes(lambda d, dx: round_trees(d, dx, ys, seed, step, size[0], size[1], shrink=0.45, off=(-size[0] * 0.3, -size[0] * 0.45)))
    else:
        base = shapes(lambda d, dx: conifers(d, dx, ys, seed, step, size[0], size[1])) | (Y >= ys[None, :])
        hi = shapes(lambda d, dx: conifers(d, dx, ys, seed, step, size[0], size[1], light=True))
    a = paint(base, dark, mix(dark, haze, k), y0, depth)
    b = paint(hi & base, lite, mix(lite, haze, k), y0, depth * 0.8)
    return over(a, b)


def trunks(seed, n, wmin, wmax, col, lite, haze, k, lean=0.0, canopy_y=None, canopy_col=None):
    """Tall trunks running off the top of the frame, with a canopy mass overhead."""
    rnd = random.Random(seed)
    specs = [(int((i + rnd.uniform(0.15, 0.85)) * BW / n), rnd.uniform(wmin, wmax), rnd.uniform(-lean, lean)) for i in range(n)]

    def draw(d, dx, edge):
        for x, w, ln in specs:
            if edge:
                d.polygon([(x + dx - w, BH), (x + dx - w * 0.45, BH), (x + dx - w * 0.3 + ln, 0), (x + dx - w * 0.7 + ln, 0)], fill=255)
            else:
                d.polygon([(x + dx - w, BH), (x + dx + w, BH), (x + dx + w * 0.7 + ln, 0), (x + dx - w * 0.7 + ln, 0)], fill=255)
                d.polygon([(x + dx - w * 1.8, BH), (x + dx + w * 1.8, BH), (x + dx + w, BH - 46), (x + dx - w, BH - 46)], fill=255)

    base = shapes(lambda d, dx: draw(d, dx, False))
    edge = shapes(lambda d, dx: draw(d, dx, True))
    layers = [paint(base, mix(col, haze, k * 0.5), mix(col, haze, k), 0, BH), paint(edge & base, mix(lite, haze, k * 0.5), mix(lite, haze, k), 0, BH)]
    if canopy_y is not None:
        cy = rolls(rnd, canopy_y, [(2, 16), (5, 10), (11, 5)])
        blobs = shapes(lambda d, dx: round_trees(d, dx, cy, seed + 1, 18, 12, 24, lift=-0.2))
        layers.append(paint(blobs | (Y <= cy[None, :]), canopy_col, mix(canopy_col, haze, k), 0, canopy_y + 40))
    return over(*layers)


def fields(im, ys, rnd, cols, haze):
    """Patchwork farmland, a hamlet and a river laid over a hill layer (only where it is already opaque)."""
    a = np.asarray(im).copy()
    op = a[..., 3] > 0
    x = 0
    while x < BW:
        w = rnd.randint(26, 70)
        if rnd.random() < 0.6:
            c = rgb(rnd.choice(cols))
            top = rnd.randint(6, 22)
            hgt = rnd.randint(8, 20)
            for xx in range(x, min(BW, x + w)):
                y0 = int(ys[xx]) + top + int((xx - x) * 0.12)
                seg = slice(max(0, y0), min(BH, y0 + hgt))
                t = np.clip((np.arange(seg.start, seg.stop) - ys[xx]) / 150.0, 0, 1)[:, None] * 0.7
                stripe = 0.92 if (xx // 3) % 2 == 0 else 1.0
                col = c * stripe * (1 - t) + rgb(haze) * t
                m = op[seg, xx]
                a[seg, xx, :3] = np.where(m[:, None], col, a[seg, xx, :3])
        x += w + rnd.randint(4, 18)
    out = Image.fromarray(a, "RGBA")
    d = ImageDraw.Draw(out)
    for hx in (rnd.randint(120, 300), rnd.randint(560, 820)):
        for i in range(rnd.randint(5, 9)):
            x0 = hx + rnd.randint(-34, 34)
            y0 = int(ys[x0 % BW]) + rnd.randint(4, 14)
            d.rectangle([x0, y0, x0 + 6, y0 + 4], fill=mix(C("efe4c8"), haze, 0.35))
            d.polygon([(x0 - 1, y0), (x0 + 7, y0), (x0 + 3, y0 - 4)], fill=mix(C("b8503a"), haze, 0.35))
        d.rectangle([hx, int(ys[hx % BW]) - 6, hx + 2, int(ys[hx % BW]) + 6], fill=mix(C("d8d0c0"), haze, 0.3))
        d.polygon([(hx - 1, int(ys[hx % BW]) - 6), (hx + 3, int(ys[hx % BW]) - 6), (hx + 1, int(ys[hx % BW]) - 13)], fill=mix(C("5a6a9a"), haze, 0.3))
    px = rnd.randint(380, 520)
    pts = [(px + 40 * math.sin(i * 0.5) + i * 3, ys[px % BW] + 6 + i * 9) for i in range(22)]
    for i in range(len(pts) - 1):
        d.line([pts[i], pts[i + 1]], fill=mix(C("9fd8f0"), haze, 0.25), width=2 + i // 5)
    return out


def near_trees(seed, pal, base_y, tint, haze, n=7, tall=(150, 250), spread=(46, 74), sparse=False):
    """Big foreground-ish trees: dark trunks with shaded crowns, standing on a bushy bank."""
    rnd = random.Random(seed)
    im = Image.new("RGBA", (BW, BH))
    ys = rolls(rnd, base_y, [(1, 10), (3, 7), (7, 3)])
    bank = shapes(lambda d, dx: round_trees(d, dx, ys, seed + 3, 16, 10, 20, lift=0.3)) | (Y >= ys[None, :])
    leaf = [mix(C(h), tint, 0.5) for h in pal["leaf"]]
    trunk = mix(pal["trunk"][0], tint, 0.4)
    d = ImageDraw.Draw(im)
    for i in range(n):
        r2 = random.Random(seed * 31 + i)
        cx = int((i + r2.uniform(0.2, 0.8)) * BW / n)
        hgt = r2.randint(*tall)
        w = r2.randint(9, 15)
        rx = r2.randint(*spread)
        ry = rx * 0.72
        top = base_y - hgt
        crowns = [(0, top + ry, rx, ry)]
        if not sparse:
            crowns += [(-rx * 0.75, top + ry * 1.7, rx * 0.6, ry * 0.6), (rx * 0.8, top + ry * 1.5, rx * 0.55, ry * 0.55)]
        blobs = []
        for (ox, cy, crx, cry) in crowns:
            for _ in range(7 if sparse else 22):
                a = r2.uniform(0, 2 * math.pi); t = r2.uniform(0, 1) ** 0.55
                blobs.append((ox + math.cos(a) * crx * t, cy + math.sin(a) * cry * t, r2.uniform(0.26, 0.42) * crx * (0.45 if sparse else 1.0)))
        for dx in (0, -BW, BW):
            x = cx + dx
            d.polygon([(x - w, BH), (x + w, BH), (x + w * 0.45, top + ry), (x - w * 0.45, top + ry)], fill=trunk)
            d.line([(x - w * 0.45, top + ry), (x - w, BH)], fill=mix(trunk, C(pal["leaf"][2]), 0.25), width=2)
            for (ox, cy, crx, cry) in crowns[1:] or [(-rx * 0.7, top + ry * 1.6, 0, 0), (rx * 0.7, top + ry * 1.3, 0, 0)]:
                d.line([(x, cy + ry * 1.1), (x + ox, cy)], fill=trunk, width=5)
            for k, (sx, sy, shr) in enumerate([(0, 0, 0), (-2, -3, 0.22), (-4, -7, 0.5), (-6, -10, 0.74)]):
                for (bx, by, r) in blobs:
                    rr = r * (1 - shr)
                    if rr >= 1.5:
                        d.ellipse([x + bx + sx - rr, by + sy - rr, x + bx + sx + rr, by + sy + rr], fill=leaf[k])
    return over(im, paint(bank, mix(C(pal["leaf"][0]), tint, 0.55), mix(mix(C(pal["leaf"][0]), tint, 0.55), haze, 0.45), base_y - 30, 150))


def front(seed, pal, kind):
    """Near-black framing silhouettes: undergrowth along the bottom and branches hanging from above.
    Everything is planned first and then stamped three times so the layer tiles without a seam."""
    rnd = random.Random(seed)
    ink = mix(C(pal["leaf"][0]), C("06080e"), 0.72)
    rim = mix(C(pal["leaf"][1]), C("06080e"), 0.45)
    clumps = [(rnd.randint(0, BW), rnd.randint(70, 150)) for _ in range(5)]
    ops = []  # (kind, args...) in canvas coordinates
    for x in range(0, BW, 3):
        near = max(max(0.0, 1.0 - min(abs(x - cx), BW - abs(x - cx)) / cw) for cx, cw in clumps)
        hgt = 5 + 44 * near ** 1.5 + rnd.randint(0, 7)
        lean = rnd.randint(-5, 5)
        roll = rnd.random()
        if kind == "reeds" and roll < 0.3 * near:
            ops.append(("line", [(x, BH), (x + lean, BH - hgt * 1.5)], ink, 1))
            ops.append(("rect", [x + lean - 1, BH - hgt * 1.5 - 7, x + lean + 1, BH - hgt * 1.5], ink))
        elif kind == "ferns" and roll < 0.25 * near:
            for s in (-1, 1):
                ops.append(("poly", [(x, BH), (x + s * 26, BH - hgt * 0.9), (x + s * 12, BH - hgt * 0.3)], ink))
                ops.append(("line", [(x, BH), (x + s * 26, BH - hgt * 0.9)], rim, 1))
        else:
            ops.append(("poly", [(x - 1, BH), (x + 2, BH), (x + lean, BH - hgt)], ink))
    for cx, cw in clumps[:3]:
        for _ in range(7):
            bx, by, r = cx + rnd.randint(-cw // 2, cw // 2), BH - rnd.randint(0, 26), rnd.randint(8, 18)
            ops.append(("oval", [bx - r, by - r, bx + r, by + r], ink))
    for bx0, s in ((rnd.randint(40, 200), 1), (rnd.randint(560, 800), -1)) if kind == "ferns" else ():
        length = rnd.randint(150, 240)
        pts = [(bx0 + s * i * length / 8, -6 + 34 * math.sin(i / 8 * 1.9) + i * 3) for i in range(9)]
        ops.append(("line", pts, ink, 3))
        for (px, py) in pts[2:]:
            for _ in range(13 if kind != "reeds" else 3):
                lx, ly, r = px + rnd.randint(-24, 24), py + rnd.randint(-8, 30), rnd.randint(3, 8)
                ops.append(("oval", [lx - r, ly - r * 0.7, lx + r, ly + r * 0.7], ink))
                if rnd.random() < 0.4:
                    ops.append(("arc", [lx - r, ly - r * 0.7, lx + r, ly + r * 0.7], rim))
        if kind == "ferns":
            for (px, py) in pts[3::2]:
                ops.append(("line", [(px, py), (px + rnd.randint(-4, 4), py + rnd.randint(40, 110))], ink, 1))
    im = Image.new("RGBA", (BW, BH))
    d = ImageDraw.Draw(im)
    for dx in (0, -BW, BW):
        for op in ops:
            if op[0] == "line":
                d.line([(x + dx, y) for x, y in op[1]], fill=op[2], width=op[3])
            elif op[0] == "poly":
                d.polygon([(x + dx, y) for x, y in op[1]], fill=op[2])
            else:
                b = [op[1][0] + dx, op[1][1], op[1][2] + dx, op[1][3]]
                if op[0] == "rect":
                    d.rectangle(b, fill=op[2])
                elif op[0] == "oval":
                    d.ellipse(b, fill=op[2])
                else:
                    d.arc(b, 200, 300, fill=op[2])
    return im


# ------------------------------------------------------------------ regions

def region(name, pal):
    rnd = random.Random("cine" + name)
    far, mid, near, haze = C(pal["far"]), C(pal["mid"]), C(pal["near"]), C(pal["haze"])
    L = [None] * 5
    if name == "meadow":
        L[0] = mountain(grit(rnd, peaks(rnd, 300, [(960, 60), (320, 46), (120, 18)]), 1.2), mix(far, haze, 0.55), haze, 150, lit=0.3, snow_line=250)
        m = mountain(grit(rnd, peaks(rnd, 330, [(960, 150), (480, 90), (160, 40), (64, 12)], 1.5), 1.6), far, haze, 230, snow_line=210)
        castle(m, 610, 300, mix(far, C("38406a"), 0.4), 0.95)
        L[1] = m
        ys = rolls(rnd, 356, [(1, 16), (2, 10), (5, 5)])
        hills = paint(Y >= ys[None, :], mix(mid, haze, 0.35), mix(mid, haze, 0.8), 330, 150)
        copse = shapes(lambda d, dx: round_trees(d, dx, ys + 5, 5, 9, 4, 8)) & (tri(480, rnd.random()) < 0.4)[None, :]
        L[2] = over(fields(hills, ys, rnd, [C("b8cc6a"), C("8fb85a"), C("d8c878"), C("6fa860")], haze),
                    paint(copse, mix(mid, C("2f6a44"), 0.45), mix(mid, haze, 0.5), 330, 90))
        L[3] = forest(rolls(rnd, 392, [(1, 14), (3, 9), (6, 4)]), 9, mix(near, C("1a3a2a"), 0.2), mix(mid, C("a8e070"), 0.25), mix(haze, mid, 0.4), 170, step=17, size=(12, 22), k=0.6)
        L[4] = near_trees(21, pal, 430, near, mix(haze, near, 0.5), n=3)
        fr = front(31, pal, "grass")
    elif name == "wood":
        glow = C("eef5a8")
        L[0] = trunks(1, 13, 10, 20, mix(far, C("5a8a48"), 0.35), mix(far, glow, 0.5), glow, 0.75, canopy_y=96, canopy_col=mix(C(pal["leaf"][2]), glow, 0.5))
        L[1] = trunks(2, 9, 16, 30, mix(C(pal["leaf"][1]), far, 0.35), mix(far, glow, 0.3), glow, 0.55, lean=6, canopy_y=70, canopy_col=mix(C(pal["leaf"][1]), glow, 0.3))
        ys = rolls(rnd, 372, [(1, 14), (3, 8), (7, 4)])
        ruin = Image.new("RGBA", (BW, BH)); d = ImageDraw.Draw(ruin); rc = mix(C("8a9a80"), glow, 0.45)
        d.pieslice([330, 236, 412, 318], 180, 360, fill=rc); d.pieslice([350, 256, 392, 298], 180, 360, fill=(0, 0, 0, 0))
        d.rectangle([330, 277, 350, 400], fill=rc); d.rectangle([392, 277, 412, 360], fill=rc)
        L[2] = over(ruin, forest(ys, 4, mix(C(pal["leaf"][1]), far, 0.25), mix(C(pal["leaf"][3]), far, 0.3), glow, 150, step=13, size=(9, 17), k=0.6))
        L[3] = over(trunks(3, 6, 22, 38, mix(pal["trunk"][1], C(pal["leaf"][0]), 0.5), mix(C(pal["leaf"][2]), glow, 0.2), mix(glow, mid, 0.5), 0.3, lean=10),
                    forest(rolls(rnd, 404, [(1, 12), (4, 7)]), 6, mix(C(pal["leaf"][0]), mid, 0.3), C(pal["leaf"][2]), mix(glow, mid, 0.6), 150, step=15, size=(11, 20), k=0.45))
        L[4] = near_trees(22, pal, 440, near, mix(haze, near, 0.6), n=5, tall=(260, 420), spread=(60, 96))
        fr = front(32, pal, "ferns")
        rays(name, glow)
    elif name == "moor":
        L[0] = mountain(grit(rnd, peaks(rnd, 290, [(960, 70), (240, 40), (96, 14)]), 1.4), mix(far, haze, 0.5), haze, 140, lit=0.12, shade=0.1)
        m = mountain(grit(rnd, peaks(rnd, 330, [(960, 130), (320, 80), (120, 34), (48, 10)], 1.7), 1.8), mix(far, C("1a2438"), 0.35), haze, 220, lit=0.14, shade=0.25)
        castle(m, 300, 286, mix(far, C("0e1424"), 0.6), 1.05, ruined=True)
        L[1] = m
        L[2] = forest(rolls(rnd, 360, [(1, 14), (3, 8), (8, 3)]), 7, mix(mid, haze, 0.35), mix(mid, haze, 0.6), haze, 150, kind="conifer", step=9, size=(26, 44), k=0.85)
        L[3] = forest(rolls(rnd, 392, [(1, 12), (2, 9), (6, 4)]), 8, mix(near, mid, 0.4), mix(mid, haze, 0.3), mix(haze, mid, 0.5), 160, kind="conifer", step=13, size=(40, 72), k=0.6)
        L[4] = near_trees(23, pal, 436, near, mix(haze, near, 0.6), n=5, tall=(140, 230), spread=(40, 60), sparse=True)
        fr = front(33, pal, "reeds")
    else:  # autumn
        L[0] = mountain(grit(rnd, peaks(rnd, 300, [(960, 60), (320, 50), (120, 16)]), 1.2), mix(far, haze, 0.5), haze, 150, lit=0.3, snow_line=240)
        ys = grit(rnd, peaks(rnd, 340, [(960, 210), (320, 46), (96, 14)], 2.2), 1.5)
        ys = np.roll(ys, 560 - int(np.argmin(ys)))  # keep the great peak clear of the tiling seam
        m = mountain(ys, far, haze, 250, lit=0.28, snow_line=190, snow=C("fff0e4"))
        px = int(np.argmin(ys))
        castle(m, px - 6, int(ys[px]) + 44, mix(far, C("fbe4d0"), 0.45), 0.7)
        castle(m, (px + 150) % BW, int(ys[(px + 150) % BW]) + 30, mix(far, C("fbe4d0"), 0.35), 0.45)
        L[1] = m
        L[2] = forest(rolls(rnd, 352, [(1, 16), (2, 10), (5, 5)]), 11, mix(mid, haze, 0.3), mix(C("f6b440"), haze, 0.35), haze, 150, step=10, size=(7, 13), k=0.85)
        L[3] = forest(rolls(rnd, 388, [(1, 14), (3, 9), (6, 4)]), 12, mix(near, mid, 0.5), C("f0903a"), mix(haze, mid, 0.5), 170, step=16, size=(12, 22), k=0.6)
        L[4] = near_trees(24, pal, 432, mix(near, C("b03a2a"), 0.3), mix(haze, near, 0.5), n=4, tall=(160, 270))
        fr = front(34, pal, "grass")
    for i, im in enumerate(L):
        save(im, "bg/%s_%d.png" % (name, i))
    save(fr, "bg/%s_front.png" % name)


def rays(name, col):
    """Slanted light shafts, drawn additively in the engine."""
    im = Image.new("RGBA", (BW, BH)); rnd = random.Random("rays" + name)
    for _ in range(9):
        x = rnd.randint(-100, BW); w = rnd.randint(14, 46); a = rnd.randint(22, 52)
        beam = Image.new("RGBA", (BW, BH)); d = ImageDraw.Draw(beam)
        for dx in (0, -BW, BW):
            d.polygon([(x + dx, 0), (x + dx + w, 0), (x + dx + w + 230, BH), (x + dx + 230 - w, BH)], fill=col[:3] + (a,))
        im.alpha_composite(beam)
    arr = np.asarray(im).copy().astype(float)
    arr[..., 3] *= np.clip(1.15 - Y / BH, 0.0, 1.0)
    save(Image.fromarray(arr.astype(np.uint8), "RGBA"), "bg/%s_rays.png" % name)


# ------------------------------------------------------------------ sky furniture

def cloud_layer(seed, n, size, height, name):
    """Towering cumulus with a lit top-left and a cool shaded belly. Tinted by time of day in the engine."""
    rnd = random.Random(seed)
    im = Image.new("RGBA", (BW, height)); d = ImageDraw.Draw(im)
    shade, body, lite = C("9fb2d8"), C("dfe8f8"), C("ffffff")
    for i in range(n):
        cx = int((i + rnd.uniform(0.1, 0.9)) * BW / n)
        base = rnd.randint(int(height * 0.55), height - 14)
        s = rnd.uniform(*size)
        blobs = []
        for k in range(rnd.randint(7, 12)):
            bx = cx + rnd.uniform(-70, 70) * s
            tower = max(0.0, 1.0 - abs(bx - cx) / (80.0 * s))
            blobs.append((bx, base - rnd.uniform(4, 16) * s - tower * rnd.uniform(10, 46) * s, rnd.uniform(13, 26) * s))
        for dx in (0, -BW, BW):
            for (bx, by, r) in blobs:
                d.ellipse([bx + dx - r, by - r * 0.8, bx + dx + r, by + r * 0.8], fill=shade)
            for (bx, by, r) in blobs:
                d.ellipse([bx + dx - r + 1, by - r * 0.8 - 2, bx + dx + r - 2, by + r * 0.55 - 2], fill=body)
            for (bx, by, r) in blobs:
                d.ellipse([bx + dx - r * 0.75, by - r * 0.8 - 2, bx + dx + r * 0.2, by - r * 0.1], fill=lite)
            d.rectangle([cx + dx - 110 * s, base + 2, cx + dx + 110 * s, base + 40 * s], fill=(0, 0, 0, 0))
    save(im, "bg/%s.png" % name)


def sky_bits():
    cloud_layer("far", 9, (0.35, 0.6), 150, "clouds_far")
    cloud_layer("near", 4, (0.9, 1.6), 260, "clouds_near")
    rnd = random.Random("stars")
    im = Image.new("RGBA", (BW, BH)); p = im.load()
    for _ in range(420):
        x, y = rnd.randrange(BW), rnd.randrange(BH - 150)
        p[x, y] = C("ffffff", rnd.choice((90, 140, 200, 255)))
        if rnd.random() < 0.06:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if 0 <= x + dx < BW and 0 <= y + dy < BH:
                    p[x + dx, y + dy] = C("cfe0ff", 130)
    save(im, "bg/stars.png")
    # stepped radial falloff used for lamp light and halos
    im = Image.new("RGBA", (128, 128)); p = im.load()
    for y in range(128):
        for x in range(128):
            t = 1 - math.hypot(x - 63.5, y - 63.5) / 64
            band = max(0, math.floor(t * 10) / 10)
            p[x, y] = (255, 255, 255, int(255 * band ** 1.6))
    save(im, "light.png")
    # vignette: darkens the corners, dithered so it stays pixel-crisp
    yy, xx = np.mgrid[0:BH, 0:BW]
    dist = np.hypot((xx - BW / 2) / (BW / 2), (yy - BH / 2) / (BH / 2))
    a = np.clip((dist - 0.62) / 0.75, 0, 1) ** 1.6 * 150
    a = np.floor(a / 12 + ((xx + yy) % 2) * 0.5) * 12
    out = np.zeros((BH, BW, 4), np.uint8)
    out[..., 0], out[..., 1], out[..., 2] = 8, 8, 20
    out[..., 3] = np.clip(a, 0, 255).astype(np.uint8)
    save(Image.fromarray(out, "RGBA"), "bg/vignette.png")


def spikes(d, dx, seed, n, from_top, lo, hi, wd):
    rnd = random.Random(seed)
    for i in range(n):
        x = int((i + rnd.uniform(0.1, 0.9)) * BW / n) + dx
        hgt = rnd.uniform(lo, hi); w = rnd.uniform(wd * 0.6, wd * 1.4)
        if from_top:
            d.polygon([(x - w, 0), (x + w, 0), (x + rnd.uniform(-4, 4), hgt)], fill=255)
        else:
            d.polygon([(x - w, BH), (x + w, BH), (x + rnd.uniform(-4, 4), BH - hgt)], fill=255)


def isles(d, dx, seed, n, y0, y1, lo, hi, pillars=False):
    rnd = random.Random(seed)
    for i in range(n):
        x = int((i + rnd.uniform(0.15, 0.85)) * BW / n) + dx
        y = rnd.uniform(y0, y1); w = rnd.uniform(lo, hi)
        d.ellipse([x - w, y - w * 0.16, x + w, y + w * 0.16], fill=255)
        d.polygon([(x - w, y), (x + w, y), (x + rnd.uniform(-w * 0.3, w * 0.3), y + w * rnd.uniform(0.7, 1.2))], fill=255)
        if pillars:
            for k in range(3):
                px = x - w * 0.5 + k * w * 0.5
                d.rectangle([px - 3, y - w * 0.6, px + 3, y], fill=255)
            d.rectangle([x - w * 0.6, y - w * 0.66, x + w * 0.6, y - w * 0.56], fill=255)
        else:
            d.ellipse([x - w * 0.5, y - w * 0.5, x + w * 0.1, y], fill=255)


def region2(name, pal):
    """Backdrops for the outer regions, picked by the palette's "bg" style."""
    rnd = random.Random("cine" + name)
    far, mid, near, haze = C(pal["far"]), C(pal["mid"]), C(pal["near"]), C(pal["haze"])
    kind = pal["bg"]
    L = [None] * 5
    leaf = [C(h) for h in pal["leaf"]]
    if kind == "peaks":
        hot = name == "ash"
        L[0] = mountain(grit(rnd, peaks(rnd, 300, [(960, 70), (320, 46), (120, 18)]), 1.2), mix(far, haze, 0.5), haze, 150, lit=0.3, snow_line=None if hot else 260)
        m = mountain(grit(rnd, peaks(rnd, 336, [(960, 170), (480, 80), (160, 40), (64, 12)], 1.6), 1.6), far, haze, 240, lit=0.2, shade=0.3 if hot else 0.2, snow_line=None if hot else 230)
        if hot:
            castle(m, 640, 300, mix(far, C("120a0e"), 0.6), 0.9, ruined=True)
        L[1] = m
        L[2] = forest(rolls(rnd, 360, [(1, 14), (3, 8), (8, 3)]), 7, mix(mid, haze, 0.3), mix(mid, haze, 0.6), haze, 150, kind="conifer", step=9, size=(24, 42), k=0.8)
        L[3] = forest(rolls(rnd, 392, [(1, 12), (2, 9), (6, 4)]), 8, mix(near, mid, 0.4), leaf[3] if not hot else leaf[2], mix(haze, mid, 0.5), 160, kind="conifer", step=13, size=(40, 70), k=0.55)
        L[4] = near_trees(25, pal, 436, near, mix(haze, near, 0.6), n=4, sparse=hot) if hot else forest(rolls(rnd, 430, [(1, 10), (3, 6)]), 9, near, leaf[3], mix(haze, near, 0.5), 150, kind="conifer", step=22, size=(70, 120), k=0.4)
    elif kind == "dunes":
        L[0] = mountain(peaks(rnd, 300, [(960, 60), (240, 50)], 0.5), mix(far, haze, 0.5), haze, 140, lit=0.25, shade=0.1)
        L[1] = mountain(rolls(rnd, 330, [(1, 30), (2, 18), (5, 8)]), far, haze, 200, lit=0.3, shade=0.15)
        ys = rolls(rnd, 366, [(1, 16), (3, 9), (7, 4)])
        cols = shapes(lambda d, dx: spikes(d, dx, 3, 7, False, 150, 230, 0)) | shapes(lambda d, dx: [d.rectangle([x + dx - 7, 250 + (x * 7) % 60, x + dx + 7, BH], fill=255) for x in range(60, BW, 140)])
        L[2] = over(paint(cols, mix(mid, haze, 0.4), mix(mid, haze, 0.8), 240, 160), paint(Y >= ys[None, :], mix(mid, haze, 0.25), mix(mid, haze, 0.7), 350, 140))
        L[3] = mountain(rolls(rnd, 398, [(1, 14), (2, 10), (6, 4)]), mix(near, mid, 0.5), mix(haze, mid, 0.5), 150, lit=0.3, shade=0.2)
        L[4] = mountain(rolls(rnd, 440, [(1, 12), (4, 6)]), near, mix(haze, near, 0.5), 120, lit=0.25, shade=0.2)
    elif kind == "jungle":
        glow = haze
        L[0] = trunks(11, 12, 10, 20, mix(far, leaf[1], 0.35), mix(far, glow, 0.5), glow, 0.75, canopy_y=100, canopy_col=mix(leaf[2], glow, 0.5))
        L[1] = trunks(12, 8, 16, 30, mix(leaf[1], far, 0.35), mix(far, glow, 0.3), glow, 0.55, lean=8, canopy_y=74, canopy_col=mix(leaf[1], glow, 0.3))
        falls = shapes(lambda d, dx: [d.rectangle([x + dx, 120, x + dx + 16, BH], fill=255) for x in (180, 520, 790)])
        L[2] = over(paint(falls, C("9fe8e0"), C("5fc8c0"), 120, 300), forest(rolls(rnd, 372, [(1, 14), (3, 8), (7, 4)]), 14, mix(leaf[1], far, 0.25), mix(leaf[3], far, 0.3), glow, 150, step=13, size=(9, 17), k=0.6))
        L[3] = over(trunks(13, 6, 22, 38, mix(pal["trunk"][1], leaf[0], 0.5), mix(leaf[2], glow, 0.2), mix(glow, mid, 0.5), 0.3, lean=10),
                    forest(rolls(rnd, 404, [(1, 12), (4, 7)]), 16, mix(leaf[0], mid, 0.3), leaf[2], mix(glow, mid, 0.6), 150, step=15, size=(11, 20), k=0.45))
        L[4] = near_trees(26, pal, 440, near, mix(haze, near, 0.6), n=5, tall=(260, 420), spread=(60, 96))
        rays(name, C("e8ffd0"))
    elif kind == "cave":
        wall = np.ones((BH, BW), bool)
        lumps = shapes(lambda d, dx: [d.ellipse([x + dx - 60, y - 40, x + dx + 60, y + 40], fill=255) for x, y in [((i * 197) % BW, 60 + (i * 131) % 400) for i in range(14)]])
        L[0] = over(paint(wall, far, mix(far, C("000000"), 0.35), 0, BH), paint(lumps, mix(far, haze, 0.25), far, 0, BH))
        L[1] = paint(shapes(lambda d, dx: (spikes(d, dx, 1, 16, True, 60, 190, 16), spikes(d, dx, 2, 12, False, 90, 200, 22))), mix(mid, haze, 0.3), mid, 0, BH)
        L[2] = paint(shapes(lambda d, dx: [d.polygon([(x + dx - 26, BH), (x + dx + 26, BH), (x + dx + 14, 0), (x + dx - 14, 0)], fill=255) for x in (110, 420, 700)]), mid, mix(mid, C("000000"), 0.3), 0, BH)
        glow = shapes(lambda d, dx: [d.ellipse([x + dx - 4, y - 4, x + dx + 4, y + 4], fill=255) for x, y in [((i * 83) % BW, 330 + (i * 47) % 90) for i in range(26)]])
        L[3] = over(paint(shapes(lambda d, dx: (spikes(d, dx, 3, 9, True, 40, 120, 22), spikes(d, dx, 4, 10, False, 110, 180, 30))), mix(near, mid, 0.5), near, 0, BH), paint(glow, leaf[3], leaf[2], 300, 200))
        L[4] = paint(shapes(lambda d, dx: (spikes(d, dx, 5, 7, True, 30, 90, 30), spikes(d, dx, 6, 8, False, 70, 130, 44))), near, mix(near, C("000000"), 0.5), 0, BH)
    elif kind == "clouds":
        holy = name == "heaven"
        L[0] = paint(Y >= rolls(rnd, 330, [(1, 22), (3, 12), (7, 6)])[None, :], mix(far, haze, 0.6), haze, 320, 200)
        L[1] = paint(shapes(lambda d, dx: isles(d, dx, 1, 5, 150, 300, 22, 44, holy)), mix(far, mid, 0.4), mix(far, haze, 0.7), 140, 260)
        bank = rolls(rnd, 372, [(1, 18), (2, 12), (6, 6)])
        puffs = shapes(lambda d, dx: round_trees(d, dx, bank, 31, 22, 16, 30, lift=0.2)) | (Y >= bank[None, :])
        L[2] = paint(puffs, C("ffffff"), mix(mid, haze, 0.5), 340, 200)
        isl = shapes(lambda d, dx: isles(d, dx, 2, 3, 200, 330, 50, 86, holy))
        tops = shapes(lambda d, dx: isles(d, dx, 2, 3, 196, 326, 50, 86, False)) & (Y < 340) & ~isl
        L[3] = over(paint(isl, mix(near, mid, 0.4), mix(near, haze, 0.5), 180, 280), paint(tops, leaf[2], leaf[1], 150, 200))
        bank2 = rolls(rnd, 430, [(1, 14), (3, 8)])
        L[4] = paint(shapes(lambda d, dx: round_trees(d, dx, bank2, 33, 30, 24, 44, lift=0.2)) | (Y >= bank2[None, :]), C("ffffff"), mix(near, haze, 0.6), 400, 160)
    else:  # void
        rings = shapes(lambda d, dx: [d.arc([x + dx - r, 120 - r * 0.4, x + dx + r, 120 + r * 1.6], 180, 360, fill=255, width=3) for x, r in ((200, 180), (640, 260))])
        L[0] = paint(rings, mix(far, haze, 0.6), far, 0, BH)
        L[1] = paint(shapes(lambda d, dx: isles(d, dx, 5, 6, 120, 320, 18, 40)), mix(far, haze, 0.3), far, 100, 300)
        L[2] = paint(shapes(lambda d, dx: [d.line([(x + dx, 0), (x + dx + 150, BH)], fill=255, width=5) for x in (60, 380, 720)]), mix(mid, haze, 0.35), mid, 0, BH)
        L[3] = paint(shapes(lambda d, dx: isles(d, dx, 6, 3, 220, 340, 50, 90)), mix(near, haze, 0.25), near, 200, 260)
        L[4] = paint(shapes(lambda d, dx: spikes(d, dx, 7, 9, False, 80, 170, 34)), near, mix(near, C("000000"), 0.5), 380, 160)
    for i, im in enumerate(L):
        save(im, "bg/%s_%d.png" % (name, i))
    save(front(40 + len(name), pal, "ferns" if kind == "jungle" else ("reeds" if kind in ("cave", "void") else "grass")), "bg/%s_front.png" % name)


def build(regions):
    for name, pal in regions.items():
        if "bg" in pal:
            region2(name, pal)
        else:
            region(name, pal)
    sky_bits()
