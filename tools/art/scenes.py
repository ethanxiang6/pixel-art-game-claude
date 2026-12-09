"""Cutscene panels: the painted stills the story is told in (see docs/STORY.md, section 7).

Each panel is 960x400 and is composed here from the game's own backdrops and figures plus whatever
that scene needs drawn for it (a bed, a bell, a ring of stones, a key). Memories are pushed into a
single faded ramp, because that is how thirty-year-old days look. Saved to assets/sprites/scenes.
"""
import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw

import px
from px import C, SPR, save

W, H = 960, 400
GROUND = 352
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]], float) / 16.0 - 0.5

SKY = {"meadow": ("70b3e4", "c2d9fa"), "wood": ("2e5c69", "92afa0"), "moor": ("3f3d54", "83a2cd"), "autumn": ("c1523c", "f5af51"),
       "snow": ("83a2cd", "d6dfeb"), "jungle": ("155f4e", "68d081"), "desert": ("f89646", "faeda0"), "cave": ("031a39", "13304b"),
       "deep": ("031a39", "3f3d54"), "sky": ("418dc1", "c2d9fa"), "heaven": ("e3c48e", "fbf7ee"), "ash": ("421c2b", "c1523c"), "abyss": ("031a39", "13304b")}
MEMORY = ["082230", "3f3d54", "5c3e54", "7c634f", "a87755", "e3c48e", "f5e7c3"]
NIGHT = ["031a39", "082230", "13304b", "2f4671", "4b6797", "83a2cd", "c2d9fa"]
FROST = ["031a39", "13304b", "2d648d", "418dc1", "9ac9e5", "c2d9fa", "fbf7ee"]
DAWN = ["421c2b", "78313c", "c1523c", "f89646", "f5af51", "fede5e", "faeda0"]


def backdrop(region, shift=0):
    im = Image.new("RGBA", (W, H))
    top, bot = C(SKY[region][0]), C(SKY[region][1])
    d = ImageDraw.Draw(im)
    for y in range(H):
        t = y / (H - 1)
        d.line([(0, y), (W, y)], fill=tuple(int(top[i] + (bot[i] - top[i]) * t) for i in range(3)) + (255,))
    for i in range(5):
        path = os.path.join(SPR, "bg", "%s_%d.png" % (region, i))
        if os.path.exists(path):
            layer = Image.open(path).convert("RGBA")
            im.alpha_composite(layer.crop((0, 540 - H - shift, W, 540 - shift)))
    return im


def floor(im, col="082230", top=GROUND):
    ImageDraw.Draw(im).rectangle([0, top, W, H], fill=C(col))
    return im


