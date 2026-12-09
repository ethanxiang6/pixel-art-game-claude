"""The look of the interface: brass-bound frames on deep blue, slots, bars, keycaps, the HUD's
medallion, the title logo and the two display fonts. Everything a menu or the HUD is drawn with
comes from here (assets/sprites/ui, assets/fonts/title.fnt and head.fnt).

Frames are nine-patches: corners are fixed, edges and middle tile."""
import os

from PIL import Image, ImageDraw

import lettering
from px import C, Mask, ROOT, put, ramp, save

INK = "082230"
NAVY = "031a39"
NAVY2 = "13304b"
NAVY3 = "2f4671"
B0, B1, B2, B3, B4 = "595d42", "847d40", "b5ae5e", "e3c48e", "faeda0"   # brass, dark to light
GOLD, AMBER = "fede5e", "f5af51"


def new(w, h):
    return Image.new("RGBA", (w, h))


def rect(im, x0, y0, x1, y1, col, a=255):
    ImageDraw.Draw(im).rectangle([x0, y0, x1, y1], fill=C(col, a))


def dot(im, x, y, col, a=255):
    if 0 <= x < im.width and 0 <= y < im.height:
        im.putpixel((x, y), C(col, a))


def stud(im, cx, cy, r=3):
    """A brass stud: a little diamond with a light on it."""
    for dy in range(-r - 1, r + 2):
        for dx in range(-r - 1, r + 2):
            m = abs(dx) + abs(dy)
            if m == r + 1:
                dot(im, cx + dx, cy + dy, INK)
            elif m <= r:
                dot(im, cx + dx, cy + dy, B3 if dx + dy < 0 else (B2 if dx + dy == 0 else B1))
    dot(im, cx - 1, cy - 1, B4); dot(im, cx, cy - r, B4)
    dot(im, cx, cy, GOLD)


