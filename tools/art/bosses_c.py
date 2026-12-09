"""Boss models, part three: the Sun Tyrant, the World Eater, the Crimson Wyrm, the Abyssal Eye."""
import math
import random

from px import C
from sculpt import Model, curve, pt


def sun_tyrant():
    """A king who would not stop burning: a giant in cracked bronze with noon coming through the
    cracks, a crown of rays, and a spear whose point is on fire."""
    b = Model("sun_tyrant", 560, 440, light=(-0.4, -0.9), rim=("fede5e", "lrt"), haze=("f5af51", 0.88, 0.35))
    rnd = random.Random(3)
    # ---- the spear, behind the hand that holds it
    b.to("spear", (442, 300), parent="fore_r", behind=True, sym=False)
    foot, head = (404, 438), (522, 52)
    b.limb(foot, head, 3.5, 3.0, "bark", z=0, tone=0.05)
    b.limb((500, 120), (506, 100), 6, 6, "gold", z=2)
    b.plate([(504, 104), (522, 96), (534, 26), (514, 60)], "gold", z=3, bevel=3, tilt=(0.2, 0.0))
    b.lit(lambda d: (d.polygon([(506, 96), (500, 40), (520, 60), (528, 4), (540, 40), (546, 20), (540, 80), (524, 100)], fill=C("f89646")),
                     d.polygon([(514, 90), (512, 54), (524, 66), (530, 30), (536, 70), (526, 94)], fill=C("fede5e"))), sym=False)
    b.halo([(524, 50)], "f89646", r=44, sym=False)
    # ---- legs
    b.to("leg", (246, 268), pair=True)
    b.mass(lambda m: (m.limb((246, 268), (232, 350), 58), m.limb((232, 350), (226, 410), 44)), "bronze", "rock", size=18, depth=20, relief=1.2, rough=2, tone=0.1)
    b.mass(lambda m: m.poly([(190, 404), (270, 404), (276, 438), (180, 438)]), "bronze", "rock", size=14, depth=10, z=10, relief=1.2)
    b.ball((234, 350), 18, "gold", z=30, ry=14, tone=-0.05)
    b.cracks("fede5e", 8, (200, 280, 270, 420), seed=2, width=1, steps=(3, 6))
    # ---- the cloth at his waist, long since scorched
    b.to("tabard", (280, 268), soft=0.6, sym=False)
    for k in range(5):
        x = 240 + k * 20
        ln = 80 + rnd.randint(-14, 20) - abs(k - 2) * 8
        b.plate([(x - 11, 266), (x + 11, 266), (x + 9, 266 + ln), (x, 266 + ln + 10), (x - 8, 266 + ln - 6)], "rust", z=2 + k % 2, bevel=3, tilt=(rnd.uniform(-0.1, 0.1), 0.0), tone=-0.05)
    # ---- the body
    b.to("body", (280, 280), sym=False)
    b.mass(lambda m: m.poly([(190, 116), (370, 116), (392, 176), (346, 282), (214, 282), (168, 176)]), "bronze", "rock", size=24, depth=26, relief=1.3, rough=2, tone=0.1)
    b.mass(lambda m: m.poly([(214, 262), (346, 262), (338, 290), (222, 290)]), "gold", "rock", size=12, depth=8, z=8, relief=1.0, tone=0.08)
    b.cracks("fede5e", 9, (190, 124, 370, 270), seed=5, width=2, steps=(3, 6), branch=0.25)
    b.halo([(280, 190)], "f89646", r=40, sym=False)
    # ---- arms: pauldrons that are suns themselves
    b.to("arm", (186, 138), pair=True)
    for k in range(9):
        ang = 150 + k * 22
        b.spike(pt((180, 132), ang, 18), pt((180, 132), ang, 50 + (k % 2) * 14), 8, "gold", z=2)
    b.mass(lambda m: m.limb((186, 142), (148, 232), 56), "bronze", "rock", size=18, depth=20, z=6, relief=1.2, rough=2, tone=0.1)
    b.ball((182, 134), 30, "gold", z=30, ry=26, tone=-0.02)
    b.cracks("fede5e", 4, (150, 150, 200, 230), seed=7, width=1, steps=(3, 5))
    b.to("fore", (148, 232), pair=True, parent="arm")
    b.mass(lambda m: m.limb((148, 232), (138, 300), 46), "bronze", "rock", size=16, depth=18, z=8, relief=1.2, rough=2, tone=0.1)
    b.mass(lambda m: m.ellipse(112, 286, 164, 338), "bronze", "rock", size=12, depth=14, z=20, relief=1.4)
    b.cracks("fede5e", 4, (126, 240, 164, 320), seed=8, width=1, steps=(2, 5))
    # ---- the crown of rays, turning behind his head
    b.to("crown", (280, 86), parent="head", behind=True, sym=False)
    for k in range(18):
        ang = k * 20 + 6
        ln = 78 if k % 2 == 0 else 52
        b.spike(pt((280, 86), ang, 20), pt((280, 86), ang, ln), 10, "gold", z=0, tone=0.05)
    b.ball((280, 86), 24, "gold", z=4, tone=0.1)
    # ---- the head
    b.to("head", (280, 118), sym=False)
    b.mass(lambda m: m.poly([(254, 60), (306, 60), (314, 100), (300, 124), (260, 124), (246, 100)]), "bronze", "rock", size=13, depth=14, z=20, relief=1.2, tone=0.08)
    b.plate([(274, 50), (286, 50), (284, 96), (276, 96)], "gold", z=40, bevel=2)
    b.paint(lambda d: d.rectangle([258, 84, 302, 92], fill=C("031a39")), sym=False)
    for s in (-1, 1):
        b.eye((280 + s * 12, 88), 8, 3, "fede5e", sym=False, sock=1)
    return b.finish()


