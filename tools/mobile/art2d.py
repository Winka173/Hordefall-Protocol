"""Turns the concept pictures into the 2D art of the game: tiling ground textures, icons, portraits.
  python art2d.py F:/HordefallAssets/concepts <repo>/mobile/art
"""
import sys, os, glob
import numpy as np
from PIL import Image

src, out = sys.argv[1], sys.argv[2]
os.makedirs(out + "/tex", exist_ok=True)
os.makedirs(out + "/ui", exist_ok=True)


def tile(im, band=0.16):
    a = np.asarray(im.convert("RGB")).astype(np.float32)
    for axis in (1, 0):
        n = a.shape[axis]
        b = int(n * band)
        t = np.linspace(0, 1, b, dtype=np.float32)
        t = t * t * (3 - 2 * t)
        if axis == 1:
            head, tail = a[:, :b], a[:, n - b:]
            a = np.concatenate([head * t[None, :, None] + tail * (1 - t[None, :, None]), a[:, b:n - b]], axis=1)
        else:
            head, tail = a[:b], a[n - b:]
            a = np.concatenate([head * t[:, None, None] + tail * (1 - t[:, None, None]), a[b:n - b]], axis=0)
    return Image.fromarray(a.clip(0, 255).astype(np.uint8))


def trim(im, pad=0.04):
    im = im.convert("RGBA")
    box = im.split()[3].point(lambda v: 255 if v > 12 else 0).getbbox()
    if box:
        im = im.crop(box)
    p = int(max(im.size) * pad)
    c = Image.new("RGBA", (im.width + 2 * p, im.height + 2 * p), (0, 0, 0, 0))
    c.paste(im, (p, p))
    return c


def fit(im, w, h):
    im = im.copy()
    im.thumbnail((w, h), Image.LANCZOS)
    c = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    c.paste(im, ((w - im.width) // 2, (h - im.height) // 2))
    return c


for f in glob.glob(src + "/tex_*.png"):
    n = os.path.basename(f)[4:-4]
    tile(Image.open(f)).resize((512, 512), Image.LANCZOS).save("%s/tex/%s.jpg" % (out, n), quality=90)
for f in glob.glob(src + "/ico_*.png"):
    n = os.path.basename(f)[4:-4]
    fit(trim(Image.open(f)), 192, 192).save("%s/ui/ico_%s.png" % (out, n))
for f in glob.glob(src + "/bg_*.png"):
    n = os.path.basename(f)[:-4]
    Image.open(f).convert("RGB").resize((756, 1344), Image.LANCZOS).save("%s/ui/%s.jpg" % (out, n), quality=88)
for f in glob.glob(src + "/gun_*.png"):
    n = os.path.basename(f)[:-4]
    fit(trim(Image.open(f)), 512, 256).save("%s/ui/%s.png" % (out, n))
for pre in ("hero_", "zed_", "alpha_", "npc_"):
    for f in glob.glob(src + "/" + pre + "*.png"):
        n = os.path.basename(f)[:-4]
        im = trim(Image.open(f), 0.0)
        full = im.copy()
        full.thumbnail((640, 900), Image.LANCZOS)
        full.save("%s/ui/%s.png" % (out, n))
        # bust: the head sits in the top middle of an A-pose picture
        w, h = im.size
        s = int(h * 0.27)
        cx = w // 2
        bust = im.crop((cx - s // 2, 0, cx + s // 2, s))
        if pre in ("zed_", "alpha_"):
            s = int(h * 0.36)
            bust = im.crop((cx - s // 2, 0, cx + s // 2, s))
        bust.resize((192, 192), Image.LANCZOS).save("%s/ui/face_%s.png" % (out, n))
print("done", len(os.listdir(out + "/ui")), "ui files,", len(os.listdir(out + "/tex")), "textures")
