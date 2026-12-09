"""Item icons, effects, projectiles, particles and the bitmap UI font."""
import math
import os
import random

from PIL import Image, ImageDraw

from px import C, Mask, ROOT, mix, outline, put, ramp, save, sheet

ICON_NAMES = ["herb", "berry", "mushroom", "fish", "gold_fish", "slime_gel", "scrap", "ember", "grilled_fish",
              "berry_tart", "herb_soup", "ramen", "tonic", "mana_tonic", "sigil", "coin", "sword", "armor", "focus", "map",
              "g_gem", "g_ore", "g_feather", "g_dust", "g_stick", "g_gravel", "g_fang", "g_scale", "g_heart", "g_bell", "g_wing", "g_eye", "g_hand",
              "g_helm", "g_chest", "g_gloves", "g_boots", "g_sword", "g_axe", "g_spear", "g_bow", "g_arrow"]


def icon(name):
    im = Image.new("RGBA", (16, 16)); d = ImageDraw.Draw(im)

    def blob(box, rp):
        m = Mask((16, 16)); m.ellipse(*box); put(im, m, rp)

    def fish(rp):
        m = Mask((16, 16)); m.ellipse(2, 5, 11, 11); m.poly([(10, 8), (14, 4), (14, 12)]); put(im, m, rp)
        ImageDraw.Draw(im).point((4, 7), fill=C("161a26"))

    def bottle(rp):
        d.rectangle([6, 2, 9, 5], fill=C("c8d6e6")); d.rectangle([6, 1, 9, 2], fill=C("7a5234"))
        blob((3, 5, 12, 14), rp); ImageDraw.Draw(im).point((5, 8), fill=C("ffffff"))

    def bowl(fill):
        m = Mask((16, 16)); m.ellipse(1, 3, 14, 15); m.rect(0, 0, 15, 8, fill=0); put(im, m, ramp("7a2a24", "c84434", "f07858"))
        dd = ImageDraw.Draw(im); dd.ellipse([2, 6, 13, 10], fill=C(fill)); return dd

    green = ramp("2f7a3a", "58b848", "a8e870")
    if name == "herb":
        d.line([(8, 14), (8, 7)], fill=C("2f7a3a")); blob((2, 5, 7, 10), green); blob((8, 3, 13, 8), green); blob((6, 1, 10, 5), green)
    elif name == "berry":
        red = ramp("8a1f34", "d83a4a", "ff8a8a")
        blob((2, 7, 7, 12), red); blob((8, 8, 13, 13), red); blob((5, 3, 10, 8), red); ImageDraw.Draw(im).line([(8, 3), (11, 1)], fill=C("2f7a3a"))
    elif name == "mushroom":
        d.rectangle([6, 8, 9, 14], fill=C("e8dcc0"))
        m = Mask((16, 16)); m.ellipse(2, 2, 13, 14); m.rect(0, 9, 15, 15, fill=0); put(im, m, ramp("8a3a24", "c8603a", "f09060"))
        dd = ImageDraw.Draw(im); dd.point((5, 5), fill=C("fbf4e0")); dd.point((9, 4), fill=C("fbf4e0")); dd.point((11, 7), fill=C("fbf4e0"))
    elif name == "fish":
        fish(ramp("3a5a7a", "6a94b8", "b0d0e8"))
    elif name == "gold_fish":
        fish(ramp("a86a1c", "e8b030", "fff0a0"))
    elif name == "slime_gel":
        m = Mask((16, 16)); m.ellipse(2, 5, 13, 17); m.rect(0, 14, 15, 15, fill=0); put(im, m, ramp("2c5aa8", "4f8fe0", "9cc8ff"))
        ImageDraw.Draw(im).rectangle([5, 7, 6, 8], fill=C("e8f4ff"))
    elif name == "scrap":
        m = Mask((16, 16)); m.poly([(2, 12), (5, 4), (9, 6), (7, 13)]); m.poly([(8, 13), (10, 5), (14, 8), (12, 14)]); put(im, m, ramp("3a4250", "6a7686", "a8b4c2"))
    elif name == "ember":
        d.polygon([(8, 1), (12, 8), (10, 14), (6, 14), (4, 8)], fill=C("2f8f8a")); d.polygon([(8, 5), (10, 9), (9, 13), (7, 13), (6, 9)], fill=C("a8f5e6"))
    elif name == "grilled_fish":
        d.line([(1, 14), (14, 3)], fill=C("7a5234")); fish(ramp("6a3a1c", "b0703a", "e8b070"))
    elif name == "berry_tart":
        blob((1, 6, 14, 14), ramp("8a5a2a", "d0984a", "f0c880")); blob((3, 5, 12, 10), ramp("8a1f34", "d83a4a", "ff8a8a"))
    elif name == "herb_soup":
        dd = bowl("7fc860"); dd.point((5, 7), fill=C("c8f490")); dd.point((9, 8), fill=C("2f7a3a"))
    elif name == "ramen":
        dd = bowl("f0d890")
        for x in (4, 7, 10):
            dd.line([(x, 7), (x + 1, 9)], fill=C("c8a050"))
        dd.rectangle([9, 6, 11, 7], fill=C("f09060")); dd.line([(5, 1), (4, 4)], fill=C("ffffff", 160)); dd.line([(10, 0), (9, 3)], fill=C("ffffff", 160))
    elif name == "tonic":
        bottle(ramp("8a1f34", "d83a4a", "ff8a8a"))
    elif name == "mana_tonic":
        bottle(ramp("244a9a", "4078e0", "90b8ff"))
    elif name == "sigil":
        m = Mask((16, 16)); m.poly([(3, 2), (12, 2), (12, 9), (8, 14), (3, 9)]); put(im, m, ramp("a86a1c", "e8b030", "fff0a0"))
        ImageDraw.Draw(im).rectangle([7, 5, 8, 8], fill=C("d83a4a"))
    elif name == "coin":
        blob((3, 3, 12, 12), ramp("a86a1c", "e8b030", "fff0a0")); ImageDraw.Draw(im).line([(7, 6), (7, 9)], fill=C("a86a1c"))
    elif name == "sword":
        d.line([(3, 12), (12, 3)], fill=C("8fa2b8"), width=3); d.line([(4, 11), (12, 3)], fill=C("eef4fb"))
        d.line([(2, 9), (6, 13)], fill=C("c9a24a"), width=2); d.line([(2, 13), (3, 12)], fill=C("5a3a26"), width=2)
    elif name == "armor":
        m = Mask((16, 16)); m.poly([(2, 3), (6, 2), (8, 4), (10, 2), (13, 3), (12, 13), (3, 13)]); put(im, m, ramp("3b4a63", "7d8fa8", "c8d6e6"))
        ImageDraw.Draw(im).line([(8, 5), (8, 12)], fill=C("3b4a63"))
    elif name == "map":
        m = Mask((16, 16)); m.rect(3, 3, 12, 12); put(im, m, ramp("b89a6a", "e8d4a0", "fbf0d0"))
        dd = ImageDraw.Draw(im)
        dd.rectangle([2, 2, 3, 13], fill=C("a8843a")); dd.rectangle([12, 2, 13, 13], fill=C("a8843a"))
        dd.line([(5, 9), (7, 6), (9, 8)], fill=C("7a5234")); dd.line([(9, 10), (11, 12)], fill=C("d83a4a")); dd.line([(11, 10), (9, 12)], fill=C("d83a4a"))
    elif name.startswith("g_"):  # pale shapes, tinted per item by the engine
        pale = ramp("787884", "b8b8c4", "f2f2f8"); k = name[2:]
        m = Mask((16, 16))
        if k == "gem":
            m.poly([(8, 1), (13, 6), (8, 14), (3, 6)])
        elif k == "ore":
            m.poly([(2, 12), (4, 5), (9, 3), (13, 7), (12, 13)])
        elif k == "feather":
            m.poly([(3, 13), (5, 5), (11, 2), (12, 8), (7, 13)])
        elif k == "dust":
            m.circle((5, 10), 3); m.circle((10, 8), 3.5); m.circle((8, 5), 2)
        elif k == "stick":
            m.limb((3, 13), (13, 3), 3)
        elif k == "gravel":
            m.circle((5, 10), 3); m.circle((11, 10), 2.5); m.circle((8, 6), 2.5)
        elif k == "fang":
            m.poly([(4, 2), (11, 2), (9, 9), (7, 14), (6, 8)])
        elif k == "scale":
            m.poly([(8, 2), (13, 7), (8, 14), (3, 7)]); m.circle((8, 6), 4)
        elif k == "heart":
            m.circle((5, 6), 3.5); m.circle((11, 6), 3.5); m.poly([(2, 7), (14, 7), (8, 14)])
        elif k == "bell":
            m.ellipse(3, 2, 12, 12); m.rect(2, 10, 13, 12); m.rect(7, 12, 8, 14)
        elif k == "wing":
            m.poly([(2, 12), (4, 3), (13, 2), (10, 6), (13, 7), (9, 10), (11, 12)])
        elif k == "eye":
            m.ellipse(1, 4, 14, 12)
        elif k == "hand":
            m.rect(5, 7, 11, 14); [m.rect(4 + i * 2, 2 + (i % 2), 5 + i * 2, 8) for i in range(4)]
        elif k == "helm":
            m.ellipse(3, 2, 12, 12); m.rect(3, 7, 12, 13)
        elif k == "chest":
            m.poly([(2, 3), (6, 2), (8, 4), (10, 2), (13, 3), (12, 13), (3, 13)])
        elif k == "gloves":
            m.rect(4, 6, 11, 13); m.rect(4, 2, 5, 6); m.rect(7, 1, 8, 6); m.rect(10, 2, 11, 6)
        elif k == "boots":
            m.rect(5, 2, 9, 12); m.rect(5, 10, 13, 13)
        elif k == "sword":
            m.limb((3, 13), (12, 3), 3); m.limb((2, 9), (6, 13), 2)
        elif k == "axe":
            m.limb((4, 14), (11, 3), 2); m.poly([(8, 2), (14, 3), (13, 9), (9, 7)])
        elif k == "spear":
            m.limb((2, 14), (11, 5), 2); m.poly([(10, 2), (14, 2), (14, 6), (11, 6)])
        elif k == "bow":
            m.d.arc([1, 1, 14, 14], -70, 70, fill=255, width=2); m.limb((8, 2), (8, 13), 1)
        elif k == "arrow":
            m.limb((3, 13), (12, 4), 1); m.poly([(10, 2), (14, 2), (14, 6)])
        put(im, m, pale)
        if k == "eye":
            ImageDraw.Draw(im).rectangle([7, 5, 8, 11], fill=C("161a26"))
    elif name == "focus":
        blob((3, 3, 12, 12), ramp("2f8f8a", "5fd0e8", "e8fbff")); ImageDraw.Draw(im).rectangle([5, 5, 6, 6], fill=C("ffffff"))
    return outline(im)


