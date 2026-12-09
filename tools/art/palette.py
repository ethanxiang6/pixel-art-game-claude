"""The game's master palette, and the remapping that puts every generated sprite on it.

75 of these 76 colours were sampled from the reference paintings (dominant colours by k-means in
Lab space, plus a second pass over only the vivid pixels for the accents); the warm white was added.
The character of the set: deep teal-navy darks instead of black or brown, greens that run from teal
shadow to lime light, and warm peach/gold lights against cool blue haze.
"""
import os

import numpy as np
from PIL import Image

RAMPS = {
    "navy":    ["031a39", "13304b", "2f4671", "4b6797", "83a2cd", "a2b9dd", "c2d9fa", "d6dfeb"],
    "blue":    ["244967", "2d648d", "418dc1", "70b3e4", "9ac9e5", "bbd2e8"],
    "teal":    ["082230", "1b3740", "1f4b4c", "2e5c69", "2f7e92", "3ea0af", "59cab7", "b4dbdd"],
    "emerald": ["0d2922", "153a25", "155f4e", "137d66", "48a97f", "68d081"],
    "moss":    ["2c4038", "3e5a50", "4c7063", "608a6c", "92afa0"],
    "leaf":    ["2a5432", "496e42", "76955d", "8aa34e", "b0c962", "addb70", "c1c8b1"],
    "gold":    ["595d42", "847d40", "b5ae5e", "e3c48e", "f5af51", "fede5e", "faeda0", "f5e7c3"],
    "orange":  ["463b36", "7c634f", "a87755", "c1523c", "e76541", "f89646", "f4a55e"],
    "rose":    ["421c2b", "78313c", "b63a49", "f06376", "f29279", "e0a193", "ecd5c0"],
    "violet":  ["3f3d54", "5c3e54", "4c589e", "6d63c6", "818dc6", "c7a3d9", "b5abc0"],
    "stone":   ["57575d", "6e7980", "7893a3", "8b8b89", "b1b3b4", "e4e1df"],
    "white":   ["fbf7ee"],
}
COLORS = [c for ramp in RAMPS.values() for c in ramp]

## Lights, particles and the font are tinted or blended at run time, so they are never remapped.
SKIP = ("light.png", "vignette", "stars", "p_", "pixel")
## Strips that mix coloured art with grey tintable pieces: only their coloured pixels are remapped.
MIXED = ("icons", "proj")

_lut = None
_BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]], float) / 16.0 - 0.5


def _lab(rgb):
    c = rgb / 255.0
    c = np.where(c > 0.04045, ((c + 0.055) / 1.055) ** 2.4, c / 12.92)
    m = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
    xyz = c @ m.T / np.array([0.9505, 1.0, 1.089])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], axis=-1)


def _table():
    """Nearest palette colour for every 5-bit-per-channel RGB value, judged in Lab."""
    global _lut
    if _lut is None:
        pal = np.array([[int(c[i:i + 2], 16) for i in (0, 2, 4)] for c in COLORS], float)
        g = np.arange(32) * 8 + 4
        grid = np.stack(np.meshgrid(g, g, g, indexing="ij"), axis=-1).reshape(-1, 3).astype(float)
        gl, pl = _lab(grid), _lab(pal)
        idx = np.concatenate([((gl[i:i + 4096, None, :] - pl[None]) ** 2).sum(-1).argmin(1) for i in range(0, len(gl), 4096)])
        _lut = pal[idx].astype(np.uint8).reshape(32, 32, 32, 3)
    return _lut


def nearest(hexcol):
    c = [int(hexcol[i:i + 2], 16) >> 3 for i in (0, 2, 4)]
    return "%02x%02x%02x" % tuple(_table()[c[0], c[1], c[2]])


def snap(im, dither=0.0, coloured_only=False, key_safe=False):
    """Returns the image with every visible pixel moved to its nearest palette colour.
    `dither` adds an ordered pattern first, so smooth gradients break into pixel-art bands."""
    a = np.asarray(im.convert("RGBA")).copy()
    rgb = a[..., :3].astype(float)
    if dither > 0.0:
        h, w = a.shape[:2]
        rgb = np.clip(rgb + np.tile(_BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w, None] * dither, 0, 255)
    q = (rgb.astype(np.uint8) >> 3).astype(int)
    mapped = _table()[q[..., 0], q[..., 1], q[..., 2]]
    keep = a[..., 3] > 0
    if key_safe:
        # the knight's armour is drawn in magenta key tones that a shader recolours: leave them be
        k = a[..., :3].astype(int)
        keep &= ~((k[..., 1] < 24) & (np.abs(k[..., 0] - k[..., 2]) < 24) & (k[..., 0] > 60))
    if coloured_only:
        src = a[..., :3].astype(int)
        keep &= (src.max(axis=-1) - src.min(axis=-1)) > 14
    a[..., :3] = np.where(keep[..., None], mapped, a[..., :3])
    return Image.fromarray(a, "RGBA")


def apply(im, rel):
    """Called for every sprite the generator saves; `rel` is its path under assets/sprites."""
    base = os.path.basename(rel)
    if any(base.startswith(s) for s in SKIP) or "_rays" in base:
        return im
    if any(base.startswith(s) for s in MIXED):
        return snap(im, coloured_only=True)
    return snap(im, dither=14.0 if rel.replace("\\", "/").startswith("bg/") else 0.0, key_safe=base.startswith("knight_"))


def swatch(path):
    cell, pad = 30, 4
    rows = list(RAMPS.items())
    im = Image.new("RGB", (pad + 8 * (cell + pad), pad + len(rows) * (cell + pad)), (8, 34, 48))
    for y, (_name, ramp) in enumerate(rows):
        for x, c in enumerate(ramp):
            col = tuple(int(c[i:i + 2], 16) for i in (0, 2, 4))
            im.paste(Image.new("RGB", (cell, cell), col), (pad + x * (cell + pad), pad + y * (cell + pad)))
    im.save(path)
    with open(os.path.splitext(path)[0] + ".hex", "w", newline="\n") as f:
        f.write("\n".join(COLORS) + "\n")
