"""A sculpting kit for the bosses.

A boss is modelled, not drawn: every layer of its rig holds a height field built up from many
overlapping pieces (boulders, bricks, scales, tufts of fur, feathers, plates, horns), each with its
own material. When the model is finished each layer is lit once from the model's key light, shaded
into its material's palette ramp with ordered dithering, given crease lines wherever one piece
stands proud of its neighbour, ambient shadow in the hollows, and a rim of the arena's backlight.

Because big forms are made of small ones, silhouettes come out broken and particular (a mountain is
a heap of rocks, not an ellipse with a rock texture on it), and because everything is lit by the
same pass the figure holds together.

Layers are exported one PNG each with a pivot, a parent and how loosely they hang, for the engine's
rig (src/bosses/boss.gd).
"""
import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

from px import C, Mask, ROOT, save

BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]], float) / 16.0 - 0.5
RIGS = {}
NONE = -1.0e6

## Material ramps, darkest first. Every colour is on the game's palette.
RAMPS = {
    "stone": ["082230", "3f3d54", "57575d", "6e7980", "8b8b89", "b1b3b4", "e4e1df"],
    "navy": ["031a39", "13304b", "2f4671", "4b6797", "83a2cd", "a2b9dd", "c2d9fa"],
    "ice": ["13304b", "2d648d", "418dc1", "70b3e4", "9ac9e5", "c2d9fa", "fbf7ee"],
    "frost": ["2f4671", "4b6797", "83a2cd", "a2b9dd", "c2d9fa", "d6dfeb", "fbf7ee"],
    "iron": ["031a39", "082230", "1b3740", "3f3d54", "57575d", "6e7980", "b1b3b4"],
    "night": ["031a39", "082230", "13304b", "2f4671", "3f3d54", "4c589e"],
    "bone": ["463b36", "7c634f", "b5abc0", "ecd5c0", "f5e7c3", "fbf7ee"],
    "horn": ["463b36", "595d42", "847d40", "b5ae5e", "e3c48e", "faeda0"],
    "bronze": ["421c2b", "78313c", "c1523c", "e76541", "f89646", "f5af51", "fede5e"],
    "gold": ["595d42", "847d40", "b5ae5e", "f5af51", "fede5e", "faeda0"],
    "crimson": ["421c2b", "78313c", "b63a49", "c1523c", "f06376", "f29279"],
    "brick": ["421c2b", "463b36", "7c634f", "a87755", "e0a193", "ecd5c0"],
    "roof": ["421c2b", "78313c", "b63a49", "c1523c", "e76541", "f89646"],
    "basalt": ["031a39", "082230", "421c2b", "3f3d54", "5c3e54", "57575d", "8b8b89"],
    "emerald": ["0d2922", "153a25", "155f4e", "137d66", "48a97f", "68d081", "addb70"],
    "moss": ["0d2922", "2c4038", "3e5a50", "4c7063", "608a6c", "92afa0"],
    "leaf": ["153a25", "2a5432", "496e42", "76955d", "8aa34e", "b0c962"],
    "violet": ["031a39", "3f3d54", "4c589e", "6d63c6", "818dc6", "c7a3d9"],
    "void": ["031a39", "082230", "13304b", "3f3d54", "4c589e", "6d63c6"],
    "plum": ["031a39", "421c2b", "3f3d54", "5c3e54", "78313c", "b5abc0"],
    "feather": ["3f3d54", "57575d", "6e7980", "8b8b89", "b1b3b4", "e4e1df", "fbf7ee"],
    "blood": ["082230", "421c2b", "78313c", "b63a49", "c1523c"],
    "bark": ["082230", "2c4038", "463b36", "7c634f", "a87755", "e3c48e"],
    "storm": ["031a39", "13304b", "2f4671", "4b6797", "83a2cd", "c2d9fa", "fbf7ee"],
    "cloth": ["031a39", "13304b", "3f3d54", "4c589e", "6d63c6", "818dc6"],
    "rust": ["421c2b", "463b36", "78313c", "7c634f", "c1523c", "a87755"],
}
_RAMP_IDS = {name: i for i, name in enumerate(RAMPS)}
_RAMP_RGB = [np.array([C(h)[:3] for h in RAMPS[name]], np.uint8) for name in RAMPS]