def icons():
    strip = Image.new("RGBA", (16 * len(ICON_NAMES), 16))
    for i, n in enumerate(ICON_NAMES):
        strip.paste(icon(n), (i * 16, 0))
    save(strip, "icons.png")
    return {n: i for i, n in enumerate(ICON_NAMES)}


def fx():
    spark, dust = [], []
    for i in range(5):
        im = Image.new("RGBA", (24, 24)); d = ImageDraw.Draw(im); t = i / 4
        for k in range(6):
            a = k * math.pi / 3 + 0.3
            r0, r1 = 2 + 8 * t, 5 + 7 * t + (2 if k % 2 else 0)
            d.line([(12 + math.cos(a) * r0, 12 + math.sin(a) * r0), (12 + math.cos(a) * r1, 12 + math.sin(a) * r1)],
                   fill=C("ffffff" if i < 2 else "ffe08a", int(255 * (1 - t * 0.7))), width=2 if i < 2 else 1)
        if i < 2:
            d.ellipse([9 - i, 9 - i, 14 + i, 14 + i], fill=C("ffffff"))
        spark.append(im)
        im = Image.new("RGBA", (24, 24)); d = ImageDraw.Draw(im); rnd = random.Random(i)
        for k in range(4):
            x = 6 + k * 4 + rnd.randint(-1, 1); r = 2 + i * 0.8 - k * 0.2
            y = 19 - i * 2 - (k % 2) * 2
            d.ellipse([x - r, y - r, x + r, y + r], fill=C("e8e0d0", int(210 * (1 - t))))
        dust.append(im)
    sheet("fx", [("spark", spark, 20, False), ("dust", dust, 14, False)], 24, 24, 12, 12)
    bolt, orb = [], []
    for i in range(4):
        im = Image.new("RGBA", (16, 16)); d = ImageDraw.Draw(im)
        d.ellipse([0, 5, 9 + (i % 2), 10], fill=C("5fd0e8", 120)); d.ellipse([5, 4, 14, 11], fill=C("5fd0e8", 220)); d.ellipse([8, 6, 13, 9], fill=C("e8fbff"))
        d.point((2 + i, 4 + (i % 2) * 7), fill=C("e8fbff"))
        bolt.append(im)
        im = Image.new("RGBA", (16, 16)); d = ImageDraw.Draw(im); r = 4 + (i % 2)
        d.ellipse([8 - r, 8 - r, 8 + r, 8 + r], fill=C("4fd0c0", 160)); d.ellipse([5, 5, 10, 10], fill=C("e8fff8"))
        orb.append(im)
    arrow = Image.new("RGBA", (16, 16)); d = ImageDraw.Draw(arrow)
    d.line([(1, 8), (13, 8)], fill=C("d8c8a0")); d.polygon([(12, 6), (15, 8), (12, 10)], fill=C("a8b4c2"))
    d.line([(1, 6), (3, 8)], fill=C("e8e4d8")); d.line([(1, 10), (3, 8)], fill=C("e8e4d8"))
    def pale(draw):
        im = Image.new("RGBA", (16, 16)); draw(ImageDraw.Draw(im)); return im
    shard = pale(lambda d: (d.polygon([(1, 8), (9, 5), (15, 8), (9, 11)], fill=C("d8d8e4")), d.line([(3, 8), (13, 8)], fill=C("ffffff"))))
    ball = [pale(lambda d, r=r: (d.ellipse([8 - r, 8 - r, 8 + r, 8 + r], fill=C("c8c8d4", 170)), d.ellipse([5, 5, 10, 10], fill=C("ffffff")))) for r in (5, 6, 5, 4)]
    rock = pale(lambda d: (d.polygon([(3, 5), (9, 2), (14, 7), (11, 13), (4, 12)], fill=C("b0b0bc")), d.polygon([(4, 6), (9, 3), (10, 8), (5, 9)], fill=C("e4e4ee")), d.line([(4, 12), (11, 13), (14, 7)], fill=C("70707c"))))
    sheet("proj", [("bolt", bolt, 14, True), ("arrow", [arrow], 1, True), ("orb", orb, 12, True),
                   ("shard", [shard], 1, True), ("ball", ball, 12, True), ("rock", [rock], 1, True)], 16, 16, 8, 8)
    im = Image.new("RGBA", (2, 2), C("ffffff")); save(im, "p_snow.png")
    im = Image.new("RGBA", (2, 8)); p = im.load()
    for y in range(8):
        p[0, y] = C("cfe6ff", 60 + y * 20); p[1, y] = C("cfe6ff", 30 + y * 10)
    save(im, "p_rain.png")
    im = Image.new("RGBA", (3, 3)); d = ImageDraw.Draw(im); d.point((1, 1), fill=C("ffffff")); d.line([(0, 1), (2, 1)], fill=C("ffffff", 150)); d.line([(1, 0), (1, 2)], fill=C("ffffff", 150)); d.point((1, 1), fill=C("ffffff"))
    save(im, "p_mote.png")
    im = Image.new("RGBA", (4, 3)); d = ImageDraw.Draw(im); d.rectangle([0, 1, 3, 1], fill=C("ffffff")); d.rectangle([1, 0, 2, 2], fill=C("ffffff"))
    save(im, "p_leaf.png")
    im = Image.new("RGBA", (5, 7)); d = ImageDraw.Draw(im); d.rectangle([1, 2, 3, 5], fill=C("f4f0e0")); d.rectangle([1, 2, 3, 3], fill=C("d83a4a")); d.point((2, 0), fill=C("161a26")); d.point((2, 1), fill=C("161a26"))
    save(im, "bobber.png")


