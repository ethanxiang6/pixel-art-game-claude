"""The twelve memories, each painted as its own scene: one for every month of the princess's last
year, shown when the Keeper of that month is released (data/cutscenes.gd, docs/STORY.md section 4).

Every panel is drawn in greys, by lightness alone, and then washed into the faded brown of an old
day by scenes.toned(). The figures are the game's own sprites; everything they stand in is drawn
here, and no two panels share a setting."""
import math
import random

from PIL import Image, ImageDraw

import scenes
from scenes import GROUND, H, MEMORY, W, frame, glow, stand, toned, vignette
from px import C, save

L = ["141414", "383838", "575757", "767676", "989898", "c4c4c4", "ededed"]   # seven greys, dark to light
YS = scenes.YSMAY[0]


def g(k):
    return C(L[max(0, min(6, k))])


def canvas(k):
    return Image.new("RGBA", (W, H), g(k))


def finish(im, name, lift=0.04, vig=0.7):
    save(vignette(toned(im, MEMORY, lift), vig), "scenes/%s.png" % name)


def bricks(d, x0, y0, x1, y1, base, line, bw=44, bh=18):
    d.rectangle([x0, y0, x1, y1], fill=g(base))
    for r, y in enumerate(range(y0, y1, bh)):
        d.line([(x0, y), (x1, y)], fill=g(line))
        for x in range(x0 + (bw // 2 if r % 2 else 0), x1, bw):
            d.line([(x, y), (x, min(y1, y + bh))], fill=g(line))


def january():
    """Orrin takes her down a great many stairs to look at the dark."""
    im = canvas(0); d = ImageDraw.Draw(im)
    d.polygon([(0, 0), (300, 0), (150, 150), (0, 190)], fill=g(1))                   # what light there is comes from above and behind
    d.rectangle([40, 20, 130, 150], fill=g(4)); d.rectangle([52, 32, 118, 150], fill=g(5))   # the door they came in by
    for k in range(13):                                                                # the stair, going down and away
        x = 120 + k * 64; y = 150 + k * 16
        d.rectangle([x, y, x + 70, H], fill=g(1)); d.rectangle([x, y, x + 70, y + 5], fill=g(3 if k < 6 else 2))
    d.rectangle([330, GROUND, 620, H], fill=g(1)); d.rectangle([330, GROUND, 620, GROUND + 6], fill=g(3))   # the landing they stop on
    for k in range(7):                                                                 # and below it, more stair than the lamp can reach
        d.line([(640 + k * 44, GROUND + 14 + k * 6), (700 + k * 44, GROUND + 14 + k * 6)], fill=g(1))
    stand(im, frame(YS, scale=3), 420)
    stand(im, frame("folk_last_lantern_elder", scale=3, flip=True), 540)
    d = ImageDraw.Draw(im)
    d.line([(520, GROUND - 96), (508, GROUND - 150)], fill=g(2), width=3)             # his arm, and the lamp held up for her
    d.rectangle([498, GROUND - 176, 518, GROUND - 150], fill=g(2)); d.rectangle([502, GROUND - 172, 514, GROUND - 154], fill=g(6))
    glow(im, 508, GROUND - 162, 150, "ededed", 120)
    finish(im, "memory_january", 0.0, 0.85)


def february():
    """Brannoch's forge: her arms shaking on the bellows, the blade drawn out white."""
    im = canvas(1); d = ImageDraw.Draw(im)
    bricks(d, 0, 0, W, GROUND, 1, 0)
    d.rectangle([0, GROUND, W, H], fill=g(0)); d.line([(0, GROUND), (W, GROUND)], fill=g(2), width=2)
    d.rectangle([640, 120, 900, GROUND], fill=g(2)); d.pieslice([680, 150, 860, 330], 180, 360, fill=g(0)); d.rectangle([680, 240, 860, GROUND], fill=g(0))   # the hearth
    d.polygon([(700, GROUND), (730, 280), (770, 250), (810, 284), (840, GROUND)], fill=g(5)); d.polygon([(735, GROUND), (760, 296), (770, 280), (790, 300), (806, GROUND)], fill=g(6))
    d.rectangle([640, 80, 900, 122], fill=g(2)); d.polygon([(700, 80), (740, 0), (800, 0), (840, 80)], fill=g(2))      # hood and flue
    for x, h in ((80, 70), (120, 100), (160, 60), (200, 90)):                                                             # tongs and hammers on their hooks
        d.line([(x, 60), (x, 60 + h)], fill=g(3), width=3); d.rectangle([x - 8, 60 + h, x + 8, 70 + h], fill=g(3))
    d.rectangle([40, 52, 240, 58], fill=g(0))
    d.polygon([(250, GROUND - 60), (360, GROUND - 90), (360, GROUND - 30)], fill=g(3)); d.rectangle([356, GROUND - 68, 420, GROUND - 52], fill=g(2))   # the bellows
    d.rectangle([240, GROUND - 30, 380, GROUND], fill=g(2))
    d.polygon([(470, GROUND - 60), (590, GROUND - 60), (566, GROUND - 40), (560, GROUND), (500, GROUND), (494, GROUND - 40)], fill=g(0))               # the anvil
    d.rectangle([462, GROUND - 68, 600, GROUND - 58], fill=g(3)); d.polygon([(600, GROUND - 68), (640, GROUND - 62), (600, GROUND - 58)], fill=g(3))
    d.line([(480, GROUND - 72), (596, GROUND - 74)], fill=g(6), width=4)                                                 # the blade, white from the fire
    glow(im, 540, GROUND - 74, 80, "ededed", 110); glow(im, 770, 290, 190, "ededed", 110)
    stand(im, frame(YS, scale=3), 280)
    stand(im, frame("folk_smith", scale=3, flip=True), 610)
    finish(im, "memory_february", 0.02, 0.75)


def march():
    """The high stair, a wind you can lean on, and a hawk that will not fly."""
    im = canvas(5); d = ImageDraw.Draw(im); rnd = random.Random(3)
    for y in range(0, 200, 4):
        d.rectangle([0, y, W, y + 4], fill=g(5 if (y // 4) % 9 else 6))
    for k in range(16):                                                # cloud tops, far below
        x = rnd.randint(-40, W); y = rnd.randint(250, 330); r = rnd.randint(40, 90)
        d.ellipse([x, y, x + r * 2, y + r], fill=g(6))
    d.rectangle([0, 330, W, H], fill=g(6))
    d.polygon([(0, H), (0, GROUND - 60), (140, GROUND - 60), (140, GROUND), (760, GROUND), (760, H)], fill=g(2))   # the head of the stair
    d.rectangle([140, GROUND, 760, GROUND + 6], fill=g(4))
    for k in range(5):
        d.rectangle([760 + k * 26, GROUND + k * 9, 790 + k * 26, H], fill=g(2)); d.rectangle([760 + k * 26, GROUND + k * 9, 790 + k * 26, GROUND + k * 9 + 4], fill=g(3))
    for x in range(150, 760, 60):                                      # the balustrade
        d.rectangle([x, GROUND - 46, x + 10, GROUND], fill=g(3))
    d.rectangle([140, GROUND - 52, 760, GROUND - 44], fill=g(3))
    d.line([(90, GROUND - 60), (90, 40)], fill=g(1), width=5)          # a pennant, streaming
    d.polygon([(92, 44), (250, 60), (200, 76), (260, 96), (92, 90)], fill=g(1))
    stand(im, frame(YS, scale=3), 400)
    stand(im, frame("folk_skyhaven_woman", scale=3, flip=True), 560)
    d = ImageDraw.Draw(im)
    d.line([(420, GROUND - 92), (452, GROUND - 120)], fill=g(2), width=5)                                       # her gloved arm, held out
    d.polygon([(446, GROUND - 124), (458, GROUND - 160), (476, GROUND - 150), (470, GROUND - 122)], fill=g(1)) # the hawk, gripping
    d.polygon([(458, GROUND - 160), (466, GROUND - 172), (476, GROUND - 162)], fill=g(1)); d.point((470, GROUND - 164), fill=g(6))
    d.line([(476, GROUND - 150), (492, GROUND - 132)], fill=g(1), width=3)
    for (x, y, s) in ((700, 90, 16), (780, 130, 10), (640, 60, 8)):    # others, already gone
        d.line([(x - s, y - s // 2), (x, y), (x + s, y - s // 2)], fill=g(1), width=2)
    finish(im, "memory_march", 0.08, 0.5)


def april():
    """The garden behind the nursery: the old pear cut to a stump, and a slip of it set in the ground."""
    im = canvas(5); d = ImageDraw.Draw(im); rnd = random.Random(4)
    bricks(d, 0, 110, W, GROUND, 3, 2, 52, 20)
    d.rectangle([0, 96, W, 112], fill=g(2))
    for x in range(0, W, 46):                                          # ivy along the top of the wall
        d.ellipse([x, 84 + rnd.randint(0, 10), x + 60, 124 + rnd.randint(0, 16)], fill=g(1))
    d.rectangle([110, 150, 230, 290], fill=g(1)); d.rectangle([120, 160, 220, 290], fill=g(5))            # the nursery window
    d.line([(170, 160), (170, 290)], fill=g(1), width=5); d.line([(120, 222), (220, 222)], fill=g(1), width=5)
    d.rectangle([0, GROUND, W, H], fill=g(2))
    for x in range(0, W, 9):
        d.line([(x, GROUND), (x + rnd.randint(-3, 3), GROUND - rnd.randint(3, 10))], fill=g(1))
    d.polygon([(600, GROUND), (608, GROUND - 70), (626, GROUND - 78), (668, GROUND - 76), (682, GROUND - 66), (690, GROUND)], fill=g(1))   # the stump
    d.ellipse([606, GROUND - 86, 684, GROUND - 62], fill=g(4)); d.ellipse([622, GROUND - 82, 668, GROUND - 68], outline=g(2)); d.ellipse([636, GROUND - 78, 654, GROUND - 72], outline=g(2))
    d.ellipse([440, GROUND - 10, 540, GROUND + 14], fill=g(0))                                             # turned earth
    d.line([(490, GROUND), (490, GROUND - 74)], fill=g(1), width=3)                                         # the slip, staked and tied
    d.line([(476, GROUND + 4), (478, GROUND - 90)], fill=g(4), width=4); d.line([(478, GROUND - 46), (490, GROUND - 50)], fill=g(6), width=2)
    for (dx, dy) in ((-14, -70), (12, -78), (-10, -54)):
        d.ellipse([490 + dx - 8, GROUND + dy - 5, 490 + dx + 8, GROUND + dy + 5], fill=g(1))
    d.line([(750, GROUND + 6), (770, GROUND - 90)], fill=g(1), width=5); d.polygon([(738, GROUND + 14), (764, GROUND + 14), (760, GROUND - 14), (746, GROUND - 14)], fill=g(3))   # a spade, left standing
    d.polygon([(820, GROUND), (826, GROUND - 40), (876, GROUND - 40), (884, GROUND)], fill=g(4)); d.line([(876, GROUND - 30), (910, GROUND - 52)], fill=g(4), width=6)                # a can
    for _ in range(40):                                                 # last year's blossom, still on the grass
        x, y = rnd.randint(540, 760), rnd.randint(GROUND + 2, H - 8)
        d.rectangle([x, y, x + 3, y + 3], fill=g(6))
    stand(im, frame(YS, scale=3), 400)
    stand(im, frame("folk_hrimhold_elder", scale=3, flip=True), 570)
    finish(im, "memory_april", 0.08, 0.55)


def may():
    """The feast, the whole hall at one table, and Garran, who will not sit down."""
    im = canvas(2); d = ImageDraw.Draw(im); rnd = random.Random(5)
    for x in range(40, W, 184):                                         # tall windows between the piers
        d.rectangle([x + 40, 30, x + 130, 230], fill=g(5)); d.pieslice([x + 40, -15, x + 130, 75], 180, 360, fill=g(5))
        d.line([(x + 85, 0), (x + 85, 230)], fill=g(2), width=4)
        d.rectangle([x - 14, 0, x + 14, GROUND], fill=g(3)); d.rectangle([x - 20, GROUND - 24, x + 20, GROUND], fill=g(3))
    for x in (270, 640):                                                # banners
        d.polygon([(x, 0), (x + 70, 0), (x + 70, 150), (x + 35, 120), (x, 150)], fill=g(1)); d.ellipse([x + 22, 40, x + 48, 66], outline=g(4), width=3)
    d.rectangle([0, GROUND, W, H], fill=g(1))
    for k in range(11):                                                 # the hall, seated, down the far side of the table
        x = 150 + k * 62
        d.ellipse([x - 12, GROUND - 124, x + 12, GROUND - 100], fill=g(1)); d.polygon([(x - 24, GROUND - 60), (x - 16, GROUND - 100), (x + 16, GROUND - 100), (x + 24, GROUND - 60)], fill=g(1))
    d.rectangle([90, GROUND - 68, 870, GROUND - 54], fill=g(5)); d.rectangle([90, GROUND - 54, 870, GROUND - 46], fill=g(3))   # the board
    for x in (110, 480, 850):
        d.rectangle([x - 8, GROUND - 46, x + 8, GROUND], fill=g(1))
    for k in range(12):                                                 # what is on it
        x = 130 + k * 60 + rnd.randint(-6, 6)
        kind = k % 4
        if kind == 0:
            d.ellipse([x - 16, GROUND - 78, x + 16, GROUND - 66], fill=g(6))
        elif kind == 1:
            d.rectangle([x - 4, GROUND - 92, x + 4, GROUND - 68], fill=g(4)); d.ellipse([x - 7, GROUND - 100, x + 7, GROUND - 88], fill=g(4))
        elif kind == 2:
            d.rectangle([x - 2, GROUND - 104, x + 2, GROUND - 68], fill=g(6)); d.polygon([(x - 3, GROUND - 104), (x, GROUND - 116), (x + 3, GROUND - 104)], fill=g(6)); glow(im, x, GROUND - 110, 30, "ededed", 90); d = ImageDraw.Draw(im)
        else:
            d.pieslice([x - 22, GROUND - 96, x + 22, GROUND - 52], 180, 360, fill=g(3)); d.ellipse([x - 26, GROUND - 76, x + 26, GROUND - 66], fill=g(6))
    stand(im, frame(YS, scale=3), 190)
    stand(im, frame("folk_deepforge_man", scale=3, flip=True), 760)
    d = ImageDraw.Draw(im)
    d.line([(742, GROUND - 92), (716, GROUND - 76)], fill=g(6), width=3)   # the carving knife
    finish(im, "memory_may", 0.04, 0.6)


def june():
    """Noon on the Coronation Stone, and her uncle will not let her put the spear down."""
    im = canvas(6); d = ImageDraw.Draw(im); rnd = random.Random(6)
    d.ellipse([400, -90, 560, 70], fill=g(6))
    for k in range(18):                                                  # the sun, straight overhead
        a = k * math.pi / 18.0
        d.line([(480 + math.cos(a) * 100, -10 + math.sin(a) * 100), (480 + math.cos(a) * (150 + (k % 3) * 30), -10 + math.sin(a) * (150 + (k % 3) * 30))], fill=g(5), width=3)
    d.polygon([(0, 250), (220, 210), (430, 250), (640, 204), (W, 240), (W, H), (0, H)], fill=g(5))                # dunes
    d.polygon([(0, 300), (300, 270), (560, 300), (820, 262), (W, 280), (W, H), (0, H)], fill=g(4))
    d.polygon([(250, H), (286, GROUND - 6), (330, GROUND - 12), (640, GROUND - 12), (690, GROUND - 4), (730, H)], fill=g(2))   # the Stone
    d.polygon([(286, GROUND - 6), (330, GROUND - 12), (640, GROUND - 12), (690, GROUND - 4), (660, GROUND + 4), (310, GROUND + 4)], fill=g(4))
    for (x, y) in ((360, GROUND + 20), (520, GROUND + 28), (610, GROUND + 16), (300, GROUND + 34)):
        d.line([(x, y), (x + rnd.randint(10, 26), y + rnd.randint(6, 18))], fill=g(1))
    for x in (410, 580):                                                  # no shadow to speak of, at noon
        d.ellipse([x - 26, GROUND - 14, x + 26, GROUND - 6], fill=g(1))
    stand(im, frame(YS, scale=3), 410, GROUND - 10)
    stand(im, frame("folk_tal_oasis_guard", scale=3, flip=True), 580, GROUND - 10)
    d = ImageDraw.Draw(im)
    d.line([(446, GROUND - 6), (384, GROUND - 190)], fill=g(1), width=4); d.polygon([(384, GROUND - 190), (376, GROUND - 216), (394, GROUND - 204)], fill=g(1))   # her spear
    d.line([(612, GROUND - 6), (630, GROUND - 180)], fill=g(1), width=4)                                                                                         # his, grounded
    finish(im, "memory_june", 0.12, 0.4)


def july():
    """The deep workings: Durra carries her through them on her shoulders."""
    im = canvas(0); d = ImageDraw.Draw(im); rnd = random.Random(7)
    for k in range(7):                                                    # the timbers, set after set, going away down the drift
        s = 1.0 - k * 0.12
        cx, top, wd = 480 + k * 16, int(GROUND - 300 * s), int(430 * s)
        d.rectangle([cx - wd, top, cx - wd + int(26 * s), GROUND], fill=g(2 if k < 3 else 1))
        d.rectangle([cx + wd - int(26 * s), top, cx + wd, GROUND], fill=g(2 if k < 3 else 1))
        d.rectangle([cx - wd - 10, top - int(22 * s), cx + wd + 10, top], fill=g(3 if k < 3 else 1))
        if k % 2 == 0:
            lx, ly = cx - wd + int(60 * s), top + int(30 * s)
            d.line([(lx, top), (lx, ly)], fill=g(2)); d.rectangle([lx - 5, ly, lx + 5, ly + 12], fill=g(6)); glow(im, lx, ly + 6, int(90 * s), "ededed", 110); d = ImageDraw.Draw(im)
    d.rectangle([0, GROUND, W, H], fill=g(1))
    d.line([(60, H), (560, GROUND)], fill=g(3), width=3); d.line([(420, H), (600, GROUND)], fill=g(3), width=3)     # the rails
    for k in range(9):
        d.line([(90 + k * 54, H - k * 5), (260 + k * 40, H - k * 5 - 2)], fill=g(2), width=3)
    for _ in range(26):
        x, y = rnd.randint(0, W), rnd.randint(GROUND + 4, H - 4)
        d.rectangle([x, y, x + rnd.randint(3, 9), y + 3], fill=g(0))
    stand(im, frame("folk_deepforge_woman", scale=3), 470)
    stand(im, frame(YS, scale=3), 470, GROUND - 104)                      # up on her shoulders, as when she was six
    finish(im, "memory_july", 0.0, 0.8)


def august():
    """The city wall at evening: Bryn walks her the length of it and names every tower."""
    im = canvas(4); d = ImageDraw.Draw(im); rnd = random.Random(8)
    for y in range(0, 260, 6):
        d.rectangle([0, y, W, y + 6], fill=g(4 + (1 if y > 120 else 0) + (1 if y > 200 else 0)))
    d.ellipse([110, 190, 210, 290], fill=g(6))                            # the sun, going
    for k in range(26):                                                   # the roofs of the city, below and behind
        x = k * 38 + rnd.randint(-6, 6); hgt = rnd.randint(20, 56)
        d.polygon([(x, 300), (x + 20, 300 - hgt), (x + 40, 300)], fill=g(3)); d.rectangle([x, 300, x + 40, GROUND], fill=g(3))
    for k, (x, hgt) in enumerate(((560, 210), (720, 160), (840, 120), (920, 90))):   # the towers, each a little further along the wall
        w2 = 46 - k * 8
        d.rectangle([x - w2, GROUND - hgt, x + w2, GROUND], fill=g(2)); d.polygon([(x - w2 - 8, GROUND - hgt), (x, GROUND - hgt - 60 + k * 8), (x + w2 + 8, GROUND - hgt)], fill=g(1))
        d.line([(x, GROUND - hgt - 60 + k * 8), (x, GROUND - hgt - 86 + k * 8)], fill=g(1), width=2); d.polygon([(x, GROUND - hgt - 86 + k * 8), (x + 22, GROUND - hgt - 78 + k * 8), (x, GROUND - hgt - 70 + k * 8)], fill=g(1))
        d.rectangle([x - 5, GROUND - hgt + 30, x + 5, GROUND - hgt + 50], fill=g(5))
    d.rectangle([0, GROUND - 40, W, GROUND], fill=g(2))                    # the parapet, between them and the drop
    for x in range(0, W, 64):
        d.rectangle([x, GROUND - 70, x + 34, GROUND - 40], fill=g(2)); d.rectangle([x, GROUND - 70, x + 34, GROUND - 66], fill=g(4))
    d.rectangle([0, GROUND, W, H], fill=g(1)); d.rectangle([0, GROUND, W, GROUND + 5], fill=g(3))
    for x in range(0, W, 80):
        d.line([(x, GROUND + 5), (x - 20, H)], fill=g(0))
    stand(im, frame(YS, scale=3), 330)
    stand(im, frame("folk_aurelle_guard", scale=3), 250)
    d = ImageDraw.Draw(im)
    d.line([(280, GROUND - 96), (330, GROUND - 120)], fill=g(1), width=4)   # his arm, pointing them out
    finish(im, "memory_august", 0.06, 0.55)


def september():
    """In bed now, most days. Numer sits beside it with her counting frame, and they count."""
    im = scenes.floor(canvas(4), "383838")
    scenes.sickroom(im)
    scenes.window(im, 780, 60, col="767676")
    scenes.bed(im, 330)
    d = ImageDraw.Draw(im)
    d.rectangle([548, GROUND - 150, 700, GROUND - 40], outline=g(1), width=6)          # the counting frame, on its stand
    d.line([(560, GROUND - 40), (540, GROUND)], fill=g(1), width=5); d.line([(688, GROUND - 40), (708, GROUND)], fill=g(1), width=5)
    for r in range(4):
        y = GROUND - 132 + r * 26
        d.line([(554, y), (694, y)], fill=g(2), width=2)
        for k in range(8):                                                             # most of the beads are over on the one side now
            x = 566 + k * 13 if (r, k) not in ((3, 6), (3, 7), (2, 7)) else 600 + k * 13
            d.ellipse([x - 6, y - 7, x + 6, y + 7], fill=g(1))
    d.rectangle([488, GROUND - 60, 530, GROUND - 52], fill=g(2)); d.rectangle([504, GROUND - 52, 512, GROUND], fill=g(2))   # a stool, and a candle on it
    d.rectangle([506, GROUND - 84, 512, GROUND - 60], fill=g(6)); glow(im, 509, GROUND - 90, 60, "ededed", 100)
    stand(im, frame("folk_astral_court_woman", scale=3, flip=True), 770)
    finish(im, "memory_september", 0.02, 0.7)


def october():
    """They carry her down to the bell, because she asked, and Tollan lets her ring the evening."""
    im = canvas(1); d = ImageDraw.Draw(im)
    bricks(d, 0, 0, W, GROUND, 1, 0, 60, 24)
    for x in (120, 760):                                                   # the louvres, with the last of the light in them
        d.rectangle([x, 60, x + 80, 250], fill=g(0))
        for y in range(70, 250, 22):
            d.polygon([(x + 4, y + 12), (x + 76, y), (x + 76, y + 6), (x + 4, y + 18)], fill=g(4))
    d.rectangle([0, 14, W, 40], fill=g(0)); d.rectangle([440, 0, 520, 60], fill=g(0))      # the headstock
    scenes.bell(im, 480, 46, 1.25)
    d = ImageDraw.Draw(im)
    d.line([(556, 60), (560, GROUND - 110), (372, GROUND - 96)], fill=g(5), width=4)       # the rope, down to her two hands
    d.rectangle([0, GROUND, W, H], fill=g(0))
    for x in range(0, W, 70):
        d.line([(x, GROUND), (x, H)], fill=g(1)); d.line([(0, GROUND), (W, GROUND)], fill=g(2), width=2)
    d.rectangle([250, GROUND - 40, 330, GROUND], fill=g(2)); d.rectangle([244, GROUND - 46, 336, GROUND - 38], fill=g(3))   # the chair they carried her down in
    d.rectangle([250, GROUND - 120, 262, GROUND - 40], fill=g(2))
    stand(im, frame(YS, scale=3), 350)
    stand(im, frame("folk_deepforge_elder", scale=3, flip=True), 660)
    finish(im, "memory_october", 0.02, 0.75)


def november():
    """First snow. The hound comes back alone, and lies down under her window."""
    im = canvas(4); d = ImageDraw.Draw(im); rnd = random.Random(11)
    d.rectangle([0, 0, W, 250], fill=g(4))
    d.polygon([(420, 250), (640, 196), (800, 220), (W, 190), (W, 270), (420, 270)], fill=g(5))     # the ridge she rode out over
    for x in (700, 760, 880):                                                                         # bare trees on it
        d.line([(x, 222), (x, 170)], fill=g(2), width=3); d.line([(x, 190), (x - 14, 170)], fill=g(2)); d.line([(x, 182), (x + 12, 164)], fill=g(2))
    d.rectangle([0, 0, 400, GROUND], fill=g(2))                                                        # the nursery wall
    for y in range(0, GROUND, 22):
        d.line([(0, y), (400, y)], fill=g(1))
    d.rectangle([130, 70, 290, 250], fill=g(1)); d.rectangle([142, 82, 278, 250], fill=g(6))         # her window, lit
    d.line([(210, 82), (210, 250)], fill=g(1), width=6); d.line([(142, 160), (278, 160)], fill=g(1), width=6)
    d.ellipse([176, 180, 206, 210], fill=g(1)); d.polygon([(160, 250), (170, 214), (212, 214), (222, 250)], fill=g(1))   # and her in it, watching
    glow(im, 210, 170, 170, "ededed", 80); d = ImageDraw.Draw(im)
    d.rectangle([118, 250, 302, 262], fill=g(6))                                                       # snow on the sill
    d.rectangle([0, GROUND, W, H], fill=g(6))
    d.polygon([(0, GROUND), (400, GROUND - 14), (W, GROUND), (W, GROUND + 8), (0, GROUND + 8)], fill=g(6))
    scenes.hound(im, 250, GROUND - 4, col="575757")
    d = ImageDraw.Draw(im)
    for k in range(9):                                                                                 # one line of prints, coming in
        d.ellipse([400 + k * 56, GROUND + 10 + (k % 2) * 6, 408 + k * 56, GROUND + 15 + (k % 2) * 6], fill=g(4))
    for _ in range(170):
        x, y = rnd.randint(0, W), rnd.randint(0, H)
        d.rectangle([x, y, x + 2, y + 2], fill=g(6))
    finish(im, "memory_november", 0.08, 0.5)


def december():
    """She cannot kneel, so Cassiel does. On the last night her father asks him to hold it still."""
    im = scenes.floor(canvas(4), "383838")
    scenes.sickroom(im)
    scenes.window(im, 800, 60, col="141414")
    d = ImageDraw.Draw(im)
    d.rectangle([40, 70, 150, GROUND], fill=g(0))                          # the door, and who is standing in it
    stand(im, frame("folk_aurelle_elder", scale=3, sil="1c1c1c"), 96)
    scenes.bed(im, 400)
    d = ImageDraw.Draw(im)
    d.polygon([(318, GROUND - 78), (372, GROUND - 86), (410, GROUND - 78), (372, GROUND - 66)], fill=g(4))   # the breastplate she asked to be dressed in
    stand(im, frame("folk_astral_court_guard", scale=3, flip=True), 640, GROUND + 46)   # down on one knee beside the bed
    d = ImageDraw.Draw(im)
    d.rectangle([560, GROUND, 720, H], fill=g(3))
    d.line([(612, GROUND - 62), (392, GROUND - 74)], fill=g(6), width=4)   # the flat of the sword, laid where her shoulder is
    d.line([(612, GROUND - 72), (612, GROUND - 50)], fill=g(5), width=5)
    d.rectangle([760, GROUND - 60, 800, GROUND - 52], fill=g(2)); d.rectangle([776, GROUND - 52, 784, GROUND], fill=g(2))
    d.rectangle([777, GROUND - 86, 783, GROUND - 60], fill=g(6)); glow(im, 780, GROUND - 92, 70, "ededed", 110)
    finish(im, "memory_december", 0.0, 0.8)


def build():
    for f in (january, february, march, april, may, june, july, august, september, october, november, december):
        f()
