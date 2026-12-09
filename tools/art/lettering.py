"""The game's display capitals: a Roman alphabet drawn from strokes (stems, hairlines, diagonals,
bowls and serifs), so the logo and the big titles have letterforms of their own instead of the
small text font scaled up.

Every glyph is described in units where the cap height is 100 (y runs down, the baseline is at
100), rendered large, and then reduced to hard pixels at whatever height is asked for."""
import math

from PIL import Image, ImageDraw

T = 15.0     # thick strokes
H = 6.0      # hairlines
SER = 13.0   # half the width of a serif
SS = 8       # supersampling


class Glyph:
    def __init__(self, width):
        self.w = width
        self.polys = []
        self.dots = []

    # ---- strokes
    def stem(self, x, y0=0.0, y1=100.0, w=T):
        self.polys.append([(x - w / 2, y0), (x + w / 2, y0), (x + w / 2, y1), (x - w / 2, y1)])
        return self

    def bar(self, x0, x1, y, w=H):
        self.polys.append([(x0, y - w / 2), (x1, y - w / 2), (x1, y + w / 2), (x0, y + w / 2)])
        return self

    def diag(self, x0, y0, x1, y1, w=T):
        self.polys.append([(x0 - w / 2, y0), (x0 + w / 2, y0), (x1 + w / 2, y1), (x1 - w / 2, y1)])
        return self

    def arc(self, cx, cy, rx, ry, a0, a1, ws=T, wt=H):
        """A piece of an elliptical ring: thick at the sides, thin at top and bottom."""
        outer, inner = [], []
        n = max(8, int(abs(a1 - a0) / 4))
        for k in range(n + 1):
            a = math.radians(a0 + (a1 - a0) * k / n)
            th = wt + (ws - wt) * abs(math.cos(a)) ** 1.4
            outer.append((cx + (rx + th / 2) * math.cos(a), cy + (ry + th / 2) * math.sin(a)))
            inner.append((cx + (rx - th / 2) * math.cos(a), cy + (ry - th / 2) * math.sin(a)))
        self.polys.append(outer + inner[::-1])
        return self

    def sweep(self, pts, w0, w1, mid=None):
        """A brush drawn along a path: w0 at the ends, `mid` (or w1) in the middle."""
        n = len(pts)
        for k, (x, y) in enumerate(pts):
            u = k / max(1, n - 1)
            w = w0 + (w1 - w0) * u if mid is None else w0 + (mid - w0) * math.sin(math.pi * u) ** 1.3
            self.dots.append((x, y, w / 2))
        return self

    def serif(self, x, top=False, half=SER, w=H - 1):
        y = w / 2 if top else 100 - w / 2
        self.bar(x - half, x + half, y, w)
        # bracketed: a little flare where the serif meets the stem
        s = 1 if top else -1
        yb = w if top else 100 - w
        self.polys.append([(x - half * 0.75, yb), (x + half * 0.75, yb), (x + 4, yb + s * 8), (x - 4, yb + s * 8)])
        return self

    def dot(self, x, y, r):
        self.dots.append((x, y, r))
        return self

    def poly(self, pts):
        self.polys.append(pts)
        return self

    # ---- to pixels
    def render(self, cap, pad_top=1, pad_bottom=4):
        k = cap / 100.0 * SS
        w = int(math.ceil(self.w * cap / 100.0))
        im = Image.new("L", (w * SS, (cap + pad_top + pad_bottom) * SS), 0)
        d = ImageDraw.Draw(im)
        oy = pad_top * SS
        for p in self.polys:
            d.polygon([(x * k, y * k + oy) for x, y in p], fill=255)
        for (x, y, r) in self.dots:
            d.ellipse([(x - r) * k, (y - r) * k + oy, (x + r) * k, (y + r) * k + oy], fill=255)
        small = im.resize((w, cap + pad_top + pad_bottom), Image.BOX)
        return small.point(lambda v: 255 if v >= 112 else 0)


