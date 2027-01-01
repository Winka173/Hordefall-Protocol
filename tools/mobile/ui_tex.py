"""Makes the interface materials: worn steel, chipped paint, edge wear frame, rivet.
Usage: python tools/mobile/ui_tex.py   (writes into mobile/art/ui)"""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = "mobile/art/ui/"
N = 1024
rng = np.random.default_rng(7)


def fractal(n, octaves, base=4, seed=0, wrap=True):
    """value noise that tiles, 0..1"""
    r = np.random.default_rng(seed)
    out = np.zeros((n, n), np.float32)
    amp, tot = 1.0, 0.0
    for o in range(octaves):
        g = base * 2 ** o
        a = r.random((g, g)).astype(np.float32)
        im = Image.fromarray((a * 255).astype(np.uint8))
        # pad by wrapping so the upscale tiles
        big = Image.new("L", (g * 3, g * 3))
        for i in range(3):
            for j in range(3):
                big.paste(im, (i * g, j * g))
        big = big.resize((n * 3, n * 3), Image.BICUBIC).crop((n, n, 2 * n, 2 * n))
        out += np.asarray(big, np.float32) / 255.0 * amp
        tot += amp
        amp *= 0.5
    return out / tot


def scratches(n, count, seed, long=(40, 420), near_flat=0.75):
    im = Image.new("L", (n, n), 0)
    d = ImageDraw.Draw(im)
    r = np.random.default_rng(seed)
    for _ in range(count):
        x, y = r.random(2) * n
        ang = r.normal(0.0, 0.16) if r.random() < near_flat else r.random() * np.pi
        ln = r.uniform(*long) * (r.random() ** 1.6 + 0.12)
        bend = r.normal(0, 0.05)
        pts = []
        for k in range(8):
            t = k / 7.0
            a2 = ang + bend * t * 3
            pts.append((x + np.cos(a2) * ln * t, y + np.sin(a2) * ln * t))
        d.line(pts, fill=int(r.uniform(90, 255)), width=1 if r.random() < 0.8 else 2)
    return np.asarray(im, np.float32) / 255.0