def _box_blur(a, r, axis):
    pad = [(0, 0), (0, 0)]
    pad[axis] = (r + 1, r)
    c = np.cumsum(np.pad(a, pad, mode="edge"), axis=axis, dtype=np.float64)
    n = a.shape[axis]
    out = c[2 * r + 1:2 * r + 1 + n] - c[:n] if axis == 0 else c[:, 2 * r + 1:2 * r + 1 + n] - c[:, :n]
    return (out / (2 * r + 1)).astype(np.float32)


def blur(a, sigma):
    """Gaussian blur of a float field (three box passes for wide ones, a small kernel for narrow)."""
    a = a.astype(np.float32)
    if sigma < 1.6:
        k = np.exp(-0.5 * (np.arange(-3, 4) / max(0.3, sigma)) ** 2)
        k /= k.sum()
        for axis in (0, 1):
            p = np.pad(a, [(3, 3), (0, 0)] if axis == 0 else [(0, 0), (3, 3)], mode="edge")
            n = a.shape[axis]
            a = sum(k[i] * (p[i:i + n] if axis == 0 else p[:, i:i + n]) for i in range(7)).astype(np.float32)
        return a
    r = max(1, int(round((math.sqrt(4.0 * sigma * sigma + 1.0) - 1.0) / 2.0)))
    for _ in range(3):
        a = _box_blur(_box_blur(a, r, 0), r, 1)
    return a


def pt(c, ang, r):
    """Screen-space polar point: 0 = right, 90 = down, 270 = up."""
    a = math.radians(ang)
    return (c[0] + math.cos(a) * r, c[1] + math.sin(a) * r)


def curve(p0, p1, p2, n=12):
    """Points along a quadratic bend from p0 to p2, pulled toward p1."""
    out = []
    for i in range(n + 1):
        t = i / n
        out.append(((1 - t) ** 2 * p0[0] + 2 * t * (1 - t) * p1[0] + t * t * p2[0], (1 - t) ** 2 * p0[1] + 2 * t * (1 - t) * p1[1] + t * t * p2[1]))
    return out


def value_noise(w, h, cell, seed):
    rnd = np.random.default_rng(seed)
    gw, gh = w // cell + 3, h // cell + 3
    g = rnd.uniform(-1, 1, (gh, gw)).astype(np.float32)
    im = Image.fromarray(g, "F").resize((gw * cell, gh * cell), Image.BICUBIC)
    return np.asarray(im, np.float32)[:h, :w]


