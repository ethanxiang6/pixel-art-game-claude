"""Boss models, part one: the White Death."""
import math
import random

from px import C
from sculpt import Model, curve, pt


def white_death():
    """A beast of the snowfields, hunched over its own forelegs: a wolf's snarl low in the middle,
    two great horns of ice sweeping up past a mane of frozen shards, old weapons standing in its back."""
    b = Model("white_death", 600, 400, light=(-0.45, -0.85), rim=("fbf7ee", "lrt"), haze=("c2d9fa", 0.86, 0.4))
    rnd = random.Random(11)
    mid = (300, 250)

    # ---- the back: a dark hump under a mane of ice that stands up and back from behind the skull
    b.to("back", (300, 400))
    b.mass(lambda m: (m.ellipse(64, 70, 536, 420), m.rect(60, 250, 540, 400)), "navy", "rock", size=30, depth=26, relief=0.9, rough=5, tone=0.06)
    away = lambda x, y: math.degrees(math.atan2(y - 340, x - 300))
    b.tufts(lambda m: m.ellipse(84, 70, 516, 330), "ice", away, length=52, width=13, n=150, depth=30, z=8, jitter=12, tip=0.22, taper=0.3)
    b.tufts(lambda m: m.ellipse(130, 50, 470, 240), "frost", away, length=44, width=10, n=70, depth=30, z=22, jitter=10, tip=0.3, taper=0.3)
    # weapons left in it by everyone who tried
    b.to("spines", (300, 120), soft=0.5, parent="back", sym=False)
    for k in range(9):
        x = 150 + k * 37 + rnd.randint(-8, 8); top = 30 + abs(k - 4) * 9 + rnd.randint(-6, 10); lean = rnd.uniform(-0.25, 0.25)
        base = (x + lean * 60, top + 70)
        b.limb(base, (x, top), 2.2, 1.6, "iron", z=40, tone=0.1)
        gx, gy = x + lean * 14, top + 16
        b.limb((gx - 7, gy + lean * 4), (gx + 7, gy - lean * 4), 1.6, 1.6, "iron", z=41)
        if k % 3 == 0:
            b.plate([(x - 3, top), (x + 3, top), (x + 2, top - 16), (x, top - 20)], "stone", z=41, bevel=1.2)
    # ---- forelegs: shag to the elbow, then plates of ice down to the claws
    b.to("leg", (150, 210), pair=True)
    b.mass(lambda m: (m.ellipse(70, 150, 230, 330), m.poly([(84, 250), (222, 250), (236, 392), (70, 392)])), "navy", "smooth", depth=22, rough=3)
    down = lambda x, y: 90 + (x - 150) * 0.25
    b.tufts(lambda m: m.ellipse(78, 150, 226, 300), "ice", down, length=34, width=6, n=120, depth=22, z=6, tip=0.3)
    b.mass(lambda m: m.poly([(80, 290), (226, 286), (238, 380), (68, 382)]), "ice", "rock", size=20, depth=14, z=14, relief=1.3, rough=3, tone=0.14)
    b.mass(lambda m: m.poly([(58, 372), (246, 370), (254, 399), (50, 399)]), "frost", "rock", size=16, depth=10, z=20, relief=1.0, tone=0.1)
    for k in range(4):
        x = 70 + k * 50
        b.spike((x + 8, 384), (x - 6, 399), 14, "bone", z=34)
    # ---- the horns: ridged ice, out, up and in over the head
    b.to("horn", (236, 236), pair=True, parent="head", behind=True)
    b.tube(curve((246, 250), (96, 250), (150, 110), 14) + curve((150, 110), (190, 20), (268, 14), 10)[1:], 25, 3, "frost", z=10, rings=15, tip=0.25, zr=6)
    # ---- the throat, seen between the jaws
    b.to("maw", (300, 300), parent="head", behind=True)
    b.plate([(262, 292), (338, 292), (332, 372), (300, 382), (268, 372)], "blood", z=0, bevel=5, rise=-4)
    b.ball((300, 352), 16, "blood", z=2, ry=12, tone=0.25)
    # ---- the head: a dark wolf's face in a ruff of ice
    b.to("head", mid)
    b.mass(lambda m: (m.ellipse(214, 178, 386, 314), m.poly([(240, 240), (360, 240), (346, 304), (254, 304)])), "navy", "smooth", depth=20, z=20, rough=2)
    ruff = lambda x, y: math.degrees(math.atan2(y - 250, x - 300))
    b.tufts(lambda m: m.ellipse(200, 172, 400, 316), "frost", ruff, length=44, width=11, n=80, depth=16, z=22, jitter=12, tip=0.3, taper=0.3)
    b.tufts(lambda m: m.ellipse(226, 186, 374, 280), "ice", lambda x, y: 90 + (x - 300) * 0.6, length=20, width=8, n=70, depth=14, z=40, tip=0.15, taper=0.4)
    # ears
    for s in (-1, 1):
        b.plate([(300 + s * 52, 200), (300 + s * 84, 150), (300 + s * 80, 214)], "ice", z=44, bevel=3, tilt=(0.1 * s, 0.0))
    # the muzzle: bridge, lips and nose
    b.mass(lambda m: m.poly([(280, 232), (320, 232), (334, 286), (266, 286)]), "ice", "smooth", depth=10, z=60)
    b.ball((274, 288), 15, "frost", z=62, ry=12)
    b.ball((300, 284), 10, "night", z=78, ry=7)
    for k, x in enumerate((262, 272, 284)):
        b.spike((x, 294), (x - 1, 294 + (26 if k == 1 else 13)), 10, "bone", z=58)
    b.spike((296, 296), (296, 308), 8, "bone", z=58)
    for s in (-1, 1):
        b.eye((300 + s * 40, 246), 17, 6, "fbf7ee", slant=-0.4 * s, sym=False, sock=6)
    # ---- the lower jaw
    b.to("jaw", (300, 304), parent="head")
    b.mass(lambda m: m.poly([(256, 344), (344, 344), (336, 380), (300, 392), (264, 380)]), "navy", "smooth", depth=12, z=24)
    b.tufts(lambda m: m.poly([(258, 352), (342, 352), (334, 382), (266, 382)]), "frost", lambda x, y: 90 + (x - 300) * 0.9, length=18, width=7, n=36, depth=8, z=30, taper=0.4)
    for k, x in enumerate((266, 278, 290)):
        b.spike((x, 352), (x - 1, 352 - (22 if k == 0 else 11)), 9, "bone", z=44)
    return b.finish()
