"""Boss models, part two: the Mountain Maw, the Last Titan, the Bell Keeper."""
import random

from px import C
from sculpt import Model, curve


def crenels(b, x0, x1, y, mat, z, w=7, h=7, gap=6):
    """Battlements along the top of a wall."""
    x = x0
    while x + w <= x1:
        b.plate([(x, y), (x + w, y), (x + w, y - h), (x, y - h)], mat, z=z, bevel=1.4)
        x += w + gap


def tower(b, x0, x1, y0, y1, mat, z, roof=None, size=7):
    """A masonry tower with battlements, or a cone of roof tiles."""
    b.mass(lambda m: m.rect(x0, y0, x1, y1), mat, "brick", size=size, depth=6, z=z, relief=0.8, tone=0.12)
    if roof:
        b.mass(lambda m: m.poly([(x0 - 4, y0 + 2), (x1 + 4, y0 + 2), ((x0 + x1) / 2, y0 - (x1 - x0) * 1.1)]), roof, "scale", size=6, depth=5, z=z + 2)
    else:
        crenels(b, x0 - 2, x1 + 2, y0 + 1, mat, z + 2)
    b.paint(lambda d: d.rectangle([(x0 + x1) / 2 - 2, y0 + 12, (x0 + x1) / 2 + 2, y0 + 22], fill=C("031a39")), sym=False)