def world_eater():
    """A serpent long enough to have a castle caught in its coils. The head comes down to look at
    you with six eyes; the mouth under it is a ring of teeth."""
    b = Model("world_eater", 640, 420, light=(-0.45, -0.85), rim=("addb70", "lrt"), haze=("48a97f", 0.86, 0.4))
    rnd = random.Random(9)

    def snake(pts, w):
        return lambda m: [m.limb(pts[i], pts[i + 1], w) for i in range(len(pts) - 1)]

    # ---- the far coil, and the castle it has not let go of
    b.to("coil", (320, 420), lag=0.55, sym=False)
    for (x0, x1, y0, y1) in ((226, 262, 16, 150), (264, 322, -6, 150), (326, 360, 30, 150), (190, 222, 52, 150), (364, 392, 60, 150)):
        b.mass(lambda m, x0=x0, x1=x1, y0=y0, y1=y1: m.rect(x0, y0, x1, y1), "moss", "brick", size=7, depth=6, z=0, relief=0.9, rough=1.5, tone=0.14, gaps=0.08)
        x = x0
        while x + 6 <= x1:
            b.plate([(x, y0 + 1), (x + 6, y0 + 1), (x + 6, y0 - 7), (x, y0 - 7)], "moss", z=4, bevel=1.4)
            x += 11
        b.paint(lambda d, x0=x0, x1=x1, y0=y0: d.rectangle([(x0 + x1) / 2 - 2, y0 + 14, (x0 + x1) / 2 + 2, y0 + 26], fill=C("0d2922")), sym=False)
    far = curve((30, 430), (60, 110), (300, 140), 14) + curve((300, 140), (560, 160), (610, 430), 14)[1:]
    b.mass(snake(far, 128), "emerald", "scale", size=17, depth=44, z=10, relief=1.2, tone=0.1)
    # ---- the neck, coming down out of the coil with its belly showing
    b.to("neck", (420, 150), parent="coil", sym=False)
    neck = curve((470, 120), (430, 230), (330, 300), 12)
    b.mass(snake(neck, 150), "emerald", "scale", size=16, depth=46, z=40, relief=1.2, tone=0.1)
    b.mass(snake(curve((452, 150), (410, 240), (330, 300), 10), 66), "leaf", "scale", size=13, depth=22, z=70, relief=1.0, tone=0.08)

    def runes(d):
        r2 = random.Random(4)
        for k in range(14):
            x, y = 450 - k * 8 + r2.randint(-10, 10), 150 + k * 9
            d.line([(x, y), (x + r2.randint(3, 6), y + r2.randint(-4, 4)), (x + r2.randint(-2, 2), y + 7)], fill=C("addb70"), width=1)
            d.point((x + 6, y + 2), fill=C("fbf7ee"))
    b.lit(runes, sym=False)
    # ---- the mouth: dark, and ringed
    b.to("maw", (320, 350), parent="head", behind=True, sym=False)
    b.ball((320, 356), 62, "blood", z=0, ry=44, k=-0.3, tone=-0.1)
    for k in range(14):
        ang = k * 360 / 14
        b.spike(pt((320, 356), ang, 54), pt((320, 356), ang, 34), 8, "bone", z=6)
    # ---- the head: broad, flat and many-eyed
    b.to("head", (320, 270), sym=False)
    b.mass(lambda m: (m.ellipse(196, 214, 444, 372), m.poly([(214, 300), (426, 300), (398, 404), (242, 404)])), "emerald", "scale", size=15, depth=40, z=80, relief=1.2, tone=0.1)
    b.mass(lambda m: m.ellipse(246, 226, 394, 300), "leaf", "scale", size=12, depth=14, z=118, relief=1.0, tone=0.08)
    b.paint(lambda d: d.ellipse([266, 324, 374, 398], fill=(0, 0, 0, 0)), sym=False)
    # a lip of heavier scales round the mouth
    for k in range(18):
        ang = k * 20
        c = pt((320, 360), ang, 60)
        b.ball((c[0], 360 + (c[1] - 360) * 0.72), 9, "emerald", z=126, tone=0.06)
    for s in (-1, 1):
        for k, (dx, dy, w) in enumerate(((58, 282, 12), (86, 296, 10), (70, 312, 8))):
            b.eye((320 + s * dx, dy), w, w * 0.55, "addb70", slant=-0.3 * s, pupil="0d2922", sym=False, sock=3)
        b.paint(lambda d, s=s: d.ellipse([320 + s * 12 - 3, 318, 320 + s * 12 + 3, 324], fill=C("0d2922")), sym=False)
    # ---- the two great fangs that fold down over the mouth
    b.to("fang", (286, 344), pair=True, parent="head")
    b.tube(curve((282, 338), (262, 372), (290, 404), 8), 9, 2, "bone", z=140, tip=0.15)
    # ---- the lower lip
    b.to("jaw", (320, 384), parent="head", sym=False)
    b.mass(lambda m: m.poly([(262, 388), (378, 388), (366, 418), (274, 418)]), "emerald", "scale", size=12, depth=12, z=120, relief=1.0)
    return b.finish()