# ------------------------------------------------------------------ font

G = {
    "A": ".###./#...#/#...#/#####/#...#/#...#/#...#", "B": "####./#...#/#...#/####./#...#/#...#/####.",
    "C": ".###./#...#/#..../#..../#..../#...#/.###.", "D": "####./#...#/#...#/#...#/#...#/#...#/####.",
    "E": "#####/#..../#..../####./#..../#..../#####", "F": "#####/#..../#..../####./#..../#..../#....",
    "G": ".###./#...#/#..../#.###/#...#/#...#/.###.", "H": "#...#/#...#/#...#/#####/#...#/#...#/#...#",
    "I": "###/.#./.#./.#./.#./.#./###", "J": "..###/...#./...#./...#./...#./#..#./.##..",
    "K": "#...#/#..#./#.#../##.../#.#../#..#./#...#", "L": "#..../#..../#..../#..../#..../#..../#####",
    "M": "#...#/##.##/#.#.#/#.#.#/#...#/#...#/#...#", "N": "#...#/##..#/#.#.#/#..##/#...#/#...#/#...#",
    "O": ".###./#...#/#...#/#...#/#...#/#...#/.###.", "P": "####./#...#/#...#/####./#..../#..../#....",
    "Q": ".###./#...#/#...#/#...#/#.#.#/#..#./.##.#", "R": "####./#...#/#...#/####./#.#../#..#./#...#",
    "S": ".####/#..../#..../.###./....#/....#/####.", "T": "#####/..#../..#../..#../..#../..#../..#..",
    "U": "#...#/#...#/#...#/#...#/#...#/#...#/.###.", "V": "#...#/#...#/#...#/#...#/#...#/.#.#./..#..",
    "W": "#...#/#...#/#...#/#.#.#/#.#.#/##.##/#...#", "X": "#...#/#...#/.#.#./..#../.#.#./#...#/#...#",
    "Y": "#...#/#...#/.#.#./..#../..#../..#../..#..", "Z": "#####/....#/...#./..#../.#.../#..../#####",
    "a": "...../...../.###./....#/.####/#...#/.####", "b": "#..../#..../####./#...#/#...#/#...#/####.",
    "c": "..../..../.###/#.../#.../#.../.###", "d": "....#/....#/.####/#...#/#...#/#...#/.####",
    "e": "...../...../.###./#...#/#####/#..../.###.", "f": "..##/.#../###./.#../.#../.#../.#..",
    "g": "...../...../.####/#...#/#...#/#...#/.####/....#/.###.", "h": "#..../#..../####./#...#/#...#/#...#/#...#",
    "i": "#/./#/#/#/#/#", "j": "..#/.../..#/..#/..#/..#/..#/..#/##.", "k": "#.../#.../#..#/#.#./##../#.#./#..#",
    "l": "#/#/#/#/#/#/#", "m": "...../...../##.#./#.#.#/#.#.#/#.#.#/#.#.#", "n": "...../...../####./#...#/#...#/#...#/#...#",
    "o": "...../...../.###./#...#/#...#/#...#/.###.", "p": "...../...../####./#...#/#...#/#...#/####./#..../#....",
    "q": "...../...../.####/#...#/#...#/#...#/.####/....#/....#", "r": "..../..../#.##/##../#.../#.../#...",
    "s": "..../..../.###/#.../.##./...#/###.", "t": ".#../.#../###./.#../.#../.#../..##",
    "u": "...../...../#...#/#...#/#...#/#...#/.####", "v": "...../...../#...#/#...#/#...#/.#.#./..#..",
    "w": "...../...../#...#/#...#/#.#.#/#.#.#/.#.#.", "x": "...../...../#...#/.#.#./..#../.#.#./#...#",
    "y": "...../...../#...#/#...#/#...#/#...#/.####/....#/.###.", "z": "...../...../#####/...#./..#../.#.../#####",
    "0": ".###./#...#/#..##/#.#.#/##..#/#...#/.###.", "1": ".#./##./.#./.#./.#./.#./###",
    "2": ".###./#...#/....#/...#./..#../.#.../#####", "3": ".###./#...#/....#/..##./....#/#...#/.###.",
    "4": "...#./..##./.#.#./#..#./#####/...#./...#.", "5": "#####/#..../####./....#/....#/#...#/.###.",
    "6": ".###./#..../#..../####./#...#/#...#/.###.", "7": "#####/....#/...#./..#../..#../..#../..#..",
    "8": ".###./#...#/#...#/.###./#...#/#...#/.###.", "9": ".###./#...#/#...#/.####/....#/....#/.###.",
    ".": "./././././.#".replace("/.#", "/#") + "", ",": "../../../../../../.#/.#/#.", "!": "#/#/#/#/#/./#",
    "?": ".###./#...#/....#/...#./..#../...../..#..", "'": "#/#/./././././.".rstrip("/."), '"': "#.#/#.#/.../.../.../.../...",
    ":": "././#/././#/.", ";": "../../.#/../../../.#/.#/#.", "-": ".../.../.../###/.../.../...",
    "+": ".../.../.#./###/.#./.../...", "=": ".../.../###/.../###/.../...", "/": "..#/..#/.#./.#./.#./#../#..",
    "(": ".#/#./#./#./#./#./.#", ")": "#./.#/.#/.#/.#/.#/#.", "[": "##/#./#./#./#./#./##", "]": "##/.#/.#/.#/.#/.#/##",
    "%": "#...#/#..#./...#./..#../.#.../.#..#/#...#", "*": ".../#.#/.#./#.#/.../.../...",
    "#": ".#.#./.#.#./#####/.#.#./#####/.#.#./.#.#.", "&": ".##../#..#./#.#../.#.../#.#.#/#..#./.##.#",
    "<": "...#/..#./.#../#.../.#../..#./...#", ">": "#.../.#../..#./...#/..#./.#../#...",
    "_": "..../..../..../..../..../..../####", "~": "...../...../.#.../#.#.#/...#./...../.....", "|": "#/#/#/#/#/#/#",
}
G["."] = "./././././.#"[:0] + "/".join(["."] * 6 + ["#"])
G["'"] = "/".join(["#", "#"] + ["."] * 5)


