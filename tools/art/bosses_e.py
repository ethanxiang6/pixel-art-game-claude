"""Boss models, part five: the thirteenth. The Hollow King (docs/STORY.md, Act IV)."""
import math
import random

from px import C
from sculpt import Model, curve, pt


def hollow_king():
    """A man in a plain chair with his hand on a key, in front of a clock that has said a little
    before midnight for thirty years. The stillness has grown round him like frost. He is not a
    monster and is not drawn as one: he is an old king, bowed, who has not moved."""
    b = Model("hollow_king", 560, 420, light=(-0.4, -0.9), rim=("c2d9fa", "lrt"), haze=("13304b", 0.9, 0.35))
    rnd = random.Random(13)
    mid = (280, 150)
    # ---- the Year-Clock
    b.to("clock", (280, 420), sym=False)
    b.ball(mid, 150, "night", z=0, k=0.06, tone=-0.1)
    for k in range(60):
        a = k * 6
        long = k % 5 == 0
        b.limb(pt(mid, a - 90, 126 if long else 136), pt(mid, a - 90, 144), 2.4 if long else 1.2, 2.4 if long else 1.2, "gold", z=14, tone=0.1 if long else -0.15)
    for k in range(40):
        a = k * 9
        b.ball(pt(mid, a, 154), 7, "iron", z=6, tone=((k % 2) - 0.5) * 0.2)
    b.mass(lambda m: m.poly([(190, 420), (214, 250), (346, 250), (370, 420)]), "iron", "brick", size=9, depth=10, z=2, relief=0.8, tone=0.1)
    b.ball(mid, 12, "gold", z=30)
    # the hands, a little before midnight
    b.to("hand_h", mid, parent="clock", sym=False)
    b.plate([(274, 150), (286, 150), (283, 66), (280, 54), (277, 66)], "gold", z=20, bevel=2.5, tilt=(0.1, 0.0))
    b.to("hand_m", mid, parent="clock", sym=False)
    b.plate([(276, 156), (284, 156), (282, 30), (280, 16), (278, 30)], "bone", z=24, bevel=2, tilt=(0.1, 0.0))
    # ---- the pendulum, stopped mid-swing
    b.to("pendulum", (280, 250), soft=0.8, parent="clock", sym=False)
    b.limb((280, 250), (280, 380), 2.6, 2.6, "gold", z=8, tone=-0.1)
    b.ball((280, 388), 22, "gold", z=12, tone=0.05)
    b.ball((274, 382), 7, "bone", z=30, tone=0.2)
    # ---- frost: thirty years of one hour, grown up round the chair
    b.to("frost", (150, 420), pair=True, soft=0.05)
    b.tufts(lambda m: m.poly([(96, 419), (150, 300), (210, 330), (228, 419)]), "ice", lambda x, y: 270 + (x - 170) * 0.5, length=54, width=10, n=46, depth=8, z=0, taper=0.3, tip=0.3, jitter=14)
    b.tufts(lambda m: m.poly([(120, 419), (160, 360), (214, 372), (220, 419)]), "frost", lambda x, y: 270 + (x - 170) * 0.6, length=34, width=8, n=30, depth=6, z=10, taper=0.3, tip=0.3, jitter=16)
    # ---- the chair: the one from the nursery
    b.to("chair", (280, 420), sym=False)
    b.mass(lambda m: m.rect(226, 150, 334, 330), "bark", "rock", size=8, depth=8, z=10, relief=0.8, tone=0.1, aniso=(0.7, 5.0))
    b.mass(lambda m: m.rect(214, 320, 346, 340), "bark", "rock", size=8, depth=6, z=14, relief=0.8, aniso=(5.0, 0.7))
    for x in (222, 338):
        b.limb((x, 336), (x, 418), 7, 7, "bark", z=12, tone=-0.05)
        b.ball((x, 150), 9, "bark", z=18)
    # ---- the cloak, down to the floor
    b.to("cloak", (280, 210), soft=0.35, sym=False)
    b.mass(lambda m: m.poly([(214, 216), (346, 216), (378, 400), (350, 418), (300, 404), (262, 418), (212, 406), (184, 400)]), "plum", "rock", size=10, depth=14, z=16, relief=0.8, tone=0.08, aniso=(0.8, 5.0))
    # ---- the body: a big man, sunk into himself
    b.to("body", (280, 330), sym=False)
    b.mass(lambda m: m.poly([(222, 206), (338, 206), (352, 262), (330, 336), (230, 336), (208, 262)]), "cloth", "rock", size=10, depth=20, z=26, relief=0.8, tone=0.08, aniso=(0.8, 4.0))
    b.mass(lambda m: m.poly([(226, 326), (334, 326), (346, 366), (214, 366)]), "cloth", "rock", size=9, depth=10, z=30, relief=0.8, tone=0.08, aniso=(0.8, 4.0))
    b.tufts(lambda m: m.poly([(212, 204), (348, 204), (340, 232), (220, 232)]), "frost", lambda x, y: 90 + (x - 280) * 0.5, length=18, width=8, n=44, depth=8, z=48, taper=0.5, tip=0.15)
    b.limb((262, 250), (298, 250), 3, 3, "gold", z=52, tone=0.05)
    # ---- legs, and boots that have not moved
    b.to("leg", (252, 350), pair=True)
    b.limb((252, 350), (246, 404), 13, 11, "plum", z=30, tone=-0.04)
    b.plate([(230, 402), (262, 402), (264, 419), (224, 419)], "iron", z=36, bevel=3)
    # ---- arms: one hand on the arm of the chair, one on the key
    b.to("arm", (222, 222), pair=True)
    b.mass(lambda m: m.limb((224, 224), (204, 290), 34), "cloth", "rock", size=9, depth=12, z=40, relief=0.8, tone=0.08, aniso=(0.8, 4.0))
    b.to("fore", (204, 290), pair=True, parent="arm")
    b.mass(lambda m: m.limb((204, 290), (212, 336), 28), "cloth", "rock", size=9, depth=10, z=44, relief=0.8, tone=0.08, aniso=(0.8, 4.0))
    b.ball((214, 344), 10, "bone", z=58, tone=-0.1)
    for k in range(4):
        b.limb((208 + k * 5, 346), (206 + k * 5, 360), 2.6, 2.0, "bone", z=56, tone=-0.1)
    # ---- the key
    b.to("key", (346, 344), parent="fore_r", sym=False)
    b.limb((346, 352), (346, 412), 4, 4, "gold", z=50)
    for k in (0, 1):
        b.limb((346, 396 + k * 12), (360, 396 + k * 12), 3.5, 3.5, "gold", z=50)
    b.ball((346, 340), 15, "gold", z=48, k=0.5)
    b.paint(lambda d: d.ellipse([339, 333, 353, 347], fill=(0, 0, 0, 0)), sym=False)
    b.halo([(346, 380)], "fede5e", r=24, sym=False)
    # ---- the head: bowed, crowned, bearded to the chest
    b.to("head", (280, 206), sym=False)
    b.mass(lambda m: m.ellipse(250, 150, 310, 216), "bone", "smooth", depth=14, z=60, tone=-0.16)
    b.tufts(lambda m: m.poly([(252, 196), (308, 196), (300, 250), (280, 268), (260, 250)]), "feather", lambda x, y: 90 + (x - 280) * 0.9, length=30, width=7, n=70, depth=8, z=64, taper=0.4, tip=0.15)
    b.tufts(lambda m: m.ellipse(246, 150, 314, 190), "feather", lambda x, y: 90 + (x - 280) * 2.4, length=22, width=6, n=40, depth=6, z=62, taper=0.5, tip=0.1)
    b.limb((262, 186), (298, 186), 3.5, 3.5, "bone", z=74, tone=-0.3)
    b.plate([(274, 188), (286, 188), (284, 204), (276, 204)], "bone", z=76, bevel=2, tone=-0.12)
    for s in (-1, 1):
        b.eye((280 + s * 13, 192), 7, 2.2, "c2d9fa", slant=0.1 * s, sym=False, sock=1)
    # the crown: plain, heavy, rimed
    b.mass(lambda m: m.rect(250, 150, 310, 166), "gold", "brick", size=6, depth=5, z=80, relief=0.8, tone=0.1)
    for k in range(5):
        x = 254 + k * 13
        b.spike((x, 152), (x, 132 - (6 if k == 2 else 0)), 9, "gold", z=82)
    for k in range(7):
        x = 252 + k * 9 + rnd.randint(-2, 2)
        b.limb((x, 164), (x + rnd.randint(-2, 2), 176 + rnd.randint(0, 6)), 2.2, 0.8, "frost", z=84, tip=0.2)
    return b.finish()