def frame(im, x0, y0, x1, y1, fill=NAVY, alpha=242, studs=True, rivets=12):
    """The bound frame every panel wears: ink, two lines of brass with the light from the top
    left, ink again, and a blue field with a little light along its top edge."""
    rect(im, x0 + 3, y0 + 3, x1 - 3, y1 - 3, fill, alpha)
    # light falling in along the top, dithered away
    for k, a in enumerate((255, 200, 120)):
        for x in range(x0 + 4, x1 - 3):
            if k == 0 or (x + k) % 2 == 0:
                dot(im, x, y0 + 4 + k, NAVY2, a if k == 0 else 255)
    for x in range(x0 + 4, x1 - 3):   # and a darker foot
        if x % 2 == 0:
            dot(im, x, y1 - 4, "020f24")
    d = ImageDraw.Draw(im)
    d.rectangle([x0, y0, x1, y1], outline=C(INK))
    d.rectangle([x0 + 3, y0 + 3, x1 - 3, y1 - 3], outline=C(INK))
    d.line([(x0 + 1, y0 + 1), (x1 - 1, y0 + 1)], fill=C(B3)); d.line([(x0 + 1, y0 + 1), (x0 + 1, y1 - 1)], fill=C(B3))
    d.line([(x0 + 2, y0 + 2), (x1 - 2, y0 + 2)], fill=C(B2)); d.line([(x0 + 2, y0 + 2), (x0 + 2, y1 - 2)], fill=C(B2))
    d.line([(x0 + 1, y1 - 1), (x1 - 1, y1 - 1)], fill=C(B0)); d.line([(x1 - 1, y0 + 1), (x1 - 1, y1 - 1)], fill=C(B0))
    d.line([(x0 + 2, y1 - 2), (x1 - 2, y1 - 2)], fill=C(B1)); d.line([(x1 - 2, y0 + 2), (x1 - 2, y1 - 2)], fill=C(B1))
    if rivets:   # a nick in the brass every so often, which tiles along the edges
        for x in range(x0 + 14 + rivets // 2, x1 - 13, rivets):
            dot(im, x, y0 + 2, B1); dot(im, x, y1 - 2, B0)
        for y in range(y0 + 14 + rivets // 2, y1 - 13, rivets):
            dot(im, x0 + 2, y, B1); dot(im, x1 - 2, y, B0)
    for (cx, cy) in ((x0, y0), (x1, y0), (x0, y1), (x1, y1)):   # the very corners are cut
        im.putpixel((cx, cy), (0, 0, 0, 0))
    if studs:
        for (cx, cy) in ((x0 + 4, y0 + 4), (x1 - 4, y0 + 4), (x0 + 4, y1 - 4), (x1 - 4, y1 - 4)):
            stud(im, cx, cy)
        # a short bracket of brass running in from each stud
        for (cx, cy, sx, sy) in ((x0 + 4, y0 + 4, 1, 1), (x1 - 4, y0 + 4, -1, 1), (x0 + 4, y1 - 4, 1, -1), (x1 - 4, y1 - 4, -1, -1)):
            for k in range(5, 9):
                dot(im, cx + sx * k, cy + sy * 1, B1, 200); dot(im, cx + sx * 1, cy + sy * k, B1, 200)


def shadowed(body, off=3, a=96):
    """The same picture with a soft block of shadow down its right and bottom."""
    im = new(body.width + off, body.height + off)
    sh = Image.new("RGBA", body.size, C(INK, a))
    mask = body.split()[3].point(lambda v: 255 if v > 0 else 0)
    im.paste(sh, (off, off), mask)
    im.alpha_composite(body)
    return im


def panel():
    b = new(40, 40); frame(b, 0, 0, 39, 39)
    save(shadowed(b), "ui/panel.png")
    b = new(28, 28); frame(b, 0, 0, 27, 27, studs=False, rivets=0)     # the plainer one, for small boxes
    save(shadowed(b, 2), "ui/panel_small.png")
    # the dialogue box: the same binding, a touch more opaque, with a brighter upper edge
    b = new(40, 40); frame(b, 0, 0, 39, 39, alpha=250)
    save(shadowed(b), "ui/panel_talk.png")


def plaque():
    """A dark slip behind HUD text: no frame to speak of, just enough to read against the sky."""
    im = new(16, 16)
    rect(im, 1, 1, 14, 14, NAVY, 150)
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, 15, 15], outline=C(INK, 190))
    for (x, y) in ((0, 0), (15, 0), (0, 15), (15, 15)):
        im.putpixel((x, y), (0, 0, 0, 0))
    for (x, y, sx, sy) in ((1, 1, 1, 1), (14, 1, -1, 1), (1, 14, 1, -1), (14, 14, -1, -1)):
        dot(im, x, y, B2); dot(im, x + sx, y, B1); dot(im, x, y + sy, B1)
    save(im, "ui/plaque.png")


def inset():
    im = new(12, 12)
    rect(im, 0, 0, 11, 11, "020f24", 200)
    d = ImageDraw.Draw(im)
    d.line([(0, 0), (11, 0)], fill=C(INK)); d.line([(0, 0), (0, 11)], fill=C(INK))
    d.line([(1, 11), (11, 11)], fill=C(NAVY3, 200)); d.line([(11, 1), (11, 11)], fill=C(NAVY3, 200))
    d.line([(1, 1), (10, 1)], fill=C("020f24")); d.line([(1, 1), (1, 10)], fill=C("020f24"))
    save(im, "ui/inset.png")


def slots():
    im = new(20, 20)
    rect(im, 1, 1, 18, 18, "0b2340", 235)
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, 19, 19], outline=C(INK))
    d.line([(1, 1), (18, 1)], fill=C("020f24")); d.line([(1, 1), (1, 18)], fill=C("020f24"))
    d.line([(2, 18), (18, 18)], fill=C(NAVY3)); d.line([(18, 2), (18, 18)], fill=C(NAVY3))
    for (x, y) in ((0, 0), (19, 0), (0, 19), (19, 19)):
        im.putpixel((x, y), (0, 0, 0, 0))
    for x in range(3, 17, 2):   # a little weave in the bottom of the tray
        dot(im, x, 16, NAVY2, 160)
    save(im, "ui/slot.png")
    # what goes round the chosen one: brass corners that stand a pixel proud
    im = new(24, 24); d = ImageDraw.Draw(im)
    d.rectangle([1, 1, 22, 22], outline=C(GOLD)); d.rectangle([0, 0, 23, 23], outline=C(INK)); d.rectangle([2, 2, 21, 21], outline=C(INK))
    for (x, y, sx, sy) in ((0, 0, 1, 1), (23, 0, -1, 1), (0, 23, 1, -1), (23, 23, -1, -1)):
        for k in range(0, 6):
            dot(im, x + sx * k, y, INK); dot(im, x, y + sy * k, INK)
            dot(im, x + sx * (k + 1), y + sy, B4 if k < 4 else GOLD); dot(im, x + sx, y + sy * (k + 1), B4 if k < 4 else GOLD)
        dot(im, x, y, INK)
    for x in range(8, 16):   # the sides are open, so the corners read as corners
        for y in (0, 1, 2, 21, 22, 23):
            im.putpixel((x, y), (0, 0, 0, 0)); im.putpixel((y, x), (0, 0, 0, 0))
    save(im, "ui/slot_sel.png")


