"""Shared pixel-drawing helpers for the art generator."""
import math
import os

import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SPR = os.path.join(ROOT, "assets", "sprites")
META = {}  # sheet name -> dict, written to assets/sheet_meta.gd


def C(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def ramp(dark, base, light):
    return (C(dark), C(base), C(light))


def mix(c1, c2, t):
    return tuple(int(round(c1[i] + (c2[i] - c1[i]) * t)) for i in range(4))


def darker(rp, t=0.28, toward="1a1c2c"):
    return tuple(mix(c, C(toward), t) for c in rp)


def vec(a, l=1.0):
    """Angle in degrees: 0 = down, 90 = forward (+x), 180 = up."""
    r = math.radians(a)
    return (math.sin(r) * l, math.cos(r) * l)


def add(p, q):
    return (p[0] + q[0], p[1] + q[1])


def ipt(p):
    return (int(round(p[0])), int(round(p[1])))


OUTLINE = C("082230")  # the palette's deep teal, not black


class Mask:
    """1-bit layer: draw shapes, then shade() turns it into bevelled colour."""

    def __init__(self, size):
        self.im = Image.new("L", size, 0)
        self.d = ImageDraw.Draw(self.im)

    def limb(self, p0, p1, w):
        p0, p1 = ipt(p0), ipt(p1)
        self.d.line([p0, p1], fill=255, width=w)
        r = (w - 1) / 2.0
        for p in (p0, p1):
            self.d.ellipse([p[0] - r, p[1] - r, p[0] + r, p[1] + r], fill=255)

    def circle(self, p, r):
        p = ipt(p)
        self.d.ellipse([p[0] - r, p[1] - r, p[0] + r, p[1] + r], fill=255)

    def ellipse(self, x0, y0, x1, y1):
        self.d.ellipse([x0, y0, x1, y1], fill=255)

    def poly(self, pts):
        self.d.polygon([ipt(p) for p in pts], fill=255)

    def rect(self, x0, y0, x1, y1, fill=255):
        self.d.rectangle([x0, y0, x1, y1], fill=fill)


def shade(mask, rp):
    """Light from the upper left: lit edges take the light tone, far edges the dark one."""
    a = np.asarray(mask) > 0
    up = np.zeros_like(a); up[1:] = a[:-1]
    dn = np.zeros_like(a); dn[:-1] = a[1:]
    lf = np.zeros_like(a); lf[:, 1:] = a[:, :-1]
    rt = np.zeros_like(a); rt[:, :-1] = a[:, 1:]
    out = np.zeros(a.shape + (4,), np.uint8)
    out[a] = rp[1]
    out[a & ~(dn & rt)] = rp[0]
    out[a & ~(up & lf)] = rp[2]
    return Image.fromarray(out, "RGBA")


def outline(img, col=OUTLINE):
    a = np.asarray(img).copy()
    op = a[..., 3] > 0
    nb = np.zeros_like(op)
    nb[1:] |= op[:-1]; nb[:-1] |= op[1:]; nb[:, 1:] |= op[:, :-1]; nb[:, :-1] |= op[:, 1:]
    a[nb & ~op] = col
    return Image.fromarray(a, "RGBA")


def ground(img, oy):
    """Shift the image vertically so its lowest opaque row rests on row oy-1."""
    a = np.asarray(img)
    rows = np.where(a[..., 3].any(axis=1))[0]
    if len(rows) == 0:
        return img
    out = Image.new("RGBA", img.size)
    out.paste(img, (0, (oy - 1) - int(rows[-1])))
    return out


def put(img, mask, rp):
    img.alpha_composite(shade(mask.im, rp))


def sheet(name, rows, fw, fh, ox, oy, extra=None, folder=""):
    """rows: list of (anim, [frames], fps, loop). Saves the PNG and records metadata."""
    cols = max(len(r[1]) for r in rows)
    im = Image.new("RGBA", (cols * fw, len(rows) * fh))
    anims = {}
    for r, (anim, frames, fps, loop) in enumerate(rows):
        for c, f in enumerate(frames):
            im.paste(f, (c * fw, r * fh))
        anims[anim] = [r, len(frames), fps, loop]
    rel = os.path.join(folder, name + ".png") if folder else name + ".png"
    save(im, rel)
    META[name] = {"path": "res://assets/sprites/" + rel.replace("\\", "/"), "fw": fw, "fh": fh,
                  "ox": ox, "oy": oy, "anims": anims}
    if extra:
        META[name].update(extra)


def save(im, rel):
    import palette
    path = os.path.join(SPR, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    palette.apply(im, rel).save(path)


def gd(v, ind=0):
    """Serialise a Python value as a GDScript literal."""
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return repr(v)
    if isinstance(v, str):
        return '"' + v + '"'
    if isinstance(v, (list, tuple)):
        return "[" + ", ".join(gd(x, 2) for x in v) + "]"
    if isinstance(v, dict):
        pad = "\t" * (ind + 1)
        if ind >= 2:
            return "{" + ", ".join(gd(k) + ": " + gd(x, ind + 1) for k, x in v.items()) + "}"
        return "{\n" + "".join(pad + gd(k) + ": " + gd(x, ind + 1) + ",\n" for k, x in v.items()) + "\t" * ind + "}"
    raise TypeError(type(v))