def crimson_wyrm():
    """A dragon the colour of the inside of a forge, crouched over its own claws, with the sword
    of the king who nearly killed it still standing in its shoulder."""
    b = Model("crimson_wyrm", 640, 400, light=(-0.45, -0.85), rim=("f89646", "lr"), haze=("c1523c", 0.86, 0.4))
    rnd = random.Random(21)
    # ---- wings, half folded behind the shoulders
    b.to("wing", (228, 150), pair=True, behind=True)
    b.mass(lambda m: m.poly([(232, 150), (60, 40), (10, 150), (40, 300), (120, 230), (170, 320), (230, 240)]), "blood", "smooth", depth=10, tone=0.0)
    for end in ((60, 44), (14, 150), (44, 296), (168, 316)):
        b.tube(curve((230, 152), ((230 + end[0]) / 2, (152 + end[1]) / 2 - 20), end, 8), 7, 2, "crimson", z=14, tone=-0.05)
    b.spike((60, 44), (40, 10), 12, "iron", z=18)
    # ---- the back: a hill of scales with a ridge of spines
    b.to("body", (320, 400), sym=False)
    b.mass(lambda m: (m.ellipse(150, 70, 490, 360), m.rect(170, 240, 470, 400)), "crimson", "scale", size=15, depth=44, relief=1.2, tone=0.1)
    for k in range(9):
        x = 216 + k * 26
        top = 78 - (1 - abs(k - 4) / 4.5) * 34
        b.plate([(x - 12, top + 34), (x + 12, top + 34), (x + rnd.randint(-3, 3), top - 8)], "iron", z=30, bevel=3, tilt=(rnd.uniform(-0.1, 0.1), 0.0))
    # the sword
    b.to("sword", (452, 150), parent="body", sym=False)
    b.plate([(444, 150), (458, 146), (500, 30), (490, 24)], "stone", z=40, bevel=2.5, tilt=(0.25, 0.0))
    b.limb((476, 40), (516, 54), 4, 4, "iron", z=44)
    b.limb((496, 28), (512, -6), 3.5, 3.5, "iron", z=44)
    b.ball((514, -8), 6, "gold", z=46)
    # ---- forelegs
    b.to("leg", (190, 220), pair=True)
    b.mass(lambda m: (m.limb((196, 216), (160, 310), 84), m.limb((160, 310), (150, 366), 64)), "crimson", "scale", size=14, depth=28, z=20, relief=1.2, tone=0.1)
    b.mass(lambda m: m.poly([(104, 352), (204, 352), (214, 398), (92, 398)]), "crimson", "scale", size=12, depth=14, z=34, relief=1.1)
    for k in range(4):
        x = 104 + k * 30
        b.tube(curve((x + 8, 372), (x - 4, 384), (x - 12, 399), 5), 8, 2, "iron", z=50, tip=0.1)
    # ---- the fire in its throat
    b.to("maw", (320, 300), parent="head", behind=True, sym=False)
    b.plate([(250, 286), (390, 286), (380, 372), (320, 392), (260, 372)], "bronze", z=0, bevel=10, rise=8)
    b.lit(lambda d: (d.ellipse([270, 310, 370, 392], fill=C("f89646", 150)), d.ellipse([292, 336, 348, 392], fill=C("fede5e", 190))), sym=False)
    # ---- horns
    b.to("horn", (262, 190), pair=True, parent="head", behind=True)
    b.tube(curve((268, 196), (212, 170), (214, 100), 10) + curve((214, 100), (218, 60), (250, 44), 6)[1:], 19, 3, "iron", z=20, rings=12, tip=0.12, zr=4)
    # ---- the head: a wedge of plate and scale
    b.to("head", (320, 240), sym=False)
    b.mass(lambda m: m.poly([(236, 196), (404, 196), (432, 250), (398, 304), (242, 304), (208, 250)]), "crimson", "scale", size=13, depth=30, z=60, relief=1.2, tone=0.1)
    b.mass(lambda m: m.poly([(290, 188), (350, 188), (362, 290), (320, 304), (278, 290)]), "crimson", "rock", size=16, depth=14, z=88, relief=1.3, tone=0.08)
    for s in (-1, 1):
        b.plate([(320 + s * 34, 214), (320 + s * 92, 196), (320 + s * 84, 226), (320 + s * 40, 234)], "blood", z=100, bevel=3, tilt=(0.0, -0.2))
        b.eye((320 + s * 58, 238), 17, 6, "fede5e", slant=-0.4 * s, pupil="421c2b", sym=False, sock=4)
        b.spike((320 + s * 96, 214), (320 + s * 126, 190), 12, "iron", z=70)
        b.spike((320 + s * 104, 244), (320 + s * 138, 240), 10, "iron", z=70)
        b.paint(lambda d, s=s: d.ellipse([320 + s * 14 - 4, 280, 320 + s * 14 + 4, 288], fill=C("421c2b")), sym=False)
    for k, x in enumerate((252, 268, 284, 300, 320, 340, 356, 372, 388)):
        b.spike((x, 300), (x, 300 + (26 if k in (1, 7) else 14)), 10, "bone", z=92)
    # ---- the lower jaw
    b.to("jaw", (320, 306), parent="head", sym=False)
    b.mass(lambda m: m.poly([(254, 350), (386, 350), (374, 388), (320, 399), (266, 388)]), "crimson", "scale", size=12, depth=14, z=66, relief=1.1)
    for k, x in enumerate((266, 284, 302, 320, 338, 356, 374)):
        b.spike((x, 356), (x, 356 - (22 if k in (0, 6) else 12)), 10, "bone", z=84)
    return b.finish()


