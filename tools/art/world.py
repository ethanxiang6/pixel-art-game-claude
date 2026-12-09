"""Environment art: tilesets, props and parallax backgrounds, one palette per region."""
import math
import random

from PIL import Image, ImageDraw

from px import C, Mask, darker, mix, outline, put, ramp, save, sheet

# Every colour below is from palette.py. Ramps shift hue as they change value: shadows lean teal or
# navy, lights lean lime, gold or peach, which is what gives the reference paintings their look.
REGIONS = {
    "meadow": dict(grass=ramp("496e42", "8aa34e", "b0c962"), dirt=ramp("463b36", "7c634f", "a87755"), stone=ramp("57575d", "7893a3", "b1b3b4"),
                   leaf=["155f4e", "496e42", "8aa34e", "addb70"], trunk=ramp("463b36", "7c634f", "a87755"),
                   far="83a2cd", mid="76955d", near="2a5432", haze="bbd2e8", flowers=["fbf7ee", "f06376", "fede5e", "c7a3d9"]),
    "wood": dict(grass=ramp("2a5432", "496e42", "8aa34e"), dirt=ramp("2c4038", "595d42", "847d40"), stone=ramp("3e5a50", "608a6c", "92afa0"),
                 leaf=["0d2922", "155f4e", "137d66", "68d081"], trunk=ramp("2c4038", "463b36", "7c634f"),
                 far="b0c962", mid="48a97f", near="155f4e", haze="faeda0", flowers=["fbf7ee", "c7a3d9", "fede5e", "9ac9e5"]),
    "moor": dict(grass=ramp("1f4b4c", "2e5c69", "608a6c"), dirt=ramp("082230", "1b3740", "244967"), stone=ramp("1b3740", "2f4671", "4b6797"),
                 leaf=["082230", "1f4b4c", "2e5c69", "3ea0af"], trunk=ramp("082230", "1b3740", "3f3d54"),
                 far="2f4671", mid="244967", near="13304b", haze="4b6797", flowers=["a2b9dd", "818dc6", "b4dbdd", "4c589e"]),
    "autumn": dict(grass=ramp("78313c", "c1523c", "f89646"), dirt=ramp("463b36", "7c634f", "a87755"), stone=ramp("57575d", "8b8b89", "b1b3b4"),
                   leaf=["78313c", "c1523c", "e76541", "fede5e"], trunk=ramp("421c2b", "463b36", "7c634f"),
                   far="818dc6", mid="c1523c", near="78313c", haze="ecd5c0", flowers=["faeda0", "e76541", "fede5e", "b63a49"]),
    "snow": dict(grass=ramp("83a2cd", "d6dfeb", "fbf7ee"), dirt=ramp("2f4671", "4b6797", "83a2cd"), stone=ramp("4b6797", "7893a3", "b1b3b4"),
                 leaf=["1b3740", "2e5c69", "608a6c", "d6dfeb"], trunk=ramp("3f3d54", "57575d", "6e7980"),
                 far="a2b9dd", mid="83a2cd", near="4b6797", haze="d6dfeb", flowers=["d6dfeb", "9ac9e5", "fbf7ee", "b1b3b4"], tree="conifer", bg="peaks"),
    "jungle": dict(grass=ramp("155f4e", "137d66", "68d081"), dirt=ramp("2c4038", "3e5a50", "4c7063"), stone=ramp("3e5a50", "608a6c", "92afa0"),
                   leaf=["0d2922", "155f4e", "48a97f", "addb70"], trunk=ramp("2c4038", "463b36", "7c634f"),
                   far="59cab7", mid="137d66", near="155f4e", haze="b4dbdd", flowers=["f06376", "f89646", "c7a3d9", "fbf7ee"], tree="round", bg="jungle"),
    "desert": dict(grass=ramp("b5ae5e", "e3c48e", "faeda0"), dirt=ramp("7c634f", "a87755", "e3c48e"), stone=ramp("7c634f", "a87755", "ecd5c0"),
                   leaf=["595d42", "847d40", "b5ae5e", "faeda0"], trunk=ramp("463b36", "7c634f", "a87755"),
                   far="f29279", mid="f4a55e", near="c1523c", haze="f5e7c3", flowers=["faeda0", "f89646", "fbf7ee", "c1523c"], tree="pillar", bg="dunes"),
    "cave": dict(grass=ramp("2e5c69", "608a6c", "92afa0"), dirt=ramp("082230", "1b3740", "2c4038"), stone=ramp("1b3740", "3e5a50", "6e7980"),
                 leaf=["1f4b4c", "2e5c69", "48a97f", "b4dbdd"], trunk=ramp("3f3d54", "57575d", "6e7980"),
                 far="1b3740", mid="13304b", near="082230", haze="2e5c69", flowers=["59cab7", "b4dbdd", "70b3e4", "d6dfeb"], tree="shroom", bg="cave"),
    "deep": dict(grass=ramp("4c589e", "6d63c6", "c7a3d9"), dirt=ramp("031a39", "3f3d54", "5c3e54"), stone=ramp("3f3d54", "4c589e", "818dc6"),
                 leaf=["3f3d54", "4c589e", "6d63c6", "c7a3d9"], trunk=ramp("3f3d54", "5c3e54", "818dc6"),
                 far="3f3d54", mid="13304b", near="031a39", haze="4c589e", flowers=["c7a3d9", "6d63c6", "59cab7", "f06376"], tree="crystal", bg="cave"),
    "sky": dict(grass=ramp("48a97f", "68d081", "addb70"), dirt=ramp("818dc6", "a2b9dd", "d6dfeb"), stone=ramp("83a2cd", "c2d9fa", "fbf7ee"),
                leaf=["137d66", "48a97f", "68d081", "faeda0"], trunk=ramp("7c634f", "a87755", "e0a193"),
                far="c2d9fa", mid="9ac9e5", near="70b3e4", haze="fbf7ee", flowers=["fbf7ee", "f06376", "9ac9e5", "fede5e"], tree="round", bg="clouds"),
    "heaven": dict(grass=ramp("f5af51", "fede5e", "faeda0"), dirt=ramp("a87755", "e3c48e", "f5e7c3"), stone=ramp("b1b3b4", "e4e1df", "fbf7ee"),
                   leaf=["f5af51", "fede5e", "faeda0", "fbf7ee"], trunk=ramp("b1b3b4", "e4e1df", "fbf7ee"),
                   far="ecd5c0", mid="f5e7c3", near="e3c48e", haze="fbf7ee", flowers=["fbf7ee", "faeda0", "f29279", "c2d9fa"], tree="pillar", bg="clouds"),
    "ash": dict(grass=ramp("421c2b", "78313c", "c1523c"), dirt=ramp("082230", "421c2b", "463b36"), stone=ramp("3f3d54", "57575d", "8b8b89"),
                leaf=["421c2b", "78313c", "c1523c", "f89646"], trunk=ramp("082230", "421c2b", "463b36"),
                far="78313c", mid="421c2b", near="082230", haze="e76541", flowers=["f89646", "fede5e", "c1523c", "7c634f"], tree="dead", bg="peaks"),
    "abyss": dict(grass=ramp("3f3d54", "4c589e", "818dc6"), dirt=ramp("031a39", "13304b", "3f3d54"), stone=ramp("13304b", "3f3d54", "4c589e"),
                  leaf=["031a39", "3f3d54", "6d63c6", "c7a3d9"], trunk=ramp("031a39", "3f3d54", "5c3e54"),
                  far="3f3d54", mid="13304b", near="031a39", haze="6d63c6", flowers=["c7a3d9", "6d63c6", "f06376", "59cab7"], tree="crystal", bg="void"),
}
WOOD = ramp("4a3020", "7a5234", "a87a4c")