def selection():
    for name, edge, body, a in (("sel", GOLD, AMBER, 86), ("sel_dim", "7893a3", "4b6797", 60)):
        im = new(28, 15)
        for x in range(2, 28):
            fade = a if x < 16 else int(a * max(0.0, (27 - x) / 12.0))
            for y in range(1, 14):
                if fade > 0 and not (x > 18 and (x + y) % 2 == 0):
                    dot(im, x, y, body, fade)
            dot(im, x, 0, edge, min(255, fade * 2)); dot(im, x, 14, edge, min(255, fade * 2))
        rect(im, 0, 0, 1, 14, edge)
        dot(im, 0, 0, INK, 0); dot(im, 0, 14, INK, 0)
        dot(im, 2, 1, B4 if name == "sel" else "bbd2e8"); dot(im, 2, 13, B4 if name == "sel" else "bbd2e8")
        save(im, "ui/%s.png" % name)


def keycap():
    im = new(13, 13); d = ImageDraw.Draw(im)
    d.rectangle([1, 0, 11, 12], fill=C(INK)); d.rectangle([0, 1, 12, 11], fill=C(INK))
    d.rectangle([1, 1, 11, 9], fill=C("e4e1df")); d.rectangle([1, 10, 11, 11], fill=C("8b8b89"))
    d.line([(1, 1), (11, 1)], fill=C("fbf7ee")); d.line([(1, 9), (11, 9)], fill=C("b1b3b4"))
    dot(im, 1, 1, "b1b3b4"); dot(im, 11, 1, "b1b3b4"); dot(im, 1, 11, "57575d"); dot(im, 11, 11, "57575d")
    save(im, "ui/key.png")


def nameplate():
    """The plate a speaker's name sits on, hung on the top edge of the dialogue box."""
    im = new(34, 16); m = Mask((34, 16))
    m.poly([(5, 0), (28, 0), (33, 5), (33, 10), (28, 15), (5, 15), (0, 10), (0, 5)])
    put(im, m, ramp(INK, INK, INK))
    m = Mask((34, 16)); m.poly([(5, 1), (28, 1), (32, 5), (32, 10), (28, 14), (5, 14), (1, 10), (1, 5)])
    put(im, m, ramp(B1, B2, B3))
    m = Mask((34, 16)); m.poly([(6, 3), (27, 3), (30, 6), (30, 9), (27, 12), (6, 12), (3, 9), (3, 6)])
    put(im, m, ramp(NAVY, NAVY, NAVY))
    d = ImageDraw.Draw(im)
    d.line([(6, 2), (27, 2)], fill=C(INK)); d.line([(6, 13), (27, 13)], fill=C(INK))
    d.line([(6, 1), (27, 1)], fill=C(B3)); d.line([(6, 14), (27, 14)], fill=C(B0))
    for x in (2, 31):
        dot(im, x, 7, GOLD); dot(im, x, 8, B1)
    save(im, "ui/nameplate.png")