class Model:
    def __init__(self, name, w, h, light=(-0.5, -0.8), rim=None, haze=None, ink="031a39", top=0.1):
        self.name, self.w, self.h = name, w, h
        ln = math.hypot(*light)
        self.light = (light[0] / ln, light[1] / ln)
        self.rim, self.haze, self.ink, self.top = rim, haze, C(ink), top
        self.layers = []
        self.cur = ()
        self.sym = True
        self.seed = 1
        self.yy, self.xx = np.mgrid[0:h, 0:w].astype(np.float32)

    # ------------------------------------------------------------------ layers

    def to(self, name, pivot=None, pair=False, parent="", lag=0.0, soft=0.0, behind=False, sym=None):
        """Select the layer that following pieces go into, creating it on first use. A pair layer is
        two layers, <name>_l and <name>_r: whatever is modelled goes into the left one and its mirror
        image into the right. `soft` (0 to 1) is how loosely the layer hangs: the engine lets soft
        layers swing and settle on springs. `behind` draws it behind its parent."""
        found = [l for l in self.layers if l["base"] == name]
        if not found:
            px, py = pivot if pivot else (self.w / 2, self.h)
            for side in ((-1, 1) if pair else (0,)):
                found.append({"name": name + {-1: "_l", 0: "", 1: "_r"}[side], "base": name, "side": side,
                              "parent": (parent + {-1: "_l", 0: "", 1: "_r"}[side]) if (pair and parent and self._is_pair(parent)) else parent,
                              "lag": lag, "soft": soft, "behind": behind,
                              "px": int(round(self.w - px if side > 0 else px)), "py": int(round(py)),
                              "H": np.full((self.h, self.w), NONE, np.float32), "M": np.full((self.h, self.w), -1, np.int16),
                              "T": np.zeros((self.h, self.w), np.float32),
                              "over": Image.new("RGBA", (self.w, self.h)), "glow": Image.new("RGBA", (self.w, self.h))})
            self.layers += found
        self.cur = tuple(found)
        self.sym = (not pair) if sym is None else sym
        if pair:
            self.sym = True

    def _is_pair(self, base):
        return any(l["base"] == base and l["side"] != 0 for l in self.layers)

    def _targets(self):
        """[(layer, mirrored)] for a piece modelled on the left."""
        if len(self.cur) == 2:
            return [(self.cur[0], False), (self.cur[1], True)]
        return [(self.cur[0], False)] + ([(self.cur[0], True)] if self.sym else [])

    def _add(self, hgt, mat, x0, y0, tone=0.0):
        """Union a patch of height into the current layer(s). hgt: 2D array, NONE where empty."""
        ph, pw = hgt.shape
        tone_a = tone if isinstance(tone, np.ndarray) else None
        mid = _RAMP_IDS[mat]
        for layer, flip in self._targets():
            hp = hgt[:, ::-1] if flip else hgt
            tp = (tone_a[:, ::-1] if flip else tone_a) if tone_a is not None else None
            lx = self.w - (x0 + pw) if flip else x0
            ax0, ay0 = max(0, lx), max(0, y0)
            ax1, ay1 = min(self.w, lx + pw), min(self.h, y0 + ph)
            if ax1 <= ax0 or ay1 <= ay0:
                continue
            sub = hp[ay0 - y0:ay1 - y0, ax0 - lx:ax1 - lx]
            H = layer["H"][ay0:ay1, ax0:ax1]
            win = sub > H
            H[win] = sub[win]
            layer["M"][ay0:ay1, ax0:ax1][win] = mid
            if tp is not None:
                layer["T"][ay0:ay1, ax0:ax1][win] = tp[ay0 - y0:ay1 - y0, ax0 - lx:ax1 - lx][win]
            else:
                layer["T"][ay0:ay1, ax0:ax1][win] = tone

    def _box(self, x0, y0, x1, y1):
        x0, y0 = int(math.floor(x0)) - 1, int(math.floor(y0)) - 1
        x1, y1 = int(math.ceil(x1)) + 2, int(math.ceil(y1)) + 2
        yy, xx = np.mgrid[y0:y1, x0:x1].astype(np.float32)
        return xx, yy, x0, y0

    # ------------------------------------------------------------------ single pieces

    def ball(self, c, r, mat, z=0.0, ry=None, tone=0.0, k=1.0):
        """A dome: boulders, knuckles, eyeballs, shoulders. ry flattens or stretches it."""
        ry = ry if ry else r
        xx, yy, x0, y0 = self._box(c[0] - r, c[1] - ry, c[0] + r, c[1] + ry)
        d2 = ((xx - c[0]) / r) ** 2 + ((yy - c[1]) / ry) ** 2
        hgt = np.where(d2 < 1.0, z + k * min(r, ry) * np.sqrt(np.clip(1.0 - d2, 0, 1)), NONE)
        self._add(hgt, mat, x0, y0, tone)

    def limb(self, p0, p1, r0, r1, mat, z=0.0, tone=0.0, tip=0.0, k=1.0):
        """A tapered, rounded length: arms, fingers, fur, feathers, spikes. `tip` lightens toward p1."""
        rr = max(r0, r1)
        xx, yy, x0, y0 = self._box(min(p0[0], p1[0]) - rr, min(p0[1], p1[1]) - rr, max(p0[0], p1[0]) + rr, max(p0[1], p1[1]) + rr)
        vx, vy = p1[0] - p0[0], p1[1] - p0[1]
        ln2 = max(1e-6, vx * vx + vy * vy)
        t = np.clip(((xx - p0[0]) * vx + (yy - p0[1]) * vy) / ln2, 0, 1)
        r = r0 + (r1 - r0) * t
        d2 = (xx - (p0[0] + vx * t)) ** 2 + (yy - (p0[1] + vy * t)) ** 2
        hgt = np.where(d2 < r * r, z + k * np.sqrt(np.clip(r * r - d2, 0, None)), NONE)
        self._add(hgt, mat, x0, y0, (tone + t * tip) if tip else tone)

    def tube(self, pts, r0, r1, mat, z=0.0, rings=0.0, tone=0.0, tip=0.0, k=1.0, zr=0.0):
        """A bending tapered length through pts: horns, tails, tentacles, necks. `rings` is the spacing
        of ridges along it (0 for smooth); `zr` raises it toward its far end, so a coil overlaps itself."""
        n = len(pts) - 1
        run = 0.0
        for i in range(n):
            a, b = pts[i], pts[i + 1]
            ra = r0 + (r1 - r0) * i / n
            rb = r0 + (r1 - r0) * (i + 1) / n
            seg = math.hypot(b[0] - a[0], b[1] - a[1])
            tn = tone + tip * i / n
            if rings:
                tn += 0.1 * math.sin(run / rings * 6.283)
                ra *= 1.0 + 0.06 * math.sin(run / rings * 6.283)
            self.limb(a, b, ra, rb, mat, z + zr * i / n, tn, k=k)
            run += seg

    def plate(self, pts, mat, z=0.0, bevel=2.5, tilt=(0.0, 0.0), tone=0.0, rise=None):
        """A flat-topped piece with bevelled edges: armour, bricks, blades, crystals, teeth.
        `tilt` slopes its face so neighbouring plates catch the light differently."""
        xs, ys = [p[0] for p in pts], [p[1] for p in pts]
        pad = int(bevel) + 3
        x0, y0 = int(min(xs)) - pad, int(min(ys)) - pad
        pw, ph = int(max(xs)) - x0 + pad + 1, int(max(ys)) - y0 + pad + 1
        im = Image.new("L", (pw, ph), 0)
        ImageDraw.Draw(im).polygon([(p[0] - x0, p[1] - y0) for p in pts], fill=255)
        a = np.asarray(im, np.float32) / 255.0
        e = blur(a, max(0.6, bevel * 0.6))
        yy, xx = np.mgrid[0:ph, 0:pw].astype(np.float32)
        cx, cy = sum(xs) / len(xs) - x0, sum(ys) / len(ys) - y0
        hgt = z + (rise if rise is not None else bevel) * np.clip((e - 0.5) * 2.4, 0, 1) + (xx - cx) * tilt[0] + (yy - cy) * tilt[1]
        self._add(np.where(a > 0.5, hgt, NONE), mat, x0, y0, tone)

    def spike(self, base, tip, width, mat, z=0.0, tone=0.0):
        """A ridged cone: teeth, thorns, icicles, the points of a crown."""
        self.limb(base, tip, width * 0.5, 0.6, mat, z, tone, tip=0.18)

    # ------------------------------------------------------------------ big forms made of small ones

    def _mask(self, shape):
        m = Mask((self.w, self.h))
        shape(m)
        return np.asarray(m.im, np.float32) / 255.0

    def mass(self, shape, mat, kind="rock", size=14.0, depth=10.0, z=0.0, relief=1.0, rough=0.0, tone=0.1, aniso=(1.0, 1.0),
             mat2=None, mix2=0.0, gaps=0.0):
        """A big form: `shape(mask)` draws its silhouette, which becomes a dome `depth` high made of
        pieces `size` across.
          rock   irregular facets, each tilted its own way (boulders, ice blocks, bark with aniso)
          brick  courses of masonry, some stones proud, some missing
          scale  overlapping rows, each lapping the one below
          smooth nothing but the dome (flesh, cloth)
        rough breaks up the silhouette; mat2/mix2 scatter a second material through it; gaps knocks pieces out."""
        self.seed += 1
        rnd = np.random.default_rng(self.seed * 7919)
        keep_sym, self.sym = self.sym, False   # a form is drawn whole; only single pieces mirror themselves
        try:
            self._mass(shape, mat, kind, size, depth, z, relief, rough, tone, aniso, mat2, mix2, gaps, rnd)
        finally:
            self.sym = keep_sym

    def _mass(self, shape, mat, kind, size, depth, z, relief, rough, tone, aniso, mat2, mix2, gaps, rnd):
        a = self._mask(shape)
        if rough > 0.0:
            a = np.where(blur(a, rough * 1.2) + value_noise(self.w, self.h, max(4, int(size * 0.9)), self.seed) * 0.3 > 0.5, 1.0, 0.0).astype(np.float32)
        ins = a > 0.5
        if not ins.any():
            return
        dome = blur(a, depth * 0.7) * 0.6 + blur(a, depth * 2.0) * 0.4
        base = z + depth * np.clip((dome - 0.45) * 2.0, 0, 1.2)
        ys, xs = np.where(ins)
        hgt = np.full((self.h, self.w), NONE, np.float32)
        tn = np.zeros((self.h, self.w), np.float32)
        which = np.zeros((self.h, self.w), bool)
        if kind == "rock":
            n = max(3, int(ins.sum() / (size * size * aniso[0] * aniso[1]) * 1.25))
            pick = rnd.choice(len(xs), min(n, len(xs)), replace=False)
            sx, sy = xs[pick].astype(np.float32), ys[pick].astype(np.float32)
            d1 = np.full(len(xs), 1e9, np.float32); d2 = np.full(len(xs), 1e9, np.float32); i1 = np.zeros(len(xs), np.int32)
            for k in range(len(sx)):
                d = ((xs - sx[k]) / aniso[0]) ** 2 + ((ys - sy[k]) / aniso[1]) ** 2
                closer = d < d1
                d2 = np.where(closer, d1, np.minimum(d2, d))
                i1 = np.where(closer, k, i1)
                d1 = np.where(closer, d, d1)
            edge = np.sqrt(d2) - np.sqrt(d1)
            tx, ty = rnd.uniform(-0.28, 0.28, len(sx)) * relief, rnd.uniform(-0.28, 0.28, len(sx)) * relief
            lift = rnd.uniform(-0.25, 0.25, len(sx)) * size * relief
            jitter = rnd.uniform(-1, 1, len(sx)) * tone
            out_of = rnd.uniform(0, 1, len(sx))
            cell_h = lift[i1] + (xs - sx[i1]) * tx[i1] + (ys - sy[i1]) * ty[i1] - 2.2 * relief * np.exp(-edge / 1.6)
            keep = out_of[i1] >= gaps
            hgt[ys[keep], xs[keep]] = base[ys[keep], xs[keep]] + cell_h[keep]
            tn[ys, xs] = jitter[i1]
            which[ys, xs] = out_of[i1] < gaps + mix2
        elif kind == "brick":
            bh = size; bw = size * 2.0
            row = np.floor(ys / bh).astype(np.int32)
            off = (row % 2) * bw * 0.5 + (np.sin(row * 12.7) * 2.0)
            col = np.floor((xs + off) / bw).astype(np.int32)
            ly = ys - row * bh; lx = (xs + off) - col * bw
            hsh = np.abs(np.sin(row * 127.1 + col * 311.7) * 43758.5453) % 1.0
            mortar = (ly < 1.2) | (lx < 1.2)
            cell_h = (hsh - 0.5) * 2.2 * relief - np.where(mortar, 2.2, 0.0) + np.where((ly < 2.4) | (lx < 2.4), 0.0, 0.5)
            keep = hsh >= gaps
            hgt[ys[keep], xs[keep]] = base[ys[keep], xs[keep]] + cell_h[keep]
            tn[ys, xs] = (hsh - 0.5) * 2.0 * tone
            which[ys, xs] = ((hsh * 7.0) % 1.0) < mix2
        elif kind == "scale":
            # rows of rounded scales, each row half a scale along from the last; the free lower edge
            # of every scale stands proud of the one it overlaps
            cw = size; rh = size * 0.55; rad = size * 0.62
            row = np.floor(ys / rh).astype(np.int32)
            off = (row % 2) * cw * 0.5
            col = np.floor((xs + off) / cw).astype(np.int32)
            ly = ys - row * rh; lx = (xs + off) - col * cw - cw * 0.5
            d = np.sqrt(lx * lx + ly * ly) / rad
            own = d < 1.0
            # outside its own scale a pixel is the top of the one below, which starts low
            row2 = np.where(own, row, row + 1)
            col2 = np.where(own, col, np.floor((xs + ((row + 1) % 2) * cw * 0.5) / cw).astype(np.int32))
            lip = np.where(own, d * d * 2.8 * relief, 0.0)
            hsh = np.abs(np.sin(row2 * 91.7 + col2 * 47.3) * 9631.77) % 1.0
            hgt[ys, xs] = base[ys, xs] + lip
            tn[ys, xs] = (hsh - 0.5) * 2.0 * tone + np.where(own, (d - 0.5) * 0.14, -0.07)
            which[ys, xs] = hsh < mix2
        else:
            hgt[ys, xs] = base[ys, xs]
        if mat2 and which.any():
            self._add(np.where(which, hgt, NONE), mat2, 0, 0, tn)
            hgt = np.where(which, NONE, hgt)
        self._add(hgt, mat, 0, 0, tn)

    def tufts(self, shape, mat, flow, length=18.0, width=4.0, n=200, z=0.0, depth=8.0, tone=0.1, tip=0.25, taper=0.5, jitter=18.0, margin=0.0):
        """Fur, feathers, ice shards, grass: `n` tapered strokes rooted inside `shape`, each running
        along flow(x, y) (an angle in degrees). They are laid from the far end of the flow to the near
        one, so each overlaps the last like thatch."""
        self.seed += 1
        rnd = random.Random(self.seed * 104729)
        a = self._mask(shape)
        dome = blur(a, depth * 1.2)
        ys, xs = np.where(a > 0.5)
        if len(xs) == 0:
            return
        roots = [(float(xs[i]), float(ys[i])) for i in (rnd.randrange(len(xs)) for _ in range(n))]
        angs = [flow(x, y) + rnd.uniform(-jitter, jitter) for (x, y) in roots]
        order = sorted(range(n), key=lambda i: -(roots[i][0] * math.cos(math.radians(angs[i])) + roots[i][1] * math.sin(math.radians(angs[i]))))
        keep_sym, self.sym = self.sym, False
        for rank, i in enumerate(order):
            x, y = roots[i]
            ln = length * rnd.uniform(0.6, 1.25)
            end = pt((x, y), angs[i], ln)
            zz = z + depth * float(dome[int(y), int(x)]) + rank * 0.004 + margin
            self.limb((x, y), end, width * rnd.uniform(0.75, 1.2), width * taper * 0.4, mat, zz, rnd.uniform(-tone, tone), tip=tip)
        self.sym = keep_sym

    # ------------------------------------------------------------------ paint on top, and light

    def _over(self, sym):
        if len(self.cur) == 2:
            return [(self.cur[0], False), (self.cur[1], True)]
        return [(self.cur[0], False)] + ([(self.cur[0], True)] if (self.sym if sym is None else sym) else [])

    def paint(self, fn, sym=None):
        """Unlit detail over the sculpture: pupils, runes, the dark of a mouth. fn(draw) uses palette colours."""
        for layer, flip in self._over(sym):
            g = Image.new("RGBA", (self.w, self.h)); fn(ImageDraw.Draw(g))
            layer["over"].alpha_composite(g.transpose(Image.FLIP_LEFT_RIGHT) if flip else g)

    def lit(self, fn, sym=None):
        """Things that give off light (eyes, fire, cracks): drawn on the glow layer the engine pulses."""
        for layer, flip in self._over(sym):
            g = Image.new("RGBA", (self.w, self.h)); fn(ImageDraw.Draw(g))
            layer["glow"].alpha_composite(g.transpose(Image.FLIP_LEFT_RIGHT) if flip else g)

    def halo(self, points, col, r=9, sym=None):
        def fn(d):
            for (x, y) in points:
                for k, a in ((r, 40), (r * 0.66, 80), (r * 0.36, 150)):
                    d.ellipse([x - k, y - k, x + k, y + k], fill=C(col, a))
        self.lit(fn, sym)

    def eye(self, c, w, h, col, slant=0.0, pupil=None, sym=None, sock=3):
        """A glowing eye: a lit almond with a hot core in a dark socket, and a halo round it."""
        x, y = c
        k = sock

        def socket(d):
            d.polygon([(x - w - k * 1.5, y + slant * w), (x, y - h - k), (x + w + k * 1.5, y - slant * w), (x, y + h + k)], fill=C("031a39"))

        def fn(d):
            d.polygon([(x - w, y + slant * w), (x, y - h), (x + w, y - slant * w), (x, y + h)], fill=C(col))
            d.polygon([(x - w * 0.5, y + slant * w * 0.5), (x, y - h * 0.5), (x + w * 0.5, y - slant * w * 0.5), (x, y + h * 0.5)], fill=C("fbf7ee"))
            if pupil:
                d.line([(x, y - h + 1), (x, y + h - 1)], fill=C(pupil), width=max(1, int(w * 0.25)))
        self.paint(socket, sym)
        self.lit(fn, sym)
        self.halo([c], col, r=max(w, h) * 2.2, sym=sym)

    def cracks(self, col, n, box, seed=1, branch=0.35, width=2, steps=(3, 7), drift=(9, 3, 11)):
        """Glowing fissures that wander and fork, kept inside what has been sculpted in this layer."""
        rnd = random.Random(seed)
        c = C(col)
        solid = [(l["M"] >= 0) for l in self.cur]

        def make(mask, flip):
            def inside(p):
                x = self.w - 1 - int(p[0]) if flip else int(p[0])
                return 0 <= x < self.w and 0 <= p[1] < self.h and mask[int(p[1]), x]

            def fn(d):
                def walk(x, y, left):
                    pts = [(x, y)]
                    for _ in range(left):
                        x += rnd.randint(-drift[0], drift[0]); y += rnd.randint(drift[1], drift[2])
                        if not inside((x, y)):
                            break
                        pts.append((x, y))
                        if rnd.random() < branch and left > 2:
                            walk(x, y, left // 2)
                    if len(pts) > 1:
                        d.line(pts, fill=c, width=width)
                        d.line(pts, fill=C("fbf7ee", 200), width=1)
                for _ in range(n):
                    x, y = rnd.randint(box[0], box[2]), rnd.randint(box[1], box[3])
                    if inside((x, y)):
                        walk(x, y, rnd.randint(*steps))
            return fn
        for (layer, flip), mask in zip(self._over(False), solid):
            g = Image.new("RGBA", (self.w, self.h)); make(mask, flip)(ImageDraw.Draw(g))
            layer["glow"].alpha_composite(g.transpose(Image.FLIP_LEFT_RIGHT) if flip else g)

    # ------------------------------------------------------------------ shading and export

    def _shade(self, layer):
        H, M, T = layer["H"], layer["M"], layer["T"]
        op = M >= 0
        if not op.any():
            return None
        floor = float(H[op].min()) - 5.0
        Hf = np.where(op, H, floor)
        Hs = blur(Hf, 0.75)
        gy, gx = np.gradient(Hs)
        lam = np.clip(-(gx * self.light[0] + gy * self.light[1]), -1.4, 1.4)
        tone = 0.45 + lam * 0.42 + T
        # hollows are darker: anything lower than its surroundings
        tone -= np.clip(blur(Hf, 5.0) - Hf, 0.0, 9.0) * 0.055
        # a crease line on the low side of every step between pieces
        hi = np.maximum(np.maximum(np.roll(Hf, 1, 0), np.roll(Hf, -1, 0)), np.maximum(np.roll(Hf, 1, 1), np.roll(Hf, -1, 1)))
        step = hi - Hf
        tone = np.where(step > 1.6, tone - 0.3, np.where(step > 0.9, tone - 0.14, tone))
        # light from above: the top of the figure is a little brighter than its feet
        rows = np.where(op.any(axis=1))[0]
        tone += self.top * (0.5 - np.clip((self.yy - rows[0]) / max(1, rows[-1] - rows[0]), 0, 1))
        out = np.zeros((self.h, self.w, 4), np.uint8)
        dither = np.tile(BAYER, (self.h // 4 + 1, self.w // 4 + 1))[:self.h, :self.w]
        for mid, rgb in enumerate(_RAMP_RGB):
            sel = op & (M == mid)
            if not sel.any():
                continue
            n = len(rgb)
            idx = np.clip(((tone + dither / n * 0.85) * n).astype(int), 0, n - 1)
            out[sel, :3] = rgb[idx[sel]]
            out[sel, 3] = 255
        return out

    def finish(self):
        shaded = []
        whole = np.zeros((self.h, self.w), bool)
        for l in self.layers:
            s = self._shade(l)
            if s is None and (l["over"].getbbox() or l["glow"].getbbox()):
                s = np.zeros((self.h, self.w, 4), np.uint8)   # a layer that is only paint and light
            if s is not None:
                im = Image.fromarray(s, "RGBA")
                im.alpha_composite(l["over"])
                s = np.asarray(im).copy()
                whole |= s[..., 3] > 0
            shaded.append(s)
        edge = np.zeros_like(whole)
        if self.rim:  # the arena's backlight catching the outer silhouette
            sides = self.rim[1]
            for _ in range(2):
                grown = whole & ~edge
                if "l" in sides:
                    edge[:, 1:] |= grown[:, 1:] & ~(grown[:, :-1])
                if "r" in sides:
                    edge[:, :-1] |= grown[:, :-1] & ~(grown[:, 1:])
                if "t" in sides:
                    edge[1:] |= grown[1:] & ~(grown[:-1])
        meta = []
        preview = Image.new("RGBA", (self.w, self.h))
        for l, s in zip(self.layers, shaded):
            if s is None:
                continue
            a = s.astype(np.float32)
            op = a[..., 3] > 0
            if self.haze:  # feet dissolve into the arena's dust and mist
                hz, start, amt = self.haze
                t = np.clip((self.yy - self.h * start) / (self.h * (1 - start)), 0, 1) * amt
                a[..., :3] = a[..., :3] * (1 - t[..., None]) + np.array(C(hz)[:3], np.float32) * t[..., None]
            if self.rim:
                rim = edge & op
                a[rim, :3] = a[rim, :3] * 0.2 + np.array(C(self.rim[0])[:3], np.float32) * 0.8
            out = a.astype(np.uint8)
            nb = np.zeros_like(op)  # each layer carries its own ink line, which also separates overlapping limbs
            nb[1:] |= op[:-1]; nb[:-1] |= op[1:]; nb[:, 1:] |= op[:, :-1]; nb[:, :-1] |= op[:, 1:]
            out[nb & ~op] = self.ink
            im = Image.fromarray(out, "RGBA")
            both = Image.alpha_composite(im, l["glow"])
            box = both.getbbox()
            has_glow = l["glow"].getbbox() is not None
            save(im.crop(box), "boss/%s/%s.png" % (self.name, l["name"]))
            if has_glow:
                save(l["glow"].crop(box), "boss/%s/%s_glow.png" % (self.name, l["name"]))
            meta.append({"name": l["name"], "base": l["base"], "side": l["side"], "parent": l["parent"], "lag": l["lag"],
                         "soft": l["soft"], "behind": l["behind"], "x": box[0], "y": box[1], "px": l["px"], "py": l["py"], "glow": has_glow})
            preview.alpha_composite(both)
        os.makedirs(os.path.join(ROOT, "tools", "art", "preview"), exist_ok=True)
        preview.save(os.path.join(ROOT, "tools", "art", "preview", self.name + ".png"))
        RIGS[self.name] = {"w": self.w, "h": self.h, "layers": meta}
        return preview