def steel():
    tone = fractal(N, 5, 3, 1)                       # slow blotches
    fine = fractal(N, 3, 96, 2)                      # grain
    streak = rng.random((N, N)).astype(np.float32)
    streak = np.asarray(Image.fromarray((streak * 255).astype(np.uint8)).filter(ImageFilter.BoxBlur(0)).resize((N // 24, N), Image.BILINEAR).resize((N, N), Image.BICUBIC), np.float32) / 255.0
    v = 0.80 + (tone - 0.5) * 0.26 + (fine - 0.5) * 0.07 + (streak - 0.5) * 0.09
    # stains that ran down
    st = fractal(N, 4, 5, 3)
    drip = np.clip((st - 0.58) * 5.0, 0, 1)
    drip = np.asarray(Image.fromarray((drip * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(3)), np.float32) / 255.0
    v -= drip * 0.16
    sc = scratches(N, 520, 4)
    sc_soft = np.asarray(Image.fromarray((sc * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.6)), np.float32) / 255.0
    v += sc_soft * 0.30
    v -= np.roll(sc_soft, 1, axis=0) * 0.12           # a dark twin under each scratch
    # pits
    pit = (rng.random((N, N)) > 0.9991).astype(np.float32)
    pit = np.asarray(Image.fromarray((pit * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.1)), np.float32) / 255.0
    v -= pit * 1.6
    v = np.clip(v, 0.25, 1.0)
    # rust: a warm tint in the stained parts
    rust = np.clip((fractal(N, 4, 6, 9) - 0.6) * 4.0, 0, 1) * 0.55
    rgb = np.stack([v * (1.0 + 0.10 * rust), v * (1.0 - 0.12 * rust), v * (1.0 - 0.34 * rust)], -1)
    Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8)).save(OUT + "ui_steel.jpg", quality=90)


def paint():
    tone = fractal(N, 4, 4, 11)
    v = 0.93 + (tone - 0.5) * 0.12 + (fractal(N, 2, 128, 12) - 0.5) * 0.04
    # chips: islands of a mid-frequency noise, with a crisp edge
    m = fractal(N, 4, 34, 13) * 0.7 + fractal(N, 2, 120, 14) * 0.3
    area = fractal(N, 3, 5, 15)                      # where chips gather
    chip = ((m + (area - 0.5) * 0.5) > 0.752).astype(np.float32)
    chip_s = np.asarray(Image.fromarray((chip * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.7)), np.float32) / 255.0
    bare = 0.36 + (fractal(N, 3, 40, 16) - 0.5) * 0.16  # the metal underneath
    v = v * (1 - chip_s) + bare * chip_s
    # the paint is thick: a light rim above a chip, a shade below
    rim = np.clip(chip_s - np.roll(chip_s, 2, axis=0), 0, 1)
    shade = np.clip(np.roll(chip_s, 2, axis=0) - chip_s, 0, 1)
    v += shade * 0.10
    v -= rim * 0.22
    sc = scratches(N, 170, 17, long=(30, 260), near_flat=0.6)
    sc = np.asarray(Image.fromarray((sc * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.5)), np.float32) / 255.0
    v -= sc * 0.17                                    # scratches cut through to the metal
    # grime
    v -= np.clip((fractal(N, 4, 5, 18) - 0.6) * 3.0, 0, 1) * 0.10
    v = np.clip(v, 0.16, 1.0)
    Image.fromarray((v * 255).astype(np.uint8)).save(OUT + "ui_paint.jpg", quality=90)


def wear():
    """a frame for a nine patch: scuffed, darkened edges; the middle is clear"""
    n = 128
    yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
    edge = np.minimum(np.minimum(xx, n - 1 - xx), np.minimum(yy, n - 1 - yy))   # distance to the border
    noise = fractal(n, 4, 8, 21)
    grit = fractal(n, 2, 64, 22)
    reach = 5 + noise * 19                                                    # how far the dirt creeps in
    dirt = np.clip(1.0 - edge / reach, 0, 1) ** 1.5 * (0.55 + grit * 0.45)
    # bright nicks right on the edge
    nick = ((fractal(n, 3, 40, 23) > 0.6) & (edge < 2.5 + noise * 5)).astype(np.float32)
    nick = np.asarray(Image.fromarray((nick * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.6)), np.float32) / 255.0
    a_dark = dirt * 0.62
    rgb = np.zeros((n, n, 3), np.float32)
    rgb[..., 0] = 0.10 + nick * 0.72
    rgb[..., 1] = 0.07 + nick * 0.70
    rgb[..., 2] = 0.04 + nick * 0.64
    alpha = np.clip(a_dark * (1 - nick) + nick * 0.55, 0, 1)
    # the plates have cut corners: nothing may show outside them
    diag = np.minimum(np.minimum(xx + yy, (n - 1 - xx) + yy), np.minimum(xx + (n - 1 - yy), (n - 1 - xx) + (n - 1 - yy)))
    alpha *= np.clip((diag - 15.0) / 3.0, 0, 1)
    out = np.concatenate([rgb, alpha[..., None]], -1)
    Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8), "RGBA").save(OUT + "ui_wear.png")


def rivet():
    n = 96
    yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
    cx = cy = (n - 1) / 2
    d = np.hypot(xx - cx, yy - cy) / (n / 2)
    body = np.clip((0.78 - d) * 14, 0, 1)
    # lit from the top left
    nx, ny = (xx - cx) / (n / 2), (yy - cy) / (n / 2)
    dome = np.clip(1 - d / 0.78, 0, 1) ** 0.5
    light = 0.42 + (-nx * 0.5 - ny * 0.6) * 0.42 * (1 - dome * 0.55) + dome * 0.12
    shadow = np.clip((1.0 - np.hypot(xx - cx - 4, yy - cy - 5) / (n / 2)) * 3.0, 0, 1) * 0.55
    a = np.maximum(body, shadow * (1 - body))
    v = light * body
    rgb = np.stack([v * 1.02, v, v * 0.94], -1)
    out = np.concatenate([rgb, a[..., None]], -1)
    Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8), "RGBA").resize((32, 32), Image.LANCZOS).save(OUT + "ui_rivet.png")


steel(); paint(); wear(); rivet()
print("ui textures done")