def cs(hexes):
    return [C(h) for h in hexes]


# ------------------------------------------------------------------ tiles

def dirt_tile(rnd, pal):
    im = Image.new("RGBA", (16, 16), pal["dirt"][1]); p = im.load()
    for _ in range(26):
        p[rnd.randrange(16), rnd.randrange(16)] = pal["dirt"][0]
    for _ in range(9):
        p[rnd.randrange(16), rnd.randrange(16)] = pal["dirt"][2]
    for _ in range(2):
        x, y = rnd.randrange(14), rnd.randrange(3, 14)
        p[x, y] = p[x + 1, y] = pal["dirt"][2]; p[x, y + 1] = p[x + 1, y + 1] = pal["dirt"][0]
    return im


def grass_cap(im, rnd, pal, left=False, right=False):
    p = im.load(); g = pal["grass"]
    for x in range(16):
        depth = rnd.choice((4, 5, 5, 6, 7))
        for y in range(depth):
            p[x, y] = g[2] if y == 0 else (g[1] if y < depth - 1 else g[0])
        if rnd.random() < 0.3:
            p[x, 1] = g[2]
    for side, on in ((0, left), (1, right)):
        if on:
            for y in range(13):
                wdt = 2 + (rnd.random() < 0.4) - (y > 9)
                for k in range(max(1, wdt)):
                    x = k if side == 0 else 15 - k
                    p[x, y] = g[2] if (k == 0 and side == 0) else (g[0] if k == wdt - 1 else g[1])
    return im


def stone_tile(rnd, pal, top=False):
    s = pal["stone"]
    im = Image.new("RGBA", (16, 16), s[1]); d = ImageDraw.Draw(im); p = im.load()
    for y0, xs in ((0, (7, 15)), (8, (3, 11))):
        d.line([(0, y0 + 7), (15, y0 + 7)], fill=s[0])
        d.line([(0, y0), (15, y0)], fill=s[2])
        for x in xs:
            d.line([(x, y0), (x, y0 + 7)], fill=s[0])
    for _ in range(10):
        p[rnd.randrange(16), rnd.randrange(16)] = mix(s[1], s[0], 0.5)
    if top:
        for x in range(16):
            p[x, 0] = mix(s[2], C("ffffff"), 0.3)
            if rnd.random() < 0.35:
                p[x, 0] = pal["grass"][2]; p[x, 1] = pal["grass"][1]
    return im


def platform_tile(end=0):
    im = Image.new("RGBA", (16, 16)); d = ImageDraw.Draw(im)
    d.rectangle([0, 0, 15, 4], fill=WOOD[1]); d.line([(0, 0), (15, 0)], fill=WOOD[2]); d.line([(0, 4), (15, 4)], fill=WOOD[0])
    d.line([(7, 1), (7, 3)], fill=WOOD[0]); d.line([(15, 1), (15, 3)], fill=WOOD[0])
    if end:
        x = 2 if end < 0 else 11
        d.rectangle([x, 5, x + 2, 15], fill=WOOD[1]); d.line([(x + 2, 5), (x + 2, 15)], fill=WOOD[0])
        d.line([(x + (3 if end < 0 else -1), 5), (x + (7 if end < 0 else -5), 9)], fill=WOOD[0])
    return im


def water_tile(top):
    im = Image.new("RGBA", (16, 16), C("3f8fc0", 150)); p = im.load()
    if top:
        for x in range(16):
            p[x, 0] = C("e8fbff", 220) if (x % 8) in (1, 2, 3, 6) else C("9fdcf0", 190)
            p[x, 1] = C("6fbfe0", 170)
    else:
        for x in range(0, 16, 5):
            p[x, 6] = p[(x + 1) % 16, 6] = C("5fa8d4", 160)
    return im


def cobble_tile(rnd, pal):
    im = dirt_tile(rnd, pal); d = ImageDraw.Draw(im)
    d.rectangle([0, 0, 15, 7], fill=C("4a4e5a"))
    cols = cs(["8a8e98", "9a9ea8", "7c808c", "a8acb4"])
    x = 0
    for row, y in enumerate((0, 4)):
        x = -2 if row else 0
        while x < 16:
            w = rnd.choice((4, 5, 6))
            c = rnd.choice(cols)
            d.rectangle([x, y, x + w - 2, y + 2], fill=c); d.line([(x, y), (x + w - 2, y)], fill=mix(c, C("ffffff"), 0.35))
            x += w
    return im


