"""The game's icon: the knight at dusk, in a brass frame. Writes icon.png at the project root."""
import os

from PIL import Image

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SIZE = 256
INK = (8, 34, 48, 255)
BRASS = (181, 174, 94, 255)
BRASS_DARK = (89, 93, 66, 255)
# the sky of the title page, top to bottom
SKY = [(0.0, (20, 28, 66)), (0.45, (74, 58, 110)), (0.72, (201, 96, 84)), (0.86, (254, 188, 104)), (1.0, (254, 222, 94))]


def _sky(t):
    for (t0, c0), (t1, c1) in zip(SKY, SKY[1:]):
        if t <= t1:
            k = (t - t0) / (t1 - t0)
            return tuple(round(c0[i] + (c1[i] - c0[i]) * k) for i in range(3)) + (255,)
    return SKY[-1][1] + (255,)


def _steel(p):
    """The knight's armour is drawn in magenta and coloured by a shader; here it is plain steel."""
    r, g, bl, al = p
    if al == 0 or g > 12 or abs(r - bl) > 12:
        return p
    dark, base, light = (48, 78, 96), (120, 147, 163), (194, 208, 212)
    t = r / 255.0
    lo, hi, k = (dark, base, (t - 0.38) / 0.36) if t < 0.74 else (base, light, (t - 0.74) / 0.26)
    k = min(1.0, max(0.0, k))
    return tuple(round(lo[i] + (hi[i] - lo[i]) * k) for i in range(3)) + (255,)


def build():
    px = 3                      # one art pixel is this many icon pixels
    n = 80
    small = Image.new("RGBA", (n, n))
    ground = n - 9
    for y in range(n):
        # banded, like the game's own skies
        band = round(y / ground * 9) / 9 if y < ground else 1.0
        c = _sky(min(1.0, band)) if y < ground else (20, 44, 52, 255)
        for x in range(n):
            small.putpixel((x, y), c)
    for x in range(n):          # the lit edge of the ground
        small.putpixel((x, ground), (58, 96, 84, 255))
    # the knight: the first frame of his idle, cut to what is drawn
    sheet = Image.open(os.path.join(ROOT, "assets", "sprites", "knight", "knight_0_sword.png")).convert("RGBA")
    frame = sheet.crop((0, 0, 96, 80))
    knight = frame.crop(frame.getbbox())
    knight.putdata([_steel(p) for p in knight.getdata()])
    small.alpha_composite(knight, ((n - knight.width) // 2, ground - knight.height + 1))
    icon = Image.new("RGBA", (SIZE, SIZE), INK)
    icon.alpha_composite(small.resize((n * px, n * px), Image.NEAREST), ((SIZE - n * px) // 2, (SIZE - n * px) // 2))
    # the frame: ink, brass, dark brass, ink
    for i, c in enumerate([INK] * 4 + [BRASS] * 6 + [BRASS_DARK] * 3 + [INK] * 3):
        for x in range(i, SIZE - i):
            icon.putpixel((x, i), c)
            icon.putpixel((x, SIZE - 1 - i), c)
        for y in range(i, SIZE - i):
            icon.putpixel((i, y), c)
            icon.putpixel((SIZE - 1 - i, y), c)
    icon.save(os.path.join(ROOT, "icon.png"))
    print("icon.png")


if __name__ == "__main__":
    build()
