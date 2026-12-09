"""Attack effects for the bosses: every boss has its own, drawn here and used by data/boss_moves.gd.

Each effect is a tiny sheet named fx_<name> (animation "a"), or a seamless tile (tile_<name>.png) for
beams and columns of light that the engine stretches to any length.
"""
import math
import random

from PIL import Image, ImageDraw

from px import C, Mask, mix, outline, put, ramp, save, sheet


def canvas(w, h):
    return Image.new("RGBA", (w, h))


def add(name, frames, fps=10, loop=True, anchor=None):
    w, h = frames[0].size
    ox, oy = anchor if anchor else (w // 2, h // 2)
    sheet("fx_" + name, [("a", frames, fps, loop)], w, h, ox, oy, folder="bossfx")


def halo(im, box, col, a=80):
    g = canvas(*im.size); ImageDraw.Draw(g).ellipse(box, fill=C(col, a))
    g.alpha_composite(im); return g


# ------------------------------------------------------------------ painters

def shard(name, w, h, rp, core=None, barbs=0, fps=8):
    """Something long and sharp falling point-first: icicles, spears of void."""
    frames = []
    for i in range(2):
        im = canvas(w, h); m = Mask((w, h)); cx = w / 2
        m.poly([(cx - w * 0.34, 1 + i), (cx + w * 0.34, 2), (cx + w * 0.14, h * 0.55), (cx, h - 1), (cx - w * 0.16, h * 0.5)])
        for b in range(barbs):
            y = h * (0.2 + 0.2 * b)
            m.poly([(cx - w * 0.3, y), (cx - w * 0.5, y + 5), (cx - w * 0.2, y + 6)]); m.poly([(cx + w * 0.3, y), (cx + w * 0.5, y + 5), (cx + w * 0.2, y + 6)])
        put(im, m, rp); im = outline(im)
        if core:
            ImageDraw.Draw(im).line([(cx - 1, 4 + i), (cx - 1, h * 0.55)], fill=C(core))
        frames.append(im)
    add(name, frames, fps, anchor=(w // 2, h - 2))


def dart(name, w, h, rp, vane=None, core=None):
    """Flies point-first to the right; the engine turns it to face its heading."""
    frames = []
    for i in range(2):
        im = canvas(w, h); m = Mask((w, h)); cy = h / 2
        m.poly([(w - 1, cy), (w * 0.55, cy - h * 0.34), (2 + i, cy - h * 0.2), (w * 0.2, cy), (2 + i, cy + h * 0.2), (w * 0.55, cy + h * 0.34)])
        put(im, m, rp); im = outline(im); d = ImageDraw.Draw(im)
        if vane:
            for x in range(4, int(w * 0.6), 4):
                d.line([(x, cy), (x - 2, cy - h * 0.22)], fill=C(vane)); d.line([(x, cy), (x - 2, cy + h * 0.22)], fill=C(vane))
        if core:
            d.line([(3, cy), (w - 3, cy)], fill=C(core))
        frames.append(im)
    add(name, frames, 10)


def rock(name, w, h, rp, seed=1, cracks=None, frames_n=4):
    rnd = random.Random(seed)
    pts = [(w / 2 + math.cos(a) * w * rnd.uniform(0.34, 0.46), h / 2 + math.sin(a) * h * rnd.uniform(0.34, 0.46)) for a in [k * math.pi / 5 for k in range(10)]]
    base = canvas(w, h); m = Mask((w, h)); m.poly(pts); put(base, m, rp)
    d = ImageDraw.Draw(base)
    for _ in range(3):
        x, y = rnd.randint(w // 4, 3 * w // 4), rnd.randint(h // 4, 3 * h // 4)
        d.line([(x, y), (x + rnd.randint(-6, 6), y + rnd.randint(3, 8))], fill=C(cracks) if cracks else rp[0])
    add(name, [outline(base.rotate(-90 * k, resample=Image.NEAREST)) for k in range(frames_n)], 10)


def crest(name, w, h, rp, foam=None, teeth=0, seed=1):
    """A wave running along the ground toward the right; flipped in the engine for the other way."""
    rnd = random.Random(seed); frames = []
    for i in range(3):
        im = canvas(w, h); m = Mask((w, h))
        top = 3 + i
        m.poly([(0, h), (w * 0.15, h * 0.55), (w * 0.4, top + 4), (w * 0.72, top), (w - 2, h * 0.3 + i), (w * 0.8, h * 0.5), (w * 0.9, h)])
        for t in range(teeth):
            x = w * (0.12 + 0.2 * t) + rnd.randint(-2, 2)
            m.poly([(x, h * 0.6), (x + 7, h * 0.62), (x + 3 + i, top - 2 + rnd.randint(0, 6))])
        put(im, m, rp); im = outline(im)
        if foam:
            d = ImageDraw.Draw(im)
            for k in range(5):
                x = int(w * (0.3 + 0.13 * k)); y = top + 4 + (k + i) % 3
                d.rectangle([x, y, x + 2, y + 1], fill=C(foam))
        frames.append(im)
    add(name, frames, 10, anchor=(w // 2, h - 1))


def flames(name, w, h, cols, tongues=4, lean=0.3, seed=1, anchor_bottom=True, fps=10):
    """Layered tongues of fire (or of anything that burns): cols run outer to inner."""
    frames = []
    for i in range(3):
        rnd = random.Random(seed * 10 + i)
        im = canvas(w, h); d = ImageDraw.Draw(im)
        for k, col in enumerate(cols):
            shrink = 1.0 - k * 0.26
            for t in range(tongues):
                bx = w * (0.14 + 0.72 * t / max(1, tongues - 1))
                ht = h * rnd.uniform(0.55, 0.98) * shrink
                wd = w / tongues * 0.75 * shrink
                d.polygon([(bx - wd, h), (bx + wd, h), (bx + wd * 0.5 + lean * ht * 0.3, h - ht * 0.5), (bx + lean * ht, h - ht), (bx - wd * 0.6, h - ht * 0.45)], fill=C(col))
        frames.append(im)
    add(name, frames, fps, anchor=(w // 2, h - 1) if anchor_bottom else None)


def spikes(name, w, h, rp, count=3, jag=0.2, seed=1, tip=None):
    """A cluster that bursts up out of the ground. Anchored at its base; the engine makes it rise."""
    rnd = random.Random(seed)
    im = canvas(w, h); m = Mask((w, h))
    for k in range(count):
        bx = w * (0.2 + 0.6 * k / max(1, count - 1)); ht = h * (0.96 if k == count // 2 else rnd.uniform(0.5, 0.78))
        wd = w / count * 0.62
        lean = rnd.uniform(-jag, jag) * ht
        m.poly([(bx - wd, h), (bx + wd, h), (bx + wd * 0.4 + lean * 0.5, h - ht * 0.55), (bx + lean, h - ht), (bx - wd * 0.5 + lean * 0.4, h - ht * 0.5)])
    put(im, m, rp); im = outline(im)
    if tip:
        d = ImageDraw.Draw(im); px = im.load()
        for x in range(w):
            for y in range(h):
                if px[x, y][3] and px[x, y] != (8, 34, 48, 255) and not px[x, max(0, y - 2)][3]:
                    d.point((x, y), fill=C(tip))
    add(name, [im], 1, anchor=(w // 2, h - 1))


def orb(name, size, cols, rays=0, eye=None, tail=False):
    frames = []
    for i in range(4):
        im = canvas(size, size); d = ImageDraw.Draw(im); c = size / 2; r = size * 0.3 + (i % 2)
        d.ellipse([c - r - 3, c - r - 3, c + r + 3, c + r + 3], fill=C(cols[0], 110))
        for k in range(rays):
            a = k * 2 * math.pi / rays + i * 0.4
            d.line([(c + math.cos(a) * r, c + math.sin(a) * r), (c + math.cos(a) * (r + 5), c + math.sin(a) * (r + 5))], fill=C(cols[1]), width=2)
        if tail:
            d.polygon([(c, c - r), (c, c + r), (1 + i % 2, c)], fill=C(cols[0], 170))
        d.ellipse([c - r, c - r, c + r, c + r], fill=C(cols[1]))
        d.ellipse([c - r * 0.55, c - r * 0.55, c + r * 0.55, c + r * 0.55], fill=C(cols[2]))
        if eye:
            d.ellipse([c - 2, c - r * 0.5, c + 1, c + r * 0.5], fill=C(eye))
        frames.append(im)
    add(name, frames, 10)


def arc(name, w, h, cols, a0, a1, thick, count=1, fade=3):
    """A crescent slash (or several, side by side) that flares and is gone."""
    frames = []
    for i in range(fade):
        im = canvas(w, h); d = ImageDraw.Draw(im); k = 1.0 - i / fade
        for c in range(count):
            cx = w * (0.5 + (c - (count - 1) / 2) * 0.2); cy = h * 0.95; rx = w * 0.46 - c * 3; ry = h * 0.9
            outer, inner = [], []
            n = 16
            for s in range(n + 1):
                t = s / n; a = math.radians(a0 + (a1 - a0) * t); th = thick * math.sin(math.pi * t) * k
                outer.append((cx + math.cos(a) * rx, cy + math.sin(a) * ry)); inner.append((cx + math.cos(a) * (rx - th), cy + math.sin(a) * (ry - th)))
            d.polygon(outer + inner[::-1], fill=C(cols[0], int(230 * k)))
            d.line(outer, fill=C(cols[1], int(255 * k)), width=2)
        frames.append(im)
    add(name, frames, 14, loop=False)


def puffs(name, w, h, cols, n=7, seed=1, fps=6):
    frames = []
    for i in range(3):
        rnd = random.Random(seed)
        im = canvas(w, h); d = ImageDraw.Draw(im)
        for k in range(n):
            x, y = rnd.uniform(w * 0.2, w * 0.8), rnd.uniform(h * 0.3, h * 0.75); r = rnd.uniform(h * 0.16, h * 0.3) + (i + k) % 2
            d.ellipse([x - r, y - r, x + r, y + r], fill=C(cols[0], 150))
        rnd = random.Random(seed)
        for k in range(n):
            x, y = rnd.uniform(w * 0.2, w * 0.8), rnd.uniform(h * 0.3, h * 0.75); r = (rnd.uniform(h * 0.16, h * 0.3) + (i + k) % 2) * 0.6
            d.ellipse([x - r - 2, y - r - 3, x + r - 2, y + r - 3], fill=C(cols[1], 190))
        for k in range(6):
            d.point((rnd.randint(4, w - 4), rnd.randint(4, h - 4)), fill=C(cols[2]))
        frames.append(im)
    add(name, frames, fps)


def pool(name, w, h, cols, bubbles=True, seed=1):
    frames = []
    for i in range(3):
        rnd = random.Random(seed + i)
        im = canvas(w, h); d = ImageDraw.Draw(im)
        d.ellipse([1, h * 0.35, w - 2, h - 1], fill=C(cols[0])); d.ellipse([5, h * 0.45, w - 6, h - 3], fill=C(cols[1]))
        if bubbles:
            for _ in range(5):
                x = rnd.randint(8, w - 10); r = rnd.randint(1, 3)
                d.ellipse([x - r, h * 0.5 - r - rnd.randint(0, int(h * 0.4)), x + r, h * 0.5 + r], fill=C(cols[2]))
        frames.append(im)
    add(name, frames, 6, anchor=(w // 2, h - 1))


def limb(name, w, h, rp, sway=6, tip=None, knobs=None, thick=9):
    """A tentacle, root or coil rising out of the ground."""
    frames = []
    for i in range(2):
        im = canvas(w, h); m = Mask((w, h)); pts = []
        for s in range(9):
            t = s / 8
            pts.append((w / 2 + math.sin(t * 3.2 + i * 0.8) * sway * (0.3 + t), h - 1 - t * (h - 8)))
        for s in range(8):
            m.limb(pts[s], pts[s + 1], max(3, int(thick * (1 - s / 10))))
        put(im, m, rp); im = outline(im); d = ImageDraw.Draw(im)
        if knobs:
            for s in range(1, 8, 2):
                d.rectangle([pts[s][0] - 1, pts[s][1] - 1, pts[s][0] + 1, pts[s][1] + 1], fill=C(knobs))
        if tip:
            d.ellipse([pts[8][0] - 3, pts[8][1] - 3, pts[8][0] + 3, pts[8][1] + 3], fill=C(tip))
        frames.append(im)
    add(name, frames, 4, anchor=(w // 2, h - 1))


def tile(name, w, h, cols, vertical, sparks=None, seed=1):
    """A seamless strip of light: edge colour, body colour, white-hot core."""
    rnd = random.Random(seed)
    im = canvas(w, h); d = ImageDraw.Draw(im)
    span = w if vertical else h
    for k, (col, frac, a) in enumerate(((cols[0], 1.0, 120), (cols[1], 0.62, 220), (cols[2], 0.26, 255))):
        half = span * frac / 2; c = span / 2
        box = [c - half, 0, c + half - 1, h - 1] if vertical else [0, c - half, w - 1, c + half - 1]
        d.rectangle(box, fill=C(col, a))
    if sparks:
        for _ in range(6):
            x, y = rnd.randrange(w), rnd.randrange(h); d.point((x, y), fill=C(sparks))
    save(im, "bossfx/tile_%s.png" % name)


def zigzag(name, w, h, cols, seed=1):
    """A seamless vertical strip of forked lightning."""
    rnd = random.Random(seed)
    im = canvas(w, h); d = ImageDraw.Draw(im)
    x = w / 2; pts = [(x, 0)]
    for y in range(8, h, 8):
        x = min(w - 6, max(6, x + rnd.randint(-7, 7))); pts.append((x, y))
    pts.append((w / 2, h))
    d.line(pts, fill=C(cols[0], 140), width=9); d.line(pts, fill=C(cols[1]), width=4); d.line(pts, fill=C(cols[2]), width=1)
    save(im, "bossfx/tile_%s.png" % name)


def bell(name):
    frames = []
    for i in range(2):
        im = canvas(26, 32); m = Mask((26, 32))
        m.ellipse(4, 4, 21, 24); m.poly([(4, 16), (21, 16), (25, 28), (1, 28)]); m.rect(10, 0, 15, 5)
        put(im, m, ramp("595d42", "b5ae5e", "faeda0")); im = outline(im); d = ImageDraw.Draw(im)
        d.ellipse([10 + i * 2, 27, 15 + i * 2, 31], fill=C("463b36")); d.line([(12, 9), (10, 15), (14, 20)], fill=C("f5af51"))
        frames.append(im)
    add(name, frames, 8, anchor=(13, 30))


def hand(name):
    """An open hand sweeping along the ground, palm forward."""
    frames = []
    rp = ramp("3f3d54", "6d63c6", "c7a3d9")
    for i in range(2):
        im = canvas(52, 60); m = Mask((52, 60))
        m.ellipse(12, 26, 44, 58)
        for k, (x, top) in enumerate(((16, 8), (24, 2), (32, 4), (40, 12))):
            m.limb((x, 36), (x + (k - 1.5) * 2 + i, top + i), 7)
        m.limb((14, 44), (4, 34 - i), 7)
        put(im, m, rp); im = outline(im); d = ImageDraw.Draw(im)
        d.ellipse([22, 36, 34, 48], fill=C("f5e7c3")); d.ellipse([26, 38, 30, 46], fill=C("031a39"))
        frames.append(halo(im, [6, 20, 50, 60], "c7a3d9", 50))
    add(name, frames, 6, anchor=(26, 59))


def jaws(name, w, h, rp, tooth, fps=14):
    """Two rows of teeth that snap shut."""
    frames = []
    for i, gap in enumerate((h * 0.34, h * 0.16, 0)):
        im = canvas(w, h); cy = h / 2
        m = Mask((w, h)); m.poly([(4, cy - gap - 16), (w - 4, cy - gap - 22), (w - 8, cy - gap), (8, cy - gap)]); m.poly([(8, cy + gap), (w - 8, cy + gap), (w - 4, cy + gap + 22), (4, cy + gap + 16)])
        put(im, m, rp)
        t = Mask((w, h)); n = 7
        for k in range(n):
            x0 = 10 + k * (w - 20) / n; x1 = x0 + (w - 20) / n
            t.poly([(x0, cy - gap), (x1, cy - gap), ((x0 + x1) / 2, cy - gap + 13)]); t.poly([(x0, cy + gap), (x1, cy + gap), ((x0 + x1) / 2, cy + gap - 13)])
        put(im, t, tooth)
        frames.append(outline(im))
    add(name, frames, fps, loop=False)


def streak(name, w, h, cols, wavy=0.0, links=False):
    """A long horizontal strike: a spear thrust, a whipping vine, a lashing chain."""
    frames = []
    for i in range(3):
        im = canvas(w, h); d = ImageDraw.Draw(im); k = 1.0 - i / 3
        pts = [(x, h / 2 + math.sin(x * 0.09 + i) * h * wavy) for x in range(2, w - 2, 4)]
        if links:
            for (x, y) in pts[::2]:
                d.rectangle([x - 3, y - 3, x + 3, y + 3], outline=C(cols[1], int(255 * k)), width=2)
        else:
            d.line(pts, fill=C(cols[0], int(220 * k)), width=max(2, int(h * 0.45 * k)))
            d.line(pts, fill=C(cols[1], int(255 * k)), width=max(1, int(h * 0.16 * k)))
            d.polygon([(w - 2, h / 2), (w - 16, h / 2 - h * 0.4 * k), (w - 16, h / 2 + h * 0.4 * k)], fill=C(cols[1], int(255 * k)))
        frames.append(im)
    add(name, frames, 12, loop=False)


def rake(name, w, h, cols):
    """Three talons dragged level through the air."""
    frames = []
    for i in range(3):
        im = canvas(w, h); d = ImageDraw.Draw(im); k = 1.0 - i / 3
        for t in range(3):
            y = h * (0.2 + 0.3 * t); x0 = 6 + t * 10 + i * 8
            d.polygon([(x0, y), (w - 20 + t * 6, y - 3 * k - 1), (w - 2 - (2 - t) * 6, y + 1), (w - 20 + t * 6, y + 3 * k + 1)], fill=C(cols[0], int(230 * k)))
            d.line([(x0 + 10, y), (w - 8 - (2 - t) * 6, y)], fill=C(cols[1], int(255 * k)))
        frames.append(im)
    add(name, frames, 12, loop=False)


def echo(name):
    """A knight made of a held hour: pale, see-through, sword raised. It stands up out of the floor."""
    frames = []
    for i in range(2):
        im = canvas(44, 70); m = Mask((44, 70))
        m.rect(14, 2, 27, 16); m.poly([(10, 18), (32, 18), (34, 42), (8, 42)]); m.limb((14, 42), (13, 68), 7); m.limb((28, 42), (30, 68), 7)
        m.limb((31, 22), (38, 10 - i), 5); m.limb((38, 10 - i), (41, -14 + i * 2 + 16), 3); m.limb((11, 22), (6, 36), 5)
        put(im, m, ramp("4b6797", "a2b9dd", "fbf7ee")); im = outline(im, C("13304b"))
        d = ImageDraw.Draw(im); d.rectangle([20, 8, 27, 9], fill=C("031a39"))
        a = im.split()[3].point(lambda v: int(v * 0.72)); im.putalpha(a)
        frames.append(im)
    add(name, frames, 5, anchor=(22, 69))


def build():
    ice = ramp("2d648d", "9ac9e5", "fbf7ee"); stone = ramp("57575d", "8b8b89", "e4e1df"); brick = ramp("463b36", "7c634f", "a87755")
    # ---- the White Death
    shard("icicle", 16, 42, ice, core="fbf7ee")
    puffs("frost_puff", 30, 30, ["70b3e4", "c2d9fa", "fbf7ee"], n=5, seed=2)
    spikes("ice_spike", 44, 76, ice, count=3, jag=0.25, seed=3)
    crest("snow_wave", 46, 30, ramp("83a2cd", "d6dfeb", "fbf7ee"), foam="fbf7ee", seed=4)
    # ---- the Last Titan
    rock("brick", 20, 20, brick, seed=5)
    rock("boulder", 34, 34, stone, seed=6)
    crest("rubble_wave", 46, 32, stone, teeth=4, seed=7)
    arc("tower_slam", 150, 70, ["8b8b89", "e4e1df"], 200, 340, 22)
    # ---- the Sun Tyrant
    tile("sunbeam", 32, 24, ["f89646", "fede5e", "fbf7ee"], vertical=False, sparks="fbf7ee", seed=8)
    tile("sun_pillar", 48, 32, ["f89646", "fede5e", "fbf7ee"], vertical=True, sparks="faeda0", seed=9)
    orb("flare", 28, ["f89646", "fede5e", "fbf7ee"], rays=8)
    streak("thrust", 240, 30, ["f89646", "fbf7ee"])
    # ---- the Bell Keeper
    arc("toll_ring", 30, 46, ["b5ae5e", "faeda0"], 250, 470, 7, fade=1)
    bell("small_bell")
    streak("chain_lash", 200, 26, ["57575d", "b1b3b4"], wavy=0.25, links=True)
    # ---- the World Eater
    orb("venom_glob", 22, ["155f4e", "68d081", "addb70"], tail=True)
    pool("venom_pool", 70, 18, ["155f4e", "48a97f", "addb70"], seed=10)
    jaws("serpent_bite", 150, 90, ramp("155f4e", "137d66", "68d081"), ramp("92afa0", "c1c8b1", "fbf7ee"))
    tile("rune_beam", 32, 20, ["137d66", "68d081", "faeda0"], vertical=False, sparks="addb70", seed=11)
    limb("coil", 54, 96, ramp("0d2922", "137d66", "68d081"), sway=10, knobs="addb70", thick=18)
    # ---- the Many-Handed
    hand("hand_slap")
    orb("palm_orb", 22, ["4c589e", "c7a3d9", "fbf7ee"], eye="031a39")
    tile("finger_light", 26, 32, ["6d63c6", "c7a3d9", "fbf7ee"], vertical=True, seed=12)
    # ---- the Crimson Wyrm
    flames("fire_wave", 50, 44, ["b63a49", "f89646", "fede5e"], tongues=4, lean=0.35, seed=13)
    orb("fireball", 26, ["b63a49", "f89646", "fede5e"], tail=True)
    flames("ember_pool", 70, 24, ["c1523c", "f89646", "faeda0"], tongues=6, lean=0.0, seed=14, fps=8)
    arc("claw", 130, 90, ["b63a49", "fede5e"], 205, 335, 12, count=3)
    orb("ember", 12, ["c1523c", "f89646", "fede5e"])
    # ---- the Mountain Maw
    rock("big_boulder", 46, 46, ramp("3f3d54", "57575d", "8b8b89"), seed=15, cracks="f89646")
    flames("lava_geyser", 40, 96, ["c1523c", "f89646", "fede5e"], tongues=2, lean=0.0, seed=16)
    rock("rolling_stone", 46, 46, ramp("421c2b", "5c3e54", "8b8b89"), seed=17, cracks="e76541", frames_n=1)
    jaws("maw_bite", 190, 110, ramp("3f3d54", "57575d", "8b8b89"), ramp("3f3d54", "6e7980", "b1b3b4"), fps=10)
    # ---- the Fallen Seraph
    dart("feather_blade", 30, 12, ramp("57575d", "b1b3b4", "fbf7ee"), vane="6e7980", core="f06376")
    tile("light_pillar", 40, 32, ["b63a49", "f29279", "fbf7ee"], vertical=True, sparks="fbf7ee", seed=18)
    arc("sword_arc", 150, 100, ["b63a49", "fbf7ee"], 195, 345, 20)
    arc("wing_sweep", 230, 70, ["6e7980", "e4e1df"], 185, 355, 16, count=2)
    # ---- the Abyssal Eye
    tile("gaze_beam", 32, 22, ["6d63c6", "f06376", "fbf7ee"], vertical=False, sparks="c7a3d9", seed=19)
    limb("tentacle", 40, 96, ramp("031a39", "3f3d54", "6d63c6"), sway=9, knobs="c7a3d9", thick=13)
    orb("void_orb", 22, ["3f3d54", "6d63c6", "f06376"])
    shard("void_spear", 14, 46, ramp("031a39", "4c589e", "c7a3d9"), core="f06376", barbs=2)
    # ---- the Rootmother
    spikes("root_spike", 40, 74, ramp("463b36", "7c634f", "a87755"), count=3, jag=0.5, seed=20, tip="68d081")
    orb("seed_pod", 22, ["2a5432", "8aa34e", "f06376"])
    streak("vine_whip", 260, 34, ["155f4e", "addb70"], wavy=0.3)
    puffs("spore_cloud", 76, 50, ["8aa34e", "b0c962", "faeda0"], n=8, seed=21)
    # ---- the Hollow King
    arc("pendulum_swing", 250, 60, ["847d40", "faeda0"], 196, 344, 16)
    tile("hand_beam", 32, 18, ["4b6797", "c2d9fa", "fbf7ee"], vertical=False, sparks="faeda0", seed=31)
    shard("sand_fall", 14, 40, ramp("847d40", "e3c48e", "faeda0"), core="fbf7ee")
    pool("sand_drift", 70, 16, ["a87755", "e3c48e", "faeda0"], bubbles=False, seed=32)
    spikes("frost_grasp", 44, 70, ramp("2d648d", "c2d9fa", "fbf7ee"), count=4, jag=0.45, seed=33)
    echo("echo_knight")
    arc("echo_slash", 90, 70, ["83a2cd", "fbf7ee"], 200, 340, 12)
    # ---- the Storm Herald
    zigzag("lightning", 36, 64, ["4b6797", "c2d9fa", "fbf7ee"], seed=22)
    dart("feather_dart", 26, 10, ramp("13304b", "4b6797", "c2d9fa"), vane="83a2cd", core="fbf7ee")
    rake("talon_rake", 220, 60, ["4b6797", "fbf7ee"])
    crest("gust_wave", 46, 36, ramp("83a2cd", "c2d9fa", "fbf7ee"), foam="fbf7ee", seed=23)