def mountain_maw():
    """A mountain that woke up hungry: crags for a brow, coals for eyes, a mouth of stone teeth
    with the fire of the earth behind them, and a castle still standing on its head."""
    b = Model("mountain_maw", 680, 420, light=(-0.4, -0.9), rim=("f89646", "lr"), haze=("c1523c", 0.86, 0.4))
    rnd = random.Random(7)
    # ---- the fire inside, seen through the mouth
    b.to("fire", (340, 330), sym=False)
    b.plate([(170, 250), (510, 250), (530, 366), (150, 366)], "bronze", z=0, bevel=14, rise=10, tone=0.1)
    b.ball((340, 356), 110, "gold", z=4, ry=40, tone=0.25)
    b.lit(lambda d: (d.ellipse([220, 300, 460, 366], fill=C("f89646", 120)), d.ellipse([270, 322, 410, 366], fill=C("fede5e", 150))), sym=False)
    # ---- the mountain
    b.to("body", (340, 420), sym=False)
    hill = [(10, 420), (50, 320), (96, 250), (150, 180), (214, 120), (270, 84), (330, 50), (392, 70), (452, 116), (520, 176), (580, 250), (628, 322), (670, 420),
            (540, 420), (512, 268), (440, 244), (240, 244), (168, 268), (140, 420)]
    b.mass(lambda m: m.poly(hill), "basalt", "rock", size=36, depth=30, relief=1.4, rough=6, tone=0.1, mat2="plum", mix2=0.25)
    # the floor of the mouth, so nothing shows through when the jaw comes up
    b.mass(lambda m: m.rect(132, 364, 548, 420), "basalt", "rock", size=24, depth=8, z=-6, relief=1.0, tone=0.06)
    # shoulders of loose boulders
    for (x, y, r) in ((70, 360, 44), (130, 300, 36), (610, 360, 44), (552, 300, 36), (96, 400, 30), (590, 404, 30), (190, 210, 30), (492, 206, 30)):
        b.mass(lambda m, x=x, y=y, r=r: m.ellipse(x - r, y - r, x + r, y + r), "basalt", "rock", size=18, depth=r * 0.6, z=22, relief=1.5, rough=3, tone=0.12)
    # the upper lip and its teeth
    b.mass(lambda m: m.poly([(160, 236), (520, 236), (536, 276), (144, 276)]), "plum", "rock", size=22, depth=12, z=40, relief=1.2, rough=3)
    for k in range(13):
        x = 172 + k * 28 + rnd.randint(-4, 4)
        ln = rnd.randint(22, 46) if k not in (0, 12) else 16
        b.plate([(x - 9, 268), (x + 9, 268), (x + rnd.randint(-3, 3), 268 + ln)], "stone", z=46, bevel=3, tilt=(rnd.uniform(-0.15, 0.15), 0.0), tone=-0.08)
    b.cracks("f89646", 40, (40, 120, 640, 400), seed=4, width=2, steps=(3, 6))
    b.cracks("fede5e", 10, (150, 250, 530, 300), seed=9, width=1, steps=(2, 4))
    # ---- what was built on it
    b.to("crown", (340, 70), parent="body", soft=0.15, sym=False)
    tower(b, 300, 330, 14, 62, "stone", 44)
    tower(b, 336, 372, 28, 78, "stone", 42, roof="roof")
    tower(b, 262, 290, 44, 94, "stone", 40)
    b.mass(lambda m: m.rect(286, 52, 392, 86), "stone", "brick", size=6, depth=5, z=38, gaps=0.12)
    tower(b, 168, 190, 124, 168, "stone", 40)
    tower(b, 490, 514, 118, 160, "stone", 40, roof="roof")
    # ---- the eyes: coals in their sockets
    b.to("eyes", (340, 200), parent="body", sym=False)
    for s in (-1, 1):
        cx = 340 + s * 92
        b.paint(lambda d, cx=cx, s=s: d.polygon([(cx - 44, 200 - s * 10), (cx + 44, 200 + s * 10), (cx + 30, 226), (cx - 30, 226)], fill=C("031a39")), sym=False)
        b.lit(lambda d, cx=cx, s=s: (d.polygon([(cx - 36, 204 - s * 8), (cx + 36, 204 + s * 8), (cx + 24, 222), (cx - 24, 222)], fill=C("f89646")),
                                     d.polygon([(cx - 20, 210 - s * 4), (cx + 20, 210 + s * 4), (cx + 12, 220), (cx - 12, 220)], fill=C("fede5e"))), sym=False)
        b.halo([(cx, 212)], "f89646", r=40, sym=False)
    # ---- the brows: slabs that can lower over the eyes
    b.to("brow", (250, 176), pair=True, parent="body")
    b.mass(lambda m: m.poly([(180, 176), (252, 150), (318, 172), (316, 196), (250, 184), (184, 206)]), "plum", "rock", size=20, depth=12, z=44, relief=1.4, rough=2)
    # ---- the lower jaw
    b.to("jaw", (340, 340), sym=False)
    b.mass(lambda m: m.poly([(130, 356), (550, 356), (580, 420), (100, 420)]), "basalt", "rock", size=26, depth=18, z=30, relief=1.4, rough=4, mat2="plum", mix2=0.25)
    for k in range(12):
        x = 160 + k * 30 + rnd.randint(-5, 5)
        ln = rnd.randint(20, 40)
        b.plate([(x - 10, 366), (x + 10, 366), (x + rnd.randint(-3, 3), 366 - ln)], "stone", z=50, bevel=3, tilt=(rnd.uniform(-0.15, 0.15), 0.0), tone=-0.06)
    b.cracks("f89646", 14, (120, 360, 560, 410), seed=6, width=2, steps=(2, 4))
    # ---- boulders that hang in the heat at its sides
    b.to("rock", (60, 200), pair=True, soft=0.4)
    for (x, y, r) in ((54, 196, 22), (96, 150, 13), (30, 250, 11)):
        b.mass(lambda m, x=x, y=y, r=r: m.ellipse(x - r, y - r, x + r, y + r), "basalt", "rock", size=10, depth=r * 0.7, relief=1.6, rough=2, tone=0.12)
    return b.finish()


