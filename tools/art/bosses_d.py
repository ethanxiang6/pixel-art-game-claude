"""Boss models, part four: the Fallen Seraph, the Many-Handed, the Rootmother, the Storm Herald."""
import math
import random

from px import C
from sculpt import Model, curve, pt


def wing(b, root, a0, a1, n, l0, l1, w, mat, tip=None, tip_from=0.62, z=0.0, coverts=None):
    """A wing laid feather by feather: the longest at angle a0, the shortest at a1, each overlapping
    the last. `tip` paints the outer part of the long ones in another material; `coverts` adds a
    bed of small feathers over the roots."""
    for i in range(n - 1, -1, -1):
        t = i / (n - 1)
        length = l1 + (l0 - l1) * t ** 0.85
        ang = a0 + (a1 - a0) * t
        end = pt(root, ang, length)
        zz = z + (n - i) * 0.6
        b.limb(pt(root, ang, 12), end, w, w * 0.45, mat, zz, tone=((i % 3) - 1) * 0.04, tip=0.1)
        b.limb(pt(root, ang, length * 0.2), pt(root, ang, length * 0.96), 0.9, 0.9, mat, zz + w * 0.9, tone=-0.22)
        if tip and t < 0.75:
            b.limb(pt(root, ang, length * tip_from), end, w * 0.92, w * 0.45, tip, zz + 0.3, tone=((i % 2) - 0.5) * 0.08)
    if coverts:
        mid = (a0 + a1) / 2.0
        b.tufts(lambda m: m.poly([root, pt(root, a0, l1 * 0.42), pt(root, mid, l1 * 0.36), pt(root, a1, l0 * 0.5)]), coverts, lambda x, y: mid, length=20, width=6, n=60, depth=6, z=z + n * 0.6 + 4, taper=0.5, jitter=24, tip=0.15)