def marks():
    # "there is more": a small brass arrowhead that bobs
    im = new(9, 6); d = ImageDraw.Draw(im)
    d.polygon([(0, 0), (8, 0), (4, 5)], fill=C(INK)); d.polygon([(1, 0), (7, 0), (4, 4)], fill=C(GOLD)); d.line([(2, 0), (6, 0)], fill=C(B4))
    dot(im, 4, 3, AMBER)
    save(im, "ui/more.png")
    # the pointer beside a choice
    im = new(8, 9); d = ImageDraw.Draw(im)
    d.polygon([(0, 0), (7, 4), (0, 8)], fill=C(INK)); d.polygon([(1, 2), (5, 4), (1, 6)], fill=C(GOLD)); dot(im, 1, 2, B4); dot(im, 1, 6, AMBER)
    save(im, "ui/cursor.png")
    # the diamond in the middle of a rule
    im = new(9, 9)
    for dy in range(-4, 5):
        for dx in range(-4, 5):
            m = abs(dx) + abs(dy)
            if m == 4:
                dot(im, 4 + dx, 4 + dy, INK)
            elif m < 4:
                dot(im, 4 + dx, 4 + dy, B4 if dx + dy < -1 else (GOLD if dx + dy <= 0 else B1))
    dot(im, 4, 4, "fbf7ee")
    save(im, "ui/diamond.png")
    # month pips, for a save: one for each of the twelve
    for name, c0, c1 in (("pip_on", GOLD, B4), ("pip_off", NAVY3, "4b6797")):
        im = new(7, 7)
        for dy in range(-3, 4):
            for dx in range(-3, 4):
                m = abs(dx) + abs(dy)
                if m == 3:
                    dot(im, 3 + dx, 3 + dy, INK)
                elif m < 3:
                    dot(im, 3 + dx, 3 + dy, c1 if dx + dy < 0 else c0)
        save(im, "ui/%s.png" % name)
    # the pennant beside the quest you are following
    im = new(7, 10); d = ImageDraw.Draw(im)
    d.rectangle([0, 0, 1, 9], fill=C(INK)); d.line([(0, 0), (0, 9)], fill=C(B2))
    d.polygon([(1, 0), (6, 0), (4, 3), (6, 6), (1, 6)], fill=C(INK)); d.polygon([(2, 1), (4, 1), (3, 3), (4, 5), (2, 5)], fill=C("b63a49")); dot(im, 2, 1, "f06376")
    save(im, "ui/quest_mark.png")
    # sun and moon, for the hour
    im = new(11, 11); d = ImageDraw.Draw(im)
    for (x, y) in ((5, 0), (5, 10), (0, 5), (10, 5), (1, 1), (9, 1), (1, 9), (9, 9)):
        dot(im, x, y, AMBER)
    d.ellipse([2, 2, 8, 8], fill=C(GOLD), outline=C(INK)); dot(im, 4, 4, B4); dot(im, 4, 3, "fbf7ee")
    save(im, "ui/sun.png")
    im = new(11, 11); d = ImageDraw.Draw(im)
    d.ellipse([1, 1, 9, 9], fill=C("d6dfeb"), outline=C(INK)); d.ellipse([4, 0, 11, 7], fill=(0, 0, 0, 0))
    d.arc([4, 0, 11, 7], 60, 230, fill=C(INK)); dot(im, 3, 6, "a2b9dd"); dot(im, 5, 8, "a2b9dd")
    save(im, "ui/moon.png")


def flourish():
    """What stands either side of a place name: a line that thins away, a curl and a bead."""
    im = new(64, 9); d = ImageDraw.Draw(im)
    for x in range(0, 50):
        a = int(255 * min(1.0, x / 30.0))
        dot(im, x, 4, B3, a)
        if x > 20:
            dot(im, x, 5, INK, int(a * 0.8))
    d.line([(50, 4), (53, 1), (57, 1), (59, 3)], fill=C(B3)); d.line([(50, 4), (53, 7), (57, 7), (59, 5)], fill=C(B1))
    d.rectangle([60, 3, 62, 5], fill=C(GOLD), outline=None); dot(im, 60, 3, B4); dot(im, 63, 4, B3); dot(im, 61, 6, INK); dot(im, 62, 6, INK)
    save(im, "ui/flourish.png")


