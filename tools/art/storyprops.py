"""Props for the places the story adds (docs/STORY.md, section 6): the Twelve Stones's standing
stones, the Road of Fires' tally stones and cold fire-pits, the pear tree in the Princess's Garden,
and the stopped clocks of the King's Undercroft."""
import math
import random

from PIL import Image, ImageDraw

from px import C, Mask, outline, put, ramp, save, sheet

STONE = ramp("3f3d54", "6e7980", "b1b3b4")
DARK = ramp("082230", "3f3d54", "57575d")
WOOD = ramp("463b36", "7c634f", "a87755")


def img(w, h):
    return Image.new("RGBA", (w, h))


def calstone():
    """A standing stone of the Twelve Stones: dark, and lit once its Keeper is released."""
    frames = []
    for lit in (False, True, True):
        im = img(40, 84); m = Mask((40, 84))
        m.poly([(6, 83), (8, 22), (14, 6), (24, 2), (32, 12), (34, 83)])
        put(im, m, STONE); im = outline(im); d = ImageDraw.Draw(im)
        for y in (30, 44, 58):
            d.line([(12, y), (28, y + 1)], fill=STONE[0])
        d.line([(10, 70), (16, 62), (14, 52)], fill=STONE[0])
        if lit:
            glow = C("fede5e") if len(frames) == 1 else C("faeda0")
            d.rectangle([14, 16, 26, 26], fill=glow); d.rectangle([17, 19, 23, 23], fill=C("fbf7ee"))
            for y in (30, 44, 58):
                d.line([(12, y), (28, y + 1)], fill=glow)
        frames.append(im)
    sheet("calstone", [("dark", frames[:1], 1, True), ("lit", frames[1:], 3, True)], 40, 84, 20, 83, folder="props")