def last_titan():
    """The last of the giants that were built, not born: a walking keep. Its head is a gatehouse,
    its shoulders still carry their roofs, and it swings a tower it tore from its own wall."""
    b = Model("last_titan", 600, 440, light=(-0.5, -0.8), rim=("f29279", "lrt"), haze=("c1523c", 0.86, 0.35))
    rnd = random.Random(5)
    # ---- legs: piers of masonry on block feet
    b.to("leg", (250, 286), pair=True)
    b.mass(lambda m: m.poly([(212, 270), (290, 270), (284, 384), (206, 384)]), "stone", "brick", size=9, depth=14, relief=1.0, tone=0.14, mat2="brick", mix2=0.18, gaps=0.04)
    b.mass(lambda m: m.poly([(190, 380), (296, 380), (300, 438), (180, 438)]), "stone", "brick", size=11, depth=12, z=8, relief=1.2, tone=0.14)
    b.mass(lambda m: m.ellipse(206, 300, 290, 352), "stone", "rock", size=14, depth=12, z=14, relief=1.3)
    # ---- the tower it carries, behind the arm that holds it
    b.to("club", (112, 336), parent="fore_l", behind=True, sym=False)
    ax, ay = (46 - 112) / 208.0, (140 - 336) / 208.0     # the long axis of the tower, base at the fist
    sx, sy = -ay, ax

    def quad(t0, t1, w0, w1):
        return [(112 + ax * t0 - sx * w0, 336 + ay * t0 - sy * w0), (112 + ax * t0 + sx * w0, 336 + ay * t0 + sy * w0),
                (112 + ax * t1 + sx * w1, 336 + ay * t1 + sy * w1), (112 + ax * t1 - sx * w1, 336 + ay * t1 - sy * w1)]

    b.mass(lambda m: m.poly(quad(-30, 190, 30, 34)), "stone", "brick", size=8, depth=12, relief=1.0, rough=2.5, tone=0.16, mat2="brick", mix2=0.12, gaps=0.05)
    b.mass(lambda m: m.poly(quad(180, 202, 40, 40)), "stone", "brick", size=7, depth=8, z=6)
    for k in range(5):
        w0 = -40 + k * 17
        b.plate([(112 + ax * 202 + sx * w0, 336 + ay * 202 + sy * w0), (112 + ax * 202 + sx * (w0 + 10), 336 + ay * 202 + sy * (w0 + 10)),
                 (112 + ax * 214 + sx * (w0 + 10), 336 + ay * 214 + sy * (w0 + 10)), (112 + ax * 214 + sx * w0, 336 + ay * 214 + sy * w0)], "stone", z=10, bevel=1.5)
    b.paint(lambda d: [d.polygon(quad(t, t + 14, 3, 3), fill=C("031a39")) for t in (40, 90, 140)], sym=False)
    # ---- the body: a curtain wall bent into a chest
    b.to("body", (300, 300), sym=False)
    b.mass(lambda m: m.poly([(176, 124), (424, 124), (446, 190), (392, 296), (208, 296), (154, 190)]), "stone", "brick", size=10, depth=22, relief=1.1, rough=3, tone=0.15, mat2="brick", mix2=0.2, gaps=0.05)
    b.mass(lambda m: m.poly([(214, 280), (386, 280), (372, 318), (228, 318)]), "stone", "brick", size=8, depth=10, z=4, relief=1.0, tone=0.12)
    # a gate in its chest, with the fire that drives it behind the bars
    b.paint(lambda d: (d.ellipse([268, 176, 332, 240], fill=C("031a39")), d.rectangle([268, 208, 332, 262], fill=C("031a39"))), sym=False)
    b.lit(lambda d: (d.ellipse([278, 196, 322, 250], fill=C("c1523c", 200)), d.ellipse([288, 212, 312, 246], fill=C("f89646"))), sym=False)
    b.paint(lambda d: [d.line([(x, 180), (x, 262)], fill=C("3f3d54"), width=2) for x in range(274, 332, 9)], sym=False)
    b.cracks("f89646", 10, (180, 140, 420, 290), seed=3, width=1, steps=(2, 5))
    # ---- shoulders: roofs and the stakes of old sieges
    b.to("shoulder", (176, 136), pair=True, parent="body")
    for k in range(7):
        x = 120 + k * 15
        b.limb((x + 6, 126), (x - 10 + rnd.randint(-4, 4), 70 - rnd.randint(0, 20)), 2.2, 1.0, "bark", z=2, tip=0.2)
    b.mass(lambda m: m.poly([(104, 150), (124, 96), (214, 84), (230, 138), (166, 156)]), "roof", "scale", size=9, depth=10, z=10, relief=1.2, tone=0.12)
    b.mass(lambda m: m.poly([(108, 148), (230, 136), (232, 152), (112, 164)]), "stone", "brick", size=6, depth=4, z=14)
    # ---- arms
    b.to("arm", (160, 158), pair=True)
    b.mass(lambda m: m.limb((160, 160), (122, 252), 62), "stone", "brick", size=9, depth=18, relief=1.1, rough=2.5, tone=0.15, mat2="brick", mix2=0.15, gaps=0.04)
    b.to("fore", (122, 252), pair=True, parent="arm")
    b.mass(lambda m: m.limb((122, 252), (112, 330), 56), "stone", "brick", size=9, depth=18, z=6, relief=1.1, rough=2.5, tone=0.15, mat2="brick", mix2=0.15)
    b.mass(lambda m: m.ellipse(78, 306, 150, 372), "stone", "rock", size=15, depth=18, z=16, relief=1.5, tone=0.12)
    for k in range(4):
        b.ball((90 + k * 16, 366), 10, "stone", z=30, ry=12, tone=-0.04)
    # ---- the head: a gatehouse with lamps for eyes
    b.to("head", (300, 128), sym=False)
    b.mass(lambda m: m.poly([(258, 52), (342, 52), (348, 130), (252, 130)]), "stone", "brick", size=8, depth=14, z=20, relief=1.0, tone=0.15, gaps=0.03)
    crenels(b, 254, 348, 54, "stone", 40, w=10, h=12, gap=8)
    b.mass(lambda m: m.rect(250, 50, 350, 60), "stone", "brick", size=5, depth=4, z=36)
    b.paint(lambda d: d.rectangle([266, 78, 334, 98], fill=C("031a39")), sym=False)
    for s in (-1, 1):
        b.eye((300 + s * 18, 88), 10, 7, "f89646", sym=False, sock=1)
    b.paint(lambda d: [d.rectangle([x, 108, x + 5, 128], fill=C("031a39")) for x in (274, 286, 298, 310, 322)], sym=False)
    return b.finish()