def bars():
    def trough(w, h, cap):
        im = new(w, h); d = ImageDraw.Draw(im)
        d.rectangle([0, 0, w - 1, h - 1], fill=C(INK))
        d.rectangle([cap, 1, w - 1 - cap, h - 2], fill=C("0b2340"))
        d.line([(cap, 1), (w - 1 - cap, 1)], fill=C("020f24"))
        for (x0, flip) in ((0, False), (w - cap, True)):   # brass ends
            for k in range(cap):
                x = x0 + (cap - 1 - k if flip else k)
                col = (B3, B2, B2, B1, B1, B0)[min(k if not flip else cap - 1 - k, 5)] if cap > 3 else (B3, B2, B1)[k if not flip else cap - 1 - k]
                d.line([(x, 1), (x, h - 2)], fill=C(col))
            d.line([(x0, 1), (x0 + cap - 1, 1)], fill=C(B4)); d.line([(x0, h - 2), (x0 + cap - 1, h - 2)], fill=C(B0))
        for (x, y) in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)):
            im.putpixel((x, y), (0, 0, 0, 0))
        return im
    save(trough(20, 11, 4), "ui/bar.png")       # health: 7 px of fill
    save(trough(14, 7, 3), "ui/bar_s.png")      # stamina and mana: 3 px of fill
    # a boss's bar: long, with horned ends and a jewel in each
    w, h, cap = 84, 17, 26
    im = new(w, h); d = ImageDraw.Draw(im)
    d.rectangle([cap - 2, 3, w - cap + 1, 13], fill=C(INK))
    d.rectangle([cap - 2, 4, w - cap + 1, 4], fill=C(B3)); d.rectangle([cap - 2, 12, w - cap + 1, 12], fill=C(B0))
    d.rectangle([cap - 2, 5, w - cap + 1, 11], fill=C("0b2340")); d.line([(cap - 2, 5), (w - cap + 1, 5)], fill=C("020f24"))
    for flip in (False, True):
        e = new(cap, h); m = Mask((cap, h))
        m.poly([(0, 8), (6, 2), (12, 0), (10, 4), (25, 3), (25, 13), (10, 12), (12, 16), (6, 14)])
        put(e, m, ramp(INK, INK, INK))
        m = Mask((cap, h)); m.poly([(2, 8), (7, 3), (10, 2), (9, 5), (25, 4), (25, 12), (9, 11), (10, 14), (7, 13)])
        put(e, m, ramp(B0, B2, B4))
        ed = ImageDraw.Draw(e)
        ed.polygon([(13, 8), (17, 5), (21, 8), (17, 11)], fill=C(INK)); ed.polygon([(14, 8), (17, 6), (20, 8), (17, 10)], fill=C("b63a49"))
        e.putpixel((16, 7), C("f06376")); e.putpixel((17, 9), C("78313c"))
        ed.line([(22, 5), (25, 5)], fill=C(INK)); ed.line([(22, 11), (25, 11)], fill=C(INK))
        if flip:
            e = e.transpose(Image.FLIP_LEFT_RIGHT)
        im.alpha_composite(e, (w - cap if flip else 0, 0))
    save(im, "ui/boss_bar.png")
    # the notch at half, where a Keeper remembers its voice
    im = new(5, 9); d = ImageDraw.Draw(im)
    d.polygon([(0, 0), (4, 0), (2, 3)], fill=C(INK)); d.polygon([(1, 0), (3, 0), (2, 2)], fill=C(B4)); d.line([(2, 3), (2, 8)], fill=C(INK, 150))
    save(im, "ui/boss_mark.png")


def emblem():
    """The knight's medallion at the head of the bars: a helm in a ring of brass."""
    im = new(30, 30); m = Mask((30, 30)); m.circle((15, 15), 14)
    put(im, m, ramp(INK, INK, INK))
    m = Mask((30, 30)); m.circle((15, 15), 13); put(im, m, ramp(B0, B2, B4))
    m = Mask((30, 30)); m.circle((15, 15), 10); put(im, m, ramp(INK, INK, INK))
    m = Mask((30, 30)); m.circle((15, 15), 9); put(im, m, ramp(NAVY, NAVY2, NAVY3))
    d = ImageDraw.Draw(im)
    for k in range(12):   # twelve nicks round the ring, like a clock, like a calendar
        import math
        a = k * math.pi / 6
        dot(im, int(round(15 + math.sin(a) * 11.6)), int(round(15 - math.cos(a) * 11.6)), B0 if k % 3 else "fbf7ee")
    # the helm
    m = Mask((30, 30)); m.poly([(10, 21), (10, 13), (12, 9), (15, 8), (18, 9), (20, 13), (20, 21), (17, 22), (13, 22)])
    put(im, m, ramp("57575d", "8b8b89", "e4e1df")); d = ImageDraw.Draw(im)
    d.line([(10, 21), (10, 13), (12, 9), (15, 8), (18, 9), (20, 13), (20, 21), (17, 22), (13, 22), (10, 21)], fill=C(INK))
    d.line([(11, 14), (19, 14)], fill=C(INK)); d.line([(15, 14), (15, 21)], fill=C(INK))     # the visor slit and the nasal
    d.line([(12, 15), (14, 15)], fill=C("031a39")); d.line([(16, 15), (18, 15)], fill=C("031a39"))
    for (x, y) in ((12, 18), (13, 19), (17, 18), (18, 19)):
        dot(im, x, y, "57575d")
    dot(im, 12, 11, "fbf7ee"); dot(im, 13, 10, "fbf7ee")
    d.line([(15, 8), (15, 6), (17, 4), (20, 4), (22, 6)], fill=C("b63a49")); d.line([(16, 6), (18, 5), (20, 5), (21, 7)], fill=C("f06376"))   # the plume
    dot(im, 22, 7, "78313c")
    save(im, "ui/emblem.png")