TILE_NAMES = ["top", "top_l", "top_r", "top_lr", "fill_a", "fill_b", "wall_l", "wall_r", "stone_top", "stone",
              "plat", "plat_l", "plat_r", "water_top", "water", "cobble"]


def tileset(name, pal):
    rnd = random.Random("tiles" + name)
    t = [grass_cap(dirt_tile(rnd, pal), rnd, pal), grass_cap(dirt_tile(rnd, pal), rnd, pal, left=True),
         grass_cap(dirt_tile(rnd, pal), rnd, pal, right=True), grass_cap(dirt_tile(rnd, pal), rnd, pal, True, True),
         dirt_tile(rnd, pal), dirt_tile(rnd, pal)]
    for side in (0, 15):
        w = dirt_tile(rnd, pal); p = w.load()
        for y in range(16):
            p[side, y] = pal["dirt"][2] if side == 0 else pal["dirt"][0]
            if rnd.random() < 0.3:
                p[side, y] = pal["grass"][1]
        t.append(w)
    t += [stone_tile(rnd, pal, True), stone_tile(rnd, pal), platform_tile(0), platform_tile(-1), platform_tile(1),
          water_tile(True), water_tile(False), cobble_tile(rnd, pal)]
    strip = Image.new("RGBA", (16 * len(t), 16))
    for i, im in enumerate(t):
        strip.paste(im, (i * 16, 0))
    save(strip, "tiles_%s.png" % name)


# ------------------------------------------------------------------ props

def canopy(im, cx, cy, rx, ry, leaves, rnd, n=16):
    d = ImageDraw.Draw(im)
    blobs = []
    for _ in range(n):
        a = rnd.uniform(0, 2 * math.pi); t = rnd.uniform(0, 1) ** 0.6
        blobs.append((cx + math.cos(a) * rx * t, cy + math.sin(a) * ry * t, rnd.uniform(0.3, 0.46) * min(rx, ry)))
    for k, (dx, dy, shr) in enumerate([(0, 0, 0), (-1, -2, 0.22), (-2, -4, 0.5), (-3, -6, 0.74)]):
        for (x, y, r) in blobs:
            rr = r * (1 - shr)
            if rr >= 1:
                d.ellipse([x + dx - rr, y + dy - rr, x + dx + rr, y + dy + rr], fill=leaves[k])


