"""Cuts a plain grey backdrop out of a generated picture and writes the cut-out and, optionally, a menu picture.

  python cut_backdrop.py in.png cut.png [ui.png [ui_w ui_h]] [--tol N]

The backdrop colour is read from the four corners and interpolated, so a soft gradient is fine. What touches the
border and looks like the backdrop goes; closed patches of backdrop larger than 500 px (finger holes, gaps) go too.
"""
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

args = [a for a in sys.argv[1:] if not a.startswith("--")]
tol = 14
if "--tol" in sys.argv:
    tol = int(sys.argv[sys.argv.index("--tol") + 1]); args.remove(str(tol))
src, cut = args[0], args[1]
im = Image.open(src).convert("RGB")
a = np.asarray(im).astype(np.float32)
h, w = a.shape[:2]
k = 12
c = [a[:k, :k].reshape(-1, 3).mean(0), a[:k, -k:].reshape(-1, 3).mean(0), a[-k:, :k].reshape(-1, 3).mean(0), a[-k:, -k:].reshape(-1, 3).mean(0)]
u = np.linspace(0, 1, w)[None, :, None]
v = np.linspace(0, 1, h)[:, None, None]
bg = (c[0] * (1 - u) + c[1] * u) * (1 - v) + (c[2] * (1 - u) + c[3] * u) * v
like = (np.abs(a - bg).max(2) <= tol)
pad = np.pad(like, 1, constant_values=True)
m = Image.fromarray((pad * 255).astype(np.uint8)).copy()      # a copy: the buffer from numpy is read-only
ImageDraw.floodfill(m, (0, 0), 128)
out = np.asarray(m)[1:-1, 1:-1]
gone = out == 128
try:
    from scipy import ndimage
    lab, n = ndimage.label(out == 255)
    if n:
        size = ndimage.sum(np.ones_like(lab), lab, range(1, n + 1))
        for i, s in enumerate(size):
            if s > 500:
                gone |= lab == i + 1
except ImportError:
    pass
alpha = Image.fromarray(((~gone) * 255).astype(np.uint8)).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.7))
rgba = im.convert("RGBA")
rgba.putalpha(alpha)
box = alpha.point(lambda p: 255 if p > 40 else 0).getbbox()
pad_px = 8
box = (max(0, box[0] - pad_px), max(0, box[1] - pad_px), min(w, box[2] + pad_px), min(h, box[3] + pad_px))
rgba = rgba.crop(box)
rgba.save(cut)
print("CUT", cut, rgba.size, "kept %.1f%%" % (100.0 * (~gone).mean()))
if len(args) > 2:
    uw, uh = (int(args[3]), int(args[4])) if len(args) > 4 else (512, 256)
    s = min((uw - 24) / rgba.width, (uh - 24) / rgba.height)
    small = rgba.resize((max(1, int(rgba.width * s)), max(1, int(rgba.height * s))), Image.LANCZOS)
    ui = Image.new("RGBA", (uw, uh), (0, 0, 0, 0))
    ui.paste(small, ((uw - small.width) // 2, (uh - small.height) // 2), small)
    ui.save(args[2])
    print("UI", args[2], ui.size)