def seraph():
    """An angel that fell and kept its armour: black plate split by red light, six grey wings going
    dark at the tips, a crown of thorns for a halo, and the sword it fell with."""
    b = Model("seraph", 600, 420, light=(-0.4, -0.9), rim=("f5e7c3", "lrt"), haze=("b63a49", 0.9, 0.3))
    rnd = random.Random(17)
    sh = (268, 150)
    # ---- six wings
    b.to("wing_u", sh, pair=True, behind=True, soft=0.2)
    wing(b, sh, 196, 262, 15, 110, 250, 9, "feather", tip="blood", coverts="feather")
    b.to("wing_m", (264, 190), pair=True, behind=True, soft=0.25)
    wing(b, (264, 190), 176, 128, 12, 90, 210, 9, "feather", tip="blood", z=2, coverts="feather")
    b.to("wing_d", (268, 226), pair=True, behind=True, soft=0.3)
    wing(b, (268, 226), 122, 96, 10, 80, 180, 8, "feather", tip="blood", z=1, coverts="feather")
    # ---- the halo: thorns, and a light that has gone the colour of a coal
    b.to("halo", (300, 70), soft=0.3, sym=False)
    for k in range(26):
        a = k * 360 / 26
        c = (300 + math.cos(math.radians(a)) * 40, 66 + math.sin(math.radians(a)) * 11)
        b.ball(c, 3.4, "rust", z=10 if math.sin(math.radians(a)) > 0 else 0, tone=0.05)
        if k % 2 == 0:
            b.spike(c, (c[0] + math.cos(math.radians(a)) * 8 + rnd.randint(-3, 3), c[1] - 6 + rnd.randint(-5, 2)), 3.5, "rust", z=6)
    b.lit(lambda d: d.ellipse([262, 56, 338, 76], outline=C("f89646", 190), width=2), sym=False)
    b.halo([(300, 66)], "f89646", r=30, sym=False)
    # ---- legs
    b.to("leg", (286, 272), pair=True)
    b.mass(lambda m: (m.limb((286, 272), (282, 340), 24), m.limb((282, 340), (284, 400), 18)), "iron", "rock", size=10, depth=10, relief=1.3, tone=0.1)
    b.plate([(270, 398), (298, 398), (300, 418), (264, 418)], "iron", z=14, bevel=3)
    b.ball((282, 340), 9, "iron", z=20, tone=0.08)
    b.cracks("f06376", 5, (272, 280, 296, 400), seed=3, width=1, steps=(3, 6))
    # ---- the tabard, in rags
    b.to("tabard", (300, 262), soft=0.6, sym=False)
    for k in range(4):
        x = 280 + k * 13
        ln = 86 + rnd.randint(-10, 18)
        b.plate([(x - 8, 260), (x + 8, 260), (x + 7, 260 + ln), (x + 1, 260 + ln + 9), (x - 6, 260 + ln - 5)], "night", z=4 + k % 2, bevel=2.5, tilt=(rnd.uniform(-0.1, 0.1), 0.0))
    # ---- the body
    b.to("body", (300, 270), sym=False)
    b.mass(lambda m: m.poly([(256, 150), (344, 150), (350, 196), (330, 268), (270, 268), (250, 196)]), "iron", "rock", size=14, depth=16, relief=1.4, tone=0.1)
    b.plate([(272, 158), (328, 158), (322, 206), (300, 220), (278, 206)], "iron", z=22, bevel=4, tone=0.06)
    b.cracks("f06376", 8, (262, 160, 338, 262), seed=6, width=2, steps=(3, 6))
    b.halo([(300, 196)], "b63a49", r=22, sym=False)
    # ---- arms: pauldron, upper arm; then forearm and gauntlet
    b.to("arm", (252, 160), pair=True)
    b.mass(lambda m: m.limb((252, 164), (234, 226), 22), "iron", "rock", size=10, depth=10, relief=1.3)
    b.ball((250, 158), 17, "iron", z=20, ry=14, tone=0.08)
    b.spike((244, 148), (230, 128), 9, "iron", z=24)
    b.to("fore", (234, 226), pair=True, parent="arm")
    b.mass(lambda m: m.limb((234, 226), (226, 284), 18), "iron", "rock", size=9, depth=9, z=4, relief=1.3)
    b.ball((226, 288), 9, "iron", z=14)
    b.cracks("f06376", 2, (224, 230, 240, 280), seed=9, width=1, steps=(2, 4))
    # ---- the sword, point down
    b.to("sword", (226, 288), parent="fore_l", behind=True, sym=False)
    b.plate([(222, 294), (232, 290), (150, 404), (140, 408)], "iron", z=0, bevel=2.5, tilt=(0.2, 0.1), tone=0.1)
    b.limb((214, 282), (240, 300), 3, 3, "iron", z=3)
    b.limb((228, 290), (240, 274), 3, 3, "rust", z=4)
    b.lit(lambda d: d.line([(226, 296), (146, 404)], fill=C("f06376"), width=1), sym=False)
    # ---- the head
    b.to("head", (300, 150), sym=False)
    b.mass(lambda m: m.poly([(284, 106), (316, 106), (322, 136), (310, 154), (290, 154), (278, 136)]), "iron", "rock", size=9, depth=10, z=30, relief=1.2)
    for s in (-1, 1):
        b.spike((300 + s * 14, 110), (300 + s * 24, 82), 8, "iron", z=34)
    b.plate([(296, 96), (304, 96), (303, 134), (297, 134)], "iron", z=44, bevel=1.5)
    b.paint(lambda d: d.polygon([(284, 124), (316, 124), (312, 134), (288, 134)], fill=C("031a39")), sym=False)
    for s in (-1, 1):
        b.eye((300 + s * 8, 129), 6, 2.5, "f06376", slant=-0.2 * s, sym=False, sock=0)
    return b.finish()