def bell_keeper():
    """What rings the hour under the earth: a horned brute of dark stone and old masonry, bowed
    under the cracked bell that hangs by chains from its chest."""
    b = Model("bell_keeper", 560, 420, light=(-0.35, -0.9), rim=("f89646", "lr"), haze=("c1523c", 0.88, 0.4))
    # ---- legs
    b.to("leg", (226, 296), pair=True)
    b.mass(lambda m: (m.limb((226, 290), (206, 380), 74), m.poly([(160, 372), (258, 372), (266, 419), (150, 419)])), "basalt", "rock", size=22, depth=22, relief=1.3, rough=3, tone=0.1, mat2="plum", mix2=0.2)
    # ---- the body: a hunch of rock with a ruin on each shoulder
    b.to("body", (280, 300), sym=False)
    b.mass(lambda m: (m.ellipse(120, 70, 440, 320), m.ellipse(150, 40, 410, 200)), "basalt", "rock", size=30, depth=34, relief=1.3, rough=6, tone=0.1, mat2="plum", mix2=0.22)
    for s in (-1, 1):
        cx = 280 + s * 112
        b.mass(lambda m, cx=cx: m.rect(cx - 38, 78, cx + 38, 132), "stone", "brick", size=7, depth=6, z=30, relief=0.9, rough=2, tone=0.14, gaps=0.1)
        crenels(b, cx - 36, cx + 36, 82, "stone", 38, w=9, h=9, gap=7)
        b.mass(lambda m, cx=cx, s=s: m.rect(cx + s * 10 - 12, 50, cx + s * 10 + 12, 86), "stone", "brick", size=6, depth=5, z=28, rough=2, gaps=0.12)
    # ribs showing above the bell
    for k in range(4):
        y = 214 + k * 13
        b.limb((236 + k * 4, y), (324 - k * 4, y), 4, 4, "bone", z=44, tone=-0.1 - k * 0.03)
    # ---- arms: upper, then forearm and fist
    b.to("arm", (150, 150), pair=True)
    b.mass(lambda m: m.limb((152, 150), (102, 250), 84), "basalt", "rock", size=24, depth=24, relief=1.3, rough=3, tone=0.1, mat2="plum", mix2=0.2)
    b.to("fore", (102, 250), pair=True, parent="arm")
    b.mass(lambda m: m.limb((102, 250), (96, 340), 70), "basalt", "rock", size=22, depth=22, z=6, relief=1.3, rough=3, tone=0.1, mat2="plum", mix2=0.2)
    b.mass(lambda m: m.ellipse(52, 318, 146, 400), "basalt", "rock", size=18, depth=24, z=18, relief=1.5, rough=2)
    for k in range(4):
        b.ball((68 + k * 21, 394), 12, "plum", z=40, ry=14)
    # ---- chains from the collarbones to the bell
    b.to("chain", (236, 206), pair=True, soft=0.5, parent="body")
    b.tube([(236, 206), (232, 232), (238, 258)], 5, 5, "iron", z=50, rings=9)
    # ---- the bell
    b.to("bell", (280, 256), soft=0.7, parent="body", sym=False)
    prof = [(262, 254), (298, 254), (316, 282), (330, 340), (366, 392), (372, 408), (188, 408), (194, 392), (230, 340), (244, 282)]
    b.mass(lambda m: m.poly(prof), "horn", "smooth", depth=30, z=40)
    b.limb((190, 404), (370, 404), 7, 7, "gold", z=70, tone=0.1)
    b.limb((232, 338), (328, 338), 3, 3, "horn", z=78, tone=-0.2)
    b.limb((246, 284), (314, 284), 3, 3, "horn", z=78, tone=-0.2)
    b.ball((280, 252), 13, "iron", z=60, ry=9)
    b.ball((280, 414), 13, "iron", z=44)
    b.cracks("f89646", 2, (268, 286, 292, 300), seed=8, width=2, steps=(5, 8), branch=0.3, drift=(7, 6, 14))
    b.halo([(282, 330)], "f89646", r=26, sym=False)
    # ---- horns, ridged, out and up
    b.to("horn", (246, 150), pair=True, parent="head", behind=True)
    b.tube(curve((256, 156), (130, 190), (112, 110), 12) + curve((112, 110), (104, 50), (150, 26), 8)[1:], 22, 4, "horn", z=30, rings=13, tip=0.22, zr=5)
    # ---- the head: small, low between the shoulders, mostly mouth
    b.to("maw", (280, 190), parent="head", behind=True, sym=False)
    b.plate([(252, 170), (308, 170), (302, 222), (258, 222)], "blood", z=0, bevel=4, rise=-3)
    b.to("head", (280, 150), sym=False)
    b.mass(lambda m: (m.ellipse(232, 96, 328, 182), m.poly([(246, 150), (314, 150), (306, 184), (254, 184)])), "basalt", "rock", size=16, depth=18, z=40, relief=1.0, rough=2, mat2="plum", mix2=0.2)
    for s in (-1, 1):
        b.eye((280 + s * 20, 142), 11, 4, "f5af51", slant=-0.45 * s, sym=False, sock=4)
    b.paint(lambda d: d.polygon([(276, 152), (284, 152), (280, 164)], fill=C("031a39")), sym=False)
    for k, x in enumerate((256, 266, 276, 286, 296, 306)):
        b.spike((x, 180), (x, 180 + (16 if k in (0, 5) else 9)), 8, "bone", z=62)
    b.to("jaw", (280, 196), parent="head", sym=False)
    b.mass(lambda m: m.poly([(250, 206), (310, 206), (304, 232), (280, 240), (256, 232)]), "basalt", "rock", size=12, depth=10, z=44, relief=1.0)
    for k, x in enumerate((258, 269, 280, 291, 302)):
        b.spike((x, 210), (x, 210 - (13 if k in (0, 4) else 8)), 8, "bone", z=62)
    return b.finish()