def tree(pal, rnd, w, h, sparse=False):
    im = Image.new("RGBA", (w, h)); cx = w // 2
    tw = rnd.randint(8, 11); top = int(h * 0.42)
    m = Mask((w, h))
    m.poly([(cx - tw // 2 - 3, h), (cx + tw // 2 + 3, h), (cx + tw // 2 - 1, top), (cx - tw // 2 + 1, top)])
    for s in (-1, 1):
        y0 = top + rnd.randint(6, 20)
        m.limb((cx, y0), (cx + s * rnd.randint(12, int(w * 0.3)), y0 - rnd.randint(14, 24)), 3)
    if sparse:
        m.limb((cx, top + 2), (cx + rnd.randint(-6, 6), int(h * 0.12)), 4)
    put(im, m, pal["trunk"])
    leaves = cs(pal["leaf"])
    if sparse:
        for _ in range(4):
            canopy(im, cx + rnd.randint(-w // 3, w // 3), int(h * rnd.uniform(0.15, 0.4)), w * 0.14, h * 0.08, leaves, rnd, n=4)
    else:
        canopy(im, cx, int(h * 0.33), w * 0.4, h * 0.27, leaves, rnd, n=18)
    return im


def bush(pal, rnd, w=30, h=20):
    im = Image.new("RGBA", (w, h))
    canopy(im, w // 2, h - 6, w * 0.38, h * 0.3, cs(pal["leaf"]), rnd, n=7)
    ImageDraw.Draw(im).rectangle([0, h - 1, w, h], fill=(0, 0, 0, 0))
    return im


def tuft(pal, rnd, tall=False):
    w, h = 12, (18 if tall else 9)
    im = Image.new("RGBA", (w, h)); d = ImageDraw.Draw(im); g = pal["grass"]
    for i in range(rnd.randint(4, 6)):
        x = rnd.randint(1, w - 2); top = rnd.randint(0, h // 2)
        d.line([(x, h - 1), (x + rnd.choice((-1, 0, 0, 1)), top)], fill=g[rnd.choice((0, 1, 1, 2))])
        if tall and rnd.random() < 0.5:
            d.rectangle([x - 1, top, x, top + 4], fill=C("6a4428"))
    return im


def flower(pal, rnd, col):
    im = Image.new("RGBA", (7, 11)); d = ImageDraw.Draw(im)
    d.line([(3, 10), (3, 4)], fill=pal["grass"][0]); d.point((4, 7), fill=pal["grass"][1])
    c = C(col)
    d.rectangle([2, 1, 4, 3], fill=c); d.point((3, 0), fill=c); d.point((1, 2), fill=c); d.point((5, 2), fill=c)
    d.point((3, 2), fill=C("f4d860") if col != "f4d860" else C("e08a30"))
    return im


def rock(pal, rnd, w=18, h=12):
    im = Image.new("RGBA", (w, h)); m = Mask((w, h))
    m.poly([(1, h), (2, h * 0.45), (w * 0.35, 1), (w * 0.7, 2), (w - 2, h * 0.5), (w - 1, h)])
    put(im, m, pal["stone"])
    return im


def mushroom(rnd, w, h, cap_col):
    im = Image.new("RGBA", (w, h)); m = Mask((w, h)); cx = w // 2
    sw = max(2, w // 6)
    m.poly([(cx - sw, h), (cx + sw, h), (cx + sw - 1, h * 0.4), (cx - sw + 1, h * 0.4)])
    put(im, m, ramp("b8a888", "e8dcc0", "fbf4e0"))
    m = Mask((w, h)); m.ellipse(1, 1, w - 2, h * 0.95); m.rect(0, int(h * 0.5), w, h, fill=0)
    put(im, m, cap_col)
    d = ImageDraw.Draw(im)
    for _ in range(max(3, w // 5)):
        x, y = rnd.randint(2, max(3, w - 4)), rnd.randint(2, max(3, int(h * 0.42)))
        x, y = min(x, w - 1), min(y, h - 1)
        if im.getpixel((x, y))[3]:
            r = 1 if w > 20 else 0
            d.ellipse([x, y, x + r + 1, y + r], fill=C("fbf4e0"))
    return im


def lantern():
    im = Image.new("RGBA", (18, 70)); d = ImageDraw.Draw(im)
    d.rectangle([8, 12, 9, 69], fill=C("2a2630")); d.line([(8, 12), (8, 69)], fill=C("4a4654"))
    d.rectangle([5, 65, 12, 69], fill=C("2a2630")); d.rectangle([6, 62, 11, 64], fill=C("2a2630"))
    d.rectangle([4, 0, 13, 1], fill=C("2a2630"))
    d.rectangle([5, 2, 12, 11], fill=C("f6c860")); d.rectangle([7, 3, 10, 9], fill=C("fff0b0"))
    d.rectangle([4, 11, 13, 12], fill=C("2a2630"))
    d.line([(5, 2), (5, 11)], fill=C("2a2630")); d.line([(12, 2), (12, 11)], fill=C("2a2630"))
    return im


def sign():
    im = Image.new("RGBA", (22, 24)); m = Mask((22, 24)); m.rect(10, 8, 12, 23)
    put(im, m, WOOD)
    m = Mask((22, 24)); m.rect(1, 1, 20, 11)
    put(im, m, WOOD)
    d = ImageDraw.Draw(im)
    for y in (4, 7):
        d.line([(4, y), (17, y)], fill=WOOD[0])
    return im


def fence():
    im = Image.new("RGBA", (32, 16)); m = Mask((32, 16))
    for x in (3, 18):
        m.rect(x, 2, x + 2, 15)
    m.rect(0, 5, 31, 6); m.rect(0, 10, 31, 11)
    put(im, m, WOOD)
    return im


def crate(barrel=False):
    im = Image.new("RGBA", (16, 18)); m = Mask((16, 18))
    if barrel:
        m.ellipse(1, 1, 14, 22); m.rect(0, 17, 15, 22, fill=0); m.rect(2, 1, 13, 16)
    else:
        m.rect(1, 3, 14, 17)
    put(im, m, WOOD)
    d = ImageDraw.Draw(im)
    if barrel:
        for y in (4, 13):
            d.line([(1, y), (14, y)], fill=C("3a3a44"))
    else:
        d.rectangle([1, 3, 14, 17], outline=WOOD[0]); d.line([(2, 4), (13, 16)], fill=WOOD[0])
    return im


def campfire_sheet():
    frames = []
    for i in range(4):
        im = Image.new("RGBA", (32, 32)); d = ImageDraw.Draw(im)
        for x0, x1 in ((6, 20), (12, 26)):
            d.line([(x0, 29), (x1, 26)], fill=C("4a3020"), width=3); d.line([(x0, 28), (x1, 25)], fill=C("7a5234"))
        for sx in (5, 9, 22, 26):
            d.rectangle([sx, 28, sx + 2, 30], fill=C("6a727e"))
        rnd = random.Random(i)
        for col, hgt, wdt in (("e0502a", 15, 8), ("f6a030", 11, 6), ("fde070", 7, 3)):
            pts = [(16 - wdt, 27)]
            n = 5
            for k in range(1, n):
                t = k / n
                pts.append((16 - wdt * (1 - t) + rnd.randint(-1, 1), 27 - hgt * t * rnd.uniform(0.7, 1.0)))
            pts.append((16 + rnd.randint(-2, 2), 27 - hgt - rnd.randint(0, 3)))
            for k in range(n - 1, 0, -1):
                t = k / n
                pts.append((16 + wdt * (1 - t) + rnd.randint(-1, 1), 27 - hgt * t * rnd.uniform(0.7, 1.0)))
            pts.append((16 + wdt, 27))
            d.polygon(pts, fill=C(col))
        d.point((rnd.randint(10, 22), rnd.randint(4, 10)), fill=C("fde070"))
        frames.append(im)
    unlit = Image.new("RGBA", (32, 32)); d = ImageDraw.Draw(unlit)
    for x0, x1 in ((6, 20), (12, 26)):
        d.line([(x0, 29), (x1, 26)], fill=C("4a3020"), width=3); d.line([(x0, 28), (x1, 25)], fill=C("7a5234"))
    for sx in (5, 9, 22, 26):
        d.rectangle([sx, 28, sx + 2, 30], fill=C("6a727e"))
    sheet("campfire", [("lit", frames, 9, True), ("unlit", [unlit], 1, True)], 32, 32, 16, 31, folder="props")


def chest_sheet():
    frames = []
    for opened in (False, True):
        im = Image.new("RGBA", (28, 24)); m = Mask((28, 24)); m.rect(3, 12, 24, 22)
        put(im, m, WOOD)
        m = Mask((28, 24))
        if opened:
            m.rect(3, 1, 24, 6)
        else:
            m.ellipse(3, 5, 24, 18); m.rect(0, 12, 27, 23, fill=0)
        put(im, m, ramp("5a3a22", "8c6034", "bc8c50"))
        d = ImageDraw.Draw(im)
        gold = C("e8c050")
        for x in (6, 21):
            d.line([(x, 1 if opened else 6), (x, 22)], fill=gold)
        d.line([(3, 12), (24, 12)], fill=C("3a2418"))
        if opened:
            d.rectangle([4, 7, 23, 11], fill=C("2a1a14")); d.line([(7, 10), (20, 10)], fill=gold)
        else:
            d.rectangle([12, 11, 15, 15], fill=gold); d.point((13, 13), fill=C("3a2418"))
        frames.append(outline(im))
    sheet("chest", [("closed", frames[:1], 1, True), ("open", frames[1:], 1, True)], 28, 24, 14, 23, folder="props")


def harvest_sheets(pal):
    def two(name, fn, w, h):
        sheet(name, [("full", [fn(True)], 1, True), ("empty", [fn(False)], 1, True)], w, h, w // 2, h - 1, folder="props")

    def herb(full):
        im = Image.new("RGBA", (16, 14)); d = ImageDraw.Draw(im)
        for i, (x, y) in enumerate(((3, 6), (8, 2), (12, 6), (6, 5), (10, 4)) if full else ((7, 10), (9, 11))):
            d.line([(8, 13), (x, y)], fill=C("2f7a3a")); d.ellipse([x - 2, y - 1, x + 2, y + 2], fill=C("7fd860") if i % 2 else C("58b848"))
            d.point((x, y), fill=C("c8f490"))
        return outline(im)

    def berry(full):
        rnd = random.Random(7); im = bush(pal, rnd, 26, 18); d = ImageDraw.Draw(im)
        if full:
            for x, y in ((6, 9), (11, 6), (16, 10), (20, 8), (13, 12), (8, 13)):
                d.rectangle([x, y, x + 1, y + 1], fill=C("d83a4a")); d.point((x, y), fill=C("ff8a8a"))
        return im

    def shroom(full):
        rnd = random.Random(3)
        if full:
            im = Image.new("RGBA", (16, 12)); im.alpha_composite(mushroom(rnd, 10, 11, ramp("8a3a24", "c8603a", "f09060")), (0, 1))
            im.alpha_composite(mushroom(rnd, 7, 7, ramp("8a3a24", "c8603a", "f09060")), (9, 5))
            return outline(im)
        im = Image.new("RGBA", (16, 12)); ImageDraw.Draw(im).rectangle([4, 9, 6, 11], fill=C("e8dcc0"))
        return im

    two("herb", herb, 16, 14); two("berry", berry, 26, 18); two("shroom", shroom, 16, 12)


def house(rnd, roof, w=196, h=170):
    """Two-storey timber-framed house, sized so the door is taller than the knight."""
    im = Image.new("RGBA", (w, h)); d = ImageDraw.Draw(im)
    x0, x1, wy = 16, w - 17, int(h * 0.42)
    plaster, plaster2, beam = C("e6d8bc"), C("d2c2a2"), C("4a3020")
    d.rectangle([x0, wy, x1, h - 1], fill=plaster)
    for _ in range(180):
        d.point((rnd.randint(x0, x1), rnd.randint(wy, h - 20)), fill=plaster2)
    # stone footing
    d.rectangle([x0, h - 18, x1, h - 1], fill=C("7c8490"))
    for x in range(x0, x1, 10):
        d.line([(x, h - 18), (x, h - 10)], fill=C("525a66")); d.line([(x + 5, h - 9), (x + 5, h - 1)], fill=C("525a66"))
    d.line([(x0, h - 10), (x1, h - 10)], fill=C("525a66")); d.line([(x0, h - 18), (x1, h - 18)], fill=C("a8b0ba"))
    # timber frame
    floor = wy + (h - 18 - wy) // 2
    span = (x1 - x0) // 4
    for x in [x0, x1 - 3] + [x0 + span * k for k in (1, 2, 3)]:
        d.rectangle([x, wy, x + 3, h - 19], fill=beam); d.line([(x, wy), (x, h - 19)], fill=C("6a4a30"))
    for y in (wy, floor):
        d.rectangle([x0, y, x1, y + 3], fill=beam); d.line([(x0, y), (x1, y)], fill=C("6a4a30"))
    d.line([(x0 + 4, floor), (x0 + span, wy + 4)], fill=beam, width=3)
    d.line([(x1 - 4, floor), (x1 - span, wy + 4)], fill=beam, width=3)
    # roof with overhang and shingle rows
    top = 12
    d.polygon([(0, wy + 4), (w - 1, wy + 4), (w - 34, top), (33, top)], fill=roof[1])
    for y in range(top + 5, wy + 4, 6):
        t = (y - top) / (wy + 4 - top)
        xa, xb = 33 - 33 * t, (w - 34) + 33 * t
        d.line([(xa, y), (xb, y)], fill=roof[0])
        for x in range(int(xa) + ((y // 6) % 2) * 4, int(xb), 8):
            d.line([(x, y - 5), (x, y - 1)], fill=roof[0]); d.point((x + 2, y - 3), fill=roof[2])
    d.line([(33, top), (w - 34, top)], fill=roof[2], width=3)
    d.rectangle([0, wy + 2, w - 1, wy + 5], fill=roof[0])
    d.rectangle([w - 70, 0, w - 54, top + 16], fill=C("7c8490")); d.rectangle([w - 73, 0, w - 51, 3], fill=C("525a66"))
    d.line([(w - 70, 4), (w - 70, top + 16)], fill=C("a8b0ba"))
    # door
    dx = x0 + span * 2 + 12
    d.rectangle([dx - 2, h - 80, dx + 27, h - 1], fill=beam)
    d.ellipse([dx, h - 82, dx + 25, h - 58], fill=C("7a5234")); d.rectangle([dx, h - 70, dx + 25, h - 1], fill=C("7a5234"))
    for x in (dx + 8, dx + 17):
        d.line([(x, h - 76), (x, h - 1)], fill=C("5a3a26"))
    d.rectangle([dx + 20, h - 34, dx + 22, h - 31], fill=C("e8c050"))
    d.rectangle([dx - 4, h - 3, dx + 29, h - 1], fill=C("a8b0ba"))

    def window(wx, wyy, flowers):
        d.rectangle([wx, wyy, wx + 23, wyy + 25], fill=beam)
        d.rectangle([wx + 3, wyy + 3, wx + 20, wyy + 22], fill=C("f6d070"))
        d.line([(wx + 11, wyy + 3), (wx + 11, wyy + 22)], fill=beam, width=2); d.line([(wx + 3, wyy + 12), (wx + 20, wyy + 12)], fill=beam, width=2)
        d.rectangle([wx + 4, wyy + 4, wx + 6, wyy + 5], fill=C("fff4c0"))
        if flowers:
            d.rectangle([wx - 1, wyy + 26, wx + 24, wyy + 29], fill=C("6a4a30"))
            for fx in range(wx + 1, wx + 23, 4):
                d.rectangle([fx, wyy + 23, fx + 2, wyy + 26], fill=rnd.choice((C("e0506a"), C("f4d860"), C("f4f0e0"), C("58b848"))))

    window(x0 + span // 2 - 10, wy + 12, True); window(x1 - span // 2 - 14, wy + 12, True)
    window(x0 + span // 2 - 10, floor + 12, False)
    if w > 170:
        window(x1 - span // 2 - 14, floor + 12, False)
    return im


def stall(a, b, goods, lanterns=False, w=108, h=84):
    im = Image.new("RGBA", (w, h)); d = ImageDraw.Draw(im)
    for x in (6, w - 9):
        d.rectangle([x, 20, x + 3, h - 1], fill=WOOD[1]); d.line([(x + 3, 20), (x + 3, h - 1)], fill=WOOD[0])
    d.rectangle([4, h - 22, w - 5, h - 18], fill=WOOD[2]); d.rectangle([6, h - 17, w - 7, h - 1], fill=WOOD[1])
    for x in range(8, w - 8, 9):
        d.line([(x, h - 17), (x, h - 1)], fill=WOOD[0])
    for i in range(0, w, 8):
        col = C(a) if (i // 8) % 2 == 0 else C(b)
        d.polygon([(i, 24), (i + 7, 24), (i + 7 - (i - w // 2) * 0.14, 2), (i - (i - w // 2) * 0.14, 2)], fill=col)
        d.rectangle([i, 24, i + 7, 29], fill=mix(col, C("000000"), 0.2)); d.polygon([(i, 30), (i + 7, 30), (i + 3, 34)], fill=mix(col, C("000000"), 0.2))
    rnd = random.Random(a)
    for x in range(12, w - 14, 7):
        c = C(rnd.choice(goods))
        d.rectangle([x, h - 26, x + 4, h - 23], fill=c); d.point((x + 1, h - 26), fill=mix(c, C("ffffff"), 0.5))
    if lanterns:
        for x in (16, w - 20):
            d.line([(x + 2, 30), (x + 2, 38)], fill=C("2a2630")); d.rectangle([x, 38, x + 5, 47], fill=C("f6a040")); d.rectangle([x + 1, 39, x + 4, 45], fill=C("ffe0a0"))
    return im


def gate_sheet(pal):
    frames = []
    s = pal["stone"]
    for opened in (False, True):
        w, h = 96, 128
        im = Image.new("RGBA", (w, h)); d = ImageDraw.Draw(im); rnd = random.Random(5)
        d.rectangle([0, 14, w - 1, h - 1], fill=s[1])
        for y in range(14, h, 8):
            d.line([(0, y), (w - 1, y)], fill=s[0])
            for x in range((y // 8 % 2) * 6, w, 12):
                d.line([(x, y), (x, y + 7)], fill=s[0])
            d.line([(0, y + 1), (w - 1, y + 1)], fill=s[2])
        for x in range(0, w, 16):
            d.rectangle([x, 0, x + 9, 14], fill=s[1]); d.line([(x, 0), (x + 9, 0)], fill=s[2]); d.line([(x + 9, 0), (x + 9, 14)], fill=s[0])
        d.ellipse([22, 34, 73, 90], fill=C("10121c")); d.rectangle([22, 62, 73, h - 1], fill=C("10121c"))
        if not opened:
            for x in range(26, 72, 7):
                d.line([(x, 38), (x, h - 1)], fill=C("5a626e"), width=2)
            for y in range(48, h, 12):
                d.line([(22, y), (73, y)], fill=C("5a626e"), width=2)
        else:
            for x in range(26, 72, 7):
                d.line([(x, 36), (x, 50)], fill=C("5a626e"), width=2)
        for bx in (8, 80):
            d.rectangle([bx, 40, bx + 8, 78], fill=C("b8323c")); d.polygon([(bx, 79), (bx + 8, 79), (bx + 4, 86)], fill=C("b8323c"))
            d.rectangle([bx + 3, 50, bx + 5, 56], fill=C("f4d860"))
        frames.append(im)
    sheet("gate", [("closed", frames[:1], 1, True), ("open", frames[1:], 1, True)], 96, 128, 48, 127, folder="props")


def boat():
    im = Image.new("RGBA", (52, 18)); m = Mask((52, 18))
    m.poly([(1, 5), (50, 5), (44, 16), (8, 16)])
    put(im, m, WOOD)
    d = ImageDraw.Draw(im); d.line([(3, 8), (48, 8)], fill=WOOD[0]); d.line([(20, 5), (20, 0)], fill=WOOD[0], width=2)
    return im


def anvil():
    im = Image.new("RGBA", (22, 16)); m = Mask((22, 16))
    m.poly([(0, 2), (21, 2), (17, 7), (4, 7)]); m.rect(8, 7, 13, 12); m.rect(4, 12, 17, 15)
    put(im, m, ramp("22262e", "464e5a", "7a8696"))
    return outline(im)


def any_tree(style, pal, rnd, w, h, i):
    """The tall scenery piece of a region: a tree, or whatever stands in for one there."""
    if style == "round":
        return tree(pal, rnd, w, h, False)
    if style == "dead":
        return tree(pal, rnd, w, h, i != 1)
    im = Image.new("RGBA", (w, h)); d = ImageDraw.Draw(im); cx = w // 2
    leaf = cs(pal["leaf"])
    if style == "conifer":
        d.rectangle([cx - 4, int(h * 0.7), cx + 4, h], fill=pal["trunk"][1])
        tiers = 5
        for k in range(tiers):
            t = k / tiers
            y0, y1 = int(h * (0.04 + t * 0.6)), int(h * (0.3 + t * 0.62))
            half = int(w * (0.12 + t * 0.3))
            d.polygon([(cx, y0), (cx + half, y1), (cx - half, y1)], fill=leaf[1])
            d.polygon([(cx, y0), (cx, y1), (cx - half, y1)], fill=leaf[2])
            d.polygon([(cx, y0), (cx + half * 0.5, y0 + (y1 - y0) * 0.5), (cx - half * 0.5, y0 + (y1 - y0) * 0.5)], fill=leaf[3])
            d.line([(cx - half, y1), (cx + half, y1)], fill=leaf[0])
    elif style == "crystal":
        for k in range(5):
            bx = cx + rnd.randint(-w // 3, w // 3); top = rnd.randint(int(h * 0.15), int(h * 0.7)); wd = rnd.randint(8, 16)
            lean = rnd.randint(-14, 14)
            d.polygon([(bx - wd, h), (bx + wd, h), (bx + wd * 0.6 + lean, top + 16), (bx + lean, top), (bx - wd * 0.6 + lean, top + 16)], fill=leaf[1])
            d.polygon([(bx - wd, h), (bx, h), (bx + lean, top), (bx - wd * 0.6 + lean, top + 16)], fill=leaf[2])
            d.line([(bx + lean, top), (bx, h)], fill=leaf[3])
    elif style == "pillar":
        s = pal["stone"]; pw = 22; top = int(h * (0.2 + 0.25 * (i % 2)))
        m = Mask((w, h)); m.rect(cx - pw // 2, top, cx + pw // 2, h); m.rect(cx - pw // 2 - 5, h - 10, cx + pw // 2 + 5, h); m.rect(cx - pw // 2 - 4, top, cx + pw // 2 + 4, top + 8)
        put(im, m, s)
        d = ImageDraw.Draw(im)
        for x in range(cx - pw // 2 + 4, cx + pw // 2, 5):
            d.line([(x, top + 10), (x, h - 12)], fill=s[0])
        if i == 2:
            d.polygon([(cx - pw // 2 - 4, top), (cx + pw // 2 + 4, top), (cx + 2, top - 14), (cx - 8, top - 6)], fill=s[1])
    elif style == "shroom":
        cap = mushroom(rnd, int(w * 0.9), int(h * 0.62), (leaf[0], leaf[2], leaf[3]))
        im.alpha_composite(cap, ((w - cap.width) // 2, h - cap.height))
    return im


def archway():
    """A dark stone doorway: used for stairs between layers and for boss gates (tinted in the engine)."""
    w, h = 72, 96
    im = Image.new("RGBA", (w, h)); m = Mask((w, h)); m.rect(4, 14, w - 5, h - 1); m.ellipse(4, 0, w - 5, 40)
    put(im, m, ramp("4a5060", "767e90", "a8b0c0"))
    d = ImageDraw.Draw(im)
    for y in range(18, h, 9):
        d.line([(4, y), (w - 5, y)], fill=C("4a5060"))
    d.ellipse([16, 12, w - 17, 60], fill=C("0c0e18")); d.rectangle([16, 36, w - 17, h - 1], fill=C("0c0e18"))
    for i in range(4):
        d.line([(20, h - 4 - i * 7), (w - 21, h - 4 - i * 7)], fill=C("2a2e40"))
    d.rectangle([w // 2 - 4, 4, w // 2 + 4, 12], fill=C("e8c050"))
    return im


def keep(rnd, w=300, h=230):
    """A castle front for hub kingdoms: curtain wall, gatehouse and two towers with banners."""
    im = Image.new("RGBA", (w, h)); s = ramp("5a6070", "868e9e", "b8c0cc")

    def block(x0, y0, x1, crenel=True):
        m = Mask((w, h)); m.rect(x0, y0, x1, h - 1)
        if crenel:
            for x in range(x0, x1 - 4, 12):
                m.rect(x, y0 - 8, x + 6, y0)
        put(im, m, s)
        dd = ImageDraw.Draw(im)
        for y in range(y0 + 6, h, 9):
            dd.line([(x0 + 1, y), (x1 - 1, y)], fill=s[0])
            for x in range(x0 + ((y // 9) % 2) * 7, x1, 14):
                dd.line([(x, y), (x, y + 8)], fill=s[0])

    block(20, 110, w - 21)
    for tx in (10, w - 70):
        block(tx, 40, tx + 60)
    block(w // 2 - 46, 76, w // 2 + 46)
    d = ImageDraw.Draw(im)
    for tx in (10, w - 70):
        d.polygon([(tx - 4, 34), (tx + 64, 34), (tx + 30, -8)], fill=C("3c5590")); d.line([(tx + 30, -8), (tx - 4, 34)], fill=C("6a86c0"))
        d.rectangle([tx + 24, 70, tx + 36, 96], fill=C("161a26")); d.rectangle([tx + 26, 72, tx + 34, 94], fill=C("f6d070"))
    gx = w // 2
    d.ellipse([gx - 26, h - 96, gx + 26, h - 44], fill=C("161a26")); d.rectangle([gx - 26, h - 70, gx + 26, h - 1], fill=C("161a26"))
    for x in range(gx - 22, gx + 24, 8):
        d.line([(x, h - 92), (x, h - 60)], fill=C("5a626e"), width=2)
    for bx in (gx - 40, gx + 32):
        d.rectangle([bx, 92, bx + 8, 140], fill=C("b8323c")); d.polygon([(bx, 141), (bx + 8, 141), (bx + 4, 150)], fill=C("b8323c")); d.rectangle([bx + 3, 104, bx + 5, 110], fill=C("f4d860"))
    return im


def waystone_sheet():
    """A rune-carved standing stone. "off" until attuned, then its rune burns blue."""
    frames = []
    for lit in (False, True, True):
        im = Image.new("RGBA", (28, 56)); m = Mask((28, 56))
        m.poly([(6, 55), (4, 22), (9, 6), (14, 2), (20, 7), (24, 24), (22, 55)])
        put(im, m, ramp("3a4252", "66708a", "a0aac0"))
        m = Mask((28, 56)); m.rect(1, 50, 26, 55); m.rect(3, 47, 24, 50)
        put(im, m, ramp("2e3442", "525c72", "8490a8"))
        im = outline(im); d = ImageDraw.Draw(im)
        col = C("7fe8ff") if lit else C("2a3040")
        hi = C("eaffff") if lit and len(frames) == 2 else col
        d.line([(14, 12), (14, 38)], fill=col); d.line([(14, 12), (9, 20)], fill=col); d.line([(14, 12), (19, 20)], fill=col)
        d.line([(10, 28), (18, 28)], fill=col); d.ellipse([11, 33, 17, 39], outline=hi)
        frames.append(im)
    sheet("waystone", [("off", frames[:1], 1, True), ("on", frames[1:], 3, True)], 28, 56, 14, 55, folder="props")


def marker_sheet():
    """A gold pennant planted where a quest wants you to go."""
    frames = []
    for wave in (0, 2):
        im = Image.new("RGBA", (20, 40)); d = ImageDraw.Draw(im)
        d.rectangle([4, 4, 5, 39], fill=C("7c634f")); d.rectangle([3, 37, 6, 39], fill=C("463b36"))
        d.polygon([(6, 5), (18, 9 + wave), (6, 15)], fill=C("fede5e")); d.polygon([(6, 5), (12, 8 + wave), (6, 11)], fill=C("faeda0"))
        d.rectangle([3, 2, 6, 4], fill=C("f5af51"))
        frames.append(outline(im))
    sheet("marker", [("wave", frames, 3, True)], 20, 40, 5, 39, folder="props")


def loose_sheets():
    """Sticks and gravel lying on the ground: the raw materials for arrows."""
    def stick(full):
        im = Image.new("RGBA", (18, 10)); d = ImageDraw.Draw(im)
        if full:
            d.line([(1, 8), (16, 3)], fill=C("7a5234"), width=2); d.line([(8, 6), (12, 1)], fill=C("5a3a26")); d.line([(2, 7), (15, 3)], fill=C("a87a4c"))
        return im

    def gravel(full):
        im = Image.new("RGBA", (18, 10)); d = ImageDraw.Draw(im)
        if full:
            for x, y, r, c in ((3, 7, 2, "8a94a0"), (8, 6, 3, "6a7480"), (13, 7, 2, "a8b0ba"), (10, 8, 1, "c8d0d8")):
                d.ellipse([x - r, y - r, x + r, y + r], fill=C(c))
        return im

    for name, fn in (("stick", stick), ("gravel", gravel)):
        sheet(name, [("full", [fn(True)], 1, True), ("empty", [fn(False)], 1, True)], 18, 10, 9, 9, folder="props")


def props(name, pal):
    rnd = random.Random("props" + name)
    P = lambda im, n: save(im, "props/%s_%s.png" % (name, n))
    style = pal.get("tree", "dead" if name == "moor" else "round")  # the four first regions predate the "tree" key
    for i, (w, h) in enumerate(((120, 184), (96, 150), (144, 228))):
        P(any_tree(style, pal, rnd, w, h, i), "tree%d" % i)
    for i in range(2):
        P(bush(pal, rnd, 30 + i * 8, 20 + i * 4), "bush%d" % i)
    for i in range(3):
        P(tuft(pal, rnd, tall=(i == 2)), "tuft%d" % i)
    for i, col in enumerate(pal["flowers"]):
        P(flower(pal, rnd, col), "flower%d" % i)
    for i in range(2):
        P(rock(pal, rnd, 16 + i * 10, 10 + i * 6), "rock%d" % i)


def generic_props():
    rnd = random.Random("generic")
    G = lambda im, n: save(im, "props/%s.png" % n)
    red, blue, purple, cream = (ramp("8a2a24", "c84434", "f07858"), ramp("244a7a", "3c74b0", "70a4dc"),
                                ramp("5a3a7a", "8a5cb0", "b890dc"), ramp("b89a6a", "e8d4a0", "fbf0d0"))
    for i, (w, h, col) in enumerate(((132, 150, red), (96, 108, blue), (70, 80, cream), (112, 124, purple))):
        G(mushroom(rnd, w, h, col), "bigshroom%d" % i)
    G(lantern(), "lantern"); G(sign(), "sign"); G(fence(), "fence"); G(crate(), "crate"); G(crate(True), "barrel")
    G(house(rnd, ramp("7a2a24", "b84a34", "e07a54")), "house0"); G(house(rnd, ramp("2a3a6a", "44609c", "7090c8")), "house1")
    G(house(rnd, ramp("4a3a2a", "7a6040", "a88c60"), w=156, h=150), "house2")
    G(stall("c84434", "f4f0e0", ["e0502a", "f6c860", "58b848", "a86ad0"]), "stall0")
    G(stall("3c74b0", "f4f0e0", ["f6c860", "e8dcc0", "c84434"]), "stall1")
    G(stall("e8dcc0", "c84434", ["f6e0a0", "e8dcc0"], lanterns=True), "ramen")
    G(stall("4a4e5a", "6a727e", ["6a727e", "464e5a"]), "forge")
    G(boat(), "boat"); G(anvil(), "anvil"); G(archway(), "archway"); G(keep(rnd), "keep")
    loose_sheets(); waystone_sheet(); marker_sheet()
    campfire_sheet(); chest_sheet()




def build():
    import backdrops
    for name, pal in REGIONS.items():
        tileset(name, pal); props(name, pal)
    generic_props(); harvest_sheets(REGIONS["meadow"]); gate_sheet(REGIONS["autumn"])
    backdrops.build(REGIONS)
    return {"regions": list(REGIONS.keys()), "tiles": TILE_NAMES}