def thousand_handed():
    """A tall thing in a robe that stands in front of an eclipse it brought with it. It has more
    arms than it should, and something bright in every palm."""
    b = Model("thousand_handed", 520, 440, light=(-0.4, -0.9), rim=("c7a3d9", "lrt"), haze=None)
    rnd = random.Random(31)
    # ---- the eclipse
    b.to("disc", (260, 176), sym=False)
    b.ball((260, 176), 158, "night", z=0, k=0.04, tone=-0.3)
    b.lit(lambda d: (d.ellipse([98, 14, 422, 338], outline=C("c7a3d9", 110), width=7), d.ellipse([102, 18, 418, 334], outline=C("fbf7ee"), width=3)), sym=False)
    # ---- the robe, in four ragged tiers that end in a point
    tiers = [(196, 300, 110, 12), (236, 344, 92, 10), (286, 388, 70, 8), (334, 436, 44, 6)]
    for k in range(3, -1, -1):
        y0, y1, half, n = tiers[k]
        b.to("robe%d" % k, (260, y0), soft=0.4 + k * 0.12, sym=False)
        hem = []
        for i in range(n + 1):
            x = 260 - half + i * (half * 2.0 / n)
            droop = (1 - abs(i - n / 2) / (n / 2)) * (16 if k < 3 else 30)
            hem.append((x, y1 - 14 + droop + (10 if i % 2 else -6) + rnd.randint(-4, 4)))
        top = 44 - k * 4
        shape = [(260 - top, y0), (260 + top, y0)] + hem[::-1]
        b.mass(lambda m, shape=shape: m.poly(shape), "cloth", "rock", size=9, depth=16, z=k * 2, relief=0.8, tone=0.07, aniso=(0.8, 4.5))
        b.limb((260 - top + 4, y0 + 4), (260 + top - 4, y0 + 4), 3, 3, "violet", z=30 + k * 2, tone=0.1)
    # ---- the body
    b.to("body", (260, 200), sym=False)
    b.mass(lambda m: m.poly([(232, 120), (288, 120), (298, 150), (284, 214), (236, 214), (222, 150)]), "cloth", "rock", size=9, depth=14, z=20, relief=0.8, tone=0.07, aniso=(0.8, 4.0))
    b.plate([(244, 116), (276, 116), (282, 142), (260, 156), (238, 142)], "night", z=40, bevel=3)
    b.lit(lambda d: d.polygon([(260, 128), (266, 138), (260, 148), (254, 138)], fill=C("c7a3d9")), sym=False)
    # ---- three pairs of arms, each an upper arm, a forearm, and a hand with an eye in it
    for name, ang, fang, z in (("a", 206, 250, 0), ("b", 180, 196, 2), ("c", 150, 160, 4)):
        root = (238, 136 + {"a": 0, "b": 12, "c": 26}[name])
        elbow = pt(root, ang, 62)
        hand = pt(elbow, fang, 66)
        b.to("arm_" + name, root, pair=True, behind=(name != "c"))
        b.limb(root, elbow, 7, 5, "cloth", z=z, tone=0.02)
        b.plate([pt(root, ang + 70, 9), pt(root, ang - 70, 9), pt(elbow, ang - 90, 12), pt(pt(elbow, ang, 10), ang + 90, 16)], "cloth", z=z - 1, bevel=2, tone=-0.08)
        b.to("fore_" + name, elbow, pair=True, parent="arm_" + name)
        b.limb(elbow, hand, 4.5, 3.5, "violet", z=z + 4, tone=-0.1)
        b.ball(hand, 8, "violet", z=z + 8, tone=0.05)
        for f in range(5):
            fa = fang - 56 + f * 28
            b.limb(pt(hand, fa, 5), pt(hand, fa, 17 if f in (1, 2, 3) else 12), 2.2, 1.2, "violet", z=z + 7, tip=0.2)
        b.paint(lambda d, hand=hand: d.ellipse([hand[0] - 4, hand[1] - 4, hand[0] + 4, hand[1] + 4], fill=C("031a39")))
        b.lit(lambda d, hand=hand: (d.ellipse([hand[0] - 3, hand[1] - 3, hand[0] + 3, hand[1] + 3], fill=C("c7a3d9")), d.point(hand, fill=C("fbf7ee"))))
        b.halo([hand], "c7a3d9", r=13)
    # ---- the head: a mask under a crown like a spire
    b.to("head", (260, 120), sym=False)
    b.plate([(250, 70), (270, 70), (266, 24), (260, -4), (254, 24)], "night", z=30, bevel=3, tilt=(0.1, 0.0))
    for s in (-1, 1):
        b.plate([(260 + s * 10, 78), (260 + s * 22, 80), (260 + s * 30, 34), (260 + s * 16, 52)], "night", z=26, bevel=2.5, tilt=(0.1 * s, 0.0))
        b.plate([(260 + s * 22, 86), (260 + s * 32, 90), (260 + s * 44, 58)], "night", z=24, bevel=2)
    b.mass(lambda m: m.poly([(244, 74), (276, 74), (280, 100), (260, 124), (240, 100)]), "bone", "smooth", depth=10, z=40, tone=-0.1)
    b.paint(lambda d: d.line([(260, 80), (260, 112)], fill=C("7c634f")), sym=False)
    for s in (-1, 1):
        b.eye((260 + s * 9, 94), 6, 2.5, "c7a3d9", slant=-0.35 * s, sym=False, sock=1)
    return b.finish()