def _ring(cx, cy, rx, ry, a0, a1, n=40):
    return [(cx + rx * math.cos(math.radians(a0 + (a1 - a0) * k / n)), cy + ry * math.sin(math.radians(a0 + (a1 - a0) * k / n))) for k in range(n + 1)]


def glyphs():
    g = {}
    t2 = H + 1.5   # the thin strokes of diagonals and stems carry a little more weight than a hairline

    a = Glyph(92); a.diag(45, 0, 12, 100, t2); a.diag(44, 0, 78, 100, T); a.bar(27, 64, 66); a.serif(12, half=11); a.serif(78); g["A"] = a
    b = Glyph(80); b.stem(21); b.bar(8, 44, 3); b.bar(21, 44, 49); b.bar(8, 48, 97)
    b.arc(44, 26, 20, 23, -90, 90, T - 2, H); b.arc(48, 73, 23, 24, -90, 90, T, H); g["B"] = b
    c = Glyph(90); c.arc(48, 50, 37, 47, 38, 322, T, H + 1); c.stem(79, 12, 32, H); c.stem(80, 70, 86, H); g["C"] = c
    d = Glyph(96); d.stem(21); d.bar(8, 46, 3); d.bar(8, 46, 97); d.arc(46, 50, 35, 47, -90, 90, T, H); g["D"] = d
    e = Glyph(74); e.stem(21); e.bar(8, 62, 3); e.bar(21, 52, 49); e.bar(8, 64, 97)
    e.stem(62, 0, 18, H); e.stem(64, 82, 100, H); e.stem(52, 40, 58, H); g["E"] = e
    f = Glyph(70); f.stem(21); f.bar(8, 60, 3); f.bar(21, 50, 49); f.stem(60, 0, 18, H); f.stem(50, 40, 58, H); f.serif(21); g["F"] = f
    gg = Glyph(98); gg.arc(48, 50, 37, 47, 36, 322, T, H + 1); gg.stem(79, 12, 32, H); gg.stem(80, 56, 92, T - 2); gg.bar(66, 92, 57, H); g["G"] = gg
    h = Glyph(100); h.stem(21); h.stem(79); h.bar(21, 79, 49)
    for x in (21, 79):
        h.serif(x); h.serif(x, True)
    g["H"] = h
    i = Glyph(42); i.stem(21); i.serif(21); i.serif(21, True); g["I"] = i
    j = Glyph(56); j.stem(35, 0, 76); j.serif(35, True); j.sweep(_ring(16, 76, 19, 19, 0, 140), T, H + 2); g["J"] = j
    k = Glyph(92); k.stem(21); k.diag(74, 0, 28, 56, t2); k.diag(40, 44, 80, 100, T)
    k.serif(21); k.serif(21, True); k.serif(74, True, half=10); k.serif(80, half=12); g["K"] = k
    el = Glyph(72); el.stem(21); el.bar(8, 64, 97); el.stem(64, 80, 100, H); el.serif(21, True); g["L"] = el
    m = Glyph(120); m.stem(17, 0, 100, t2); m.diag(20, 0, 60, 94, T); m.diag(100, 0, 60, 94, t2); m.stem(103)
    m.serif(17, half=10); m.serif(103); m.serif(13, True, half=8); m.serif(107, True, half=8); g["M"] = m
    n = Glyph(102); n.stem(19, 0, 100, t2); n.diag(22, 0, 80, 100, T); n.stem(83, 0, 100, t2)
    n.serif(19, half=10); n.serif(15, True, half=8); n.serif(83, True, half=10); g["N"] = n
    o = Glyph(104); o.arc(52, 50, 39, 47, 0, 360, T, H + 1); g["O"] = o
    p = Glyph(76); p.stem(21); p.bar(8, 44, 3); p.bar(21, 44, 55); p.arc(44, 29, 21, 26, -90, 90, T - 1, H); p.serif(21); g["P"] = p
    q = Glyph(104); q.arc(52, 50, 39, 47, 0, 360, T, H + 1); q.diag(58, 86, 96, 118, T - 3); g["Q"] = q
    r = Glyph(88); r.stem(21); r.bar(8, 44, 3); r.bar(21, 46, 53); r.arc(44, 28, 21, 25, -90, 90, T - 1, H)
    r.diag(44, 53, 78, 100, T); r.serif(21); r.serif(80, half=10); g["R"] = r
    s = Glyph(72)
    spine = _ring(37, 27, 21, 21, -32, -270, 34) + _ring(37, 73, 22, 22, -90, 148, 36)[1:]
    s.sweep(spine, H + 1, H + 1, mid=T + 1); s.stem(60, 10, 28, H); s.stem(13, 72, 90, H); g["S"] = s
    t = Glyph(88); t.stem(44); t.bar(6, 82, 3); t.stem(7, 0, 18, H); t.stem(81, 0, 18, H); t.serif(44); g["T"] = t
    u = Glyph(98); u.stem(21, 0, 64); u.stem(78, 0, 64, t2); u.serif(21, True); u.serif(78, True, half=10)
    u.sweep(_ring(49.5, 64, 28.5, 30, 180, 0), T, t2); g["U"] = u
    v = Glyph(92); v.diag(14, 0, 47, 100, T); v.diag(80, 0, 48, 100, t2); v.serif(14, True); v.serif(80, True, half=10); g["V"] = v
    w = Glyph(132); w.diag(12, 0, 40, 100, T); w.diag(66, 6, 42, 100, t2); w.diag(66, 0, 94, 100, T); w.diag(122, 0, 96, 100, t2)
    w.serif(12, True); w.serif(122, True, half=10); g["W"] = w
    x = Glyph(92); x.diag(16, 0, 76, 100, T); x.diag(76, 0, 16, 100, t2)
    x.serif(16, True); x.serif(76, True, half=10); x.serif(16, half=10); x.serif(76); g["X"] = x
    y = Glyph(90); y.diag(12, 0, 45, 54, T); y.diag(80, 0, 46, 54, t2); y.stem(45, 52, 100); y.serif(12, True); y.serif(80, True, half=10); y.serif(45); g["Y"] = y
    z = Glyph(80); z.bar(10, 72, 3); z.bar(8, 74, 97); z.diag(64, 0, 16, 100, T); z.stem(11, 0, 18, H); z.stem(73, 82, 100, H); g["Z"] = z

    ap = Glyph(28); ap.dot(14, 9, 8); ap.poly([(20, 6), (22, 14), (12, 34), (8, 32), (15, 16)]); g["'"] = ap
    co = Glyph(30); co.dot(14, 92, 8); co.poly([(20, 90), (22, 98), (12, 118), (8, 116), (15, 100)]); g[","] = co
    pe = Glyph(28); pe.dot(14, 92, 8); g["."] = pe
    cl = Glyph(28); cl.dot(14, 92, 8); cl.dot(14, 42, 8); g[":"] = cl
    hy = Glyph(46); hy.bar(8, 38, 62, H + 3); g["-"] = hy
    ex = Glyph(30); ex.poly([(8, 0), (22, 0), (18, 68), (12, 68)]); ex.dot(15, 92, 8); g["!"] = ex
    qu = Glyph(66); qu.sweep(_ring(32, 26, 20, 21, -160, 60, 30), H + 2, H + 2, mid=T); qu.stem(32, 52, 70, H + 3); qu.dot(32, 92, 8); g["?"] = qu
    return g


SPACE = 38


def text_mask(text, cap, track=1):
    """An 'L' image of a line of text set in the display capitals."""
    gl = glyphs()
    parts, x = [], 0
    for ch in text.upper():
        if ch == " ":
            x += int(round(SPACE * cap / 100.0))
            continue
        m = gl[ch].render(cap)
        parts.append((x, m))
        x += m.width + track
    out = Image.new("L", (max(1, x), cap + 5), 0)
    for x0, m in parts:
        out.paste(255, (x0, 0), m)
    return out