def cards():
    """A save on the title page: a leaf of the same binding, and the brighter one you are on."""
    for name, lit in (("card", False), ("card_sel", True)):
        b = new(36, 36)
        frame(b, 0, 0, 35, 35, fill=NAVY2 if lit else NAVY, alpha=236 if lit else 214, studs=lit, rivets=0)
        if lit:   # the chosen leaf has a brighter binding
            d = ImageDraw.Draw(b)
            d.line([(5, 1), (30, 1)], fill=C(B4)); d.line([(1, 5), (1, 30)], fill=C(B4))
            d.line([(5, 2), (30, 2)], fill=C(GOLD)); d.line([(2, 5), (2, 30)], fill=C(GOLD))
        save(shadowed(b, 2, 80), "ui/%s.png" % name)


# ------------------------------------------------------------------ lettering

GRAD = ("fbf7ee", "f5e7c3", "faeda0", "fede5e", "f5af51")


def gilt(mask, cap, deep="421c2b", top=1):
    """Letters in gold: light at the head, amber at the foot, a dark edge and a shadow under."""
    w, h = mask.size
    im = new(w + 4, h + 5)
    src = mask.load()
    fill = new(w, h); fp = fill.load()
    for y in range(h):
        u = min(0.999, max(0.0, (y - top) / float(cap)))
        k = u * (len(GRAD) - 1)
        for x in range(w):
            if src[x, y]:
                i = int(k)
                if k - i > 0.5 and (x + y) % 2 == 0:     # the bands are stitched with a row of dither
                    i = min(len(GRAD) - 1, i + 1)
                fp[x, y] = C(GRAD[i])
    for y in range(1, h):                                  # a highlight on every upper edge
        for x in range(w):
            if src[x, y] and not src[x, y - 1]:
                fp[x, y] = C("fbf7ee")
    edge = new(w + 4, h + 5); ep = edge.load()
    for y in range(h):
        for x in range(w):
            if src[x, y]:
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        ep[x + 2 + dx, y + 1 + dy] = C(deep)
                for dx in (-1, 0, 1, 2):                    # and its shadow, two below
                    for dy in (2, 3):
                        if ep[x + 2 + dx, y + 1 + dy][3] == 0:
                            ep[x + 2 + dx, y + 1 + dy] = C(INK, 150)
    im.alpha_composite(edge)
    im.alpha_composite(fill, (2, 1))
    return im