def rootmother():
    """The oldest tree in the forest, on its feet: a trunk for a body, boughs for arms, a face in
    the bark, a crown in flower, and a hollow where something green is lit."""
    b = Model("rootmother", 560, 440, light=(-0.45, -0.85), rim=("addb70", "lrt"), haze=("2a5432", 0.9, 0.35))
    rnd = random.Random(41)
    bark = dict(kind="rock", size=8, relief=1.0, tone=0.1, aniso=(0.7, 5.0))
    # ---- roots
    b.to("root", (250, 400), pair=True)
    for (end, bend, r) in (((60, 436), (150, 372), 20), ((130, 438), (190, 400), 16), ((210, 438), (236, 414), 14)):
        b.tube(curve((262, 370), bend, end, 12), r, 4, "bark", z=0, rings=0, tip=0.1)
    # ---- the trunk
    b.to("body", (280, 420), sym=False)
    b.mass(lambda m: m.poly([(222, 150), (338, 150), (350, 250), (372, 420), (188, 420), (210, 250)]), "bark", depth=30, rough=3, **bark)
    for k in range(5):
        x = 206 + k * 36
        b.tube(curve((x, 418), (x + rnd.randint(-10, 10), 330), (x + (2 - k) * 6, 250), 10), 9, 5, "bark", z=24, tone=-0.06)
    b.paint(lambda d: d.ellipse([256, 250, 304, 326], fill=C("031a39")), sym=False)
    b.lit(lambda d: (d.ellipse([266, 270, 294, 316], fill=C("48a97f", 190)), d.ellipse([273, 284, 287, 308], fill=C("addb70"))), sym=False)
    b.halo([(280, 294)], "68d081", r=34, sym=False)
    for (x, y) in ((232, 210), (320, 232), (246, 360), (330, 340)):
        b.tufts(lambda m, x=x, y=y: m.ellipse(x - 12, y - 8, x + 12, y + 8), "leaf", lambda px_, py_: 270 + (px_ - x) * 3, length=12, width=5, n=14, depth=4, z=40, taper=0.5)
    # ---- arms: boughs, then branches that end in twig fingers
    b.to("arm", (218, 178), pair=True)
    b.mass(lambda m: m.limb((222, 180), (150, 250), 44), "bark", depth=16, rough=2, **bark)
    b.ball((216, 176), 24, "leaf", z=20, tone=0.0)
    b.tufts(lambda m: m.ellipse(190, 150, 244, 200), "leaf", lambda x, y: math.degrees(math.atan2(y - 176, x - 216)), length=16, width=6, n=40, depth=8, z=24, taper=0.5)
    b.to("fore", (150, 250), pair=True, parent="arm")
    b.tube(curve((152, 250), (110, 300), (96, 356), 10), 17, 8, "bark", z=6, tip=0.05)
    for (ang, ln) in ((120, 54), (98, 62), (76, 56), (150, 40)):
        tipp = pt((96, 356), ang, ln)
        b.tube(curve((96, 356), pt((96, 356), ang + 14, ln * 0.5), tipp, 6), 5, 1.2, "bark", z=10, tip=0.15)
    # ---- the head: a face the bark grew into
    b.to("head", (280, 150), sym=False)
    for s in (-1, 1):   # antlers of living wood
        b.tube(curve((280 + s * 20, 82), (280 + s * 50, 60), (280 + s * 62, 8), 8), 8, 2, "bark", z=30)
        b.tube(curve((280 + s * 40, 62), (280 + s * 74, 56), (280 + s * 92, 26), 6), 5, 1.5, "bark", z=30)
    b.mass(lambda m: m.poly([(246, 74), (314, 74), (324, 120), (300, 166), (260, 166), (236, 120)]), "bark", depth=16, z=40, rough=2, kind="rock", size=7, relief=1.0, tone=0.1, aniso=(0.7, 4.0))
    b.plate([(272, 112), (288, 112), (292, 140), (280, 148), (268, 140)], "bark", z=64, bevel=3, tone=0.08)
    b.paint(lambda d: d.polygon([(264, 150), (296, 150), (288, 158), (272, 158)], fill=C("031a39")), sym=False)
    for s in (-1, 1):
        b.eye((280 + s * 20, 110), 12, 4.5, "addb70", slant=-0.4 * s, sym=False, sock=3)
    # ---- the crown: leaf, and blossom
    b.to("crown", (280, 70), parent="head", soft=0.3, sym=False)
    for (cx, cy, r) in ((170, 60, 44), (232, 34, 46), (300, 22, 44), (368, 40, 46), (410, 74, 38), (126, 90, 30), (270, 62, 38), (336, 70, 36)):
        b.mass(lambda m, cx=cx, cy=cy, r=r: m.ellipse(cx - r, cy - r * 0.8, cx + r, cy + r * 0.8), "leaf", "rock", size=11, depth=r * 0.5, z=50, relief=1.3, rough=4, tone=0.14, mat2="emerald", mix2=0.3)
        for _ in range(3):
            fx, fy = cx + rnd.randint(-r + 8, r - 8), cy + rnd.randint(-int(r * 0.5), int(r * 0.5))
            b.ball((fx, fy), 4.5, "crimson", z=70, tone=0.2)
            b.paint(lambda d, fx=fx, fy=fy: d.point((fx, fy), fill=C("faeda0")), sym=False)
    return b.finish()