def toned(im, ramp, lift=0.0):
    """Everything in one faded ramp: luminance picks the step, with a little dither."""
    a = np.asarray(im.convert("RGBA")).astype(float)
    lum = (a[..., 0] * 0.3 + a[..., 1] * 0.59 + a[..., 2] * 0.11) / 255.0 + lift
    n = len(ramp)
    lum = lum + np.tile(BAYER, (H // 4 + 1, W // 4 + 1))[:im.height, :im.width] / n * 0.8
    idx = np.clip((lum * n).astype(int), 0, n - 1)
    pal = np.array([C(h)[:3] for h in ramp], np.uint8)
    out = np.zeros(a.shape, np.uint8)
    out[..., :3] = pal[idx]
    out[..., 3] = a[..., 3].astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def vignette(im, amount=0.55):
    a = np.asarray(im).astype(float)
    yy, xx = np.mgrid[0:im.height, 0:im.width]
    r = np.sqrt(((xx - im.width / 2) / (im.width / 2)) ** 2 + ((yy - im.height / 2) / (im.height / 2)) ** 2)
    k = 1.0 - np.clip(r - 0.55, 0, 1) * amount
    a[..., :3] *= k[..., None]
    return Image.fromarray(a.astype(np.uint8), "RGBA")


def frame(sheet, anim="idle", col=0, scale=3, flip=False, sil=None):
    """One frame of a character sheet, scaled up for the page. sil paints it as a flat shape."""
    meta = px.META[sheet]
    row = meta["anims"][anim][0]
    im = Image.open(os.path.join(SPR, meta["path"].replace("res://assets/sprites/", ""))).convert("RGBA")
    fw, fh = meta["fw"], meta["fh"]
    f = im.crop((col * fw, row * fh, col * fw + fw, row * fh + fh))
    if sheet.startswith("knight_"):   # the armour is painted in key tones for the shader: give it steel here
        a = np.asarray(f).copy()
        key = (a[..., 3] > 0) & (a[..., 1] < 24) & (np.abs(a[..., 0].astype(int) - a[..., 2].astype(int)) < 24) & (a[..., 0] > 60)
        v = a[..., 0].astype(float) / 255.0
        for i, (lo, hi) in enumerate(((40, 200), (60, 214), (90, 226))):
            a[..., i] = np.where(key, lo + (hi - lo) * v, a[..., i])
        f = Image.fromarray(a, "RGBA")
    if flip:
        f = f.transpose(Image.FLIP_LEFT_RIGHT)
    f = f.crop(f.getbbox())
    f = f.resize((f.width * scale, f.height * scale), Image.NEAREST)
    if sil:
        a = np.asarray(f).copy()
        a[a[..., 3] > 0, :3] = C(sil)[:3]
        f = Image.fromarray(a, "RGBA")
    return f


def stand(im, fig, x, y=GROUND):
    im.alpha_composite(fig, (int(x - fig.width / 2), int(y - fig.height)))


def glow(im, x, y, r, col, a=110):
    g = Image.new("RGBA", im.size)
    d = ImageDraw.Draw(g)
    for k, al in ((1.0, a * 0.35), (0.66, a * 0.6), (0.36, a)):
        d.ellipse([x - r * k, y - r * k, x + r * k, y + r * k], fill=C(col, int(al)))
    im.alpha_composite(g)


# ------------------------------------------------------------------ things drawn for particular scenes

def fire(im, x, y=GROUND, lit=True, size=1.0):
    d = ImageDraw.Draw(im)
    for k in (-1, 1):
        d.line([(x - 22 * size * k, y - 2), (x + 16 * size * k, y - 10 * size)], fill=C("463b36"), width=int(6 * size))
    for sx in (-26, -10, 8, 24):
        d.ellipse([x + sx * size - 7, y - 6, x + sx * size + 7, y + 4], fill=C("57575d"))
    if lit:
        glow(im, x, y - 26 * size, 90 * size, "f89646", 90)
        d = ImageDraw.Draw(im)
        d.polygon([(x - 16 * size, y - 8), (x - 6 * size, y - 46 * size), (x, y - 26 * size), (x + 8 * size, y - 58 * size), (x + 16 * size, y - 8)], fill=C("f89646"))
        d.polygon([(x - 8 * size, y - 8), (x, y - 32 * size), (x + 8 * size, y - 8)], fill=C("fede5e"))


def stone(im, x, h, col="57575d", lit=None, w=30, y=GROUND):
    d = ImageDraw.Draw(im)
    d.polygon([(x - w / 2, y), (x - w / 2 + 4, y - h + 8), (x - 2, y - h), (x + w / 2 - 3, y - h + 10), (x + w / 2, y)], fill=C(col))
    d.line([(x - w / 2 + 4, y - h + 8), (x - 2, y - h), (x + w / 2 - 3, y - h + 10)], fill=C("8b8b89"), width=2)
    if lit:
        glow(im, x, y - h * 0.55, h * 0.5, lit, 120)
        ImageDraw.Draw(im).rectangle([x - 4, y - h * 0.7, x + 4, y - h * 0.4], fill=C(lit))


def bed(im, x, y=GROUND, empty=False):
    d = ImageDraw.Draw(im)
    d.rectangle([x - 150, y - 60, x + 150, y - 34], fill=C("ecd5c0")); d.rectangle([x - 150, y - 40, x + 150, y - 34], fill=C("b5abc0")); d.rectangle([x - 160, y - 34, x + 160, y - 22], fill=C("7c634f"))
    d.rectangle([x - 164, y - 120, x - 148, y], fill=C("463b36")); d.rectangle([x + 148, y - 70, x + 164, y], fill=C("463b36"))
    d.ellipse([x - 140, y - 84, x - 80, y - 54], fill=C("fbf7ee"))
    if empty:
        d.polygon([(x - 70, y - 60), (x + 150, y - 60), (x + 150, y - 50), (x - 40, y - 46)], fill=C("7c634f"))
    else:
        d.polygon([(x - 90, y - 62), (x - 40, y - 82), (x + 140, y - 76), (x + 150, y - 60)], fill=C("7c634f"))
        d.ellipse([x - 128, y - 92, x - 96, y - 62], fill=C("e0a193")); d.polygon([(x - 132, y - 80), (x - 100, y - 96), (x - 92, y - 70), (x - 124, y - 58)], fill=C("a87755"))


def window(im, x, y, w=120, h=170, col="c2d9fa"):
    d = ImageDraw.Draw(im)
    d.rectangle([x - w / 2 - 8, y - 8, x + w / 2 + 8, y + h + 8], fill=C("463b36"))
    d.rectangle([x - w / 2, y, x + w / 2, y + h], fill=C(col))
    d.line([(x, y), (x, y + h)], fill=C("463b36"), width=6); d.line([(x - w / 2, y + h * 0.45), (x + w / 2, y + h * 0.45)], fill=C("463b36"), width=6)


def bell(im, x, y, s=1.0, cracked=False):
    d = ImageDraw.Draw(im)
    d.rectangle([x - 90 * s, y - 12 * s, x + 90 * s, y], fill=C("463b36"))
    d.polygon([(x - 26 * s, y), (x + 26 * s, y), (x + 50 * s, y + 100 * s), (x + 80 * s, y + 150 * s), (x - 80 * s, y + 150 * s), (x - 50 * s, y + 100 * s)], fill=C("b5ae5e"))
    d.polygon([(x - 26 * s, y), (x - 6 * s, y), (x - 34 * s, y + 150 * s), (x - 80 * s, y + 150 * s), (x - 50 * s, y + 100 * s)], fill=C("faeda0"))
    d.rectangle([x - 84 * s, y + 144 * s, x + 84 * s, y + 156 * s], fill=C("847d40"))
    d.ellipse([x - 12 * s, y + 150 * s, x + 12 * s, y + 176 * s], fill=C("463b36"))
    if cracked:
        d.line([(x + 6 * s, y + 30 * s), (x - 4 * s, y + 70 * s), (x + 12 * s, y + 100 * s), (x + 2 * s, y + 144 * s)], fill=C("f89646"), width=3)


def tree(im, x, y=GROUND, s=1.0, blossom=True):
    d = ImageDraw.Draw(im)
    d.polygon([(x - 14 * s, y), (x - 8 * s, y - 120 * s), (x + 8 * s, y - 120 * s), (x + 16 * s, y)], fill=C("463b36"))
    for (bx, by) in ((-60, -150), (50, -160), (-20, -200), (30, -120), (-70, -110)):
        d.line([(x, y - 110 * s), (x + bx * s, y + by * s)], fill=C("463b36"), width=int(6 * s))
    rnd = random.Random(int(x))
    for _ in range(46):
        cx, cy = x + rnd.randint(-110, 110) * s, y + rnd.randint(-240, -100) * s
        r = rnd.randint(14, 30) * s
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=C(rnd.choice(("496e42", "76955d", "8aa34e"))))
    if blossom:
        for _ in range(60):
            cx, cy = x + rnd.randint(-116, 116) * s, y + rnd.randint(-246, -96) * s
            d.rectangle([cx, cy, cx + 4, cy + 4], fill=C(rnd.choice(("fbf7ee", "ecd5c0", "f29279"))))


def clock(im, x, y, r, hour=11.95, col="b1b3b4"):
    d = ImageDraw.Draw(im)
    d.ellipse([x - r, y - r, x + r, y + r], fill=C("3f3d54")); d.ellipse([x - r + 8, y - r + 8, x + r - 8, y + r - 8], fill=C("082230"))
    for k in range(12):
        a = k * math.pi / 6
        d.line([(x + math.sin(a) * (r - 22), y - math.cos(a) * (r - 22)), (x + math.sin(a) * (r - 12), y - math.cos(a) * (r - 12))], fill=C(col), width=4)
    a = hour / 12 * 2 * math.pi
    d.line([(x, y), (x + math.sin(a) * r * 0.5, y - math.cos(a) * r * 0.5)], fill=C(col), width=6)
    a = (hour % 1) * 2 * math.pi
    d.line([(x, y), (x + math.sin(a) * r * 0.74, y - math.cos(a) * r * 0.74)], fill=C("fbf7ee"), width=3)


def chair(im, x, y=GROUND):
    d = ImageDraw.Draw(im)
    d.rectangle([x - 44, y - 190, x + 44, y - 60], fill=C("463b36")); d.rectangle([x - 50, y - 70, x + 50, y - 54], fill=C("7c634f"))
    d.rectangle([x - 48, y - 54, x - 36, y], fill=C("463b36")); d.rectangle([x + 36, y - 54, x + 48, y], fill=C("463b36"))


def hound(im, x, y=GROUND, col="b1b3b4", lying=True):
    d = ImageDraw.Draw(im)
    if lying:
        d.ellipse([x - 70, y - 40, x + 50, y], fill=C(col)); d.ellipse([x + 30, y - 52, x + 82, y - 14], fill=C(col))
        d.polygon([(x + 40, y - 50), (x + 48, y - 72), (x + 58, y - 48)], fill=C(col)); d.rectangle([x + 70, y - 34, x + 96, y - 22], fill=C(col))
        d.rectangle([x - 96, y - 16, x - 60, y - 8], fill=C(col))


def key(im, x, y, s=1.0, col="fede5e"):
    d = ImageDraw.Draw(im)
    d.ellipse([x - 34 * s, y - 34 * s, x + 34 * s, y + 34 * s], outline=C(col), width=int(10 * s))
    d.rectangle([x + 30 * s, y - 6 * s, x + 190 * s, y + 6 * s], fill=C(col))
    for kx in (150, 174):
        d.rectangle([x + kx * s, y + 6 * s, x + (kx + 10) * s, y + 30 * s], fill=C(col))


# ------------------------------------------------------------------ the pages

YSMAY = ("villager_a", "c7a3d9")


def sickroom(im):
    """The nursery wall, behind the bed: so that the bed and who is in it stand out, and the window is a window."""
    d = ImageDraw.Draw(im)
    d.rectangle([0, 34, 960, GROUND], fill=C("a39aa9"))
    d.rectangle([0, 28, 960, 34], fill=C("8b8d8c"))
    d.rectangle([0, GROUND - 60, 960, GROUND - 54], fill=C("8b8d8c"))
    for x in range(60, 960, 150):
        d.line([(x, 34), (x, GROUND - 60)], fill=C("9a93a6"))


def memory(name, region, keeper, draw=None, ysmay_x=360, keeper_x=560, floor_col="3f3d54", bedside=False):
    """One month of the last year: the girl, a Keeper, and whatever they had between them."""
    im = floor(backdrop(region), floor_col)
    if bedside:
        sickroom(im)
    if draw:
        draw(im)
    if bedside:
        bed(im, 330)
    else:
        stand(im, frame(YSMAY[0], scale=3), ysmay_x)
    if keeper:
        stand(im, frame(keeper, scale=3, flip=True), keeper_x)
    save(vignette(toned(im, MEMORY, 0.06), 0.7), "scenes/%s.png" % name)


def extra():
    """Pages for the Year of Trying: the morning Hesper held, and the King's study."""
    # ---- the day that stayed: blossom hanging in the air, a child looking, a king watching
    im = floor(backdrop("meadow"), "2a5432")
    tree(im, 560, s=1.25)
    d = ImageDraw.Draw(im)
    rnd = random.Random(21)
    for _ in range(90):   # every petal exactly where it was
        x, y = rnd.randint(300, 860), rnd.randint(60, GROUND - 10)
        d.rectangle([x, y, x + 4, y + 4], fill=C(rnd.choice(("fbf7ee", "ecd5c0", "f29279"))))
    stand(im, frame(YSMAY[0], scale=3), 400)
    stand(im, frame("folk_hrimhold_elder", scale=3, flip=True), 700)
    stand(im, frame("folk_aurelle_elder", scale=3), 150)
    save(vignette(toned(im, MEMORY, 0.1), 0.6), "scenes/held_morning.png")
    # ---- his study: a desk, a book, one candle, a portrait turned to face the chair
    im = Image.new("RGBA", (960, 400), C("a39aa9"))
    d = ImageDraw.Draw(im)
    for x in range(0, 960, 96):   # panelling
        d.line([(x, 0), (x, GROUND)], fill=C("8b8d8c"), width=3)
    d.rectangle([0, GROUND - 120, 960, GROUND - 112], fill=C("8b8d8c"))
    d.rectangle([0, GROUND - 112, 960, GROUND], fill=C("8b8d8c"))
    d.rectangle([0, GROUND, 960, 400], fill=C("3f3d54"))
    window(im, 790, 60, col="13304b")
    d.rectangle([150, GROUND - 250, 250, GROUND - 130], fill=C("463b36")); d.rectangle([160, GROUND - 240, 240, GROUND - 140], fill=C("b5abc0"))
    d.ellipse([184, GROUND - 226, 216, GROUND - 192], fill=C("e0a193")); d.polygon([(176, GROUND - 142), (188, GROUND - 190), (212, GROUND - 190), (224, GROUND - 142)], fill=C("c7a3d9"))
    d.polygon([(180, GROUND - 216), (200, GROUND - 234), (220, GROUND - 216), (216, GROUND - 204), (184, GROUND - 204)], fill=C("f5af51"))
    chair(im, 470)
    stand(im, frame("folk_aurelle_elder", scale=3), 470, GROUND - 26)
    d = ImageDraw.Draw(im)
    d.rectangle([330, GROUND - 96, 680, GROUND - 78], fill=C("57575d")); d.rectangle([330, GROUND - 78, 680, GROUND - 70], fill=C("3f3d54"))
    d.rectangle([344, GROUND - 70, 362, GROUND], fill=C("3f3d54")); d.rectangle([648, GROUND - 70, 666, GROUND], fill=C("3f3d54"))
    d.polygon([(500, GROUND - 98), (554, GROUND - 108), (556, GROUND - 98)], fill=C("fbf7ee")); d.polygon([(556, GROUND - 98), (558, GROUND - 108), (612, GROUND - 98)], fill=C("ecd5c0"))
    d.line([(556, GROUND - 108), (556, GROUND - 98)], fill=C("463b36"), width=2)
    d.rectangle([632, GROUND - 130, 642, GROUND - 96], fill=C("ecd5c0")); d.polygon([(632, GROUND - 130), (637, GROUND - 148), (642, GROUND - 130)], fill=C("fede5e"))
    glow(im, 637, GROUND - 140, 70, "fbf7ee", 90)
    save(vignette(toned(im, MEMORY, 0.0), 0.7), "scenes/daybook.png")


def last_page():
    """The meadow at dusk, afterwards: somebody else laying the fire, and a knight with nowhere to be."""
    im = floor(backdrop("meadow"), "2a5432")
    fire(im, 430)
    glow(im, 430, GROUND - 30, 150, "f5af51", 90)
    stand(im, frame("fisher", scale=3), 300)
    stand(im, frame("knight_8_sword", scale=3, flip=True), 580)
    chair(im, 800)
    save(vignette(toned(im, DAWN, -0.06), 0.6), "scenes/the_road.png")


def build():
    extra()
    last_page()
    rnd = random.Random(99)
    # ---- the dead fire
    im = floor(backdrop("meadow"), "0d2922")
    fire(im, 470)
    stand(im, frame("elder", scale=3, flip=True, sil="031a39"), 600)
    save(vignette(toned(im, NIGHT, -0.12), 0.8), "scenes/dead_fire_a.png")
    im = floor(backdrop("meadow"), "2a5432")
    fire(im, 470, lit=False)
    stand(im, frame("knight_8_sword", "death", 3, scale=3), 360)
    save(vignette(im, 0.5), "scenes/dead_fire_b.png")

    # ---- the Twelve Stones: all dark, one lit, all lit with the socket shown
    def ring(lit, socket=False):
        img = floor(backdrop("moor"), "1b3740")
        cols = ["9ac9e5", "f89646", "c2d9fa", "68d081", "addb70", "fede5e", "f89646", "e0a193", "c7a3d9", "f5af51", "fbf7ee", "f06376"]
        for k in range(12):
            t = k / 11.0
            x = 90 + t * 780
            h = 150 - abs(t - 0.5) * 120
            stone(img, x, h, "57575d" if k % 2 else "6e7980", cols[k] if k < lit else None, w=44)
        if socket:
            d = ImageDraw.Draw(img)
            d.rectangle([452, GROUND - 26, 508, GROUND], fill=C("3f3d54")); glow(img, 480, GROUND - 30, 60, "fede5e", 120)
            key(img, 440, GROUND - 60, 0.4)
        return img
    save(vignette(ring(0), 0.6), "scenes/ring_dark.png")
    save(vignette(ring(1), 0.6), "scenes/ring_first.png")
    save(vignette(ring(12, True), 0.5), "scenes/ring_full.png")

    # ---- twelve memories
    import memories   # each of the twelve is painted as its own scene
    memories.build()

    # ---- the Road of Fires
    im = floor(backdrop("autumn"), "421c2b")
    for k in range(40):
        t = k / 39.0
        x = 30 + t * 900 + rnd.randint(-6, 6)
        s = 0.35 + 0.65 * abs(math.sin(k * 1.7))
        stone(im, x, 26 + 30 * s, "57575d", w=14 + 8 * s)
        if k % 3 == 0:
            fire(im, x + 22, GROUND, lit=False, size=0.4)
    stand(im, frame("knight_8_sword", scale=3), 180)
    stand(im, frame("folk_aurelle_elder", scale=3, flip=True), 330)
    save(vignette(im, 0.6), "scenes/ten_thousand.png")

    # ---- the postern
    im = floor(backdrop("meadow"), "2c4038")
    d = ImageDraw.Draw(im)
    d.rectangle([520, 60, 960, GROUND], fill=C("6e7980"))
    for y in range(80, GROUND, 28):
        d.line([(520, y), (960, y)], fill=C("57575d"), width=2)
    d.rectangle([660, 150, 780, GROUND], fill=C("463b36")); d.rectangle([672, 162, 768, GROUND], fill=C("031a39"))
    stand(im, frame("folk_aurelle_guard", scale=3, flip=True), 720)
    stand(im, frame("knight_8_sword", scale=3), 380)
    save(vignette(im, 0.6), "scenes/postern.png")

    # ---- the garden
    im = floor(backdrop("meadow"), "2a5432")
    tree(im, 520, s=1.25)
    d = ImageDraw.Draw(im)
    d.rectangle([330, GROUND - 34, 450, GROUND - 26], fill=C("7c634f")); d.rectangle([338, GROUND - 26, 346, GROUND], fill=C("463b36")); d.rectangle([434, GROUND - 26, 442, GROUND], fill=C("463b36"))
    d.line([(360, GROUND - 36), (410, GROUND - 40)], fill=C("a87755"), width=4); d.line([(372, GROUND - 46), (374, GROUND - 28)], fill=C("a87755"), width=3)
    stand(im, frame("elder", scale=3, flip=True), 700)
    stand(im, frame("knight_8_sword", scale=3), 200)
    save(vignette(im, 0.5), "scenes/pear_tree.png")

    # ---- the night itself
    im = floor(backdrop("heaven"), "3f3d54")
    sickroom(im)
    window(im, 760, 70, col="031a39")
    bed(im, 330)
    stand(im, frame("folk_aurelle_elder", scale=3, flip=True), 560)
    save(vignette(toned(im, MEMORY, 0.0), 0.8), "scenes/stroke_bed.png")
    im = floor(backdrop("cave"), "082230")
    bell(im, 480, 30, 1.3, cracked=True)
    glow(im, 480, 200, 200, "f89646", 70)
    save(vignette(toned(im, MEMORY, -0.04), 0.8), "scenes/stroke_bell.png")
    im = floor(backdrop("heaven"), "3f3d54")
    people = ["folk_last_lantern_elder", "folk_smith", "folk_skyhaven_woman", "folk_hrimhold_elder", "folk_deepforge_man", "folk_tal_oasis_guard",
              "folk_deepforge_woman", "folk_aurelle_guard", "folk_astral_court_woman", "folk_deepforge_elder", "folk_hrimhold_woman", "folk_astral_court_guard"]
    for k, who in enumerate(people):
        stand(im, frame(who, scale=2, flip=k >= 6), 70 + k * 74 + (30 if k >= 6 else 0), GROUND - (0 if k % 2 else 14))
    save(vignette(toned(im, MEMORY, 0.02), 0.7), "scenes/stroke_twelve.png")
    im = floor(backdrop("heaven"), "3f3d54")
    sickroom(im)
    window(im, 760, 70, col="031a39")
    bed(im, 330, empty=True)
    stand(im, frame("elder", scale=3), 600)
    save(vignette(toned(im, MEMORY, -0.02), 0.85), "scenes/stroke_empty.png")

    # ---- the stair, the throne, the key
    im = floor(backdrop("deep"), "031a39")
    d = ImageDraw.Draw(im)
    for k in range(9):
        d.rectangle([380 + k * 60, GROUND - 160 + k * 20, 960, GROUND - 140 + k * 20], fill=C("3f3d54" if k % 2 else "57575d"))
    for (cx, cy, r, hr) in ((150, 120, 70, 11.95), (300, 250, 40, 11.95), (820, 90, 54, 11.95)):
        clock(im, cx, cy, r, hr)
    stand(im, frame("folk_aurelle_guard", scale=3), 300)
    stand(im, frame("knight_8_sword", scale=3), 470, GROUND - 150)
    save(vignette(im, 0.8), "scenes/stair.png")

    def throne(face=False, hair=False):
        img = floor(backdrop("deep"), "082230")
        clock(img, 640, 150, 120, 11.97, col="c2d9fa")
        chair(img, 640)
        stand(img, frame("folk_aurelle_elder", scale=3, flip=True), 640, GROUND - 8)
        for k in range(30):   # the frost of a held hour, grown round him
            x = 520 + (k * 37) % 240; y = GROUND - 20 - (k * 53) % 220
            ImageDraw.Draw(img).line([(x, y), (x + 8, y - 22)], fill=C("c2d9fa"), width=2)
        kn = frame("knight_8_sword", scale=3)
        stand(img, kn, 260)
        if hair:   # the helm is off: seen from behind, hair down her back
            dd = ImageDraw.Draw(img)
            hx, hy = 262, GROUND - kn.height + 4
            dd.ellipse([hx - 20, hy - 6, hx + 20, hy + 36], fill=C("f5af51")); dd.polygon([(hx - 20, hy + 14), (hx + 16, hy + 14), (hx + 10, hy + 86), (hx - 26, hy + 70)], fill=C("f5af51"))
            dd.polygon([(hx - 14, hy + 20), (hx - 4, hy + 20), (hx - 12, hy + 80)], fill=C("a87755"))
            dd.ellipse([hx + 34, GROUND - 86, hx + 78, GROUND - 46], fill=C("8b8b89")); dd.rectangle([hx + 44, GROUND - 70, hx + 70, GROUND - 62], fill=C("031a39"))
        return img
    save(vignette(throne(), 0.8), "scenes/hollow_king.png")
    save(vignette(throne(hair=True), 0.7), "scenes/helm_off.png")
    im = Image.new("RGBA", (W, H), C("082230"))
    d = ImageDraw.Draw(im)
    clock(im, 480, 200, 180, 11.99, col="c2d9fa")
    key(im, 380, 200, 1.0)
    d.polygon([(0, 150), (330, 170), (350, 230), (0, 260)], fill=C("ecd5c0")); d.polygon([(960, 120), (650, 160), (630, 240), (960, 290)], fill=C("8b8b89"))
    for k in range(4):
        d.line([(650 + k * 20, 168 + k * 6), (630 + k * 18, 236 - k * 4)], fill=C("57575d"), width=3)
    save(vignette(im, 0.6), "scenes/the_key.png")

    # ---- the endings
    im = Image.new("RGBA", (W, H), C("082230"))
    for k, (cx, cy, r) in enumerate(((480, 200, 170), (160, 110, 70), (800, 300, 80), (150, 320, 50), (820, 90, 56))):
        clock(im, cx, cy, r, (k * 2.3 + 1.4) % 12, col="fede5e")
    glow(im, 480, 200, 260, "fede5e", 60)
    save(vignette(im, 0.5), "scenes/turn_clocks.png")
    im = floor(backdrop("meadow"), "2a5432")
    glow(im, 480, 240, 300, "fede5e", 90)
    stand(im, frame("knight_8_sword", scale=3), 480)
    save(vignette(toned(im, DAWN, 0.1), 0.4), "scenes/turn_morning.png")
    im = floor(backdrop("meadow"), "2a5432")
    fire(im, 470, lit=False)
    chair(im, 640)
    glow(im, 700, 120, 220, "fede5e", 70)
    save(vignette(toned(im, DAWN, 0.06), 0.5), "scenes/turn_chair.png")
    im = throne(hair=True)
    save(vignette(toned(im, FROST, -0.05), 0.9), "scenes/hold_frost.png")
    im = floor(backdrop("snow"), "83a2cd")
    glow(im, 480, 200, 320, "fede5e", 80)
    stand(im, frame("folk_hrimhold_woman", scale=3), 380)
    stand(im, frame("knight_8_sword", scale=3, flip=True), 600)
    save(vignette(toned(im, DAWN, 0.12), 0.4), "scenes/first_morning.png")
