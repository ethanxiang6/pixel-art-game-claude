"""Architecture: each town builds in its own way, each region has its own kind of doorway, and each
boss arena has its own ruin standing in it.

Saved as props/<town>_<name>.png (house0-2, stall0-1, forge, lantern, keep), props/<region>_archway.png
and props/arena_<boss>.png. The engine looks for a town's own prop first, then the region's, then the
shared one, so Brindlewick keeps the timber-framed houses in world.py and nobody else uses them.
"""
import math
import random

from PIL import Image, ImageDraw

from px import C, Mask, mix, put, ramp, save

STONE = ramp("6e7980", "b1b3b4", "e4e1df")
DARKSTONE = ramp("3f3d54", "57575d", "8b8b89")
WOOD = ramp("463b36", "7c634f", "a87755")
GLOW = "fede5e"


def img(w, h):
    return Image.new("RGBA", (w, h))


def solid(im, rp, poly=None, rect=None, ellipse=None):
    m = Mask(im.size)
    if poly:
        m.poly(poly)
    if rect:
        m.rect(*rect)
    if ellipse:
        m.ellipse(*ellipse)
    put(im, m, rp)
    return ImageDraw.Draw(im)


def courses(d, x0, y0, x1, y1, col, bh=9, bw=16):
    for k, y in enumerate(range(int(y0) + bh, int(y1), bh)):
        d.line([(x0 + 1, y), (x1 - 1, y)], fill=col)
        for x in range(int(x0) + (k % 2) * (bw // 2) + bw // 2, int(x1), bw):
            d.line([(x, y - bh + 1), (x, y - 1)], fill=col)


def window(d, x, y, w, h, frame, glow=GLOW, arch=False, bars=True):
    if arch:
        d.ellipse([x - 2, y - w // 2 - 1, x + w + 1, y + w // 2 + 2], fill=frame)
        d.ellipse([x, y - w // 2 + 1, x + w - 1, y + w // 2], fill=C(glow))
    d.rectangle([x - 2, y, x + w + 1, y + h + 1], fill=frame)
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=C(glow))
    d.rectangle([x, y, x + 1, y + 1], fill=C("fbf7ee"))
    if bars:
        d.line([(x + w // 2, y - (w // 2 if arch else 0)), (x + w // 2, y + h - 1)], fill=frame)
        d.line([(x, y + h // 2), (x + w - 1, y + h // 2)], fill=frame)


def doorway(d, x, y, w, h, frame, leaf, arch=True, dark=False):
    """x, y is the bottom-left corner."""
    if arch:
        d.ellipse([x - 3, y - h - w // 2, x + w + 2, y - h + w // 2 + 3], fill=frame)
        d.ellipse([x, y - h - w // 2 + 3, x + w - 1, y - h + w // 2], fill=leaf)
    d.rectangle([x - 3, y - h, x + w + 2, y], fill=frame)
    d.rectangle([x, y - h, x + w - 1, y], fill=leaf)
    if not dark:
        d.line([(x + w // 2, y - h - (w // 2 - 3 if arch else 0)), (x + w // 2, y)], fill=frame)
        d.rectangle([x + w // 2 + 3, y - h // 2, x + w // 2 + 4, y - h // 2 + 2], fill=C("fede5e"))


# ------------------------------------------------------------------ houses

def aurelle_house(rnd, v):
    """Crown city: tall stone townhouses under steep blue slate, each flying a banner."""
    w, h = ((150, 214), (124, 184), (176, 236))[v]
    im = img(w, h); roof = ramp("2f4671", "4b6797", "83a2cd"); wy = int(h * 0.36)
    d = solid(im, STONE, rect=(14, wy, w - 15, h - 1))
    courses(d, 14, wy, w - 15, h, STONE[0])
    for y in range(wy + 4, h - 6, 14):   # quoins
        d.rectangle([14, y, 21, y + 7], fill=STONE[2]); d.rectangle([w - 22, y, w - 15, y + 7], fill=STONE[2])
    d = solid(im, roof, poly=[(4, wy + 5), (w - 5, wy + 5), (w // 2, 8)])
    for y in range(18, wy + 4, 7):
        half = (w // 2 - 6) * (y - 8) / (wy - 3)
        d.line([(w // 2 - half, y), (w // 2 + half, y)], fill=roof[0])
        for x in range(int(w // 2 - half) + (y // 7 % 2) * 4, int(w // 2 + half), 8):
            d.point((x, y - 3), fill=roof[2])
    d.rectangle([2, wy + 3, w - 3, wy + 7], fill=roof[0])
    d.line([(w // 2, 8), (w // 2, 0)], fill=C("57575d")); d.polygon([(w // 2, 0), (w // 2 + 10, 3), (w // 2, 6)], fill=C("b63a49"))
    window(d, w // 2 - 7, wy - 30, 14, 16, STONE[0], arch=True)
    storeys = 3 if v == 2 else 2
    floor_h = (h - wy - 70) // max(1, storeys - 1) if storeys > 1 else 0
    for s in range(storeys - 1):
        y = wy + 16 + s * floor_h
        for x in ((26, w - 44) if v != 1 else (26, w - 44)):
            window(d, x, y, 18, 26, roof[0])
        d.rectangle([14, y + 34, w - 15, y + 36], fill=STONE[0])
    bx = w - 34
    d.rectangle([bx, wy + 14, bx + 9, wy + 50], fill=C("4b6797")); d.polygon([(bx, wy + 51), (bx + 9, wy + 51), (bx + 4, wy + 58)], fill=C("4b6797"))
    d.rectangle([bx + 3, wy + 24, bx + 6, wy + 30], fill=C("fede5e"))
    doorway(d, w // 2 - 14 - (10 if v == 0 else 0), h - 1, 28, 60, STONE[0], C("7c634f"))
    d.rectangle([w // 2 - 24, h - 4, w // 2 + 24, h - 1], fill=STONE[2])
    return im


def hrimhold_house(rnd, v):
    """The north: log longhouses with roofs that run almost to the ground, heavy with snow."""
    w, h = ((210, 150), (170, 132), (236, 164))[v]
    im = img(w, h); log = ramp("463b36", "7c634f", "a87755"); snow = ramp("83a2cd", "d6dfeb", "fbf7ee"); thatch = ramp("595d42", "847d40", "b5ae5e")
    wy = int(h * 0.55)
    d = solid(im, log, rect=(34, wy - 20, w - 35, h - 1))
    for y in range(wy - 14, h, 8):
        d.line([(34, y), (w - 35, y)], fill=log[0])
    for x in (34, w - 41):
        for y in range(wy - 18, h - 2, 8):
            d.ellipse([x, y, x + 6, y + 6], fill=log[2], outline=log[0])
    apex = (w // 2, 14)
    d = solid(im, thatch, poly=[(4, h - 26), (40, wy - 4), apex, (w - 41, wy - 4), (w - 5, h - 26), (w - 30, h - 30), (w // 2, 40), (30, h - 30)])
    d = solid(im, thatch, poly=[(40, wy - 4), apex, (w - 41, wy - 4), (w // 2, 40)])
    d = solid(im, snow, poly=[(22, h - 46), (44, wy - 16), apex, (w - 45, wy - 16), (w - 23, h - 46), (w - 36, h - 50), (w // 2, 30), (36, h - 50)])
    for s in (-1, 1):    # crossed gable beams ending in carved heads
        d.line([(apex[0] - s * 10, apex[1] + 14), (apex[0] + s * 16, apex[1] - 12)], fill=log[0], width=3)
        d.polygon([(apex[0] + s * 16, apex[1] - 12), (apex[0] + s * 24, apex[1] - 13), (apex[0] + s * 18, apex[1] - 6)], fill=log[1])
    doorway(d, w // 2 - 15, h - 1, 30, 56, log[0], C("5c3e54"), arch=False, dark=True)
    for k in range(4):   # a hide hung in the doorway
        d.line([(w // 2 - 13 + k * 8, h - 56), (w // 2 - 13 + k * 8, h - 4)], fill=C("7c634f"))
    for k, x in enumerate((52, w - 68)):
        d.ellipse([x, wy + 2, x + 16, wy + 18], fill=C(("b63a49", "4b6797")[k]), outline=log[0]); d.ellipse([x + 6, wy + 8, x + 10, wy + 12], fill=C("e3c48e"))
    if v != 1:
        window(d, 78, wy + 4, 12, 12, log[0], bars=False); window(d, w - 92, wy + 4, 12, 12, log[0], bars=False)
    return im


def tal_house(rnd, v):
    """The desert: flat-roofed adobe, a dome or a wind tower above, an awning over the door."""
    w, h = ((190, 170), (150, 150), (200, 200))[v]
    im = img(w, h); mud = ramp("a87755", "e3c48e", "f5e7c3"); wy = h - 110
    d = solid(im, mud, rect=(10, wy, w - 11, h - 1))
    d = solid(im, mud, rect=(6, wy - 6, w - 7, wy + 2))
    for x in range(12, w - 14, 18):
        d.rectangle([x, wy - 12, x + 9, wy - 6], fill=mud[1]); d.line([(x, wy - 12), (x + 9, wy - 12)], fill=mud[2])
    if v == 0:
        d = solid(im, ramp("2f7e92", "3ea0af", "b4dbdd"), ellipse=(w // 2 - 34, wy - 52, w // 2 + 34, wy + 20))
        d.rectangle([w // 2 - 36, wy - 6, w // 2 + 36, wy + 2], fill=mud[1]); d.line([(w // 2, wy - 52), (w // 2, wy - 64)], fill=C("f5af51"), width=2)
        d.ellipse([w // 2 - 3, wy - 70, w // 2 + 3, wy - 64], fill=C("fede5e"))
    elif v == 2:
        d = solid(im, mud, rect=(w - 76, 14, w - 30, wy))
        for x in range(w - 70, w - 34, 9):
            d.rectangle([x, 22, x + 4, 52], fill=C("463b36"))
        d.rectangle([w - 80, 10, w - 26, 16], fill=mud[2])
    else:
        d = solid(im, mud, rect=(24, wy - 44, 96, wy))
        window(d, 50, wy - 32, 14, 18, C("7c634f"), arch=True, bars=False)
    for x in range(20, w - 20, 22):   # roof beams poking through
        d.rectangle([x, wy + 8, x + 3, wy + 11], fill=C("463b36"))
    for _ in range(50):
        d.point((rnd.randint(12, w - 13), rnd.randint(wy + 4, h - 4)), fill=mud[0])
    dx = w // 2 - 16
    doorway(d, dx, h - 1, 32, 54, mud[0], C("421c2b"), dark=True)
    for k in range(6):   # striped awning
        col = C("b63a49") if k % 2 == 0 else C("fbf7ee")
        d.polygon([(dx - 14 + k * 10, h - 86), (dx - 4 + k * 10, h - 86), (dx - 8 + k * 10, h - 70), (dx - 20 + k * 10, h - 70)], fill=col)
    for x in (26, w - 46):
        d.rectangle([x, wy + 26, x + 14, wy + 44], fill=C("463b36"))
        for k in range(3):
            d.line([(x + 2 + k * 5, wy + 26), (x + 2 + k * 5, wy + 44)], fill=C("a87755"))
    return im


def deepforge_house(rnd, v):
    """Under the mountain: halls cut square from the rock, bronze doors, forge-light in every slit."""
    w, h = ((200, 170), (160, 146), (220, 196))[v]
    im = img(w, h); bronze = ramp("7c634f", "f5af51", "faeda0")
    d = solid(im, DARKSTONE, poly=[(4, h - 1), (22, 30), (w - 23, 30), (w - 5, h - 1)])
    courses(d, 14, 30, w - 15, h, DARKSTONE[0], 12, 26)
    d = solid(im, DARKSTONE, poly=[(10, 34), (30, 8), (w - 31, 8), (w - 11, 34)])
    d.rectangle([24, 30, w - 25, 36], fill=C("2f7e92"))
    for x in range(30, w - 34, 14):   # rune band
        d.line([(x, 31), (x + 4, 35), (x + 8, 31)], fill=C("59cab7"))
    for s in (-1, 1):   # angular pilasters
        px = w // 2 + s * (w // 2 - 44)
        d.polygon([(px - 9, h - 1), (px - 6, 40), (px + 6, 40), (px + 9, h - 1)], fill=DARKSTONE[2])
        d.line([(px, 44), (px, h - 4)], fill=DARKSTONE[0])
    cx, cy, r = w // 2, h - 40, 34
    d.ellipse([cx - r - 5, cy - r - 5, cx + r + 5, cy + r + 5], fill=DARKSTONE[0])
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=bronze[0]); d.ellipse([cx - r + 4, cy - r + 4, cx + r - 4, cy + r - 4], fill=bronze[1])
    d.rectangle([cx - r - 5, h - 5, cx + r + 5, h - 1], fill=DARKSTONE[0])
    for k in range(8):
        a = k * math.pi / 4
        d.rectangle([cx + math.cos(a) * 24 - 1, cy + math.sin(a) * 24 - 1, cx + math.cos(a) * 24 + 1, cy + math.sin(a) * 24 + 1], fill=bronze[2])
    d.line([(cx, cy - r + 4), (cx, cy + r - 4)], fill=bronze[0], width=2); d.ellipse([cx - 6, cy - 6, cx + 6, cy + 6], fill=bronze[0])
    for x in ((40, w - 52) if v != 1 else (34, w - 46)):
        d.rectangle([x - 2, 52, x + 12, 86], fill=DARKSTONE[0]); d.rectangle([x + 2, 56, x + 8, 82], fill=C("f89646")); d.rectangle([x + 4, 60, x + 6, 78], fill=C("fede5e"))
    if v == 2:
        d.rectangle([w - 60, 0, w - 46, 10], fill=C("57575d")); d.rectangle([w - 58, 0, w - 48, 3], fill=C("f89646"))
    return im


def skyhaven_house(rnd, v):
    """Above the clouds: round white towers with tall blue caps, rings of balcony, cloud at their feet."""
    w, h = ((130, 230), (110, 190), (170, 250))[v]
    im = img(w, h); wall = ramp("a2b9dd", "d6dfeb", "fbf7ee"); cap = ramp("2d648d", "418dc1", "9ac9e5")
    x0, x1, wy = w // 2 - 34, w // 2 + 34, int(h * 0.36)
    d = solid(im, wall, poly=[(x0 - 8, h - 1), (x0, h - 40), (x0, wy), (x1, wy), (x1, h - 40), (x1 + 8, h - 1)])
    for x in range(x0 + 6, x1 - 2, 9):   # curved shading: thin lines grow sparse toward the lit side
        if x > w // 2 + 8:
            d.line([(x, wy + 4), (x, h - 6)], fill=wall[0])
    d = solid(im, cap, poly=[(x0 - 10, wy + 4), (x1 + 10, wy + 4), (w // 2, 12)])
    d.line([(w // 2, 12), (x0 - 10, wy + 4)], fill=cap[2]); d.line([(w // 2, 12), (w // 2, 2)], fill=C("57575d"))
    d.polygon([(w // 2, 2), (w // 2 + 12, 5), (w // 2, 8)], fill=C("fede5e"))
    by = wy + int((h - wy) * 0.42)
    d.rectangle([x0 - 8, by, x1 + 8, by + 4], fill=wall[2]); d.rectangle([x0 - 8, by + 4, x1 + 8, by + 5], fill=wall[0])
    for x in range(x0 - 6, x1 + 8, 6):
        d.line([(x, by - 9), (x, by)], fill=cap[1])
    d.line([(x0 - 8, by - 9), (x1 + 8, by - 9)], fill=cap[1])
    for y in (wy + 18,) + ((by + 22,) if v != 1 else ()):
        d.ellipse([w // 2 - 9, y, w // 2 + 9, y + 18], fill=cap[0]); d.ellipse([w // 2 - 6, y + 3, w // 2 + 6, y + 15], fill=C(GLOW))
        d.line([(w // 2, y + 3), (w // 2, y + 15)], fill=cap[0])
    doorway(d, w // 2 - 13, h - 1, 26, 50, cap[0], C("83a2cd"))
    if v == 2:    # a windmill's sails on the tall one
        hub = (x1 + 6, wy + 30)
        for k in range(4):
            a = k * math.pi / 2 + 0.5
            tip = (hub[0] + math.cos(a) * 44, hub[1] + math.sin(a) * 44); side = (math.cos(a + 1.57) * 8, math.sin(a + 1.57) * 8)
            d.line([hub, tip], fill=C("7c634f"), width=2)
            d.polygon([(hub[0] + math.cos(a) * 12, hub[1] + math.sin(a) * 12), tip, (tip[0] + side[0], tip[1] + side[1]),
                       (hub[0] + math.cos(a) * 12 + side[0], hub[1] + math.sin(a) * 12 + side[1])], fill=C("fbf7ee"), outline=C("a2b9dd"))
        d.ellipse([hub[0] - 3, hub[1] - 3, hub[0] + 3, hub[1] + 3], fill=C("463b36"))
    for cx in (x0 - 14, x1 + 4, w // 2 - 30):   # cloud at the foot
        d.ellipse([cx, h - 14, cx + 30, h + 6], fill=C("fbf7ee")); d.ellipse([cx + 10, h - 20, cx + 34, h], fill=C("d6dfeb"))
    return im


def astral_house(rnd, v):
    """The Court: marble steps, fluted columns and gold on every edge."""
    w, h = ((200, 170), (150, 150), (220, 210))[v]
    im = img(w, h); marble = ramp("b5abc0", "ecd5c0", "fbf7ee"); gold = ramp("f5af51", "fede5e", "faeda0")
    base = h - 14; top = h - 110
    d = solid(im, marble, rect=(6, base, w - 7, h - 1))
    d.line([(6, base + 5), (w - 7, base + 5)], fill=marble[0]); d.line([(6, base + 10), (w - 7, base + 10)], fill=marble[0])
    d.rectangle([22, top + 8, w - 23, base], fill=C("3f3d54"))
    doorway(d, w // 2 - 14, base, 28, 62, C("5c3e54"), C(GLOW), dark=True)
    d.ellipse([w // 2 - 8, base - 50, w // 2 + 8, base - 6], fill=C("fbf7ee"))
    n = 4 if v == 1 else 6
    for k in range(n):
        cx = 22 + k * (w - 44) / (n - 1)
        d = solid(im, marble, rect=(cx - 6, top + 8, cx + 6, base))
        d.line([(cx - 2, top + 12), (cx - 2, base - 3)], fill=marble[0]); d.line([(cx + 2, top + 12), (cx + 2, base - 3)], fill=marble[0])
        d.rectangle([cx - 9, top + 4, cx + 9, top + 9], fill=gold[1]); d.rectangle([cx - 8, base - 4, cx + 8, base], fill=marble[2])
    d = solid(im, marble, rect=(8, top - 6, w - 9, top + 4))
    d.rectangle([8, top - 8, w - 9, top - 6], fill=gold[1])
    d = solid(im, marble, poly=[(8, top - 8), (w - 9, top - 8), (w // 2, top - 44)])
    d.line([(8, top - 8), (w // 2, top - 44), (w - 9, top - 8)], fill=gold[1], width=2)
    sx, sy = w // 2, top - 22
    for k in range(8):
        a = k * math.pi / 4
        d.line([(sx, sy), (sx + math.cos(a) * (9 if k % 2 == 0 else 5), sy + math.sin(a) * (9 if k % 2 == 0 else 5))], fill=gold[0])
    d.ellipse([sx - 3, sy - 3, sx + 3, sy + 3], fill=gold[1])
    if v == 2:
        d = solid(im, gold, ellipse=(w // 2 - 30, top - 86, w // 2 + 30, top - 30))
        d = solid(im, marble, rect=(w // 2 - 34, top - 52, w // 2 + 34, top - 44))
        d.line([(w // 2, top - 86), (w // 2, top - 98)], fill=gold[0], width=2)
    return im


def brimhold_house(rnd, v):
    """The underworld: basalt bunkers with buttressed walls, iron doors and vents that glow."""
    w, h = ((200, 160), (160, 136), (210, 196))[v]
    im = img(w, h); basalt = ramp("082230", "3f3d54", "57575d"); iron = ramp("421c2b", "5c3e54", "8b8b89")
    wy = 36 if v != 2 else 70
    d = solid(im, basalt, poly=[(2, h - 1), (26, wy), (w - 27, wy), (w - 3, h - 1)])
    courses(d, 16, wy, w - 17, h, basalt[0], 11, 22)
    for x in range(26, w - 30, 16):   # spiked parapet
        d.polygon([(x, wy), (x + 10, wy), (x + 5, wy - 14)], fill=basalt[1]); d.line([(x + 5, wy - 14), (x, wy)], fill=basalt[2])
    for s in (-1, 1):
        bx = w // 2 + s * (w // 2 - 30)
        d.polygon([(bx - s * 4, wy + 20), (bx + s * 22, h - 1), (bx - s * 10, h - 1)], fill=basalt[2] if s < 0 else basalt[0])
    dx = w // 2 - 18
    d.rectangle([dx - 4, h - 70, dx + 39, h - 1], fill=iron[0]); d.rectangle([dx, h - 66, dx + 35, h - 1], fill=iron[1])
    for y in (h - 56, h - 34, h - 14):
        d.rectangle([dx, y, dx + 35, y + 3], fill=iron[0])
        for x in (dx + 4, dx + 30):
            d.point((x, y + 1), fill=iron[2])
    d.line([(dx + 17, h - 66), (dx + 17, h - 1)], fill=C("f89646")); d.line([(dx + 18, h - 66), (dx + 18, h - 1)], fill=C("c1523c"))
    for x in (38, w - 62):   # vent grates
        d.rectangle([x, wy + 22, x + 24, wy + 40], fill=C("c1523c")); d.rectangle([x + 2, wy + 24, x + 22, wy + 38], fill=C("f89646"))
        for k in range(5):
            d.line([(x + 2 + k * 5, wy + 22), (x + 2 + k * 5, wy + 40)], fill=basalt[0], width=2)
    if v == 2:
        d = solid(im, basalt, rect=(w - 80, 8, w - 50, wy + 4))
        d.rectangle([w - 84, 4, w - 46, 10], fill=basalt[2]); d.rectangle([w - 76, 0, w - 54, 5], fill=C("f89646")); d.rectangle([w - 70, 0, w - 60, 2], fill=C("fede5e"))
        for y in range(18, wy, 12):
            d.line([(w - 80, y), (w - 50, y)], fill=basalt[0])
    for k, x in enumerate((w // 2 - 50, w // 2 + 46)):   # chains
        for y in range(wy + 4, wy + 34, 5):
            d.rectangle([x, y, x + 2, y + 3], outline=iron[2])
    return im


def lantern_house(rnd, v):
    """The Last Lantern: crooked shacks on stilts, patched and leaning, every one hung with lamps."""
    w, h = ((170, 180), (140, 150), (190, 150))[v]
    im = img(w, h); plank = ramp("1b3740", "3f3d54", "5c3e54"); patch = ramp("2c4038", "4c7063", "92afa0")
    d = ImageDraw.Draw(im)
    if v == 2:    # a tent of stitched hides
        d = solid(im, patch, poly=[(8, h - 1), (w // 2 - 6, 20), (w // 2 + 10, 24), (w - 9, h - 1)])
        d.polygon([(w // 2 - 16, h - 1), (w // 2 + 2, 60), (w // 2 + 18, h - 1)], fill=C("031a39"))
        for (x, y, ww, hh) in ((40, 90, 26, 18), (w - 80, 70, 22, 26), (60, 120, 18, 14)):
            d.rectangle([x, y, x + ww, y + hh], fill=plank[2]); d.line([(x, y), (x + ww, y)], fill=C("b5abc0"))
        d.line([(w // 2 + 2, 22), (w // 2 + 2, 4)], fill=plank[1], width=2)
        lamps = [(w // 2 + 2, 8), (30, h - 50)]
    else:
        lean = 8 if v == 0 else -6
        floor = h - 46
        for x in (30, w - 36, w // 2):   # stilts
            d.line([(x, floor), (x - lean // 2, h - 1)], fill=plank[1], width=4); d.line([(x + 1, floor), (x + 1 - lean // 2, h - 1)], fill=plank[0])
        d.line([(30, h - 18), (w - 36, h - 30)], fill=plank[0], width=2)
        d = solid(im, plank, poly=[(18, floor), (22 + lean, 62), (w - 22 + lean, 56), (w - 18, floor)])
        for x in range(24, w - 22, 9):
            d.line([(x + lean * (1 - (x / w)), 60), (x, floor)], fill=plank[0])
        d = solid(im, patch, poly=[(8 + lean, 66), (w // 2 + lean, 24), (w - 8 + lean, 58), (w - 14 + lean, 64)])
        d.rectangle([w // 2 - 20 + lean, 38, w // 2 - 4 + lean, 50], fill=plank[2])
        doorway(d, w // 2 - 12, floor, 24, 48, plank[0], C("031a39"), arch=False, dark=True)
        window(d, 34 + lean // 2, 80, 14, 14, plank[0], glow="59cab7")
        for k in range(5):   # ladder
            d.line([(w // 2 - 10, floor + 6 + k * 8), (w // 2 + 10, floor + 6 + k * 8)], fill=plank[2])
        d.line([(w // 2 - 10, floor), (w // 2 - 12, h - 1)], fill=plank[1]); d.line([(w // 2 + 10, floor), (w // 2 + 8, h - 1)], fill=plank[1])
        lamps = [(w - 30 + lean, 66), (20 + lean, 72)]
    for (x, y) in lamps:
        d.line([(x, y), (x, y + 8)], fill=C("8b8b89"))
        d.ellipse([x - 7, y + 4, x + 7, y + 20], fill=C("fede5e", 70)); d.rectangle([x - 3, y + 8, x + 3, y + 16], fill=C("f5af51")); d.rectangle([x - 1, y + 10, x + 1, y + 14], fill=C("fbf7ee"))
    return im


# ------------------------------------------------------------------ stalls, forges, lamps

STYLES = {
    # town: (canopy, cloth a, cloth b, counter ramp, goods, lamp shape)
    "aurelle": ("peak", "4b6797", "fbf7ee", STONE, ["f5af51", "b63a49", "68d081", "c7a3d9"], "iron"),
    "hrimhold": ("hide", "a87755", "e3c48e", WOOD, ["9ac9e5", "ecd5c0", "b63a49"], "torch"),
    "tal_oasis": ("drape", "b63a49", "f5af51", ramp("a87755", "e3c48e", "f5e7c3"), ["3ea0af", "fede5e", "f06376"], "brass"),
    "deepforge": ("hood", "57575d", "f5af51", DARKSTONE, ["59cab7", "c7a3d9", "f89646"], "crystal"),
    "skyhaven": ("balloon", "418dc1", "fbf7ee", ramp("a2b9dd", "d6dfeb", "fbf7ee"), ["fede5e", "9ac9e5", "f29279"], "orb"),
    "astral_court": ("ring", "fede5e", "fbf7ee", ramp("b5abc0", "ecd5c0", "fbf7ee"), ["fede5e", "c2d9fa", "fbf7ee"], "star"),
    "brimhold": ("cage", "421c2b", "c1523c", ramp("082230", "3f3d54", "57575d"), ["f89646", "b63a49", "8b8b89"], "brazier"),
    "last_lantern": ("tarp", "2c4038", "4c7063", ramp("1b3740", "3f3d54", "5c3e54"), ["59cab7", "c7a3d9", "f5af51"], "jar"),
}


def stall(town, v, forge=False):
    canopy, a, b, counter, goods, _lamp = STYLES[town]
    w, h = 112, 96
    im = img(w, h); rnd = random.Random(town + str(v) + str(forge)); post = WOOD if town not in ("deepforge", "brimhold", "astral_court") else counter
    if v == 1:
        a, b = b, a
    d = ImageDraw.Draw(im)
    for x in (8, w - 12):
        d.rectangle([x, 30, x + 3, h - 1], fill=post[1]); d.line([(x + 3, 30), (x + 3, h - 1)], fill=post[0])
    # the roof over it
    if canopy == "peak":
        for i in range(0, w, 8):
            col = C(a) if (i // 8) % 2 == 0 else C(b)
            d.polygon([(i, 32), (i + 7, 32), (w // 2 + (i + 7 - w // 2) * 0.2, 6), (w // 2 + (i - w // 2) * 0.2, 6)], fill=col)
            d.polygon([(i, 33), (i + 7, 33), (i + 3, 39)], fill=C("fede5e"))
    elif canopy == "hide":
        d.polygon([(2, 34), (20, 12), (w - 21, 16), (w - 3, 36)], fill=C(a)); d.polygon([(8, 32), (22, 16), (60, 18), (50, 33)], fill=C(b))
        for x in (30, 52, 78):
            d.line([(x, 36), (x, 50)], fill=C("463b36")); d.polygon([(x - 3, 50), (x + 3, 50), (x, 60)], fill=C("9ac9e5" if x != 52 else "b63a49"))
    elif canopy == "drape":
        pts = [(4 + k * (w - 8) / 12, 14 + 14 * (1 - abs(k - 6) / 6.0) ** 0.5 * (1 if k not in (0, 12) else 0)) for k in range(13)]
        d.polygon([(4, 12)] + pts + [(w - 5, 12)], fill=C(a))
        d.line(pts, fill=C(b), width=3)
        for k in range(1, 12, 2):
            d.line([pts[k], (pts[k][0], pts[k][1] + 6)], fill=C(b))
    elif canopy == "hood":
        d.polygon([(4, 34), (18, 10), (w - 19, 10), (w - 5, 34)], fill=C(a)); d.rectangle([4, 32, w - 5, 36], fill=C(b))
        d.rectangle([w // 2 - 8, 0, w // 2 + 8, 12], fill=C(a)); d.line([(18, 10), (w - 19, 10)], fill=C("8b8b89"))
        for x in (26, 46, 70, 88):
            d.line([(x, 36), (x, 46)], fill=C("8b8b89")); d.rectangle([x - 2, 46, x + 2, 50], fill=C(rnd.choice(goods)))
    elif canopy == "balloon":
        d.ellipse([w // 2 - 26, 0, w // 2 + 26, 40], fill=C(a))
        for k in (-14, 0, 14):
            d.arc([w // 2 + k - 12, 0, w // 2 + k + 12, 40], 90, 270, fill=C(b))
        d.line([(w // 2 - 18, 34), (12, 52)], fill=C("7c634f")); d.line([(w // 2 + 18, 34), (w - 13, 52)], fill=C("7c634f"))
    elif canopy == "ring":
        d.ellipse([w // 2 - 30, 4, w // 2 + 30, 26], outline=C(a), width=3); d.ellipse([w // 2 - 4, 10, w // 2 + 4, 18], fill=C(b))
        for x in (8, w - 12):
            d.rectangle([x - 3, 26, x + 6, 31], fill=C(a))
    elif canopy == "cage":
        d.rectangle([6, 20, w - 7, 26], fill=C(a))
        for x in range(10, w - 8, 8):
            d.line([(x, 26), (x, h - 30)], fill=C("57575d"))
        d.rectangle([w // 2 - 5, 26, w // 2 + 5, 38], fill=C(b)); d.rectangle([w // 2 - 2, 29, w // 2 + 2, 35], fill=C("fede5e"))
        for x in range(10, w - 10, 12):
            d.polygon([(x, 20), (x + 6, 20), (x + 3, 10)], fill=C("57575d"))
    else:   # tarp
        d.polygon([(0, 40), (10, 20), (w - 30, 12), (w - 2, 34)], fill=C(a)); d.polygon([(30, 30), (46, 20), (70, 22), (60, 34)], fill=C(b))
        d.line([(w - 20, 18), (w - 20, 44)], fill=C("8b8b89")); d.rectangle([w - 24, 44, w - 16, 54], fill=C("59cab7")); d.rectangle([w - 22, 46, w - 18, 52], fill=C("fbf7ee"))
    # what is under it
    if forge:
        d = solid(im, counter, rect=(22, h - 46, 66, h - 1))
        d.ellipse([30, h - 36, 58, h - 6], fill=C("421c2b")); d.ellipse([34, h - 30, 54, h - 8], fill=C("f89646")); d.ellipse([39, h - 24, 49, h - 10], fill=C("fede5e"))
        d = solid(im, counter, rect=(34, h - 70, 54, h - 46))
        d.rectangle([30, h - 74, 58, h - 69], fill=counter[2])
        d = solid(im, WOOD, poly=[(72, h - 26), (96, h - 34), (98, h - 12), (72, h - 14)])   # bellows
        d.line([(66, h - 20), (72, h - 20)], fill=C("57575d"), width=2)
        for x in (78, 86):
            d.line([(x, h - 60), (x, h - 44)], fill=C("8b8b89")); d.rectangle([x - 2, h - 64, x + 2, h - 60], fill=C("57575d"))
    else:
        d = solid(im, counter, rect=(4, h - 24, w - 5, h - 1))
        d.rectangle([2, h - 28, w - 3, h - 23], fill=counter[2]); d.line([(2, h - 23), (w - 3, h - 23)], fill=counter[0])
        for x in range(12, w - 14, 9):
            c = C(rnd.choice(goods)); kind = rnd.randint(0, 2)
            if kind == 0:
                d.rectangle([x, h - 33, x + 5, h - 29], fill=c)
            elif kind == 1:
                d.ellipse([x, h - 35, x + 5, h - 29], fill=c)
            else:
                d.polygon([(x, h - 29), (x + 3, h - 37), (x + 6, h - 29)], fill=c)
            d.point((x + 1, h - 33), fill=mix(c, C("ffffff"), 0.5))
    return im


def lamp(town):
    shape = STYLES[town][5]
    im = img(24, 72); d = ImageDraw.Draw(im); dark = C("3f3d54")
    def flame(x, y, col="f5af51"):
        d.ellipse([x - 8, y - 8, x + 8, y + 8], fill=C("fede5e", 60)); d.rectangle([x - 3, y - 4, x + 3, y + 4], fill=C(col)); d.rectangle([x - 1, y - 2, x + 1, y + 2], fill=C("fbf7ee"))
    if shape == "iron":      # a wrought post with a hanging cage
        d.rectangle([5, 10, 7, 71], fill=dark); d.line([(6, 10), (16, 10)], fill=dark, width=2); d.line([(16, 10), (16, 16)], fill=dark)
        flame(16, 22); d.rectangle([12, 16, 20, 17], fill=dark); d.rectangle([12, 27, 20, 28], fill=dark); d.rectangle([3, 68, 9, 71], fill=dark)
    elif shape == "torch":   # a stake with a burning head
        d.ellipse([3, 6, 21, 26], fill=C("fede5e", 50))
        d.line([(12, 71), (12, 26)], fill=C("7c634f"), width=3); d.rectangle([8, 22, 16, 28], fill=C("463b36"))
        d.polygon([(7, 22), (12, 6), (17, 22)], fill=C("f89646")); d.polygon([(10, 22), (12, 12), (15, 22)], fill=C("fede5e"))
    elif shape == "brass":   # a pierced brass lamp on a chain from a curled stand
        d.ellipse([10, 18, 28, 40], fill=C("fede5e", 50))
        d.line([(6, 71), (6, 12)], fill=C("a87755"), width=2); d.arc([6, 4, 20, 20], 180, 360, fill=C("a87755"), width=2); d.line([(19, 12), (19, 20)], fill=C("f5af51"))
        d.polygon([(19, 20), (24, 28), (19, 38), (14, 28)], fill=C("f5af51")); d.rectangle([18, 25, 20, 32], fill=C("fbf7ee"))
    elif shape == "crystal":  # a lit crystal clamped in stone
        d.ellipse([2, 12, 22, 40], fill=C("59cab7", 50))
        d.polygon([(6, 71), (9, 40), (15, 40), (18, 71)], fill=C("57575d")); d.rectangle([7, 38, 17, 42], fill=C("8b8b89"))
        d.polygon([(8, 38), (12, 12), (16, 38)], fill=C("59cab7")); d.line([(12, 14), (12, 36)], fill=C("fbf7ee"))
    elif shape == "orb":     # a light that floats above its ring
        d.line([(12, 71), (12, 40)], fill=C("a2b9dd"), width=2); d.ellipse([4, 34, 20, 42], outline=C("418dc1"), width=2)
        d.ellipse([3, 10, 21, 28], fill=C("c2d9fa", 80)); d.ellipse([7, 14, 17, 24], fill=C("fbf7ee")); d.rectangle([8, 68, 16, 71], fill=C("a2b9dd"))
    elif shape == "star":    # a gold star on a marble column
        d.rectangle([9, 30, 15, 71], fill=C("ecd5c0")); d.line([(12, 32), (12, 70)], fill=C("b5abc0")); d.rectangle([6, 26, 18, 30], fill=C("fede5e")); d.rectangle([6, 68, 18, 71], fill=C("fbf7ee"))
        for k in range(8):
            a = k * math.pi / 4; r = 10 if k % 2 == 0 else 5
            d.line([(12, 14), (12 + math.cos(a) * r, 14 + math.sin(a) * r)], fill=C("fede5e"), width=2)
        d.ellipse([9, 11, 15, 17], fill=C("fbf7ee"))
    elif shape == "brazier":  # an iron bowl of coals on three legs
        d.ellipse([2, 4, 22, 26], fill=C("f89646", 50))
        d.line([(12, 34), (4, 71)], fill=dark, width=2); d.line([(12, 34), (20, 71)], fill=dark, width=2); d.line([(12, 34), (12, 71)], fill=C("082230"))
        d.polygon([(2, 24), (22, 24), (17, 36), (7, 36)], fill=dark); d.rectangle([4, 20, 20, 24], fill=C("c1523c"))
        d.polygon([(5, 20), (9, 8), (12, 16), (15, 6), (19, 20)], fill=C("f89646"))
    else:   # a jar of pale light on a bent pole
        d.ellipse([9, 18, 25, 40], fill=C("59cab7", 60))
        d.line([(8, 71), (10, 20)], fill=C("5c3e54"), width=2); d.line([(10, 20), (17, 16)], fill=C("5c3e54"), width=2); d.line([(17, 16), (17, 22)], fill=C("8b8b89"))
        d.rectangle([13, 22, 21, 34], fill=C("b4dbdd")); d.rectangle([15, 25, 19, 31], fill=C("fbf7ee")); d.rectangle([14, 20, 20, 22], fill=C("3f3d54"))
    return im


# ------------------------------------------------------------------ landmarks

def landmark(town):
    rnd = random.Random("landmark" + town)
    if town == "hrimhold":      # the Jarl's hall: a great gable between two tusks
        w, h = 320, 230; im = img(w, h); log = WOOD; snow = ramp("83a2cd", "d6dfeb", "fbf7ee")
        d = solid(im, log, rect=(50, 120, w - 51, h - 1))
        for y in range(128, h, 9):
            d.line([(50, y), (w - 51, y)], fill=log[0])
        d = solid(im, ramp("595d42", "847d40", "b5ae5e"), poly=[(20, 130), (w // 2, 20), (w - 21, 130)])
        d = solid(im, snow, poly=[(34, 112), (w // 2, 20), (w - 35, 112), (w - 60, 104), (w // 2, 44), (60, 104)])
        for s in (-1, 1):
            pts = [(w // 2 + s * (60 + 40 * math.sin(t * 1.5)), h - 1 - t * 150) for t in [k / 10 for k in range(11)]]
            d.line(pts, fill=C("ecd5c0"), width=9); d.line(pts, fill=C("fbf7ee"), width=3)
        doorway(d, w // 2 - 24, h - 1, 48, 84, log[0], C("421c2b"), dark=True)
        d.ellipse([w // 2 - 14, 76, w // 2 + 14, 104], fill=C("b63a49"), outline=log[0]); d.ellipse([w // 2 - 4, 86, w // 2 + 4, 94], fill=C("fede5e"))
        return im
    if town == "tal_oasis":     # the Sun-Speaker's temple: a great dome and a minaret
        w, h = 300, 250; im = img(w, h); mud = ramp("a87755", "e3c48e", "f5e7c3"); tile = ramp("2f7e92", "3ea0af", "b4dbdd")
        d = solid(im, mud, rect=(30, 140, 220, h - 1))
        d = solid(im, tile, ellipse=(50, 50, 200, 200))
        d = solid(im, mud, rect=(26, 132, 224, 146))
        d.line([(125, 50), (125, 30)], fill=C("f5af51"), width=3); d.ellipse([119, 18, 131, 30], fill=C("fede5e"))
        for k in range(-3, 4):
            d.arc([125 + k * 20 - 30, 50, 125 + k * 20 + 30, 200], 180, 360, fill=tile[0])
        d = solid(im, mud, rect=(236, 30, 270, h - 1))
        d = solid(im, tile, poly=[(232, 34), (274, 34), (253, 0)])
        d.rectangle([230, 90, 276, 96], fill=mud[2])
        for y in (50, 110, 160):
            window(d, 248, y, 10, 18, mud[0], arch=True, bars=False)
        doorway(d, 105, h - 1, 40, 76, mud[0], C("421c2b"), dark=True)
        for x in (52, 172):
            window(d, x, 164, 16, 28, mud[0], arch=True, bars=False)
        return im
    if town == "deepforge":     # the Great Gear: a door that is a machine, between two stone watchers
        w, h = 320, 240; im = img(w, h); bronze = ramp("7c634f", "f5af51", "faeda0")
        d = solid(im, DARKSTONE, poly=[(0, h - 1), (30, 20), (w - 31, 20), (w - 1, h - 1)])
        courses(d, 20, 20, w - 21, h, DARKSTONE[0], 14, 30)
        cx, cy = w // 2, h - 96
        for k in range(16):
            a = k * math.pi / 8
            d.polygon([(cx + math.cos(a - 0.1) * 76, cy + math.sin(a - 0.1) * 76), (cx + math.cos(a) * 90, cy + math.sin(a) * 90), (cx + math.cos(a + 0.1) * 76, cy + math.sin(a + 0.1) * 76)], fill=bronze[0])
        d.ellipse([cx - 78, cy - 78, cx + 78, cy + 78], fill=bronze[0]); d.ellipse([cx - 68, cy - 68, cx + 68, cy + 68], fill=bronze[1])
        d.ellipse([cx - 40, cy - 40, cx + 40, cy + 40], fill=bronze[0]); d.ellipse([cx - 14, cy - 14, cx + 14, cy + 14], fill=C("f89646")); d.ellipse([cx - 6, cy - 6, cx + 6, cy + 6], fill=C("fede5e"))
        for k in range(6):
            a = k * math.pi / 3
            d.line([(cx + math.cos(a) * 40, cy + math.sin(a) * 40), (cx + math.cos(a) * 68, cy + math.sin(a) * 68)], fill=bronze[0], width=4)
        for s in (-1, 1):    # watchers
            x = cx + s * 124
            d = solid(im, DARKSTONE, poly=[(x - 16, h - 1), (x - 12, h - 110), (x + 12, h - 110), (x + 16, h - 1)])
            d = solid(im, DARKSTONE, rect=(x - 10, h - 134, x + 10, h - 110))
            d.rectangle([x - 6, h - 126, x + 6, h - 123], fill=C("59cab7")); d.polygon([(x - 8, h - 112), (x + 8, h - 112), (x, h - 84)], fill=DARKSTONE[2])
        return im
    if town == "skyhaven":      # the Beacon: a lighthouse for ships that sail on air
        w, h = 240, 280; im = img(w, h); wall = ramp("a2b9dd", "d6dfeb", "fbf7ee"); cap = ramp("2d648d", "418dc1", "9ac9e5")
        d = solid(im, wall, poly=[(70, h - 1), (92, 80), (148, 80), (170, h - 1)])
        for y in range(100, h, 40):
            d.rectangle([92 - (y - 80) * 0.11, y, 148 + (y - 80) * 0.11, y + 12], fill=cap[1])
        d.rectangle([80, 70, 160, 80], fill=wall[2]); d.rectangle([96, 40, 144, 70], fill=C("fede5e")); d.rectangle([104, 44, 136, 66], fill=C("fbf7ee"))
        for x in (96, 112, 128, 142):
            d.line([(x, 40), (x, 70)], fill=cap[0], width=2)
        d = solid(im, cap, poly=[(86, 42), (154, 42), (120, 6)])
        d.polygon([(0, 46), (96, 50), (96, 60), (0, 74)], fill=C("fede5e", 60)); d.polygon([(w - 1, 46), (144, 50), (144, 60), (w - 1, 74)], fill=C("fede5e", 60))
        doorway(d, 106, h - 1, 28, 54, cap[0], C("83a2cd"))
        d.line([(170, 150), (220, 130)], fill=C("7c634f"), width=3); d.line([(220, 130), (220, 160)], fill=C("7c634f"))
        d.ellipse([200, 96, 240, 132], fill=C("b63a49")); d.arc([208, 96, 232, 132], 90, 270, fill=C("fbf7ee"))
        for cx in (40, 150, 90):
            d.ellipse([cx, h - 18, cx + 44, h + 8], fill=C("fbf7ee")); d.ellipse([cx + 16, h - 26, cx + 50, h], fill=C("d6dfeb"))
        return im
    if town == "astral_court":  # the Star Gate: an arch with a star standing in it
        w, h = 300, 260; im = img(w, h); marble = ramp("b5abc0", "ecd5c0", "fbf7ee"); gold = ramp("f5af51", "fede5e", "faeda0")
        d = solid(im, marble, rect=(30, 60, 80, h - 1)); d = solid(im, marble, rect=(220, 60, 270, h - 1))
        m = Mask((w, h)); m.ellipse(30, 0, 270, 200); m.rect(0, 100, w, h, fill=0)
        put(im, m, marble); d = ImageDraw.Draw(im)
        d.ellipse([80, 44, 220, 190], fill=(0, 0, 0, 0)); d.rectangle([80, 100, 220, h], fill=(0, 0, 0, 0))
        d.arc([30, 0, 270, 200], 180, 360, fill=gold[1], width=4); d.arc([78, 42, 222, 192], 180, 360, fill=gold[0], width=3)
        for x in (30, 220):
            for y in range(70, h, 30):
                d.line([(x + 6, y), (x + 44, y)], fill=marble[0])
            d.rectangle([x - 6, h - 12, x + 56, h - 1], fill=marble[2]); d.rectangle([x - 4, 56, x + 54, 62], fill=gold[1])
        cx, cy = 150, 130
        d.ellipse([cx - 40, cy - 40, cx + 40, cy + 40], fill=C("faeda0", 60))
        for k in range(8):
            a = k * math.pi / 4; r = 34 if k % 2 == 0 else 16
            d.polygon([(cx + math.cos(a - 0.3) * 8, cy + math.sin(a - 0.3) * 8), (cx + math.cos(a) * r, cy + math.sin(a) * r), (cx + math.cos(a + 0.3) * 8, cy + math.sin(a + 0.3) * 8)], fill=gold[1])
        d.ellipse([cx - 8, cy - 8, cx + 8, cy + 8], fill=C("fbf7ee"))
        return im
    if town == "brimhold":      # the Crucible: a smelter tower that never stops pouring
        w, h = 260, 270; im = img(w, h); basalt = ramp("082230", "3f3d54", "57575d")
        d = solid(im, basalt, poly=[(50, h - 1), (80, 40), (180, 40), (210, h - 1)])
        courses(d, 60, 40, 200, h, basalt[0], 12, 24)
        d.rectangle([70, 30, 190, 42], fill=basalt[2])
        for x in range(74, 186, 16):
            d.polygon([(x, 30), (x + 10, 30), (x + 5, 14)], fill=basalt[1])
        d.rectangle([100, 0, 160, 30], fill=C("c1523c")); d.rectangle([110, 0, 150, 22], fill=C("f89646")); d.rectangle([120, 0, 140, 12], fill=C("fede5e"))
        d.polygon([(190, 110), (236, 122), (236, 132), (190, 126)], fill=basalt[2])   # the spout
        d.rectangle([230, 130, 238, h - 30], fill=C("f89646")); d.rectangle([232, 130, 236, h - 30], fill=C("fede5e"))
        d.ellipse([212, h - 40, 256, h - 12], fill=C("c1523c")); d.ellipse([220, h - 36, 248, h - 18], fill=C("fede5e"))
        d.polygon([(204, h - 1), (210, h - 30), (258, h - 30), (259, h - 1)], fill=basalt[1])
        for y in (80, 140):
            d.rectangle([110, y, 150, y + 26], fill=C("c1523c")); d.rectangle([114, y + 4, 146, y + 22], fill=C("f89646"))
            for k in range(5):
                d.line([(114 + k * 8, y), (114 + k * 8, y + 26)], fill=basalt[0], width=2)
        doorway(d, 112, h - 1, 36, 60, basalt[0], C("421c2b"), arch=False, dark=True)
        return im
    # the Great Lantern
    w, h = 220, 290; im = img(w, h); iron = ramp("1b3740", "3f3d54", "8b8b89")
    d = ImageDraw.Draw(im)
    d.ellipse([20, 0, 200, 180], fill=C("fede5e", 40)); d.ellipse([50, 30, 170, 150], fill=C("fede5e", 50))
    for x in (60, 160):
        d.line([(x, h - 1), (x + (110 - x) * 0.5, 170)], fill=iron[1], width=6); d.line([(x + 2, h - 1), (x + 2 + (110 - x) * 0.5, 170)], fill=iron[0], width=2)
    d.line([(60, h - 60), (160, h - 60)], fill=iron[1], width=4); d.line([(70, h - 60), (150, h - 110)], fill=iron[0], width=2); d.line([(150, h - 60), (70, h - 110)], fill=iron[0], width=2)
    d = solid(im, iron, rect=(74, 164, 146, 176))
    d.rectangle([80, 60, 140, 164], fill=C("f5af51")); d.rectangle([90, 70, 130, 156], fill=C("fede5e")); d.rectangle([100, 84, 120, 144], fill=C("fbf7ee"))
    for x in (80, 100, 120, 138):
        d.line([(x, 60), (x, 164)], fill=iron[0], width=3)
    d = solid(im, iron, poly=[(68, 62), (152, 62), (130, 30), (90, 30)])
    d.ellipse([100, 10, 120, 32], outline=iron[2], width=3)
    for k in range(5):
        d.rectangle([108, -2 + k * 0, 112, 10], fill=iron[2])
    return im


# ------------------------------------------------------------------ doorways between places

def door(region):
    w, h = 80, 104
    im = img(w, h); d = ImageDraw.Draw(im); void = C("031a39")

    def hole(x0=20, x1=59, top=24):
        d.ellipse([x0, top, x1, top + (x1 - x0)], fill=void); d.rectangle([x0, top + (x1 - x0) // 2, x1, h - 1], fill=void)

    if region == "meadow":      # mossed stone and ivy
        d = solid(im, STONE, rect=(6, 20, w - 7, h - 1)); m = Mask((w, h)); m.ellipse(6, 0, w - 7, 46); put(im, m, STONE); d = ImageDraw.Draw(im)
        courses(d, 6, 10, w - 7, h, STONE[0]); hole()
        for x, y, r in ((10, 14, 7), (20, 6, 6), (64, 18, 8), (58, 8, 5), (8, 50, 5), (70, 60, 6)):
            d.ellipse([x - r, y - r, x + r, y + r], fill=C("496e42")); d.ellipse([x - r + 2, y - r + 1, x + 1, y], fill=C("8aa34e"))
    elif region == "wood":      # a hollow in a huge old trunk
        d = solid(im, ramp("2c4038", "463b36", "7c634f"), poly=[(0, h - 1), (10, 30), (22, 2), (58, 0), (72, 26), (w - 1, h - 1)])
        for x in range(12, 70, 9):
            d.line([(x, 8 + abs(x - 40) // 3), (x - 3 + (x % 3), h - 1)], fill=C("2c4038"))
        d.ellipse([22, 34, 58, 84], fill=void); d.rectangle([22, 62, 58, h - 1], fill=void)
        for x, y in ((14, 70), (66, 78), (26, 26)):
            d.ellipse([x - 5, y - 3, x + 5, y + 3], fill=C("b63a49")); d.rectangle([x - 1, y, x + 1, y + 5], fill=C("ecd5c0"))
    elif region == "moor":      # two standing stones and a capstone
        for x0, x1, lean in ((8, 26, 3), (54, 72, -3)):
            d = solid(im, DARKSTONE, poly=[(x0, h - 1), (x0 + lean, 22), (x1 + lean, 20), (x1, h - 1)])
        d = solid(im, DARKSTONE, poly=[(2, 24), (6, 8), (76, 4), (78, 20)])
        d.rectangle([28, 24, 52, h - 1], fill=void)
        for x, y in ((14, 40), (62, 54), (30, 12)):
            d.arc([x - 4, y - 4, x + 4, y + 4], 0, 300, fill=C("59cab7"))
    elif region == "autumn":    # a red timber gate with a tiled lintel
        red = ramp("78313c", "b63a49", "f06376")
        for x in (10, 62):
            d = solid(im, red, rect=(x, 22, x + 8, h - 1))
        d = solid(im, red, rect=(4, 30, w - 5, 38))
        d = solid(im, ramp("082230", "3f3d54", "57575d"), poly=[(0, 22), (6, 10), (w - 7, 10), (w - 1, 22), (w - 8, 18), (8, 18)])
        d.rectangle([18, 38, 61, h - 1], fill=void); d.rectangle([36, 20, 44, 30], fill=C("fede5e"))
    elif region == "snow":      # the mouth of an ice cave, fanged with icicles
        ice = ramp("2d648d", "9ac9e5", "fbf7ee")
        d = solid(im, ice, poly=[(0, h - 1), (6, 40), (20, 10), (44, 0), (66, 14), (76, 44), (w - 1, h - 1)])
        d.ellipse([16, 26, 64, 90], fill=void); d.rectangle([16, 60, 64, h - 1], fill=void)
        for x in range(20, 62, 8):
            d.polygon([(x, 30 + abs(x - 40) // 4), (x + 6, 30 + abs(x - 40) // 4), (x + 3, 48 + (x % 3) * 5)], fill=ice[2])
        d.line([(10, 50), (16, 30), (28, 14)], fill=ice[2])
    elif region == "jungle":    # a ruin's doorway, strangled with vines
        moss = ramp("3e5a50", "608a6c", "92afa0")
        d = solid(im, moss, rect=(8, 14, w - 9, h - 1)); d = solid(im, moss, rect=(2, 6, w - 3, 18))
        courses(d, 8, 18, w - 9, h, moss[0], 12, 20)
        d.polygon([(22, h - 1), (26, 30), (54, 30), (58, h - 1)], fill=void)
        for x in (14, 34, 50, 66):
            pts = [(x + math.sin(y * 0.2 + x) * 3, y) for y in range(4, 60 + (x % 5) * 6, 4)]
            d.line(pts, fill=C("155f4e"), width=2)
            for (px_, py_) in pts[::3]:
                d.rectangle([px_ + 1, py_, px_ + 3, py_ + 1], fill=C("68d081"))
    elif region == "desert":    # a sandstone pylon with a sun over the lintel
        sand = ramp("a87755", "e3c48e", "f5e7c3")
        d = solid(im, sand, poly=[(2, h - 1), (10, 8), (w - 11, 8), (w - 3, h - 1)])
        d.rectangle([6, 4, w - 7, 10], fill=sand[2])
        d.polygon([(24, h - 1), (27, 34), (53, 34), (56, h - 1)], fill=void)
        d.ellipse([33, 14, 47, 28], fill=C("f5af51"))
        for k in range(7):
            a = math.pi + k * math.pi / 6
            d.line([(40 + math.cos(a) * 9, 21 + math.sin(a) * 9), (40 + math.cos(a) * 14, 21 + math.sin(a) * 14)], fill=C("f5af51"))
        for y in range(40, h - 6, 12):
            d.rectangle([13, y, 18, y + 5], outline=sand[0]); d.rectangle([62, y, 67, y + 5], outline=sand[0])
    elif region == "cave":      # a mine adit: timber frame, a lamp, a cart rail
        d = solid(im, DARKSTONE, poly=[(0, h - 1), (4, 30), (24, 4), (60, 6), (76, 34), (w - 1, h - 1)])
        d.rectangle([20, 30, 59, h - 1], fill=void)
        for x in (16, 58):
            d.rectangle([x, 26, x + 5, h - 1], fill=WOOD[1]); d.line([(x, 26), (x, h - 1)], fill=WOOD[2])
        d.rectangle([12, 22, 67, 29], fill=WOOD[1]); d.line([(12, 22), (67, 22)], fill=WOOD[2])
        d.line([(40, 29), (40, 36)], fill=C("8b8b89")); d.rectangle([37, 36, 43, 43], fill=C("f5af51")); d.ellipse([32, 32, 48, 48], fill=C("fede5e", 60))
        d.line([(26, h - 2), (54, h - 2)], fill=C("8b8b89")); d.line([(30, h - 6), (50, h - 6)], fill=C("57575d"))
    elif region == "deep":      # a split in the rock lined with crystal
        d = solid(im, ramp("082230", "3f3d54", "5c3e54"), poly=[(0, h - 1), (8, 20), (30, 0), (56, 4), (74, 26), (w - 1, h - 1)])
        d.polygon([(28, h - 1), (34, 40), (40, 14), (48, 44), (54, h - 1)], fill=void)
        for (x, y, a, ln) in ((24, 60, -0.5, 16), (58, 50, 0.6, 18), (20, 30, -0.9, 12), (60, 80, 0.3, 14), (40, 12, 0.0, 12)):
            tip = (x + math.sin(a) * ln, y - math.cos(a) * ln)
            d.polygon([(x - 3, y), tip, (x + 3, y)], fill=C("c7a3d9")); d.line([(x, y), tip], fill=C("fbf7ee"))
    elif region == "sky":       # a ring of cloud with the next sky showing through
        for k in range(14):
            a = k * math.pi / 7; cx, cy = 40 + math.cos(a) * 28, 52 + math.sin(a) * 40
            d.ellipse([cx - 11, cy - 9, cx + 11, cy + 9], fill=C("d6dfeb")); d.ellipse([cx - 9, cy - 9, cx + 6, cy + 3], fill=C("fbf7ee"))
        d.ellipse([20, 22, 60, 84], fill=C("13304b")); d.rectangle([20, 60, 60, h - 1], fill=C("13304b"))
        for x, y in ((30, 40), (48, 56), (36, 70), (50, 34)):
            d.point((x, y), fill=C("fbf7ee"))
    elif region == "heaven":    # a pair of gold gates, standing a little open
        gold = ramp("f5af51", "fede5e", "faeda0")
        for x in (6, 64):
            d = solid(im, ramp("b5abc0", "ecd5c0", "fbf7ee"), rect=(x, 16, x + 10, h - 1)); d.ellipse([x - 1, 4, x + 11, 16], fill=gold[1])
        d.rectangle([16, 30, 63, h - 1], fill=C("faeda0", 90)); d.rectangle([34, 24, 46, h - 1], fill=C("fbf7ee"))
        for s in (-1, 1):
            for k in range(4):
                x = 40 + s * (8 + k * 6)
                d.line([(x, 28 + k * 3), (x, h - 1)], fill=gold[0], width=2)
            d.arc([40 + (s - 1) * 14, 20, 40 + (s + 1) * 14, 52], 180, 360, fill=gold[1], width=2)
            d.line([(40 + s * 6, 70), (40 + s * 28, 70)], fill=gold[1], width=2)
    elif region == "ash":       # a basalt mouth with fire a long way down it
        d = solid(im, ramp("082230", "3f3d54", "57575d"), poly=[(0, h - 1), (4, 34), (18, 8), (40, 0), (62, 10), (76, 36), (w - 1, h - 1)])
        d.ellipse([18, 26, 62, 90], fill=C("421c2b")); d.rectangle([18, 60, 62, h - 1], fill=C("421c2b"))
        d.ellipse([28, 60, 52, 100], fill=C("c1523c")); d.ellipse([33, 72, 47, 102], fill=C("f89646")); d.rectangle([18, h - 3, 62, h - 1], fill=C("421c2b"))
        for x in range(20, 62, 7):
            d.polygon([(x, 30 + abs(x - 40) // 3), (x + 5, 30 + abs(x - 40) // 3), (x + 2, 42 + abs(x - 40) // 3)], fill=C("57575d"))
        d.line([(8, 60), (14, 44), (12, 30)], fill=C("f89646"))
    else:                       # the abyss: a black door, chained
        d = solid(im, ramp("031a39", "3f3d54", "5c3e54"), rect=(8, 10, w - 9, h - 1))
        d.rectangle([16, 20, 63, h - 1], fill=void); d.rectangle([18, 22, 61, h - 1], fill=C("082230"))
        d.line([(40, 22), (40, h - 1)], fill=C("3f3d54"))
        for (x0, y0, x1, y1) in ((10, 30, 70, 70), (70, 34, 10, 76)):
            n = 12
            for k in range(n + 1):
                x = x0 + (x1 - x0) * k / n; y = y0 + (y1 - y0) * k / n
                d.rectangle([x - 2, y - 2, x + 2, y + 2], outline=C("8b8b89"))
        d.rectangle([35, 48, 45, 58], fill=C("57575d")); d.rectangle([39, 51, 41, 55], fill=C("f06376"))
        d.ellipse([34, 0, 46, 12], fill=C("6d63c6")); d.ellipse([38, 2, 42, 10], fill=C("fbf7ee"))
    return im


# ------------------------------------------------------------------ what stands in each boss's arena

def arena(boss):
    w, h = 110, 250
    im = img(w, h); d = ImageDraw.Draw(im); rnd = random.Random("arena" + boss)

    def column(rp, x0, x1, top, broken=False, flute=True):
        dd = solid(im, rp, rect=(x0, top, x1, h - 1))
        if flute:
            for x in range(x0 + 4, x1 - 2, 6):
                dd.line([(x, top + 6), (x, h - 8)], fill=rp[0])
        dd.rectangle([x0 - 5, h - 10, x1 + 5, h - 1], fill=rp[2])
        if broken:
            dd.polygon([(x0 - 1, top - 1), (x0 + (x1 - x0) * 0.4, top + 14), (x0 + (x1 - x0) * 0.7, top + 4), (x1 + 1, top + 18), (x1 + 1, top - 1)], fill=(0, 0, 0, 0))
        else:
            dd.rectangle([x0 - 6, top, x1 + 6, top + 9], fill=rp[2])
        return dd

    if boss == "white_death":     # a frozen gatepost, sheathed in ice
        d = column(ramp("2f4671", "4b6797", "83a2cd"), 36, 74, 50, broken=True)
        for x in range(34, 78, 7):
            d.polygon([(x, 120), (x + 5, 120), (x + 2, 138 + (x % 4) * 6)], fill=C("fbf7ee"))
        d.polygon([(26, h - 1), (40, h - 40), (54, h - 1)], fill=C("9ac9e5")); d.polygon([(60, h - 1), (76, h - 60), (90, h - 1)], fill=C("c2d9fa"))
    elif boss == "last_titan":    # a stump of curtain wall, still burning
        brick = ramp("463b36", "7c634f", "a87755")
        d = solid(im, brick, poly=[(14, h - 1), (14, 90), (40, 70), (56, 100), (80, 60), (96, 110), (96, h - 1)])
        courses(d, 14, 60, 96, h, brick[0], 10, 18)
        d.rectangle([44, 150, 64, 190], fill=C("031a39"))
        d.polygon([(74, 60), (80, 40), (86, 60)], fill=C("f89646")); d.polygon([(77, 60), (80, 48), (83, 60)], fill=C("fede5e"))
    elif boss == "sun_tyrant":    # an obelisk with a sun disc
        sand = ramp("a87755", "e3c48e", "f5e7c3")
        d = solid(im, sand, poly=[(34, h - 1), (44, 40), (55, 22), (66, 40), (76, h - 1)])
        d.ellipse([41, 60, 69, 88], fill=C("f5af51")); d.ellipse([47, 66, 63, 82], fill=C("fede5e"))
        for y in range(100, h - 20, 16):
            d.rectangle([48, y, 62, y + 8], outline=sand[0])
        d.rectangle([24, h - 12, 86, h - 1], fill=sand[2])
    elif boss == "bell_keeper":   # a bell frame with a cracked bell hung in it
        d = column(DARKSTONE, 14, 28, 30, flute=False); d = column(DARKSTONE, 82, 96, 30, flute=False)
        d.rectangle([8, 22, 102, 32], fill=WOOD[1])
        d.line([(55, 32), (55, 52)], fill=C("8b8b89"), width=2)
        d = solid(im, ramp("595d42", "b5ae5e", "faeda0"), poly=[(40, 100), (44, 62), (55, 52), (66, 62), (70, 100)])
        d.line([(52, 70), (56, 82), (50, 96)], fill=C("463b36")); d.ellipse([51, 98, 59, 106], fill=C("463b36"))
    elif boss == "world_eater":   # a rib of something enormous
        bone = ramp("b5abc0", "ecd5c0", "fbf7ee")
        pts = [(20 + 60 * math.sin(t * 2.4) * (1 - t * 0.3), h - 1 - t * 230) for t in [k / 14 for k in range(15)]]
        m = Mask((w, h))
        for k in range(14):
            m.limb(pts[k], pts[k + 1], int(14 - k * 0.6))
        put(im, m, bone); d = ImageDraw.Draw(im)
        for (x, y) in pts[2:12:3]:
            d.ellipse([x - 6, y - 4, x + 6, y + 4], fill=C("48a97f"))
    elif boss == "thousand_handed":   # a stone hand rising from the floor, an eye in the palm
        st = ramp("3f3d54", "5c3e54", "b5abc0")
        d = solid(im, st, poly=[(30, h - 1), (36, 150), (74, 150), (80, h - 1)])
        d = solid(im, st, ellipse=(26, 96, 84, 166))
        for k, (x, top) in enumerate(((32, 44), (46, 24), (60, 30), (74, 50))):
            m = Mask((w, h)); m.limb((x, 116), (x + (k - 1.5) * 3, top), 11); put(im, m, st)
        m = Mask((w, h)); m.limb((30, 140), (12, 110), 11); put(im, m, st); d = ImageDraw.Draw(im)
        d.ellipse([42, 116, 68, 146], fill=C("fbf7ee")); d.ellipse([50, 122, 60, 140], fill=C("6d63c6")); d.ellipse([53, 124, 57, 138], fill=C("031a39"))
    elif boss == "crimson_wyrm":  # a cathedral pillar, scorched, a sword driven into it
        d = column(ramp("421c2b", "5c3e54", "8b8b89"), 34, 76, 20)
        d.line([(86, 90), (60, 150)], fill=C("b1b3b4"), width=3); d.line([(90, 82), (82, 98)], fill=C("f5af51"), width=3)
        for y in (60, 120, 190):
            d.ellipse([40, y, 70, y + 26], fill=C("082230", 150))
    elif boss == "mountain_maw":  # a tooth of rock with lava running down it
        d = solid(im, DARKSTONE, poly=[(10, h - 1), (36, 90), (52, 20), (70, 80), (100, h - 1)])
        pts = [(52 + math.sin(y * 0.07) * 8, y) for y in range(40, h, 8)]
        d.line(pts, fill=C("c1523c"), width=5); d.line(pts, fill=C("fede5e"), width=1)
        d.ellipse([34, h - 14, 78, h + 4], fill=C("f89646"))
    elif boss == "fallen_seraph":   # a broken marble column and a fallen wing of stone
        marble = ramp("b5abc0", "ecd5c0", "fbf7ee")
        d = column(marble, 38, 70, 80, broken=True)
        m = Mask((w, h)); m.poly([(4, h - 1), (20, h - 60), (40, h - 40), (34, h - 18), (50, h - 22), (44, h - 1)]); put(im, m, marble); d = ImageDraw.Draw(im)
        for k in range(4):
            d.line([(12 + k * 8, h - 4), (22 + k * 6, h - 50 + k * 10)], fill=marble[0])
        d.ellipse([40, 40, 68, 52], outline=C("fede5e"), width=2)
    elif boss == "abyssal_eye":   # a pillar wound with chain, eyes opening in the stone
        d = column(ramp("031a39", "3f3d54", "5c3e54"), 36, 74, 10, flute=False)
        for y in range(20, h - 10, 22):
            d.line([(36, y), (74, y + 14)], fill=C("8b8b89"), width=2)
        for (x, y) in ((50, 60), (60, 120), (46, 180)):
            d.ellipse([x - 7, y - 5, x + 7, y + 5], fill=C("fbf7ee")); d.ellipse([x - 2, y - 4, x + 2, y + 4], fill=C("b63a49"))
    elif boss == "rootmother":    # a root as thick as a tower, flowering
        bark = ramp("2c4038", "463b36", "7c634f")
        pts = [(55 + math.sin(t * 5) * 18, h - 1 - t * 240) for t in [k / 12 for k in range(13)]]
        m = Mask((w, h))
        for k in range(12):
            m.limb(pts[k], pts[k + 1], int(34 - k * 2))
        put(im, m, bark); d = ImageDraw.Draw(im)
        for (x, y) in pts[1:11:2]:
            d.ellipse([x + 8, y - 6, x + 22, y + 6], fill=C("48a97f")); d.ellipse([x - 20, y - 2, x - 10, y + 6], fill=C("f06376"))
    else:                         # storm_herald: a lightning-split spire with a nest of gold on top
        sky = ramp("4b6797", "83a2cd", "c2d9fa")
        d = solid(im, sky, poly=[(34, h - 1), (44, 50), (52, 60), (60, 30), (78, h - 1)])
        d.line([(58, 34), (50, 90), (60, 120), (48, 180), (56, h - 1)], fill=C("fbf7ee"), width=2)
        d.ellipse([30, 22, 84, 50], fill=C("b5ae5e")); d.ellipse([38, 20, 76, 40], fill=C("7c634f"))
        for x in (46, 56, 66):
            d.ellipse([x - 4, 22, x + 4, 34], fill=C("fbf7ee"))
    return im


HOUSES = {"aurelle": aurelle_house, "hrimhold": hrimhold_house, "tal_oasis": tal_house, "deepforge": deepforge_house,
          "skyhaven": skyhaven_house, "astral_court": astral_house, "brimhold": brimhold_house, "last_lantern": lantern_house}
DOORS = ["meadow", "wood", "moor", "autumn", "snow", "jungle", "desert", "cave", "deep", "sky", "heaven", "ash", "abyss"]
ARENAS = ["white_death", "last_titan", "sun_tyrant", "bell_keeper", "world_eater", "thousand_handed", "crimson_wyrm", "mountain_maw",
          "fallen_seraph", "abyssal_eye", "rootmother", "storm_herald"]


def build():
    for town, paint in HOUSES.items():
        rnd = random.Random("town" + town)
        for v in range(3):
            save(paint(rnd, v), "props/%s_house%d.png" % (town, v))
        for v in range(2):
            save(stall(town, v), "props/%s_stall%d.png" % (town, v))
        save(stall(town, 0, forge=True), "props/%s_forge.png" % town)
        save(lamp(town), "props/%s_lantern.png" % town)
        if town != "aurelle":   # Aurelle's landmark is the castle in world.py
            save(landmark(town), "props/%s_keep.png" % town)
    for region in DOORS:
        save(door(region), "props/%s_archway.png" % region)
    for boss in ARENAS:
        save(arena(boss), "props/arena_%s.png" % boss)
