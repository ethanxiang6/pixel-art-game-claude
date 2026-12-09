"""Every enemy has its own sheet, drawn here: no enemy is a recolour of another.

Beasts are each drawn by their own function (a `f(**pose)` that returns one frame). Enemies that
walk on two legs use the humanoid rig from chars.py, but each has its own head, gear, weapon and
its own attack animation. Their projectiles are in the "eshot" sheet at the bottom.
"""
import math

from PIL import Image, ImageDraw

import chars
from chars import FH, FW, HURT, IDLE, OX, OY, frames_idle, frames_run, humanoid
from px import C, Mask, ground, mix, outline, put, ramp, sheet

INK = C("031a39")


def cv(w, h):
    return Image.new("RGBA", (w, h))


def fade(img, k):
    if k <= 0:
        return img
    a = img.split()[3].point(lambda v: int(v * max(0.0, 1.0 - k)))
    img.putalpha(a)
    return img


def creature(name, f, w, h, ox, oy, anims):
    sheet(name, [(a, [f(**p) for p in poses], fps, loop) for a, poses, fps, loop in anims], w, h, ox, oy, folder="enemies")


def eyes(d, pts, col=INK, glint=None):
    for (x, y) in pts:
        d.rectangle([x, y, x + 1, y + 2], fill=col)
        if glint:
            d.point((x, y), fill=C(glint))


# ------------------------------------------------------------------ things that hop, slide and ooze