def logo():
    cap = 30
    words = gilt(lettering.text_mask("A KNIGHT'S ROAD", cap, track=2), cap)
    w = words.width + 24
    im = new(w, words.height + 22)
    im.alpha_composite(words, (12, 0))
    # under it, a key lying on its side for a rule: the bow at one end, the wards at the other
    y = words.height + 6
    d = ImageDraw.Draw(im)
    x0, x1 = 34, w - 34
    d.rectangle([x0 + 12, y - 2, x1, y + 2], fill=C("421c2b"))
    d.rectangle([x0 + 12, y - 1, x1 - 1, y - 1], fill=C("faeda0")); d.rectangle([x0 + 12, y, x1 - 1, y], fill=C(GOLD)); d.rectangle([x0 + 12, y + 1, x1 - 1, y + 1], fill=C(AMBER))
    m = Mask(im.size); m.circle((x0 + 4, y), 9); put(im, m, ramp("421c2b", "421c2b", "421c2b"))
    m = Mask(im.size); m.circle((x0 + 4, y), 8); put(im, m, ramp(AMBER, GOLD, "fbf7ee"))
    m = Mask(im.size); m.circle((x0 + 4, y), 4); put(im, m, ramp("421c2b", "421c2b", "421c2b"))
    d = ImageDraw.Draw(im)
    d.ellipse([x0 + 1, y - 3, x0 + 7, y + 3], fill=(0, 0, 0, 0))
    for k, tx in enumerate((x1 - 16, x1 - 8)):      # the wards
        d.rectangle([tx - 1, y + 2, tx + 4, y + 9 - k * 2], fill=C("421c2b"))
        d.rectangle([tx, y + 2, tx + 3, y + 8 - k * 2], fill=C(GOLD)); d.line([(tx, y + 2), (tx, y + 8 - k * 2)], fill=C("faeda0")); d.line([(tx + 3, y + 3), (tx + 3, y + 8 - k * 2)], fill=C(AMBER))
    for bx in (x0 + 26, x0 + 34):                    # collars on the shank
        d.rectangle([bx - 1, y - 4, bx + 2, y + 4], fill=C("421c2b")); d.rectangle([bx, y - 3, bx + 1, y + 3], fill=C(GOLD)); dot(im, bx, y - 3, "fbf7ee")
    # a soft shadow beneath the whole key
    sh = new(im.width, im.height)
    alpha = im.split()[3]
    sh.paste(Image.new("RGBA", im.size, C(INK, 130)), (1, 2), alpha.point(lambda v: 255 if v > 0 else 0))
    sh.alpha_composite(im)
    save(sh, "ui/logo.png")


def bitmap_font(name, cap, track, gilded):
    """Writes assets/fonts/<name>.fnt: the display capitals at one size. Small letters use the
    same shapes, so anything set in it comes out in capitals."""
    gl = lettering.glyphs()
    cells, x, pad = [], 0, (2 if gilded else 0)
    line = cap + 6 + (3 if gilded else 0)
    for ch in sorted(gl):
        m = gl[ch].render(cap)
        cell = gilt(m, cap) if gilded else Image.merge("RGBA", (m, m, m, m)).point(lambda v: v)
        if not gilded:
            cell = Image.new("RGBA", m.size, (255, 255, 255, 0)); cell.putalpha(m)
        cells.append((ch, x, cell, m.width)); x += cell.width + 1
    im = new(x + 2, max(c[2].height for c in cells))
    lines = []
    for ch, cx, cell, w in cells:
        im.alpha_composite(cell, (cx, 0))
        ids = [ord(ch)] + ([ord(ch.lower())] if ch.isalpha() else [])
        for i in ids:
            lines.append("char id=%d x=%d y=0 width=%d height=%d xoffset=%d yoffset=0 xadvance=%d page=0 chnl=15" % (i, cx, cell.width, cell.height, -pad, w + track))
    lines.append("char id=32 x=%d y=0 width=1 height=1 xoffset=0 yoffset=0 xadvance=%d page=0 chnl=15" % (im.width - 1, int(round(lettering.SPACE * cap / 100.0))))
    out = os.path.join(ROOT, "assets", "fonts")
    os.makedirs(out, exist_ok=True)
    im.save(os.path.join(out, name + ".png"))
    head = ['info face="%s" size=%d bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=0,0 outline=0' % (name, line),
            "common lineHeight=%d base=%d scaleW=%d scaleH=%d pages=1 packed=0 alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4" % (line, cap + 1, im.width, im.height),
            'page id=0 file="%s.png"' % name, "chars count=%d" % len(lines)]
    with open(os.path.join(out, name + ".fnt"), "w", newline="\n") as f:
        f.write("\n".join(head + lines) + "\n")


def build():
    panel(); plaque(); inset(); slots(); selection(); keycap(); nameplate(); marks(); flourish(); bars(); emblem(); cards()
    logo()
    bitmap_font("title", 14, 1, True)     # place names, the names of the great beasts
    bitmap_font("head", 9, 1, False)      # the heads of panels