def storm_herald():
    """The bird the weather follows. Slate above, pale beneath, lightning along the leading edge
    of each wing, and talons that have carried off larger things than you."""
    b = Model("storm_herald", 640, 400, light=(-0.4, -0.9), rim=("c2d9fa", "lrt"), haze=None)
    rnd = random.Random(51)
    # ---- tail
    b.to("tail", (320, 290), soft=0.4, behind=True, sym=False)
    for k in range(9):
        ang = 62 + k * 7
        b.limb(pt((320, 280), ang, 10), pt((320, 280), ang, 112 - abs(k - 4) * 6), 9, 4, "storm", z=k * 0.5, tone=((k % 2) - 0.5) * 0.08, tip=0.12)
        b.limb(pt((320, 280), ang, 84 - abs(k - 4) * 6), pt((320, 280), ang, 112 - abs(k - 4) * 6), 8, 4, "frost", z=k * 0.5 + 0.3)
    # ---- wings: the arm of the wing, then the long hand of it
    b.to("wing", (286, 170), pair=True, behind=True, soft=0.15)
    wing(b, (286, 170), 186, 118, 12, 80, 170, 10, "storm", coverts="storm")
    b.tube(curve((286, 168), (220, 130), (150, 150), 10), 13, 8, "storm", z=30, tone=0.06)
    b.to("wingtip", (150, 150), pair=True, parent="wing", soft=0.35)
    wing(b, (150, 150), 200, 136, 11, 76, 142, 9, "storm", tip="frost", tip_from=0.7, z=2, coverts="storm")
    b.lit(lambda d: [d.line([(x, y), (x - 14, y + rnd.randint(-10, 10)), (x - 30, y + rnd.randint(-8, 8)), (x - 44, y + rnd.randint(-12, 12))], fill=C("fbf7ee"), width=1)
                     for (x, y) in ((250, 150), (190, 132), (130, 140), (80, 120))])
    # ---- legs and talons
    b.to("leg", (296, 300), pair=True)
    b.tufts(lambda m: m.ellipse(280, 270, 316, 320), "storm", lambda x, y: 92, length=22, width=7, n=30, depth=8, z=0, taper=0.5)
    b.limb((298, 312), (292, 350), 6, 5, "gold", z=4, tone=-0.05)
    for (ang, ln) in ((140, 34), (100, 38), (60, 32), (190, 18)):
        b.tube(curve((292, 350), pt((292, 350), ang - 16, ln * 0.6), pt((292, 350), ang, ln), 6), 5, 1.5, "gold", z=6, tip=0.1)
        b.spike(pt((292, 350), ang, ln - 4), pt((292, 350), ang + 14, ln + 10), 5, "iron", z=8)
    # ---- the body
    b.to("body", (320, 300), sym=False)
    b.mass(lambda m: m.ellipse(256, 130, 384, 320), "storm", "smooth", depth=30, z=10)
    b.tufts(lambda m: m.ellipse(258, 132, 382, 316), "storm", lambda x, y: 90 + (x - 320) * 0.35, length=24, width=8, n=170, depth=30, z=12, taper=0.5, tip=0.12)
    b.tufts(lambda m: m.ellipse(284, 176, 356, 310), "frost", lambda x, y: 90 + (x - 320) * 0.35, length=22, width=8, n=90, depth=14, z=44, taper=0.5, tip=0.15)
    # ---- the head
    b.to("head", (320, 150), sym=False)
    b.mass(lambda m: m.ellipse(276, 84, 364, 166), "storm", "smooth", depth=22, z=60)
    b.tufts(lambda m: m.ellipse(278, 86, 362, 164), "storm", lambda x, y: math.degrees(math.atan2(y - 110, x - 320)), length=18, width=7, n=110, depth=20, z=62, taper=0.5, tip=0.12)
    for s in (-1, 1):
        b.plate([(320 + s * 8, 114), (320 + s * 44, 102), (320 + s * 40, 120), (320 + s * 12, 126)], "navy", z=90, bevel=2.5, tilt=(0.0, -0.2))
        b.eye((320 + s * 24, 124), 11, 4.5, "c2d9fa", slant=-0.35 * s, sym=False, sock=3)
    b.plate([(306, 128), (334, 128), (328, 150), (320, 176), (312, 150)], "gold", z=96, bevel=4, tilt=(0.12, 0.0))
    b.paint(lambda d: (d.point((314, 138), fill=C("463b36")), d.point((326, 138), fill=C("463b36"))), sym=False)
    b.to("crest", (320, 92), parent="head", soft=0.5, behind=True, sym=False)
    for k in range(7):
        ang = 240 + k * 10
        b.limb(pt((320, 100), ang, 6), pt((320, 100), ang, 44 - abs(k - 3) * 5), 6, 2, "storm" if k % 2 else "frost", z=k * 0.4, tip=0.15)
    b.to("beak", (320, 152), parent="head", behind=True, sym=False)
    b.plate([(310, 150), (330, 150), (326, 168), (320, 184), (314, 168)], "horn", z=80, bevel=3)
    return b.finish()