def frost_slime():
    """A block of living ice. It does not hop: it slides."""
    rp = ramp("2d648d", "9ac9e5", "fbf7ee")

    def f(skew=0, spikes=0, crack=0, shatter=0.0):
        im = cv(36, 32); m = Mask((36, 32))
        if shatter:
            for k in range(5):
                x = 18 + (k - 2) * (4 + shatter * 5); y = 27 - (2 - abs(k - 2)) * shatter * 3
                m.poly([(x - 3, y), (x, y - 7 + shatter * 4), (x + 3, y)])
            put(im, m, rp)
            return fade(outline(im), shatter * 0.7)
        m.poly([(9 + skew, 13), (26 + skew, 13), (30, 27), (5, 27)])
        for k, x in enumerate((10, 15, 21)):
            m.poly([(x + skew, 14), (x + 3 + skew, 8 - spikes * (2 + k % 2)), (x + 6 + skew, 14)])
        put(im, m, rp); d = ImageDraw.Draw(im)
        d.line([(12 + skew, 16), (21 + skew, 16), (25, 24)], fill=rp[2])
        eyes(d, [(13 + skew // 2, 19), (20 + skew // 2, 19)])
        if crack:
            d.line([(18, 14), (16, 19), (19, 23), (17, 27)], fill=rp[0])
        return outline(im)

    creature("frost_slime", f, 36, 32, 18, 28, [
        ("idle", [dict(), dict(spikes=1), dict(), dict()], 4, True),
        ("run", [dict(skew=3), dict(skew=4, spikes=1), dict(skew=2), dict()], 9, True),
        ("attack", [dict(spikes=1), dict(spikes=2), dict(spikes=3), dict(spikes=1)], 8, False),
        ("hurt", [dict(crack=1, skew=-2), dict(crack=1)], 8, False),
        ("death", [dict(crack=1), dict(shatter=0.3), dict(shatter=0.6), dict(shatter=1.0)], 8, False)])


def vine_slime():
    """A snapping bulb on a knot of roots."""
    green = ramp("155f4e", "48a97f", "68d081"); leaf = ramp("2a5432", "76955d", "b0c962")

    def f(sq=0.0, gape=0, sway=0, wilt=0.0):
        im = cv(36, 36); m = Mask((36, 36))
        ry = 9 * (1 - sq * 0.25) * (1 - wilt * 0.6); rx = 10 * (1 + sq * 0.2); cy = 30 - ry - 2
        for s in (-1, 1):   # leaf collar and root feet
            m.poly([(18 + s * 4, 29), (18 + s * 15, 26 + wilt * 4), (18 + s * 12, 31), (18 + s * 5, 32)])
        put(im, m, leaf)
        m = Mask((36, 36)); m.ellipse(18 - rx, cy - ry, 18 + rx, cy + ry)
        put(im, m, green)
        m = Mask((36, 36))
        top = cy - ry
        m.poly([(17, top + 1), (12 + sway, top - 8 + wilt * 6), (16, top - 2)]); m.poly([(19, top + 1), (25 + sway, top - 7 + wilt * 6), (21, top - 2)])
        put(im, m, leaf); d = ImageDraw.Draw(im)
        if gape:
            d.polygon([(18 - rx + 2, cy), (18 + rx - 2, cy), (18 + rx - 4, cy + gape * 2), (18 - rx + 4, cy + gape * 2)], fill=C("421c2b"))
            for x in range(int(18 - rx + 4), int(18 + rx - 3), 4):
                d.polygon([(x, cy), (x + 3, cy), (x + 1, cy + 3)], fill=C("fbf7ee"))
        else:
            d.line([(18 - rx + 3, cy + 1), (18 + rx - 3, cy + 1)], fill=C("0d2922"))
        eyes(d, [(14, int(cy - 5)), (21, int(cy - 5))], C("fede5e") if not wilt else INK)
        return fade(outline(im), wilt * 0.5)

    creature("vine_slime", f, 36, 36, 18, 33, [
        ("idle", [dict(), dict(sway=1), dict(sq=0.2), dict(sway=-1)], 5, True),
        ("run", [dict(sq=0.6), dict(sq=-0.6, sway=-1), dict(sq=-0.3, gape=1), dict(sq=0.5)], 8, True),
        ("attack", [dict(sq=0.4), dict(sq=-0.5, gape=2), dict(sq=-0.3, gape=3), dict(sq=0.3, gape=1)], 8, False),
        ("hurt", [dict(sq=0.5, sway=-2), dict(sq=-0.2, sway=2)], 8, False),
        ("death", [dict(sq=0.3, wilt=0.2), dict(wilt=0.5), dict(wilt=0.8), dict(wilt=1.0)], 7, False)])


def sand_slime():
    """A dune that watches. Only the eye-stalks show until it rears."""
    sand = ramp("a87755", "e3c48e", "f5e7c3")

    def f(up=0.0, ripple=0, snap=0, sink=0.0):
        im = cv(40, 26); m = Mask((40, 26))
        h = (5 + up * 11) * (1 - sink)
        m.poly([(4, 23), (11 + ripple, 23 - h * 0.6), (20, 23 - h), (29 + ripple, 23 - h * 0.55), (36, 23)])
        put(im, m, sand); d = ImageDraw.Draw(im)
        for x, y in ((9, 21), (15, 19), (26, 20), (31, 22), (21, 22)):
            d.point((x + ripple, y), fill=sand[0])
        if not sink:
            for s in (-1, 1):
                bx = 20 + s * 5; top = 23 - h - 6 - up * 2
                d.line([(bx, 23 - h + 2), (bx + s, top)], fill=C("7c634f"))
                d.rectangle([bx + s - 1, top - 2, bx + s + 1, top], fill=C("fbf7ee")); d.point((bx + s, top - 1), fill=INK)
        if snap and up > 0.4:
            d.polygon([(13, 23 - h * 0.5), (27, 23 - h * 0.5), (24, 23 - h * 0.5 + snap * 2), (16, 23 - h * 0.5 + snap * 2)], fill=C("463b36"))
            for x in (15, 19, 23):
                d.point((x, 23 - h * 0.5 + 1), fill=C("fbf7ee"))
        return fade(outline(im), sink * 0.6)

    creature("sand_slime", f, 40, 26, 20, 23, [
        ("idle", [dict(), dict(ripple=1), dict(), dict(ripple=-1)], 4, True),
        ("run", [dict(up=0.2, ripple=2), dict(up=0.35), dict(up=0.2, ripple=-2), dict(up=0.1)], 10, True),
        ("attack", [dict(up=0.5), dict(up=1.0, snap=1), dict(up=1.0, snap=3), dict(up=0.6, snap=1)], 8, False),
        ("hurt", [dict(up=0.6, ripple=-2), dict(up=0.3, ripple=2)], 8, False),
        ("death", [dict(up=0.4), dict(sink=0.3), dict(sink=0.6), dict(sink=0.95)], 7, False)])


def cave_slime():
    """A tall drip of cave-ooze with one lamp of an eye."""
    ooze = ramp("1b3740", "2e5c69", "3ea0af")

    def f(st=0.0, look=0, drip=0, melt=0.0):
        im = cv(28, 38); m = Mask((28, 38))
        h = (17 + st * 9) * (1 - melt); w = (8 - st * 2) * (1 + melt * 0.8)
        m.ellipse(14 - w, 33 - min(h, 12), 14 + w, 35)
        m.poly([(14 - w + 1, 30), (14, 34 - h), (14 + w - 1, 30)])
        if drip:
            m.ellipse(4, 27 + drip, 7, 31 + drip); m.ellipse(21, 28 + drip, 23, 31 + drip)
        put(im, m, ooze); d = ImageDraw.Draw(im)
        if melt < 0.5:
            ey = 33 - min(h, 12) * 0.6
            d.ellipse([11 + look, ey - 3, 17 + look, ey + 3], fill=C("fbf7ee")); d.ellipse([13 + look * 2, ey - 1, 15 + look * 2, ey + 1], fill=C("59cab7"))
        return fade(outline(im), melt * 0.6)

    creature("cave_slime", f, 28, 38, 14, 35, [
        ("idle", [dict(), dict(drip=1), dict(drip=2, look=1), dict(look=-1)], 4, True),
        ("run", [dict(st=-0.6), dict(st=1.0), dict(st=0.6, drip=1), dict(st=-0.8)], 7, True),
        ("attack", [dict(st=-0.6), dict(st=1.0, look=1), dict(st=0.8, look=1), dict(st=-0.4)], 7, False),
        ("hurt", [dict(st=-0.8, look=-1), dict(st=0.3)], 8, False),
        ("death", [dict(st=-0.5), dict(melt=0.3), dict(melt=0.6), dict(melt=0.9)], 7, False)])


def crystal_slime():
    """A geode that walks: a shell of rock with a crown of crystal."""
    rock = ramp("3f3d54", "57575d", "8b8b89"); gem = ramp("4c589e", "c7a3d9", "fbf7ee")

    def f(sq=0.0, glow=0, lean=0, crumble=0.0):
        im = cv(38, 34); m = Mask((38, 34))
        bh = 11 * (1 - sq * 0.2) * (1 - crumble * 0.7)
        if not crumble or crumble < 0.9:
            for k, (x, a, ln) in enumerate(((11, -28, 9), (16, -8, 13), (22, 10, 11), (27, 30, 8))):
                ln = (ln + glow * 2) * (1 - crumble); r = math.radians(a + lean * 3)
                tip = (x + math.sin(r) * ln, 30 - bh - math.cos(r) * ln)
                m.poly([(x - 2, 30 - bh + 2), tip, (x + 3, 30 - bh + 2)])
            put(im, m, gem)
        m = Mask((38, 34)); m.ellipse(6, 30 - bh * 2, 31, 34); m.rect(0, 31, 37, 33, fill=0)
        put(im, m, rock); d = ImageDraw.Draw(im)
        d.line([(12, 27), (17, 25), (22, 27), (26, 25)], fill=INK)
        if crumble < 0.5:
            eyes(d, [(14, 27), (22, 27)], C("c7a3d9"))
        if glow > 1:
            for x, y in ((8, 12), (20, 5), (30, 11)):
                d.line([(x - 2, y), (x + 2, y)], fill=C("fbf7ee")); d.line([(x, y - 2), (x, y + 2)], fill=C("fbf7ee"))
        return fade(outline(im), crumble * 0.5)

    creature("crystal_slime", f, 38, 34, 19, 31, [
        ("idle", [dict(), dict(glow=1), dict(), dict(lean=1)], 4, True),
        ("run", [dict(sq=0.5, lean=-1), dict(sq=-0.4), dict(sq=-0.2, lean=1), dict(sq=0.5)], 7, True),
        ("attack", [dict(glow=1), dict(glow=2), dict(glow=3), dict(glow=1)], 8, False),
        ("hurt", [dict(sq=0.5, lean=-2), dict(lean=2)], 8, False),
        ("death", [dict(sq=0.4), dict(crumble=0.4), dict(crumble=0.7), dict(crumble=1.0)], 7, False)])


def lava_slime():
    """Molten rock with a crust that keeps breaking."""
    hot = ramp("c1523c", "f89646", "fede5e"); crust = ramp("421c2b", "5c3e54", "57575d")

    def f(sq=0.0, bubble=0, split=0, cool=0.0):
        im = cv(34, 30); m = Mask((34, 30))
        bw = 11 * (1 + sq * 0.25 + cool * 0.3); bh = 13 * (1 - sq * 0.3) * (1 - cool * 0.6)
        m.ellipse(17 - bw, 26 - bh, 17 + bw, 26 + bh * 0.3); m.rect(0, 27, 33, 29, fill=0)
        put(im, m, hot if cool < 0.5 else crust)
        m = Mask((34, 30))
        for k, x in enumerate((9, 15, 21)):
            m.poly([(x - split, 26 - bh + 1 + k % 2), (x + 5, 26 - bh - 1 + (k == 1) * -1), (x + 6 + split, 26 - bh + 5), (x + 1, 26 - bh + 6)])
        put(im, m, crust); d = ImageDraw.Draw(im)
        if cool < 0.5:
            eyes(d, [(13, 20), (20, 20)], C("fbf7ee"))
            if bubble:
                d.ellipse([24, 14 - bubble * 2, 27, 17 - bubble * 2], outline=C("fede5e")); d.point((7, 12 - bubble), fill=C("f89646"))
            d.line([(8, 26), (8, 27)], fill=hot[1]); d.line([(25, 25), (25, 27)], fill=hot[1])
        return fade(outline(im), max(0.0, cool - 0.6))

    creature("lava_slime", f, 34, 30, 17, 27, [
        ("idle", [dict(), dict(bubble=1), dict(bubble=2, split=1), dict(split=1)], 5, True),
        ("run", [dict(sq=0.6), dict(sq=-0.5, split=1), dict(sq=-0.3, bubble=1), dict(sq=0.6)], 8, True),
        ("attack", [dict(sq=0.5), dict(sq=-0.5, split=2, bubble=2), dict(sq=-0.3, split=2), dict(sq=0.5)], 8, False),
        ("hurt", [dict(sq=0.5, split=2), dict(sq=-0.2, split=1)], 8, False),
        ("death", [dict(sq=0.3), dict(cool=0.4), dict(cool=0.7), dict(cool=1.0)], 6, False)])


def void_slime():
    """A puddle of the dark with too many eyes."""
    dark = ramp("031a39", "3f3d54", "6d63c6")

    def f(sq=0.0, shut=-1, reach=0, gone=0.0):
        im = cv(38, 30); m = Mask((38, 30))
        h = 9 * (1 - sq * 0.3)
        m.poly([(4, 26), (8, 26 - h * 0.7), (14, 26 - h), (20, 26 - h * 0.8), (26, 26 - h * 1.1), (31, 26 - h * 0.6), (35, 26)])
        for k, x in enumerate((9, 18, 28)):
            ln = 4 + reach * 3 + (k % 2) * 2
            m.limb((x, 26 - h * 0.7), (x + (k - 1) * reach, 26 - h - ln), 2)
        put(im, m, dark); d = ImageDraw.Draw(im)
        for k, (x, y, r) in enumerate(((11, 21, 2), (19, 19, 3), (27, 21, 2), (23, 24, 1))):
            if k == shut:
                d.line([(x - r, y), (x + r, y)], fill=C("c7a3d9"))
            else:
                d.ellipse([x - r, y - r, x + r, y + r], fill=C("fbf7ee")); d.point((x, y), fill=C("b63a49"))
        return fade(outline(im), gone)

    creature("void_slime", f, 38, 30, 19, 27, [
        ("idle", [dict(), dict(shut=0), dict(reach=1), dict(shut=2)], 5, True),
        ("run", [dict(gone=0.3), dict(gone=0.7, sq=0.5), dict(gone=0.7, sq=-0.4), dict(gone=0.3)], 9, True),
        ("attack", [dict(reach=1), dict(reach=2, sq=-0.4), dict(reach=3, sq=-0.5), dict(reach=1)], 8, False),
        ("hurt", [dict(sq=0.5, shut=1), dict(shut=3)], 8, False),
        ("death", [dict(shut=1, gone=0.2), dict(shut=0, gone=0.5, sq=0.5), dict(gone=0.75, sq=0.8), dict(gone=0.95, sq=1.0)], 7, False)])


# ------------------------------------------------------------------ things that float and cast

def frost_wisp():
    """A snowflake with a face."""
    def f(rot=0, ext=0, gone=0.0, hurt=0):
        im = cv(34, 34); d = ImageDraw.Draw(im); c = 17
        d.ellipse([c - 11, c - 11, c + 11, c + 11], fill=C("9ac9e5", 60))
        for k in range(6):
            a = math.radians(rot + k * 60); ln = 10 + ext
            ex, ey = c + math.cos(a) * ln, c + math.sin(a) * ln
            d.line([(c, c), (ex, ey)], fill=C("c2d9fa"), width=2)
            for s in (-1, 1):
                b = a + s * 0.9; mx, my = c + math.cos(a) * ln * 0.6, c + math.sin(a) * ln * 0.6
                d.line([(mx, my), (mx + math.cos(b) * 4, my + math.sin(b) * 4)], fill=C("fbf7ee"))
        d.polygon([(c - 5, c), (c - 2, c - 5), (c + 3, c - 5), (c + 5, c), (c + 3, c + 5), (c - 2, c + 5)], fill=C("fbf7ee"), outline=C("2d648d"))
        eyes(d, [(c - 3, c - 1), (c + 1, c - 1)], C("b63a49") if hurt else INK)
        return fade(im, gone)

    creature("frost_wisp", f, 34, 34, 17, 17, [
        ("idle", [dict(rot=r) for r in (0, 15, 30, 45)], 6, True),
        ("run", [dict(rot=r) for r in (0, 20, 40)], 10, True),
        ("attack", [dict(ext=1), dict(ext=3, rot=10), dict(ext=5, rot=20), dict(ext=1, rot=30)], 7, False),
        ("hurt", [dict(hurt=1, ext=-2), dict(hurt=1, rot=30)], 8, False),
        ("death", [dict(ext=2, gone=0.2), dict(ext=4, gone=0.5, rot=20), dict(ext=6, gone=0.75, rot=40), dict(ext=8, gone=0.95, rot=60)], 8, False)])


def sun_wisp():
    """A small, cross sun."""
    def f(rot=0, flare=0, gone=0.0, hurt=0):
        im = cv(38, 38); d = ImageDraw.Draw(im); c = 19
        d.ellipse([c - 13 - flare, c - 13 - flare, c + 13 + flare, c + 13 + flare], fill=C("fede5e", 50))
        for k in range(8):
            a = math.radians(rot + k * 45); ln = (13 if k % 2 == 0 else 10) + flare
            d.polygon([(c + math.cos(a - 0.22) * 7, c + math.sin(a - 0.22) * 7), (c + math.cos(a) * ln, c + math.sin(a) * ln),
                       (c + math.cos(a + 0.22) * 7, c + math.sin(a + 0.22) * 7)], fill=C("f89646" if k % 2 else "f5af51"))
        d.ellipse([c - 7, c - 7, c + 7, c + 7], fill=C("fede5e"), outline=C("c1523c"))
        d.line([(c - 5, c - 3), (c - 2, c - 2)], fill=C("78313c")); d.line([(c + 4, c - 3), (c + 1, c - 2)], fill=C("78313c"))
        eyes(d, [(c - 4, c - 1), (c + 2, c - 1)], C("78313c"))
        d.line([(c - 2, c + 4), (c + 2, c + 4)] if not hurt else [(c - 2, c + 3), (c, c + 5), (c + 2, c + 3)], fill=C("78313c"))
        return fade(im, gone)

    creature("sun_wisp", f, 38, 38, 19, 19, [
        ("idle", [dict(rot=r) for r in (0, 11, 22, 33)], 6, True),
        ("run", [dict(rot=r) for r in (0, 15, 30)], 10, True),
        ("attack", [dict(flare=1), dict(flare=3, rot=10), dict(flare=4, rot=22), dict(flare=1, rot=33)], 7, False),
        ("hurt", [dict(hurt=1, flare=-1), dict(hurt=1, rot=22)], 8, False),
        ("death", [dict(hurt=1, gone=0.2), dict(flare=3, gone=0.5), dict(flare=5, gone=0.8), dict(flare=6, gone=0.96)], 8, False)])


def ash_wisp():
    """A knot of smoke with two coals in it."""
    def f(i=0, puff=0, gone=0.0, hurt=0):
        im = cv(36, 36); d = ImageDraw.Draw(im)
        blobs = [(18, 15, 8), (11, 17, 6), (25, 17, 6), (15, 10, 5), (22, 10, 5), (18, 23, 5), (16 + (i % 2) * 3, 29, 3)]
        for shade_i, col in enumerate(("3f3d54", "57575d", "8b8b89")):
            for k, (x, y, r) in enumerate(blobs):
                r2 = r + puff - shade_i * 2
                wob = ((i + k) % 3) - 1
                if r2 > 0:
                    d.ellipse([x - r2 + wob - shade_i, y - r2 - shade_i, x + r2 + wob - shade_i, y + r2 - shade_i], fill=C(col))
        for x in (14, 21):
            d.rectangle([x, 15, x + 1, 17], fill=C("fede5e" if hurt else "f89646")); d.point((x, 14), fill=C("c1523c"))
        for k in range(3):
            d.point((6 + k * 11 + (i * 3) % 5, 4 + (k * 5 + i * 2) % 8), fill=C("f89646"))
        return fade(im, gone)

    creature("ash_wisp", f, 36, 36, 18, 17, [
        ("idle", [dict(i=k) for k in range(4)], 5, True),
        ("run", [dict(i=k) for k in range(4)], 8, True),
        ("attack", [dict(i=0, puff=1), dict(i=1, puff=2), dict(i=2, puff=3), dict(i=3, puff=1)], 6, False),
        ("hurt", [dict(i=0, hurt=1, puff=-1), dict(i=2, hurt=1)], 8, False),
        ("death", [dict(i=0, puff=1, gone=0.25), dict(i=1, puff=2, gone=0.5), dict(i=2, puff=3, gone=0.75), dict(i=3, puff=4, gone=0.95)], 7, False)])


def glow_wisp():
    """A lantern jellyfish that swims in air."""
    def f(pulse=0.0, t=0, gone=0.0, hurt=0):
        im = cv(32, 40); d = ImageDraw.Draw(im)
        w = 9 + pulse * 3; h = 9 - pulse * 2
        d.ellipse([16 - w - 3, 12 - h - 3, 16 + w + 3, 12 + h + 3], fill=C("c7a3d9", 50))
        for k in range(5):
            x = 16 + (k - 2) * (w / 2.6)
            pts = [(x + math.sin((y + t * 3 + k * 2) * 0.5) * 2, 13 + y) for y in range(0, 20 - (k % 2) * 5, 3)]
            d.line(pts, fill=C("818dc6" if k % 2 else "c7a3d9"))
        d.pieslice([16 - w, 12 - h, 16 + w, 12 + h], 180, 360, fill=C("6d63c6"))
        d.pieslice([16 - w + 2, 12 - h + 2, 16 + w - 2, 12 + h], 180, 360, fill=C("c7a3d9"))
        d.rectangle([16 - w, 12, 16 + w, 13], fill=C("4c589e"))
        for x in (12, 16, 20):
            d.point((x, 8), fill=C("fbf7ee" if not hurt else "f06376"))
        return fade(im, gone)

    creature("glow_wisp", f, 32, 40, 16, 14, [
        ("idle", [dict(pulse=p, t=k) for k, p in enumerate((0, 0.5, 1, 0.5))], 5, True),
        ("run", [dict(pulse=p, t=k * 2) for k, p in enumerate((1, 0, -0.5, 0.5))], 8, True),
        ("attack", [dict(pulse=-0.5), dict(pulse=-1, t=1), dict(pulse=1.5, t=2), dict(pulse=0.5, t=3)], 7, False),
        ("hurt", [dict(pulse=-1, hurt=1), dict(pulse=0.5, hurt=1, t=2)], 8, False),
        ("death", [dict(pulse=1, gone=0.2), dict(pulse=1.5, gone=0.5, t=1), dict(pulse=2, gone=0.75, t=2), dict(pulse=2.5, gone=0.95, t=3)], 7, False)])


def gale_wisp():
    """A whirlwind small enough to have a temper."""
    def f(i=0, wide=0, gone=0.0, hurt=0):
        im = cv(34, 40); d = ImageDraw.Draw(im)
        for k in range(7):
            y = 6 + k * 4.6; w = (13 - k * 1.7 + wide) * (1 + 0.15 * math.sin(i * 1.6 + k)); x = 17 + math.sin(i * 1.6 + k * 0.9) * (1 + k * 0.5)
            d.arc([x - w, y - 3, x + w, y + 3], 10 + (i * 40 + k * 50) % 360, 220 + (i * 40 + k * 50) % 360, fill=C("c2d9fa" if k % 2 else "fbf7ee"), width=2)
            d.arc([x - w, y - 3, x + w, y + 3], 230 + (i * 40 + k * 50) % 360, 330 + (i * 40 + k * 50) % 360, fill=C("83a2cd"))
        eyes(d, [(13, 8), (19, 8)], C("b63a49") if hurt else C("13304b"))
        return fade(im, gone)

    creature("gale_wisp", f, 34, 40, 17, 19, [
        ("idle", [dict(i=k) for k in range(4)], 8, True),
        ("run", [dict(i=k, wide=1) for k in range(4)], 12, True),
        ("attack", [dict(i=0, wide=1), dict(i=1, wide=3), dict(i=2, wide=4), dict(i=3, wide=1)], 8, False),
        ("hurt", [dict(i=0, hurt=1, wide=-2), dict(i=2, hurt=1)], 8, False),
        ("death", [dict(i=0, wide=2, gone=0.25), dict(i=1, wide=4, gone=0.5), dict(i=2, wide=6, gone=0.75), dict(i=3, wide=8, gone=0.95)], 8, False)])


def ember_wisp():
    """A horned skull that never stopped burning."""
    bone = ramp("b5abc0", "ecd5c0", "fbf7ee")

    def f(i=0, jaw=0, gone=0.0, hurt=0):
        im = cv(34, 38); d = ImageDraw.Draw(im)
        for col, shrink in (("c1523c", 0), ("f89646", 3), ("fede5e", 6)):
            pts = [(6 + shrink, 24)]
            for k in range(5):
                x = 7 + shrink + k * (20 - shrink * 2) / 4
                pts += [(x, 22), (x + 2 + ((i + k) % 3 - 1) * 2, 4 + shrink * 1.5 + ((i * 2 + k * 3) % 5))]
            pts += [(28 - shrink, 24)]
            d.polygon(pts, fill=C(col))
        m = Mask((34, 38)); m.ellipse(10, 14, 24, 27); m.rect(13, 25, 21, 29 + jaw)
        m.poly([(11, 17), (5, 11), (9, 20)]); m.poly([(23, 17), (29, 11), (25, 20)])
        put(im, m, bone); d = ImageDraw.Draw(im)
        for x in (13, 19):
            d.rectangle([x, 19, x + 2, 22], fill=INK); d.point((x + 1, 21), fill=C("fede5e" if hurt else "f89646"))
        d.point((17, 24), fill=INK)
        if jaw:
            d.rectangle([14, 27, 20, 27 + jaw], fill=C("421c2b"))
        for x in (14, 16, 18, 20):
            d.point((x, 29 + jaw), fill=INK)
        return fade(outline(im), gone)

    creature("ember_wisp", f, 34, 38, 17, 20, [
        ("idle", [dict(i=k) for k in range(4)], 8, True),
        ("run", [dict(i=k) for k in range(4)], 11, True),
        ("attack", [dict(i=0, jaw=1), dict(i=1, jaw=3), dict(i=2, jaw=4), dict(i=3, jaw=1)], 7, False),
        ("hurt", [dict(i=0, hurt=1, jaw=2), dict(i=2, hurt=1)], 8, False),
        ("death", [dict(i=0, jaw=2, gone=0.2), dict(i=1, jaw=4, gone=0.5), dict(i=2, jaw=5, gone=0.75), dict(i=3, jaw=6, gone=0.95)], 7, False)])


def light_wisp():
    """A mote of the upper air: wings, a halo, and shut eyes."""
    white = ramp("e3c48e", "f5e7c3", "fbf7ee")

    def f(wing=0.0, glow=0, gone=0.0, hurt=0):
        im = cv(44, 34); d = ImageDraw.Draw(im)
        d.ellipse([22 - 10 - glow, 18 - 10 - glow, 22 + 10 + glow, 18 + 10 + glow], fill=C("faeda0", 70))
        m = Mask((44, 34))
        for s in (-1, 1):
            tip = 18 - wing * 8
            m.poly([(22 + s * 5, 17), (22 + s * 13, tip - 3), (22 + s * 20, tip), (22 + s * 16, tip + 5), (22 + s * 18, tip + 9), (22 + s * 11, 22), (22 + s * 5, 21)])
        put(im, m, white)
        m = Mask((44, 34)); m.circle((22, 18), 6)
        put(im, m, ramp("f5af51", "faeda0", "fbf7ee")); d = ImageDraw.Draw(im)
        d.ellipse([15, 5 - glow, 29, 9 - glow], outline=C("fede5e"))
        if hurt:
            eyes(d, [(19, 17), (24, 17)], C("b63a49"))
        else:
            d.line([(18, 18), (20, 19), (21, 18)], fill=C("a87755")); d.line([(23, 18), (25, 19), (26, 18)], fill=C("a87755"))
        return fade(outline(im, C("a87755")), gone)

    creature("light_wisp", f, 44, 34, 22, 18, [
        ("idle", [dict(wing=w) for w in (1, 0.3, -0.6, 0.3)], 7, True),
        ("run", [dict(wing=w) for w in (1, -0.8, 1, -0.8)], 12, True),
        ("attack", [dict(wing=1, glow=1), dict(wing=1, glow=3), dict(wing=-1, glow=4), dict(wing=0, glow=1)], 6, False),
        ("hurt", [dict(wing=-1, hurt=1), dict(wing=0.5, hurt=1)], 8, False),
        ("death", [dict(wing=-1, hurt=1, gone=0.2), dict(wing=-1, glow=2, gone=0.5), dict(wing=-1, glow=4, gone=0.75), dict(wing=-1, glow=6, gone=0.95)], 7, False)])


def void_wisp():
    """An eye, trailing what used to hold it in a skull."""
    def f(look=0, lid=0.0, t=0, gone=0.0):
        im = cv(32, 42); d = ImageDraw.Draw(im)
        for k in range(4):
            x = 12 + k * 3
            pts = [(x + math.sin((y + t * 2 + k * 3) * 0.45) * (1 + y * 0.12), 20 + y) for y in range(0, 20 - (k % 2) * 6, 3)]
            d.line(pts, fill=C("78313c" if k % 2 else "6d63c6"))
        m = Mask((32, 42)); m.circle((16, 14), 9)
        put(im, m, ramp("b5abc0", "ecd5c0", "fbf7ee")); d = ImageDraw.Draw(im)
        d.line([(9, 9), (12, 12)], fill=C("f06376")); d.line([(23, 18), (20, 16)], fill=C("f06376"))
        d.ellipse([12 + look, 10, 20 + look, 18], fill=C("6d63c6")); d.ellipse([15 + look, 10, 17 + look, 18], fill=INK)
        if lid:
            d.pieslice([7, 5, 25, 23], 180, 360, fill=C("3f3d54")) if lid >= 1 else d.chord([7, 5, 25, 23], 200, 340, fill=C("3f3d54"))
        return fade(outline(im), gone)

    creature("void_wisp", f, 32, 42, 16, 14, [
        ("idle", [dict(t=0), dict(t=1, look=1), dict(t=2), dict(t=3, look=-1)], 5, True),
        ("run", [dict(t=k * 2, look=1) for k in range(4)], 9, True),
        ("attack", [dict(lid=0.5), dict(lid=1, t=1), dict(t=2, look=1), dict(t=3, look=1)], 6, False),
        ("hurt", [dict(lid=1), dict(lid=0.5, t=2)], 8, False),
        ("death", [dict(lid=0.5, gone=0.2), dict(lid=1, gone=0.5, t=1), dict(lid=1, gone=0.75, t=2), dict(lid=1, gone=0.95, t=3)], 7, False)])


# ------------------------------------------------------------------ things that fly at you

def jungle_bat():
    """Leafwing: its wings are two great leaves, veins and all."""
    fur = ramp("463b36", "7c634f", "a87755"); leaf = ramp("155f4e", "48a97f", "addb70")

    def f(up=0.0, hurt=0, gone=0.0):
        im = cv(48, 32); m = Mask((48, 32))
        for s in (-1, 1):
            tip = (24 + s * 21, 16 - up * 11)
            m.poly([(24 + s * 4, 15), (24 + s * 12, 9 - up * 7), tip, (24 + s * 13, 19 - up * 3), (24 + s * 5, 19)])
        put(im, m, leaf); d = ImageDraw.Draw(im)
        for s in (-1, 1):
            d.line([(24 + s * 4, 16), (24 + s * 20, 16 - up * 10)], fill=leaf[0])
            for k in (9, 14):
                d.line([(24 + s * k, 16 - up * 10 * k / 20), (24 + s * (k + 2), 12 - up * 9 * k / 20)], fill=leaf[0])
        m = Mask((48, 32)); m.ellipse(19, 11, 29, 23); m.poly([(20, 12), (17, 3), (23, 11)]); m.poly([(28, 12), (31, 3), (25, 11)])
        put(im, m, fur); d = ImageDraw.Draw(im)
        eyes(d, [(21, 15), (26, 15)], C("fbf7ee") if hurt else C("fede5e"))
        d.point((24, 19), fill=INK)
        return fade(outline(im), gone)

    creature("jungle_bat", f, 48, 32, 24, 16, [
        ("idle", [dict(up=1), dict(up=0.2), dict(up=-0.6), dict(up=0.2)], 9, True),
        ("run", [dict(up=1), dict(up=-0.8)], 12, True),
        ("attack", [dict(up=-0.8), dict(up=1), dict(up=-0.8)], 12, False),
        ("hurt", [dict(up=1, hurt=1), dict(up=-0.5, hurt=1)], 8, False),
        ("death", [dict(up=-0.8, hurt=1, gone=0.2), dict(up=-1, hurt=1, gone=0.55), dict(up=-1, hurt=1, gone=0.85)], 8, False)])


def cave_bat():
    """The ordinary kind. There are a great many of them."""
    skin = ramp("3f3d54", "5c3e54", "b5abc0")

    def f(up=0.0, hurt=0, gone=0.0):
        im = cv(38, 26); m = Mask((38, 26))
        m.ellipse(15, 9, 23, 19); m.poly([(16, 10), (15, 4), (19, 9)]); m.poly([(22, 10), (23, 4), (19, 9)])
        wy = 13 - up * 8
        for s in (-1, 1):
            m.poly([(19 + s * 3, 11), (19 + s * 10, wy - 3), (19 + s * 17, wy), (19 + s * 15, wy + 5), (19 + s * 12, wy + 2), (19 + s * 10, wy + 6), (19 + s * 7, wy + 3), (19 + s * 4, 17)])
        put(im, m, skin); d = ImageDraw.Draw(im)
        for x in (17, 21):
            d.point((x, 13), fill=C("fbf7ee") if hurt else C("f06376"))
        d.point((18, 16), fill=C("fbf7ee")); d.point((20, 16), fill=C("fbf7ee"))
        return fade(outline(im), gone)

    creature("cave_bat", f, 38, 26, 19, 13, [
        ("idle", [dict(up=1), dict(up=-0.6)], 10, True),
        ("run", [dict(up=1), dict(up=0), dict(up=-0.8)], 16, True),
        ("attack", [dict(up=-0.8), dict(up=1), dict(up=-0.8)], 14, False),
        ("hurt", [dict(up=1, hurt=1), dict(up=-0.5, hurt=1)], 8, False),
        ("death", [dict(up=-0.8, hurt=1, gone=0.2), dict(up=-1, hurt=1, gone=0.55), dict(up=-1, hurt=1, gone=0.85)], 8, False)])


def harpy():
    """A woman's head on a hawk's body. It hangs above you and then it stoops."""
    feather = ramp("7c634f", "e3c48e", "f5e7c3"); skin = ramp("a87755", "e0a193", "ecd5c0"); hair = ramp("78313c", "b63a49", "f06376")

    def f(flap=0.0, dive=0, hurt=0, gone=0.0):
        im = cv(64, 48); m = Mask((64, 48))
        for s in (-1, 1):
            y = 20 - flap * 12
            m.poly([(32 + s * 5, 20), (32 + s * 14, y - 6), (32 + s * 28, y - 2), (32 + s * 26, y + 4), (32 + s * 22, y + 2), (32 + s * 20, y + 8), (32 + s * 15, y + 5), (32 + s * 13, y + 11), (32 + s * 6, 27)])
        put(im, m, feather)
        m = Mask((64, 48)); m.poly([(27, 18), (37, 18), (36, 32), (32, 36 + dive * 2), (28, 32)])
        put(im, m, feather)
        m = Mask((64, 48)); m.poly([(26, 14), (22 - dive, 26 - dive * 2), (27, 20)]); m.ellipse(26, 7, 38, 16)
        put(im, m, hair)
        m = Mask((64, 48)); m.ellipse(28, 9, 37, 19)
        put(im, m, skin); d = ImageDraw.Draw(im)
        d.point((34, 13), fill=C("fbf7ee") if hurt else INK); d.point((31, 13), fill=C("fbf7ee") if hurt else INK)
        d.line([(31, 17), (34, 17)], fill=C("78313c"))
        for s in (-1, 1):   # talons
            fx = 32 + s * 3; fy = 35 + dive * 4
            d.line([(fx, 32), (fx, fy)], fill=C("f5af51")); d.line([(fx - 2, fy + 2), (fx, fy), (fx + 2, fy + 2)], fill=C("f5af51"))
        return fade(outline(im), gone)

    creature("harpy", f, 64, 48, 32, 24, [
        ("idle", [dict(flap=1), dict(flap=0.2), dict(flap=-0.7), dict(flap=0.2)], 7, True),
        ("run", [dict(flap=1), dict(flap=-0.8)], 9, True),
        ("attack", [dict(flap=1, dive=1), dict(flap=1, dive=2), dict(flap=0.8, dive=2), dict(flap=-0.5, dive=1)], 9, False),
        ("hurt", [dict(flap=-0.8, hurt=1), dict(flap=0.6, hurt=1)], 8, False),
        ("death", [dict(flap=-1, hurt=1, gone=0.2), dict(flap=-1, hurt=1, gone=0.55), dict(flap=-1, hurt=1, gone=0.85)], 7, False)])


def imp():
    """Horns, a tail, a fork and a grin."""
    red = ramp("78313c", "b63a49", "f06376"); wing = ramp("421c2b", "5c3e54", "78313c")

    def f(flap=0.0, jab=0, hurt=0, gone=0.0):
        im = cv(44, 42); m = Mask((44, 42))
        for s in (-1, 1):
            y = 16 - flap * 6
            m.poly([(22 + s * 5, 18), (22 + s * 14, y - 5), (22 + s * 17, y + 2), (22 + s * 13, y), (22 + s * 12, y + 5), (22 + s * 8, y + 3)])
        put(im, m, wing)
        m = Mask((44, 42)); m.limb((20, 30), (12, 34), 2); m.limb((12, 34), (9, 29), 2); m.poly([(9, 30), (5, 26), (11, 25)])
        m.ellipse(15, 19, 29, 33); m.ellipse(16, 9, 28, 21)
        m.poly([(17, 12), (14, 4), (20, 10)]); m.poly([(27, 12), (30, 4), (24, 10)])
        m.limb((19, 32), (18, 37), 3); m.limb((25, 32), (26, 37), 3)
        put(im, m, red); d = ImageDraw.Draw(im)
        eyes(d, [(19, 14), (24, 14)], C("fbf7ee") if hurt else C("fede5e"))
        d.line([(19, 18), (22, 19), (25, 18)], fill=INK)
        fx = 30 + jab * 4
        d.line([(fx - 8, 24), (fx + 8, 24)], fill=C("57575d"), width=1)
        for k in (-3, 0, 3):
            d.line([(fx + 5, 24 + k), (fx + 10, 24 + k)], fill=C("b1b3b4"))
        d.line([(fx + 5, 21), (fx + 5, 27)], fill=C("b1b3b4"))
        return fade(outline(im), gone)

    creature("imp", f, 44, 42, 22, 22, [
        ("idle", [dict(flap=1), dict(flap=-0.6)], 10, True),
        ("run", [dict(flap=1), dict(flap=0), dict(flap=-0.8)], 14, True),
        ("attack", [dict(flap=1, jab=-1), dict(flap=-0.6, jab=-1), dict(flap=1, jab=2), dict(flap=-0.6, jab=1)], 10, False),
        ("hurt", [dict(flap=-1, hurt=1), dict(flap=0.6, hurt=1)], 8, False),
        ("death", [dict(flap=-1, hurt=1, gone=0.2), dict(flap=-1, hurt=1, gone=0.55), dict(flap=-1, hurt=1, gone=0.85)], 8, False)])


def void_bat():
    """Not a bat. A flat shadow with one eye, swimming."""
    dark = ramp("031a39", "3f3d54", "6d63c6")

    def f(wave=0.0, hurt=0, gone=0.0):
        im = cv(52, 30); m = Mask((52, 30))
        m.poly([(26, 8), (40, 14 - wave * 5), (50, 12 - wave * 8), (42, 18 - wave * 3), (30, 21), (26, 20), (22, 21), (10, 18 - wave * 3), (2, 12 - wave * 8), (12, 14 - wave * 5)])
        m.limb((26, 20), (25 + wave * 2, 26), 2); m.limb((25 + wave * 2, 26), (27 - wave * 3, 29), 1)
        put(im, m, dark); d = ImageDraw.Draw(im)
        d.line([(12, 15 - wave * 5), (22, 18), (30, 18), (40, 15 - wave * 5)], fill=C("c7a3d9"))
        d.ellipse([23, 11, 29, 17], fill=C("fbf7ee")); d.ellipse([25, 12, 27, 16], fill=C("fbf7ee") if hurt else C("b63a49"))
        return fade(outline(im), gone)

    creature("void_bat", f, 52, 30, 26, 15, [
        ("idle", [dict(wave=w) for w in (1, 0.4, -0.6, 0.4)], 7, True),
        ("run", [dict(wave=w) for w in (1, 0, -1, 0)], 10, True),
        ("attack", [dict(wave=-1), dict(wave=1), dict(wave=-1)], 10, False),
        ("hurt", [dict(wave=1, hurt=1), dict(wave=-0.5, hurt=1)], 8, False),
        ("death", [dict(wave=-1, hurt=1, gone=0.25), dict(wave=-1, hurt=1, gone=0.6), dict(wave=-1, hurt=1, gone=0.9)], 8, False)])


def tick():
    """An escapement that has got loose under the city: a brass wheel, a spring, two hooked pallets.
    It hops in time. It has been keeping the same second for thirty years."""
    brass = ramp("595d42", "b5ae5e", "faeda0")

    def f(sq=0.0, turn=0, lift=0, hurt=0, gone=0.0):
        im = cv(34, 34); m = Mask((34, 34))
        cy = 16 - lift + sq * 4
        for k in range(8):   # the teeth
            a = (k * 45 + turn * 15) * math.pi / 180
            m.limb((17 + math.cos(a) * 7, cy + math.sin(a) * 7), (17 + math.cos(a) * 11, cy + math.sin(a) * 11), 2)
        m.circle((17, cy), 8)
        put(im, m, brass)
        m = Mask((34, 34))    # the pallets it stands on
        m.limb((12, cy + 6), (7, 30), 2); m.limb((7, 30), (11, 32), 2)
        m.limb((22, cy + 6), (27, 30), 2); m.limb((27, 30), (23, 32), 2)
        put(im, m, ramp("3f3d54", "57575d", "8b8d8c")); im = outline(im); d = ImageDraw.Draw(im)
        n = 5 - int(sq * 2)   # the spring under it
        for k in range(n):
            y = cy + 9 + k * (30 - cy - 9) / max(1, n)
            d.line([(14 + (k % 2) * 6, y), (20 - (k % 2) * 6, y + 2)], fill=C("8b8d8c"))
        d.ellipse([13, cy - 4, 21, cy + 4], fill=C("ecd5c0"), outline=INK)
        hand = (turn * 30) * math.pi / 180
        d.line([(17, cy), (17 + math.sin(hand) * 3, cy - math.cos(hand) * 3)], fill=C("b63a49") if hurt else INK)
        d.point((17, cy), fill=INK)
        return fade(im, gone)

    creature("tick", f, 34, 34, 17, 32, [
        ("idle", [dict(turn=0), dict(turn=0, sq=0.3), dict(turn=1), dict(turn=1, sq=0.3)], 4, True),
        ("run", [dict(turn=k, lift=(0, 4, 6, 2)[k], sq=(0.5, -0.3, 0, 0.6)[k]) for k in range(4)], 9, True),
        ("attack", [dict(sq=0.9), dict(sq=1.0, turn=1), dict(sq=-0.5, lift=7, turn=2), dict(sq=0.4, turn=3)], 9, False),
        ("hurt", [dict(sq=0.7, hurt=1, turn=2), dict(hurt=1, turn=3)], 8, False),
        ("death", [dict(hurt=1, sq=0.6, gone=0.2), dict(hurt=1, sq=1.0, gone=0.5, turn=1), dict(sq=1.0, gone=0.75, turn=1), dict(sq=1.0, gone=0.95, turn=1)], 7, False)])


def hour_moth():
    """A moth with clock-hands for antennae and wings like leaves torn off a calendar. It comes to
    anything that is still moving."""
    paper = ramp("b5abc0", "ecd5c0", "fbf7ee")

    def f(wave=0.0, hurt=0, gone=0.0):
        im = cv(50, 34); m = Mask((50, 34))
        up = wave * 7
        m.poly([(24, 14), (10, 6 - up), (2, 12 - up), (6, 22 - up * 0.4), (22, 20)])
        m.poly([(26, 14), (40, 6 - up), (48, 12 - up), (44, 22 - up * 0.4), (28, 20)])
        put(im, m, paper)
        m = Mask((50, 34)); m.limb((25, 11), (25, 24), 3)
        put(im, m, ramp("031a39", "3f3d54", "57575d")); im = outline(im); d = ImageDraw.Draw(im)
        for s in (-1, 1):   # ruled like a page; one date struck through
            for k in range(3):
                d.line([(25 + s * (6 + k * 5), 12 - up * (k + 1) / 4.0), (25 + s * (5 + k * 5), 19 - up * (k + 1) / 8.0)], fill=C("8b8d8c"))
            d.line([(25 + s * 8, 16 - up * 0.3), (25 + s * 18, 14 - up * 0.6)], fill=C("b63a49"))
        d.line([(25, 11), (21 - wave * 2, 3)], fill=C("b5ae5e")); d.line([(25, 11), (30 + wave, 6)], fill=C("b5ae5e"))   # the hands
        d.point((24, 13), fill=C("fbf7ee") if hurt else C("fede5e")); d.point((26, 13), fill=C("fbf7ee") if hurt else C("fede5e"))
        return fade(im, gone)

    creature("hour_moth", f, 50, 34, 25, 17, [
        ("idle", [dict(wave=w) for w in (1, 0.3, -0.7, 0.3)], 8, True),
        ("run", [dict(wave=w) for w in (1, 0, -1, 0)], 12, True),
        ("attack", [dict(wave=-1), dict(wave=1), dict(wave=-1)], 11, False),
        ("hurt", [dict(wave=1, hurt=1), dict(wave=-0.5, hurt=1)], 8, False),
        ("death", [dict(wave=-1, hurt=1, gone=0.25), dict(wave=-1, hurt=1, gone=0.6), dict(wave=-1, hurt=1, gone=0.9)], 8, False)])


def sheep():
    """One of Tobin's flock: a ball of wool on four black legs, with opinions about being walked home."""
    wool = ramp("b5abc0", "ecd5c0", "fbf7ee")

    def f(step=0, down=0, turn=0):
        im = cv(34, 26); m = Mask((34, 26))
        by = 12 + down
        for (cx, cy, r) in ((11, by, 7), (17, by - 2, 8), (23, by, 7), (14, by + 3, 6), (21, by + 3, 6)):
            m.circle((cx, cy), r)
        put(im, m, wool)
        m = Mask((34, 26)); m.poly([(25, by - 5), (31, by - 4 + turn), (32, by + 1 + turn), (28, by + 4 + turn), (24, by + 1)])
        put(im, m, ramp("082230", "3f3d54", "57575d")); im = outline(im); d = ImageDraw.Draw(im)
        d.point((30, by - 1 + turn), fill=C("fbf7ee"))
        d.polygon([(25, by - 6), (27, by - 9), (28, by - 5)], fill=C("3f3d54"))     # an ear
        legs = ((9, 0), (13, 1), (20, 1), (24, 0))
        for k, (x, ph) in enumerate(legs):
            lift = 2 if (step and (step + ph + k // 2) % 2 == 0) else 0
            d.line([(x, by + 7), (x + (1 if lift else 0), 24 - lift)], fill=INK, width=2)
        return im

    creature("sheep", f, 34, 26, 17, 25, [
        ("idle", [dict(), dict(down=1), dict(turn=1), dict(down=1)], 3, True),
        ("run", [dict(step=1), dict(step=2, down=1), dict(step=3), dict(step=4, down=1)], 9, True)])


# ------------------------------------------------------------------ things on two legs

CHOP = [dict(lean=-8, tf=10, kf=8, tb=-14, kb=10, af=190, ef=10, ab=150, eb=30, sw=200),
        dict(lean=-14, tf=12, kf=10, tb=-18, kb=12, af=202, ef=18, ab=160, eb=30, sw=216, plume=1),
        dict(lean=16, tf=32, kf=34, tb=-28, kb=6, af=100, ef=-6, ab=60, eb=30, sw=92, arc=(216, 92), plume=-1),
        dict(lean=26, tf=36, kf=40, tb=-30, kb=4, af=50, ef=4, ab=30, eb=30, sw=40, arc=(124, 36, 0.7), plume=-2),
        dict(lean=22, tf=30, kf=34, tb=-26, kb=6, af=44, ef=8, ab=20, eb=26, sw=34),
        dict(IDLE, lean=6)]
THRUST = [dict(lean=-6, tf=14, kf=10, tb=-18, kb=10, af=-20, ef=80, ab=40, eb=40, sw=92, dx=-2),
          dict(lean=-10, tf=16, kf=12, tb=-22, kb=12, af=-40, ef=100, ab=50, eb=40, sw=92, dx=-4, plume=1),
          dict(lean=18, tf=40, kf=36, tb=-34, kb=4, af=88, ef=2, ab=-20, eb=30, sw=90, dx=6, plume=-2),
          dict(lean=20, tf=42, kf=38, tb=-36, kb=4, af=90, ef=0, ab=-24, eb=30, sw=90, dx=7, plume=-2),
          dict(lean=8, tf=24, kf=22, tb=-20, kb=6, af=40, ef=40, ab=-10, eb=26, sw=80, dx=2),
          dict(IDLE)]
STAB = [dict(lean=4, tf=14, kf=14, tb=-14, kb=8, af=-10, ef=70, sw=90, ab=30, eb=30),
        dict(lean=16, tf=34, kf=30, tb=-28, kb=4, af=84, ef=4, sw=90, ab=-20, eb=30, dx=4),
        dict(lean=6, tf=18, kf=16, tb=-16, kb=8, af=10, ef=60, sw=90, ab=20, eb=30),
        dict(lean=18, tf=36, kf=32, tb=-30, kb=4, af=70, ef=10, sw=80, ab=-24, eb=30, dx=5, arc=(120, 60, 0.6)),
        dict(IDLE, lean=4)]
FLURRY = [dict(lean=8, tf=18, kf=22, tb=-16, kb=8, af=-24, ef=10, ab=30, eb=30, sw=-64),
          dict(lean=6, tf=30, kf=28, tb=-26, kb=6, af=72, ef=10, ab=-30, eb=30, sw=96, arc=(-20, 100)),
          dict(lean=-4, tf=28, kf=24, tb=-24, kb=6, af=134, ef=14, ab=-44, eb=30, sw=168, arc=(70, 172, 0.7)),
          dict(lean=-8, tf=14, kf=10, tb=-16, kb=12, af=178, ef=36, ab=46, eb=30, sw=232),
          dict(lean=12, tf=30, kf=30, tb=-26, kb=6, af=118, ef=-8, ab=-30, eb=30, sw=104, arc=(226, 104)),
          dict(lean=18, tf=34, kf=36, tb=-30, kb=4, af=62, ef=6, ab=-46, eb=30, sw=52, arc=(150, 46, 0.7)),
          dict(IDLE, lean=4)]
RISING = [dict(lean=10, tf=20, kf=24, tb=-18, kb=8, af=-30, ef=8, ab=34, eb=30, sw=-70),
          dict(lean=14, tf=22, kf=28, tb=-20, kb=8, af=-40, ef=4, ab=38, eb=30, sw=-84),
          dict(lean=4, tf=30, kf=28, tb=-26, kb=6, af=76, ef=10, ab=-30, eb=30, sw=100, arc=(-24, 104)),
          dict(lean=-6, tf=28, kf=24, tb=-24, kb=6, af=140, ef=14, ab=-44, eb=30, sw=172, arc=(74, 176, 0.7)),
          dict(IDLE, lean=2)]
SWEEP = [dict(lean=-4, tf=12, kf=10, tb=-16, kb=10, af=150, ef=40, ab=120, eb=50, sw=210),
         dict(lean=-10, tf=14, kf=12, tb=-20, kb=12, af=170, ef=44, ab=140, eb=50, sw=236, plume=1),
         dict(lean=-12, tf=14, kf=12, tb=-20, kb=12, af=176, ef=46, ab=146, eb=50, sw=244, plume=2),
         dict(lean=14, tf=34, kf=32, tb=-30, kb=6, af=110, ef=-6, ab=70, eb=30, sw=100, arc=(244, 100), plume=-1),
         dict(lean=24, tf=38, kf=40, tb=-32, kb=4, af=56, ef=4, ab=30, eb=30, sw=42, arc=(150, 36, 0.8), plume=-2),
         dict(lean=24, tf=38, kf=40, tb=-32, kb=4, af=40, ef=6, ab=24, eb=30, sw=24, arc=(70, 20, 0.5)),
         dict(lean=14, tf=26, kf=28, tb=-22, kb=6, af=40, ef=8, ab=20, eb=26, sw=30),
         dict(IDLE, lean=4)]
CLAW = [dict(lean=-10, tf=10, kf=8, tb=-14, kb=10, af=-40, ef=-30, ab=-60, eb=-30, cloth=1),
        dict(lean=-16, tf=10, kf=8, tb=-14, kb=10, af=-64, ef=-40, ab=-84, eb=-30, cloth=2),
        dict(lean=24, tf=30, kf=20, tb=-30, kb=4, af=104, ef=-10, ab=82, eb=-10, dx=6, arc=(150, 60, 0.8), cloth=-2),
        dict(lean=28, tf=30, kf=20, tb=-30, kb=4, af=80, ef=0, ab=60, eb=0, dx=8, cloth=-3),
        dict(lean=10, tf=18, kf=14, tb=-16, kb=6, af=30, ef=10, ab=10, eb=10, dx=3),
        dict(IDLE)]
THROW = [dict(IDLE, af=-30, ef=-60, sw=100, lean=-6),
         dict(IDLE, af=-74, ef=-84, sw=112, lean=-12, tf=-4, tb=-16),
         dict(IDLE, af=112, ef=10, lean=14, nosword=1, tf=24, kf=20, tb=-20),
         dict(IDLE, af=70, ef=20, lean=8, nosword=1),
         dict(IDLE, af=30, ef=20, nosword=1)]
LEVEL = [dict(IDLE, af=70, ef=20, ab=60, eb=30, aim=80),
         dict(IDLE, af=88, ef=4, ab=70, eb=20, aim=90, draw=1),
         dict(IDLE, af=88, ef=4, ab=70, eb=20, aim=90, draw=1, lean=-2),
         dict(IDLE, af=92, ef=8, ab=70, eb=20, aim=94, lean=-6, dx=-1),
         dict(IDLE, af=70, ef=20, ab=60, eb=30, aim=80)]
BLOW = [dict(IDLE, af=110, ef=-50, aim=90, lean=-4),
        dict(IDLE, af=124, ef=-70, aim=90, lean=-8, breath=-1),
        dict(IDLE, af=124, ef=-70, aim=90, lean=6, breath=1),
        dict(IDLE, af=110, ef=-50, aim=90, lean=2)]
STRUM = [dict(IDLE, af=60, ef=40, ab=70, eb=40, sw=150),
         dict(IDLE, af=64, ef=44, ab=40, eb=80, sw=150, orb=1),
         dict(IDLE, af=64, ef=44, ab=90, eb=20, sw=150, orb=2, lean=-3),
         dict(IDLE, af=64, ef=44, ab=50, eb=70, sw=150, orb=1),
         dict(IDLE, af=60, ef=40, ab=70, eb=40, sw=150)]


def fighter(name, st, attack, fps=8, carry=None, walk=False, death="fall"):
    """A two-legged enemy: its own look (st), its own attack frames, and how it carries its weapon."""
    st.setdefault("limb", 5); st.setdefault("arm", 4)
    carry = carry or {}
    hold = lambda poses: [humanoid(dict(p, **carry), st) for p in poses]
    run = frames_run(22, 4, 34) if walk else frames_run()
    hurt0 = humanoid(dict(HURT[0], **carry), st, do_outline=False)
    if death == "fade":
        dying = [fade(outline(hurt0.copy()), k) for k in (0.1, 0.4, 0.7, 0.95)]
    elif death == "crumble":
        pile = cv(FW, FH); m = Mask((FW, FH))
        m.ellipse(OX - 4, OY - 9, OX + 5, OY - 1); m.limb((OX - 12, OY - 2), (OX - 2, OY - 3), 3); m.limb((OX + 3, OY - 2), (OX + 13, OY - 4), 3); m.limb((OX - 8, OY - 5), (OX - 6, OY - 1), 2)
        put(pile, m, st["armor"]); d = ImageDraw.Draw(pile)
        d.rectangle([OX, OY - 6, OX + 2, OY - 4], fill=INK)
        pile = outline(pile)
        dying = [outline(hurt0.copy()), outline(ground(hurt0.rotate(40, resample=Image.NEAREST, center=(OX, OY - 6)), OY)), pile, pile]
    else:
        dying = [outline(ground(hurt0.rotate(a, resample=Image.NEAREST, center=(OX, OY - 6)), OY)) for a in (0, 28, 58, 90, 90)]
    rows = [("idle", hold(frames_idle()), 4, True), ("run", hold(run), 7 if walk else 11, True),
            ("attack", [humanoid(p, st) for p in attack], fps, False),
            ("hurt", hold(HURT), 8, False), ("death", dying, 8, False)]
    sheet(name, rows, FW, FH, OX, OY, {"hip": chars.HIP_H}, folder="enemies")


def people():
    steel = ramp("57575d", "8b8b89", "e4e1df")
    hide = ramp("463b36", "7c634f", "a87755")
    # --- the old road
    fighter("bandit", dict(head="kettle", armor=ramp("463b36", "7c634f", "a87755"), tabard=ramp("2a5432", "496e42", "76955d"), weapon="sword",
                           pauldron=True, limb=6, arm=5, bulk=1, eye=C("f29279")), chars.ATTACK1, 7)
    fighter("archer", dict(head="hood", armor=ramp("1f4b4c", "2e5c69", "3ea0af"), legs=ramp("3f3d54", "57575d", "6e7980"), weapon="bow", eye=C("faeda0")),
            chars.SHOOT, 6)
    fighter("road_bandit", dict(head="bandana", scarf=ramp("78313c", "b63a49", "f06376"), hair=ramp("082230", "1b3740", "2c4038"), armor=hide,
                                legs=ramp("3f3d54", "57575d", "6e7980"), weapon="dagger", skin=chars.SKIN), STAB, 11)
    fighter("road_hunter", dict(head="brim", armor=ramp("2c4038", "3e5a50", "608a6c"), cape=ramp("1b3740", "2c4038", "3e5a50"), legs=hide,
                                weapon="crossbow", eye=C("faeda0")), LEVEL, 6)
    # --- the north
    fighter("frost_raider", dict(head="horned", armor=ramp("2f4671", "4b6797", "83a2cd"), fur=chars.FUR, legs=hide, weapon="axe",
                                 limb=6, arm=5, bulk=2, hair=ramp("a87755", "e3c48e", "f5e7c3")), CHOP, 7, carry=dict(sw=150))
    fighter("snow_hunter", dict(head="fur", armor=ramp("83a2cd", "d6dfeb", "fbf7ee"), fur=chars.FUR, legs=ramp("57575d", "8b8b89", "b1b3b4"),
                                weapon="javelin"), THROW, 8, carry=dict(sw=170))
    # --- jungle and desert
    fighter("jungle_hunter", dict(head="mask", armor=ramp("7c634f", "a87755", "e3c48e"), legs=ramp("155f4e", "48a97f", "68d081"), sleeve=ramp("7c634f", "a87755", "e0a193"),
                                  robe=7, weapon="blowpipe", eye=C("fede5e"), limb=4, arm=3), BLOW, 6)
    sand = ramp("a87755", "e3c48e", "f5e7c3")
    fighter("sand_raider", dict(head="turban", scarf=ramp("b1b3b4", "e4e1df", "fbf7ee"), armor=sand, robe=12, legs=ramp("78313c", "b63a49", "f06376"),
                                weapon="scimitar", cape=ramp("78313c", "b63a49", "f06376")), FLURRY, 11, carry=dict(sw=20))
    # --- the burnt lands
    ash = ramp("3f3d54", "57575d", "8b8b89")
    fighter("ash_raider", dict(head="cowl", armor=ash, cape=ramp("421c2b", "5c3e54", "57575d"), weapon="mace", eye=C("f89646"), blade=C("5c3e54"), edge=C("f89646"),
                               limb=6, arm=5, bulk=1), CHOP, 6, carry=dict(sw=20, lean=8))
    fighter("cinder_knight", dict(head="flame", armor=ramp("421c2b", "78313c", "c1523c"), tabard=ramp("082230", "3f3d54", "5c3e54"), weapon="greatsword",
                                  pauldron=True, limb=7, arm=5, bulk=2, blade=C("5c3e54"), edge=C("f89646")), SWEEP, 8, carry=dict(sw=150), walk=True)
    # --- under the earth
    fighter("skeleton", dict(head="skull", armor=chars.BONE, ribs=C("3f3d54"), weapon="cleaver", shield=ramp("463b36", "7c634f", "a87755"), limb=3, arm=3,
                             eye=C("59cab7"), blade=C("7c634f"), edge=C("b1b3b4")), RISING, 9, death="crumble")
    fighter("deep_hunter", dict(head="miner", armor=ramp("2e5c69", "2f7e92", "3ea0af"), legs=hide, hair=ramp("a87755", "f5af51", "fede5e"), weapon="pick",
                                limb=6, arm=5, bulk=2), THROW, 8, carry=dict(sw=160), walk=True)
    # --- the sky and what is above it
    sky = ramp("83a2cd", "c2d9fa", "fbf7ee")
    fighter("sky_sentinel", dict(head="winged", armor=sky, cape=ramp("2d648d", "418dc1", "70b3e4"), weapon="spear", pauldron=True, limb=6, arm=5, bulk=1,
                                 edge=C("fbf7ee")), THRUST, 9, carry=dict(sw=172))
    fighter("sky_hunter", dict(head="bare", hair=ramp("e3c48e", "faeda0", "fbf7ee"), long_hair=True, hat="band", armor=ramp("418dc1", "9ac9e5", "bbd2e8"),
                               legs=ramp("b1b3b4", "e4e1df", "fbf7ee"), wings=chars.FUR, weapon="bow"), chars.SHOOT, 6)
    gold = ramp("e3c48e", "f5e7c3", "fbf7ee")
    fighter("seraph_guard", dict(head="halo", armor=gold, tabard=ramp("f5af51", "fede5e", "faeda0"), wings=chars.FUR, weapon="halberd", pauldron=True,
                                 limb=6, arm=5, bulk=1, eye=C("f5af51"), blade=C("f5af51"), edge=C("fbf7ee")), THRUST[:3] + CHOP[2:], 9, carry=dict(sw=174))
    fighter("choir_hunter", dict(head="mitre", armor=ramp("b5ae5e", "faeda0", "fbf7ee"), robe=17, weapon="lyre"), STRUM, 6, carry=dict(sw=150), walk=True)
    # --- the dark
    fighter("shade", dict(head="void", armor=ramp("031a39", "3f3d54", "4c589e"), nolegs=True, claws=C("c7a3d9"), eye=C("f06376"), limb=4, arm=3),
            CLAW, 9, death="fade")


## The knight's armour is painted in these three key tones; src/player/armor.gdshader replaces them
## with the colours of whatever material the chest armour is made of, so one sheet serves all thirteen.
KEY = (C("7d007d"), C("be00be"), C("ff00ff"))


def knights():
    """The knight: nine silhouettes (one per armour archetype, and one for no armour at all), each
    drawn with every kind of weapon, each kind with its own two attacks."""
    red = ramp("78313c", "b63a49", "f06376"); navy = ramp("13304b", "2f4671", "4b6797"); gold = ramp("f5af51", "fede5e", "faeda0")
    green = ramp("2a5432", "496e42", "76955d"); leather = ramp("463b36", "7c634f", "a87755"); violet = ramp("3f3d54", "6d63c6", "c7a3d9")
    looks = [
        dict(head="great", tabard=navy, cape=navy, plume=gold, shield=navy, pauldron=True, limb=7, arm=5, bulk=1),              # Vanguard
        dict(head="kettle", shield=leather, pauldron=True, limb=7, arm=6, bulk=2, eye=C("faeda0")),                           # Bulwark
        dict(head="winged", cape=red, limb=5, arm=4),                                                                          # Duelist
        dict(head="cloak", headcol=green, cape=green, legs=leather, limb=5, arm=4, skin=chars.SKIN),                          # Ranger
        dict(head="cowl", headcol=violet, robe=15, tabard=violet, limb=5, arm=4, eye=C("59cab7")),                            # Sage
        dict(head="bandana", scarf=red, hair=ramp("082230", "1b3740", "2c4038"), skin=chars.SKIN, legs=leather, limb=5, arm=4),  # Strider
        dict(head="horned", fur=chars.FUR, pauldron=True, legs=leather, limb=6, arm=5, bulk=1, skin=chars.SKIN),               # Reaver
        dict(head="halo", tabard=gold, cape=ramp("b1b3b4", "e4e1df", "fbf7ee"), pauldron=True, limb=6, arm=5, bulk=1, eye=C("fede5e")),  # Warden
        dict(head="great", tabard=red, plume=red, shield=navy, pauldron=True, limb=7, arm=5, bulk=1),                         # no armour: the knight as he woke
    ]
    kinds = {
        "sword": ("sword", None, None),
        "axe": ("axe", (CHOP, RISING + [dict(IDLE, lean=2)]), dict(sw=150)),
        "spear": ("spear", (THRUST, STAB + [dict(IDLE)]), dict(sw=165)),
        "bow": ("bow", None, None),
    }
    for a, st in enumerate(looks):
        for kind, (weapon, attacks, carry) in kinds.items():
            chars.humanoid_sheet("knight_%d_%s" % (a, kind), dict(st, armor=KEY, weapon=weapon), attacks=attacks, carry=carry, folder="knight")


def shots():
    """What the enemies throw and fire. All point right; the engine turns them to their heading."""
    W, H = 28, 16

    def one(draw):
        im = cv(W, H); draw(ImageDraw.Draw(im)); return im

    def spin(draw, n=4):
        base = one(draw)
        return [base.rotate(-90 * k, resample=Image.NEAREST, center=(W // 2, H // 2)) for k in range(n)]

    def pulse(draw, n=3):
        return [one(lambda d, k=k: draw(d, k)) for k in range(n)]

    rows = [
        ("javelin", [one(lambda d: (d.line([(2, 8), (22, 8)], fill=C("7c634f"), width=2), d.polygon([(21, 5), (27, 8), (21, 11)], fill=C("e4e1df"))))], 1, True),
        ("quarrel", [one(lambda d: (d.line([(6, 8), (20, 8)], fill=C("463b36"), width=2), d.polygon([(19, 6), (24, 8), (19, 10)], fill=C("8b8b89")), d.line([(6, 6), (9, 8), (6, 10)], fill=C("b63a49"))))], 1, True),
        ("dart", [one(lambda d: (d.line([(9, 8), (19, 8)], fill=C("addb70")), d.point((20, 8), fill=C("fbf7ee")), d.polygon([(6, 5), (10, 8), (6, 11)], fill=C("f06376"))))], 1, True),
        ("pick", spin(lambda d: (d.line([(8, 8), (20, 8)], fill=C("7c634f"), width=2), d.line([(18, 2), (20, 8), (18, 14)], fill=C("b1b3b4"), width=2))), 12, True),
        ("sky_arrow", [one(lambda d: (d.line([(3, 8), (22, 8)], fill=C("fbf7ee")), d.polygon([(21, 6), (26, 8), (21, 10)], fill=C("70b3e4")), d.polygon([(2, 5), (8, 8), (2, 11)], fill=C("c2d9fa"))))], 1, True),
        ("note", pulse(lambda d, k: (d.ellipse([11 - k, 5 - k, 19 + k, 13 + k], fill=C("faeda0", 110)), d.ellipse([11, 8, 16, 12], fill=C("fede5e")), d.line([(16, 3), (16, 10)], fill=C("fede5e")), d.line([(16, 3), (20, 5)], fill=C("fbf7ee")))), 8, True),
        ("ice_shard", [one(lambda d: (d.polygon([(4, 8), (14, 4), (26, 8), (14, 12)], fill=C("9ac9e5")), d.line([(7, 8), (24, 8)], fill=C("fbf7ee")), d.line([(14, 4), (26, 8)], fill=C("2d648d"))))], 1, True),
        ("sun_spark", pulse(lambda d, k: (d.polygon([(14, 2 - k % 2), (16, 6), (22, 8), (16, 10), (14, 14 + k % 2), (12, 10), (6, 8), (12, 6)], fill=C("f5af51")), d.ellipse([11, 5, 17, 11], fill=C("fede5e")), d.point((14, 8), fill=C("fbf7ee")))), 10, True),
        ("smoke", pulse(lambda d, k: (d.ellipse([7 - k, 2 - k % 2, 19, 13], fill=C("57575d")), d.ellipse([11, 3, 22 + k, 14], fill=C("8b8b89")), d.ellipse([13, 6, 17, 10], fill=C("f89646")))), 6, True),
        ("shock_orb", pulse(lambda d, k: (d.ellipse([8, 2, 20, 14], fill=C("c7a3d9", 140)), d.ellipse([11, 5, 17, 11], fill=C("fbf7ee")), d.line([(8 - k, 3 + k), (12, 7), (9, 10 + k)], fill=C("fbf7ee")), d.line([(20 + k, 4), (17, 8), (21, 12 - k)], fill=C("6d63c6")))), 12, True),
        ("gust", pulse(lambda d, k: (d.arc([4 + k, 1, 24, 15], 290, 70, fill=C("fbf7ee"), width=2), d.arc([0 + k, 3, 16, 13], 300, 60, fill=C("c2d9fa")), d.line([(2, 8), (10 - k, 8)], fill=C("83a2cd")))), 10, True),
        ("fire_skull", pulse(lambda d, k: (d.polygon([(2 + k, 8), (12, 3), (12, 13)], fill=C("c1523c")), d.polygon([(6 + k, 8), (13, 5), (13, 11)], fill=C("f89646")), d.ellipse([12, 3, 22, 13], fill=C("ecd5c0")), d.rectangle([17, 6, 18, 8], fill=C("421c2b")), d.rectangle([14, 6, 15, 8], fill=C("421c2b")))), 10, True),
        ("light_bolt", pulse(lambda d, k: (d.line([(1 + k * 2, 8), (26, 8)], fill=C("faeda0"), width=5), d.line([(4 + k * 2, 8), (27, 8)], fill=C("fbf7ee"), width=1), d.line([(22, 4), (26, 8), (22, 12)], fill=C("fbf7ee")))), 12, True),
        ("void_tear", pulse(lambda d, k: (d.polygon([(2 + k, 8), (15, 3), (24, 8), (15, 13)], fill=C("3f3d54")), d.polygon([(8 + k, 8), (16, 5), (22, 8), (16, 11)], fill=C("031a39")), d.line([(15, 3), (24, 8), (15, 13)], fill=C("c7a3d9")), d.point((18, 8), fill=C("f06376")))), 9, True),
    ]
    sheet("eshot", rows, W, H, W // 2, H // 2, folder="enemies")
    # what a lava slime leaves where it lands
    drips = []
    for k in range(3):
        im = cv(24, 12); d = ImageDraw.Draw(im)
        d.ellipse([2, 6, 21, 11], fill=C("c1523c")); d.ellipse([5, 7, 18, 10], fill=C("f89646"))
        d.polygon([(7 + k * 3, 8), (10 + k * 3, 8), (9 + k * 2, 2 + k)], fill=C("fede5e"))
        drips.append(im)
    sheet("fx_lava_drip", [("a", drips, 8, True)], 24, 12, 12, 11, folder="enemies")


def build():
    for f in (frost_slime, vine_slime, sand_slime, cave_slime, crystal_slime, lava_slime, void_slime,
              frost_wisp, sun_wisp, ash_wisp, glow_wisp, gale_wisp, ember_wisp, light_wisp, void_wisp,
              jungle_bat, cave_bat, harpy, imp, void_bat, tick, hour_moth, sheep, people, shots, knights):
        f()