def font():
    line_h, base = 11, 8
    glyphs = {ch: rows.split("/") for ch, rows in G.items()}
    cols = 16
    cw, ch_ = 6, 10
    rows_n = math.ceil((len(glyphs) + 1) / cols)
    im = Image.new("RGBA", (cols * cw, rows_n * ch_)); p = im.load()
    lines = []
    for i, (ch, rows) in enumerate(sorted(glyphs.items())):
        x0, y0 = (i % cols) * cw, (i // cols) * ch_
        w = max(len(r) for r in rows)
        for y, r in enumerate(rows):
            for x, c in enumerate(r):
                if c == "#":
                    p[x0 + x, y0 + y] = (255, 255, 255, 255)
        lines.append("char id=%d x=%d y=%d width=%d height=%d xoffset=0 yoffset=1 xadvance=%d page=0 chnl=15" % (ord(ch), x0, y0, w, len(rows), w + 1))
    lines.append("char id=32 x=%d y=%d width=1 height=1 xoffset=0 yoffset=0 xadvance=3 page=0 chnl=15" % (cols * cw - 1, rows_n * ch_ - 1))
    out = os.path.join(ROOT, "assets", "fonts")
    os.makedirs(out, exist_ok=True)
    im.save(os.path.join(out, "pixel.png"))
    head = ['info face="Pixel" size=%d bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=0,0 outline=0' % line_h,
            "common lineHeight=%d base=%d scaleW=%d scaleH=%d pages=1 packed=0 alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4" % (line_h, base, im.width, im.height),
            'page id=0 file="pixel.png"', "chars count=%d" % len(lines)]
    with open(os.path.join(out, "pixel.fnt"), "w", newline="\n") as f:
        f.write("\n".join(head + lines) + "\n")


def build():
    fx(); font()
    return icons()