def tally_stone(seed):
    rnd = random.Random(seed)
    w, h = rnd.randint(10, 14), rnd.randint(14, 22)
    im = img(w + 4, h + 2); m = Mask(im.size)
    m.poly([(2, h + 1), (2 + rnd.randint(0, 2), 5), (w // 2 + 1, 1), (w + 1 - rnd.randint(0, 2), 6), (w + 1, h + 1)])
    put(im, m, STONE if seed % 2 else DARK); im = outline(im)
    ImageDraw.Draw(im).line([(w // 2, 7), (w // 2 + 1, h - 4)], fill=STONE[0])
    return im


def cold_fire():
    im = img(30, 14); d = ImageDraw.Draw(im)
    for x in (2, 8, 16, 22):
        d.ellipse([x, 6, x + 7, 13], fill=C("57575d"), outline=C("082230"))
    d.line([(6, 9), (22, 4)], fill=C("463b36"), width=3); d.line([(8, 4), (24, 10)], fill=C("082230"), width=3)
    return im


def tam_hut():
    im = img(120, 96); m = Mask((120, 96))
    m.rect(14, 44, 104, 95)
    put(im, m, WOOD); d = ImageDraw.Draw(im)
    for x in range(20, 104, 9):
        d.line([(x, 44), (x, 95)], fill=WOOD[0])
    m = Mask((120, 96)); m.poly([(2, 48), (60, 8), (118, 48), (108, 52), (60, 20), (12, 52)]); m.poly([(12, 50), (60, 18), (108, 50)])
    put(im, m, ramp("595d42", "847d40", "b5ae5e")); im = outline(im); d = ImageDraw.Draw(im)
    d.rectangle([48, 56, 72, 95], fill=C("082230")); d.rectangle([80, 58, 96, 72], fill=C("f5af51")); d.rectangle([83, 61, 93, 69], fill=C("fede5e"))
    for k in range(5):   # the tally he keeps on his own wall
        d.line([(20 + k * 4, 62), (20 + k * 4, 74)], fill=C("fbf7ee"))
    d.line([(18, 72), (38, 64)], fill=C("fbf7ee"))
    return im


def pear_tree():
    w, h = 240, 250
    im = img(w, h); rnd = random.Random(4); m = Mask((w, h))
    m.poly([(104, h - 1), (110, 150), (104, 110), (120, 100), (136, 112), (130, 150), (138, h - 1)])
    for (ex, ey, r) in ((60, 110, 9), (176, 104, 9), (96, 70, 7), (150, 66, 7), (40, 150, 6), (200, 148, 6)):
        m.limb((120, 130), (ex, ey), r)
    put(im, m, WOOD)
    leaf = (ramp("2a5432", "496e42", "76955d"), ramp("496e42", "76955d", "b0c962"), ramp("153a25", "2a5432", "496e42"))
    for _ in range(70):
        cx, cy = rnd.randint(24, w - 24), rnd.randint(16, 150)
        if (cx - 120) ** 2 / 110.0 ** 2 + (cy - 84) ** 2 / 76.0 ** 2 > 1.0:
            continue
        r = rnd.randint(12, 24)
        m = Mask((w, h)); m.ellipse(cx - r, cy - r * 0.8, cx + r, cy + r * 0.8)
        put(im, m, rnd.choice(leaf))
    im = outline(im); d = ImageDraw.Draw(im)
    for _ in range(120):   # thirty Aprils of blossom
        cx, cy = rnd.randint(20, w - 20), rnd.randint(12, 156)
        if im.getpixel((cx, cy))[3]:
            d.rectangle([cx, cy, cx + 2, cy + 2], fill=C(rnd.choice(("fbf7ee", "ecd5c0", "f29279"))))
    for _ in range(14):    # and what has fallen
        cx = rnd.randint(60, 180)
        d.rectangle([cx, h - 3, cx + 2, h - 1], fill=C("ecd5c0"))
    return im


def garden_bench():
    im = img(64, 34); d = ImageDraw.Draw(im)
    d.rectangle([4, 14, 59, 19], fill=C("7c634f"), outline=C("082230")); d.rectangle([8, 19, 13, 33], fill=C("463b36")); d.rectangle([50, 19, 55, 33], fill=C("463b36"))
    d.rectangle([4, 2, 59, 6], fill=C("7c634f"), outline=C("082230")); d.rectangle([8, 6, 11, 14], fill=C("463b36")); d.rectangle([52, 6, 55, 14], fill=C("463b36"))
    # a child's wooden sword, left where it was put down
    d.line([(20, 12), (46, 9)], fill=C("e3c48e"), width=2); d.line([(26, 7), (27, 14)], fill=C("a87755"), width=2)
    return im


def year_socket():
    im = img(44, 30); m = Mask((44, 30))
    m.poly([(2, 29), (6, 8), (38, 6), (42, 29)])
    put(im, m, STONE); im = outline(im); d = ImageDraw.Draw(im)
    d.ellipse([14, 10, 24, 20], fill=C("031a39")); d.rectangle([22, 14, 34, 16], fill=C("031a39")); d.rectangle([30, 16, 32, 20], fill=C("031a39"))
    return im


def stopped_clock(v):
    if v == 0:    # a longcase clock, taller than a man, its door hanging open
        im = img(52, 132); m = Mask((52, 132))
        m.rect(8, 40, 43, 131); m.rect(4, 4, 47, 44); m.poly([(4, 4), (26, 0), (47, 4)])
        put(im, m, WOOD); im = outline(im); d = ImageDraw.Draw(im)
        d.ellipse([10, 8, 42, 40], fill=C("ecd5c0"), outline=C("463b36"))
        cx, cy = 26, 24
        d.line([(cx, cy), (cx - 1, cy - 12)], fill=C("082230"), width=2); d.line([(cx, cy), (cx - 3, cy - 8)], fill=C("082230"))
        d.rectangle([16, 52, 36, 122], fill=C("082230")); d.line([(26, 52), (22, 104)], fill=C("b5ae5e")); d.ellipse([17, 100, 27, 110], fill=C("f5af51"))
        return im
    im = img(76, 76); d = ImageDraw.Draw(im)   # a wall clock big enough for a tower, fallen and leaning
    d.ellipse([2, 2, 73, 73], fill=C("3f3d54"), outline=C("082230")); d.ellipse([8, 8, 67, 67], fill=C("b5abc0"))
    for k in range(12):
        a = k * math.pi / 6
        d.line([(38 + math.sin(a) * 24, 38 - math.cos(a) * 24), (38 + math.sin(a) * 28, 38 - math.cos(a) * 28)], fill=C("082230"), width=2)
    d.line([(38, 38), (36, 16)], fill=C("082230"), width=2); d.line([(38, 38), (33, 24)], fill=C("082230"), width=3)
    d.line([(20, 52), (30, 44), (26, 36)], fill=C("57575d"))
    return im


def pendulum():
    im = img(30, 170); d = ImageDraw.Draw(im)
    d.line([(15, 0), (12, 138)], fill=C("b5ae5e"), width=2)
    d.ellipse([0, 134, 26, 160], fill=C("847d40"), outline=C("082230")); d.ellipse([5, 139, 15, 149], fill=C("faeda0"))
    return im


def arena_hollow_king():
    """What stands in the last room: a pillar of clockwork, stopped."""
    w, h = 110, 250
    im = img(w, h); m = Mask((w, h))
    m.rect(40, 30, 70, h - 1); m.rect(30, h - 14, 80, h - 1); m.rect(32, 24, 78, 34)
    put(im, m, DARK); im = outline(im); d = ImageDraw.Draw(im)
    for (cx, cy, r, teeth) in ((55, 70, 22, 10), (38, 130, 16, 8), (72, 170, 18, 9), (50, 214, 14, 8)):
        for k in range(teeth):
            a = k * 2 * math.pi / teeth
            d.rectangle([cx + math.cos(a) * r - 2, cy + math.sin(a) * r - 2, cx + math.cos(a) * r + 2, cy + math.sin(a) * r + 2], fill=C("847d40"))
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=C("847d40"), outline=C("082230")); d.ellipse([cx - r + 5, cy - r + 5, cx + r - 5, cy + r - 5], fill=C("595d42"))
        d.ellipse([cx - 3, cy - 3, cx + 3, cy + 3], fill=C("faeda0"))
    for k in range(9):   # frost on it
        x, y = 34 + (k * 17) % 40, 40 + (k * 53) % 190
        d.line([(x, y), (x + 3, y - 9)], fill=C("c2d9fa"))
    return im


def first_stone():
    """The first of them: bigger than the rest, cut with care, worn nearly smooth."""
    im = img(30, 40); m = Mask((30, 40))
    m.poly([(3, 39), (4, 10), (9, 3), (20, 2), (26, 9), (27, 39)])
    put(im, m, STONE); im = outline(im); d = ImageDraw.Draw(im)
    for y in (13, 18, 23):
        d.line([(9, y), (21, y)], fill=STONE[0])
    for (x, y) in ((6, 30), (8, 33), (22, 28), (23, 34), (12, 36)):   # lichen
        d.rectangle([x, y, x + 2, y + 1], fill=C("847d40"))
    return im


def warm_fire():
    """The pit you laid a fire in yourself. It is still going."""
    im = img(30, 26); d = ImageDraw.Draw(im)
    for x in (2, 8, 16, 22):
        d.ellipse([x, 18, x + 7, 25], fill=C("57575d"), outline=C("082230"))
    d.line([(6, 21), (22, 16)], fill=C("463b36"), width=3); d.line([(8, 16), (24, 22)], fill=C("7c634f"), width=3)
    d.polygon([(9, 18), (11, 8), (14, 13), (16, 2), (19, 12), (21, 7), (22, 18)], fill=C("f5af51"))
    d.polygon([(12, 18), (14, 12), (16, 8), (18, 13), (19, 18)], fill=C("fede5e"))
    d.rectangle([15, 14, 16, 17], fill=C("fbf7ee"))
    return im


def toy_horse():
    """A wooden horse on wheels, grey with thirty years of weather."""
    im = img(34, 28); m = Mask((34, 28))
    m.rect(6, 10, 26, 18); m.poly([(22, 12), (26, 2), (32, 4), (32, 9), (28, 10), (27, 14)]); m.rect(7, 18, 10, 22); m.rect(22, 18, 25, 22)
    m.poly([(6, 11), (2, 16), (4, 18), (7, 14)])
    put(im, m, ramp("57575d", "8b8d8c", "b1b3b4")); im = outline(im); d = ImageDraw.Draw(im)
    d.rectangle([3, 21, 30, 23], fill=C("463b36"))
    for (x, col) in ((8, "463b36"), (24, "b5ae5e")):   # one wheel has been mended in brass
        d.ellipse([x - 4, 20, x + 3, 27], fill=C(col), outline=C("082230"))
    d.point((29, 6), fill=C("082230"))
    return im


def supper_tray():
    im = img(34, 12); d = ImageDraw.Draw(im)
    d.rectangle([1, 8, 32, 11], fill=C("7c634f"), outline=C("082230"))
    for x in (6, 20):
        d.ellipse([x, 2, x + 9, 9], fill=C("b1b3b4"), outline=C("082230")); d.line([(x + 2, 4), (x + 7, 4)], fill=C("c2d9fa"))
    return im


def hourglass():
    """Taller than a knight, and stopped: the sand hangs in the neck."""
    im = img(48, 96); m = Mask((48, 96))
    m.rect(4, 2, 43, 9); m.rect(4, 86, 43, 95)
    put(im, m, WOOD)
    m = Mask((48, 96)); m.poly([(8, 10), (39, 10), (26, 46), (26, 50), (39, 86), (8, 86), (21, 50), (21, 46)])
    put(im, m, ramp("3b6c8c", "7893a3", "c2d9fa")); im = outline(im); d = ImageDraw.Draw(im)
    d.polygon([(12, 12), (35, 12), (25, 38), (22, 38)], fill=C("e3c48e"))
    d.polygon([(12, 85), (35, 85), (27, 72), (20, 72)], fill=C("e3c48e"))
    for y in range(44, 70, 4):   # the grains that never landed
        d.point((23 + (y // 4) % 2, y), fill=C("fede5e"))
    for x in (6, 41):
        d.line([(x, 9), (x, 86)], fill=C("463b36"), width=2)
    for k in range(6):
        x, y = 10 + (k * 13) % 28, 16 + (k * 29) % 60
        d.line([(x, y), (x + 2, y - 6)], fill=C("fbf7ee"))
    return im


def maren_chair(v):
    """The chair by the first house. Hers; then empty; then with a lantern on the seat."""
    im = img(30, 44); d = ImageDraw.Draw(im)
    d.rectangle([4, 4, 7, 43], fill=C("463b36")); d.rectangle([22, 22, 25, 43], fill=C("463b36"))
    d.rectangle([4, 22, 25, 26], fill=C("7c634f"), outline=C("082230"))
    d.rectangle([4, 4, 8, 22], fill=C("7c634f"), outline=C("082230"))
    d.rectangle([2, 6, 10, 16], fill=C("9c4a55"), outline=C("082230")); d.line([(3, 11), (9, 11)], fill=C("f29279"))   # the blanket, folded
    if v == 1:
        d.rectangle([12, 12, 20, 21], fill=C("082230")); d.rectangle([14, 14, 18, 20], fill=C("fede5e")); d.rectangle([15, 16, 17, 19], fill=C("fbf7ee"))
        d.line([(13, 11), (16, 8), (19, 11)], fill=C("082230"))
    return im


def hart_cairn():
    """The northern mark for the place a hart was taken: a cairn with the antlers set on top. These are white."""
    im = img(54, 60); rnd = random.Random(9); m = Mask((54, 60))
    for (cx, cy, r) in ((14, 52, 8), (28, 53, 9), (41, 52, 8), (20, 42, 8), (34, 42, 8), (27, 32, 7)):
        m.ellipse(cx - r, cy - r * 0.8, cx + r, cy + r * 0.8)
    put(im, m, STONE); im = outline(im); d = ImageDraw.Draw(im)
    for (cx, cy) in ((14, 52), (28, 53), (41, 52), (20, 42), (34, 42)):
        d.arc([cx - 7, cy - 6, cx + 7, cy + 6], 20, 160, fill=STONE[0])
    for s in (-1, 1):   # the rack
        d.line([(27, 27), (27 + s * 8, 16), (27 + s * 14, 4)], fill=C("fbf7ee"), width=2)
        d.line([(27 + s * 8, 16), (27 + s * 16, 14)], fill=C("fbf7ee")); d.line([(27 + s * 11, 10), (27 + s * 18, 7)], fill=C("fbf7ee"))
        d.line([(27 + s * 4, 22), (27 + s * 10, 23)], fill=C("ecd5c0"))
    d.rectangle([24, 25, 30, 29], fill=C("ecd5c0"), outline=C("082230"))
    d.rectangle([4, 56, 50, 59], fill=C("fbf7ee"))   # snow lying against it
    return im


def physic_case():
    """What six physicians of Tal left on the Sunscar: tent-pegs fused in the glass, and a lead-lined case."""
    im = img(60, 26); d = ImageDraw.Draw(im)
    for x in (3, 14, 48, 56):
        d.line([(x, 25), (x + 2, 12)], fill=C("463b36"), width=2); d.point((x + 2, 11), fill=C("b5ae5e"))
    d.rectangle([22, 10, 44, 25], fill=C("57575d"), outline=C("082230")); d.rectangle([22, 10, 44, 14], fill=C("8b8d8c"), outline=C("082230"))
    d.rectangle([31, 13, 35, 17], fill=C("b5ae5e")); d.line([(24, 20), (42, 20)], fill=C("3f3d54"))
    d.line([(30, 9), (33, 6), (36, 9)], fill=C("082230"))
    return im


def kings_camp():
    """The King's campaign pavilion on the Obsidian Road, burned to its poles; forty spear-butts in a row."""
    im = img(150, 84); d = ImageDraw.Draw(im)
    for (x0, y0, x1, y1) in ((20, 83, 26, 14), (74, 83, 70, 4), (118, 83, 110, 18)):
        d.line([(x0, y0), (x1, y1)], fill=C("082230"), width=5); d.line([(x0, y0), (x1, y1)], fill=C("463b36"), width=3)
    d.line([(26, 14), (70, 4), (110, 18)], fill=C("463b36"), width=2)
    # what is left of the valance, with the arms still to be made out
    d.polygon([(70, 6), (96, 14), (92, 30), (84, 24), (78, 34), (72, 22)], fill=C("9c4a55"), outline=C("082230"))
    d.rectangle([79, 14, 85, 20], fill=C("fede5e")); d.point((82, 12), fill=C("fede5e"))
    d.polygon([(26, 16), (44, 12), (40, 26), (32, 22)], fill=C("57575d"), outline=C("082230"))
    d.rectangle([44, 70, 66, 83], fill=C("3f3d54"), outline=C("082230")); d.rectangle([44, 70, 66, 73], fill=C("57575d"))   # the camp table
    d.rectangle([52, 67, 60, 70], fill=C("ecd5c0"))   # the letter
    for k in range(10):   # the spears, grounded
        x = 124 + k * 2 + (k // 5) * 3
        d.line([(x, 83), (x, 58 - (k % 3))], fill=C("57575d"))
    return im


def gardeners_stone():
    """A stone the gardeners cut, half under the leaves, in the plain letters of people who were not scholars."""
    im = img(64, 46); m = Mask((64, 46))
    m.poly([(4, 45), (6, 8), (30, 2), (58, 8), (60, 45)])
    put(im, m, STONE); im = outline(im); d = ImageDraw.Draw(im)
    for y in range(12, 38, 5):
        for x in range(12, 52, 6):
            d.line([(x, y), (x + 3, y)], fill=STONE[0])
    leaf = ("2a5432", "496e42", "76955d")
    rnd = random.Random(3)
    for _ in range(26):
        x, y = rnd.choice((rnd.randint(2, 16), rnd.randint(46, 60))), rnd.randint(20, 44)
        d.ellipse([x - 3, y - 2, x + 3, y + 2], fill=C(rnd.choice(leaf)))
    for (x, y) in ((10, 18), (52, 26), (14, 34)):   # pear blossom has taken on it
        d.rectangle([x, y, x + 1, y + 1], fill=C("fbf7ee"))
    return im


def keeper_seat():
    """One of the twelve chairs of the Keepers' Hall: stone, high-backed, with the month cut in the back."""
    im = img(34, 62); m = Mask((34, 62))
    m.poly([(5, 61), (5, 10), (10, 3), (24, 3), (29, 10), (29, 61)]); m.rect(2, 36, 31, 42)
    put(im, m, STONE); im = outline(im); d = ImageDraw.Draw(im)
    d.rectangle([11, 12, 23, 22], outline=STONE[0]); d.line([(14, 17), (20, 17)], fill=STONE[0])
    d.rectangle([7, 42, 27, 44], fill=STONE[0]); d.rectangle([9, 45, 12, 60], fill=STONE[0]); d.rectangle([22, 45, 25, 60], fill=STONE[0])
    for (x, y) in ((8, 8), (25, 28), (12, 30)):   # thirty years of dust
        d.point((x, y), fill=C("b1b3b4"))
    return im


def kings_seat():
    """The thirteenth chair, at the head of the table, pushed back hard enough to mark the floor."""
    im = img(54, 78); m = Mask((54, 78))
    m.poly([(12, 74), (8, 12), (14, 2), (36, 0), (42, 10), (40, 74)]); m.poly([(4, 46), (46, 42), (48, 50), (6, 54)])
    put(im, m, WOOD); im = outline(im); d = ImageDraw.Draw(im)
    for k in range(3):   # a crown cut in the back
        d.polygon([(18 + k * 7, 20), (21 + k * 7, 10), (24 + k * 7, 20)], fill=C("b5ae5e"))
    d.rectangle([17, 20, 39, 23], fill=C("b5ae5e"))
    d.rectangle([12, 54, 16, 76], fill=WOOD[0]); d.rectangle([36, 52, 40, 76], fill=WOOD[0])
    d.line([(40, 77), (53, 77)], fill=C("b1b3b4")); d.line([(42, 75), (52, 75)], fill=C("8b8d8c"))   # the scrape on the floor
    return im


def seat_candle():
    im = img(12, 50); d = ImageDraw.Draw(im)
    d.rectangle([5, 14, 6, 46], fill=C("57575d")); d.rectangle([2, 46, 9, 49], fill=C("3f3d54")); d.rectangle([3, 12, 8, 14], fill=C("57575d"))
    d.rectangle([4, 6, 7, 12], fill=C("ecd5c0")); d.polygon([(4, 6), (5, 0), (7, 6)], fill=C("fede5e")); d.point((5, 4), fill=C("fbf7ee"))
    return im


def numers_desk():
    """The foot of the table: a writing slope, a dry inkwell, a pen worn down on one side."""
    im = img(44, 40); d = ImageDraw.Draw(im)
    d.polygon([(4, 16), (40, 10), (40, 16), (4, 22)], fill=C("7c634f"), outline=C("082230"))
    d.rectangle([8, 22, 12, 39], fill=C("463b36")); d.rectangle([32, 17, 36, 39], fill=C("463b36"))
    d.polygon([(12, 13), (30, 10), (31, 15), (13, 18)], fill=C("ecd5c0"))
    for k in range(4):
        d.line([(14, 14 + k), (27 - k * 3, 12 + k)], fill=C("8b8d8c"))
    d.rectangle([34, 6, 38, 11], fill=C("3f3d54")); d.line([(30, 2), (35, 8)], fill=C("fbf7ee"))
    return im


def name_wall():
    """Hrimhold's wall of names: everyone the White Death has taken, cut in rows."""
    im = img(84, 56); m = Mask((84, 56))
    m.rect(2, 8, 81, 55); m.poly([(2, 8), (10, 2), (74, 2), (81, 8)])
    put(im, m, STONE); im = outline(im); d = ImageDraw.Draw(im)
    rnd = random.Random(31)
    for y in range(12, 50, 5):
        x = 7
        while x < 74:
            w = rnd.randint(4, 9)
            d.line([(x, y), (x + w, y)], fill=STONE[0]); x += w + 3
    d.line([(30, 7), (52, 7)], fill=C("b1b3b4"))   # the oldest name, at the top
    d.rectangle([2, 4, 81, 5], fill=C("fbf7ee"))    # snow along it
    return im


def tal_stone():
    """The Coronation Stone of Tal: low, wide, with footprints worn in the top."""
    im = img(80, 26); m = Mask((80, 26))
    m.poly([(2, 25), (8, 8), (20, 3), (60, 3), (72, 8), (78, 25)])
    put(im, m, ramp("7c634f", "c9a26a", "e3c48e")); im = outline(im); d = ImageDraw.Draw(im)
    for x in (28, 36):   # a king's
        d.ellipse([x, 5, x + 5, 9], fill=C("7c634f"))
    for x in (46, 52):   # and a smaller, newer pair
        d.ellipse([x, 6, x + 3, 9], fill=C("a87755"))
    d.line([(12, 16), (30, 18), (44, 15), (66, 18)], fill=C("7c634f"))
    return im


def bell_mould():
    """The mould of the great bell, kept by the Bellfounders, with a note pinned to it."""
    im = img(56, 60); m = Mask((56, 60))
    m.poly([(6, 59), (10, 30), (18, 10), (28, 5), (38, 10), (46, 30), (50, 59)])
    put(im, m, ramp("463b36", "7c634f", "a87755")); im = outline(im); d = ImageDraw.Draw(im)
    d.arc([14, 16, 42, 70], 190, 350, fill=C("463b36")); d.line([(8, 50), (48, 50)], fill=C("463b36"))
    d.line([(40, 44), (43, 58)], fill=C("082230"))   # the flaw in the lip
    d.rectangle([20, 26, 34, 38], fill=C("ecd5c0"), outline=C("082230"))
    for y in (29, 32, 35):
        d.line([(22, y), (32, y)], fill=C("8b8d8c"))
    return im


def hawk_perch():
    """The old mews on the high stair: one perch, one hood, a block worn smooth."""
    im = img(40, 62); d = ImageDraw.Draw(im)
    d.rectangle([18, 12, 21, 61], fill=C("7c634f"), outline=C("082230")); d.rectangle([4, 8, 35, 12], fill=C("a87755"), outline=C("082230"))
    d.rectangle([12, 56, 27, 61], fill=C("463b36"))
    d.ellipse([27, 1, 34, 8], fill=C("9c4a55"), outline=C("082230")); d.line([(30, 0), (31, -2)], fill=C("fede5e"))   # the hood
    d.line([(8, 12), (8, 22), (11, 26)], fill=C("463b36"))   # a jess, hanging
    return im


def hymn_board():
    """The hymn board of the Astral Court: one note chalked up, the rest rubbed out."""
    im = img(46, 64); d = ImageDraw.Draw(im)
    d.rectangle([20, 34, 25, 63], fill=C("b5ae5e"), outline=C("082230")); d.rectangle([12, 60, 33, 63], fill=C("847d40"))
    d.rectangle([3, 3, 42, 36], fill=C("b5ae5e"), outline=C("082230")); d.rectangle([6, 6, 39, 33], fill=C("3f3d54"))
    for y in (11, 16, 21, 26):
        d.line([(8, y), (37, y)], fill=C("57575d"))
    d.ellipse([10, 14, 14, 18], fill=C("fbf7ee")); d.line([(14, 16), (14, 8)], fill=C("fbf7ee"))
    for x in (20, 27, 33):   # where the others were
        d.point((x, 19), fill=C("8b8d8c")); d.point((x + 1, 20), fill=C("8b8d8c"))
    return im


def nursery_chair():
    """The chair from the nursery, where he sat for thirty years. Plain. A poor sort of chair for a king."""
    im = img(34, 52); d = ImageDraw.Draw(im)
    d.rectangle([6, 4, 10, 51], fill=C("7c634f"), outline=C("082230")); d.rectangle([24, 4, 28, 51], fill=C("7c634f"), outline=C("082230"))
    for y in (8, 16, 24):
        d.rectangle([10, y, 24, y + 3], fill=C("a87755"), outline=C("082230"))
    d.rectangle([4, 30, 30, 35], fill=C("a87755"), outline=C("082230"))
    d.rectangle([5, 35, 8, 51], fill=C("463b36")); d.rectangle([26, 35, 29, 51], fill=C("463b36"))
    d.line([(8, 30), (26, 30)], fill=C("e3c48e"))   # worn pale where somebody sat
    return im


def year_clock():
    """The Year-Clock, going. The key is in it."""
    im = img(92, 150); m = Mask((92, 150))
    m.rect(34, 78, 57, 149); m.rect(24, 138, 67, 149)
    put(im, m, DARK); im = outline(im); d = ImageDraw.Draw(im)
    d.ellipse([4, 2, 87, 85], fill=C("3f3d54"), outline=C("082230")); d.ellipse([10, 8, 81, 79], fill=C("ecd5c0"), outline=C("463b36"))
    for k in range(12):
        a = k * math.pi / 6
        d.line([(46 + math.sin(a) * 28, 44 - math.cos(a) * 28), (46 + math.sin(a) * 33, 44 - math.cos(a) * 33)], fill=C("082230"), width=2)
    d.line([(46, 44), (52, 20)], fill=C("082230"), width=3); d.line([(46, 44), (64, 50)], fill=C("082230"), width=2)   # a little after midnight
    d.ellipse([43, 41, 49, 47], fill=C("b5ae5e"))
    d.ellipse([40, 100, 52, 112], outline=C("fede5e"), width=2); d.rectangle([45, 110, 47, 126], fill=C("fede5e"))   # the key, turned
    d.rectangle([47, 118, 52, 120], fill=C("fede5e")); d.rectangle([47, 123, 51, 125], fill=C("fede5e"))
    return im


def remnant():
    """What is left where a Keeper fell: a folded cloak, and one thing set down on it."""
    im = img(36, 18); m = Mask((36, 18))
    m.poly([(2, 17), (6, 9), (16, 6), (30, 8), (34, 17)])
    put(im, m, ramp("3f3d54", "6e7980", "b1b3b4")); im = outline(im); d = ImageDraw.Draw(im)
    d.line([(8, 12), (28, 11)], fill=C("3f3d54")); d.line([(12, 15), (30, 14)], fill=C("3f3d54"))
    d.rectangle([15, 4, 21, 8], fill=C("fede5e"), outline=C("082230")); d.point((18, 6), fill=C("fbf7ee"))
    return im


def build():
    save(remnant(), "props/remnant.png")
    save(nursery_chair(), "props/nursery_chair.png")
    save(year_clock(), "props/year_clock.png")
    save(name_wall(), "props/name_wall.png")
    save(tal_stone(), "props/tal_stone.png")
    save(bell_mould(), "props/bell_mould.png")
    save(hawk_perch(), "props/hawk_perch.png")
    save(hymn_board(), "props/hymn_board.png")
    save(keeper_seat(), "props/keeper_seat.png")
    save(kings_seat(), "props/kings_seat.png")
    save(seat_candle(), "props/seat_candle.png")
    save(numers_desk(), "props/numers_desk.png")
    save(hart_cairn(), "props/hart_cairn.png")
    save(physic_case(), "props/physic_case.png")
    save(kings_camp(), "props/kings_camp.png")
    save(gardeners_stone(), "props/gardeners_stone.png")
    save(first_stone(), "props/first_stone.png")
    save(warm_fire(), "props/warm_fire.png")
    save(toy_horse(), "props/toy_horse.png")
    save(supper_tray(), "props/supper_tray.png")
    save(hourglass(), "props/hourglass.png")
    save(maren_chair(0), "props/maren_chair.png")
    save(maren_chair(1), "props/maren_chair_lit.png")
    calstone()
    for i in range(3):
        save(tally_stone(i + 1), "props/tally_stone%d.png" % i)
    save(cold_fire(), "props/cold_fire.png")
    save(tam_hut(), "props/tam_hut.png")
    save(pear_tree(), "props/pear_tree.png")
    save(garden_bench(), "props/garden_bench.png")
    save(year_socket(), "props/year_socket.png")
    save(stopped_clock(0), "props/stopped_clock0.png")
    save(stopped_clock(1), "props/stopped_clock1.png")
    save(pendulum(), "props/pendulum.png")
    save(arena_hollow_king(), "props/arena_hollow_king.png")