def abyssal_eye():
    """It has been watching since before there was light to see by: one eye in a mantle of dark
    flesh, chained to the walls of its pit, with everything it holds things with hanging below."""
    b = Model("abyssal_eye", 600, 420, light=(-0.4, -0.9), rim=("c7a3d9", "lrt"), haze=("6d63c6", 0.84, 0.35))
    rnd = random.Random(13)
    # ---- the chains that hold it over the pit
    b.to("chain", (126, 150), pair=True, soft=0.3, behind=True)
    b.tube([(0, 10), (40, 60), (86, 110), (130, 156)], 7, 7, "iron", z=0, rings=11)
    b.tube([(0, 250), (50, 236), (104, 220)], 6, 6, "iron", z=0, rings=11)
    # ---- the great side arms
    b.to("tent", (150, 230), pair=True, soft=0.35)
    b.tube(curve((170, 220), (40, 250), (60, 360), 12) + curve((60, 360), (76, 416), (120, 400), 6)[1:], 30, 6, "void", z=0, rings=17, tip=0.12)
    b.tube(curve((190, 270), (110, 330), (150, 410), 12), 20, 4, "violet", z=6, rings=13, tip=0.1)
    # ---- the mantle
    b.to("body", (300, 250), sym=False)
    b.mass(lambda m: (m.ellipse(96, 40, 504, 330), m.ellipse(150, 20, 450, 220)), "void", "rock", size=15, depth=44, relief=0.9, rough=4, tone=0.08, aniso=(3.2, 1.0))
    for k in range(5):   # heavy folds of flesh over the eye
        y = 60 + k * 16
        b.tube(curve((150 + k * 14, y + 56), (300, y - 10 + k * 4), (450 - k * 14, y + 56), 14), 9, 9, "violet" if k % 2 else "void", z=40 + k * 3, tone=-0.08)
    # ---- the eye
    b.to("eye", (300, 190), parent="body", sym=False)
    b.ball((300, 190), 112, "frost", z=60, ry=62, k=0.5)
    b.paint(lambda d: (d.ellipse([240, 134, 360, 246], fill=C("6d63c6")), d.ellipse([250, 142, 350, 238], fill=C("c7a3d9")), d.ellipse([262, 152, 338, 228], fill=C("818dc6")),
                       [d.line([pt((300, 190), a, 40), pt((300, 190), a, 56)], fill=C("4c589e")) for a in range(0, 360, 12)]), sym=False)

    def veins(d):
        r2 = random.Random(2)
        for s in (-1, 1):
            for k in range(5):
                x, y = 300 + s * 108, 176 + k * 8
                pts = [(x, y)]
                for _ in range(4):
                    x -= s * r2.randint(6, 10); y += r2.randint(-4, 4); pts.append((x, y))
                d.line(pts, fill=C("f06376"))
    b.paint(veins, sym=False)
    # ---- the pupil, which follows you
    b.to("pupil", (300, 190), parent="eye", sym=False)
    b.paint(lambda d: d.polygon([(300, 140), (313, 190), (300, 240), (287, 190)], fill=C("031a39")), sym=False)
    b.lit(lambda d: (d.polygon([(300, 150), (305, 190), (300, 230), (295, 190)], fill=C("c7a3d9")), d.line([(300, 158), (300, 222)], fill=C("fbf7ee"))), sym=False)
    b.halo([(300, 190)], "c7a3d9", r=30, sym=False)
    # ---- the lids
    b.to("lid_u", (300, 130), parent="body", sym=False)
    b.mass(lambda m: m.poly([(176, 190)] + curve((176, 190), (300, 96), (424, 190), 14) + [(424, 190)] + curve((424, 190), (300, 132), (176, 190), 14)), "violet", "smooth", depth=10, z=80, tone=-0.05)
    b.to("lid_d", (300, 250), parent="body", sym=False)
    b.mass(lambda m: m.poly(curve((180, 196), (300, 286), (420, 196), 14) + curve((420, 196), (300, 250), (180, 196), 14)), "void", "smooth", depth=10, z=80, tone=0.0)
    # ---- tusks, either side of the mouthparts
    b.to("tusk", (232, 290), pair=True, parent="body")
    b.tube(curve((238, 286), (206, 340), (246, 384), 10), 10, 2, "bone", z=90, tip=0.15)
    # ---- what hangs below
    for k in range(5):
        x = 244 + k * 28
        b.to("tendril%d" % k, (x, 296), soft=0.6, sym=False)
        ln = 96 + rnd.randint(-10, 22) - abs(k - 2) * 6
        sway = rnd.randint(-16, 16)
        b.tube(curve((x, 292), (x + sway, 292 + ln * 0.6), (x - sway * 0.6, 292 + ln), 12), 13, 4, "violet" if k % 2 else "void", z=20 + k, rings=10, tip=0.12)
    return b.finish()
