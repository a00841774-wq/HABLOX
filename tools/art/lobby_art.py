"""Pictures for the lobby and hallways: recoloured furniture textures,
wallpaper, rugs. Everything is drawn here or recoloured from our own bakes.
Run: python3 tools/art/lobby_art.py   (writes ~/Desktop/HABLOX-assets/lobby)"""
import os, math, random
import numpy as np
from PIL import Image, ImageDraw

HOME = os.path.expanduser("~/Desktop/HABLOX-assets")
SRC, OUT = os.path.join(HOME, "textures"), os.path.join(HOME, "lobby")
os.makedirs(OUT, exist_ok=True)


def load(name):
    return np.asarray(Image.open(os.path.join(SRC, "hablox_%s.png" % name)).convert("RGB")).astype(float) / 255


def save(name, a):
    im = a if isinstance(a, Image.Image) else Image.fromarray((np.clip(a, 0, 1) * 255).astype("uint8"))
    im.convert("RGB").save(os.path.join(OUT, name + ".png"))


def hsv(a):
    mx, mn = a.max(2), a.min(2)
    d = np.where(mx - mn == 0, 1e-6, mx - mn)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    h = np.where(mx == r, ((g - b) / d) % 6, np.where(mx == g, (b - r) / d + 2, (r - g) / d + 4)) * 60
    return h, (mx - mn) / np.maximum(mx, 1e-6), mx


def recolour(a, lo, hi, color, min_sat=0.3):
    """Pixels with a hue between lo and hi take a new colour, keeping their shading."""
    h, s, v = hsv(a)
    mask = ((h >= lo) & (h <= hi)) if lo < hi else ((h >= lo) | (h <= hi))
    mask = mask & (s > min_sat)
    ref = np.percentile(v[mask], 70)
    c = np.array(color) / 255
    new = c * (v / ref)[..., None]
    return np.where(mask[..., None], new, a)


def darken(a, tint):
    return a * np.array(tint)


def hexc(s):
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))


def wallpaper():
    """A repeating teal paper with trellis vines and big peonies."""
    S, K = 512, 2
    N = S * K
    im = Image.new("RGB", (N, N), hexc("2c5f63"))
    d = ImageDraw.Draw(im)

    def wrap(fn):
        for ox in (-N, 0, N):
            for oy in (-N, 0, N):
                fn(ox, oy)
    # a quiet woven ground
    for y in range(0, N, 16):
        for x in range((y // 16 % 2) * 8, N, 16):
            d.rectangle((x, y, x + 5, y + 3), fill=hexc("31686b"))
    # trellis: two waving vines
    for sign, off in ((1, 0), (-1, N / 2)):
        def vine(ox, oy):
            pts = [(N / 2 * 0 + off + ox + N / 4 + sign * math.sin(t / N * 2 * math.pi) * N * 0.21, t + oy) for t in range(0, N + 9, 8)]
            d.line(pts, fill=hexc("234b4e"), width=22, joint="curve")
            d.line(pts, fill=hexc("c9a362"), width=12, joint="curve")
        wrap(vine)
    rnd = random.Random(4)

    def leaf(x, y, ang, L, col):
        pts = []
        for i in range(21):
            t = i / 20
            w = math.sin(t * math.pi) * L * 0.24
            pts.append((t * L, w))
        pts += [(p[0], -p[1]) for p in reversed(pts)]
        ca, sa = math.cos(ang), math.sin(ang)

        def go(ox, oy):
            q = [(x + ox + a * ca - b * sa, y + oy + a * sa + b * ca) for a, b in pts]
            d.polygon(q, fill=hexc(col))
            d.line([(x + ox, y + oy), (x + ox + L * ca, y + oy + L * sa)], fill=hexc("2f5a44"), width=4)
        wrap(go)

    def peony(x, y, R):
        for i in range(7):
            leaf(x, y, i * 0.9 + 0.4, R * 1.75, ("5f9468", "7bab74")[i % 2])
        for ring, (rad, size, col) in enumerate(((0.72, 0.5, "c46a62"), (0.5, 0.45, "dc8b7a"), (0.28, 0.36, "efb39c"), (0, 0.28, "f7d5b8"))):
            n = (9, 7, 5, 1)[ring]
            for i in range(n):
                a = i / n * 2 * math.pi + ring * 0.4
                cx, cy, r = x + math.cos(a) * rad * R, y + math.sin(a) * rad * R, size * R

                def petal(ox, oy):
                    d.ellipse((cx + ox - r, cy + oy - r, cx + ox + r, cy + oy + r), fill=hexc(col), outline=hexc("9c4a4c") if ring < 2 else hexc("cf7d6c"), width=5)
                wrap(petal)

        def heart(ox, oy):
            for i in range(8):
                a = i / 8 * 2 * math.pi
                d.ellipse((x + ox + math.cos(a) * R * .12 - 7, y + oy + math.sin(a) * R * .12 - 7, x + ox + math.cos(a) * R * .12 + 7, y + oy + math.sin(a) * R * .12 + 7), fill=hexc("e0a43c"))
        wrap(heart)
    peony(N * 0.25, N * 0.25, 118)
    peony(N * 0.75, N * 0.75, 118)
    peony(N * 0.76, N * 0.22, 70)
    peony(N * 0.24, N * 0.76, 70)
    for x, y in ((.5, .04), (.0, .5), (.5, .5), (.02, .02)):
        peony(N * x, N * y, 42)
    save("wallpaper", im.resize((S, S), Image.LANCZOS))


def weave(im, amount=0.07, seed=1):
    a = np.asarray(im).astype(float) / 255
    r = np.random.default_rng(seed)
    h, w = a.shape[:2]
    noise = r.normal(0, amount, (h // 2 + 1, w // 2 + 1)).repeat(2, 0).repeat(2, 1)[:h, :w]
    ribs = np.where(np.arange(h) % 4 < 2, 1.03, 0.95)[:, None]
    return a * (1 + noise)[..., None] * ribs[..., None]


def motif(d, x, y, r, cols):
    for i, c in enumerate(cols):
        k = r * (1 - i / len(cols))
        d.polygon([(x - k, y), (x, y - k), (x + k, y), (x, y + k)], fill=hexc(c))


def flower(d, x, y, r, petal, heart, n=8):
    for i in range(n):
        a = i / n * 2 * math.pi
        cx, cy = x + math.cos(a) * r * .62, y + math.sin(a) * r * .62
        d.ellipse((cx - r * .36, cy - r * .36, cx + r * .36, cy + r * .36), fill=hexc(petal))
    d.ellipse((x - r * .32, y - r * .32, x + r * .32, y + r * .32), fill=hexc(heart))


def persian(name, W, H, field, border, accent, seed):
    """A carpet with a medallion, a flowered field and three borders."""
    im = Image.new("RGB", (W, H), hexc(border))
    d = ImageDraw.Draw(im)
    f = 10
    d.rectangle((0, 0, W, f), fill=hexc("e2cfa4")); d.rectangle((0, H - f, W, H), fill=hexc("e2cfa4"))
    d.rectangle((14, 18, W - 15, H - 19), outline=hexc("d9b876"), width=7)
    b = 92
    step = 64
    for x in range(b // 2 + 8, W - b // 2, step):
        for y in (b // 2 + 8, H - b // 2 - 8):
            flower(d, x, y, 22, accent, "e9d6a6"); motif(d, x + step / 2, y, 10, ["d9b876", field])
    for y in range(b // 2 + 8 + step, H - b // 2 - step // 2, step):
        for x in (b // 2 + 8, W - b // 2 - 8):
            flower(d, x, y, 22, accent, "e9d6a6"); motif(d, x, y + step / 2, 10, ["d9b876", field])
    d.rectangle((b, b, W - b, H - b), fill=hexc(field), outline=hexc("d9b876"), width=7)
    d.rectangle((b + 14, b + 14, W - b - 14, H - b - 14), outline=hexc(border), width=5)
    rnd = random.Random(seed)
    for gy in range(b + 50, H - b - 30, 56):
        for gx in range(b + 50, W - b - 30, 56):
            x, y = gx + (gy // 56 % 2) * 26, gy
            if x > W - b - 32:
                continue
            k = rnd.random()
            if k < .5:
                flower(d, x, y, 14, rnd.choice(["e0a77c", accent, "e9d6a6"]), border)
            else:
                motif(d, x, y, 12, [border, "d9b876", field])
    cx, cy = W / 2, H / 2
    rx, ry = (W - 2 * b) * .36, (H - 2 * b) * .36
    for k, c in ((1, "d9b876"), (.95, border), (.74, "d9b876"), (.7, accent), (.42, "e9d6a6"), (.37, field)):
        pts = []
        for i in range(160):
            a = i / 160 * 2 * math.pi
            s = 1 + 0.09 * math.cos(16 * a)
            pts.append((cx + math.cos(a) * rx * k * s, cy + math.sin(a) * ry * k * s))
        d.polygon(pts, fill=hexc(c))
    flower(d, cx, cy, min(rx, ry) * .3, "e0a77c", "e9d6a6")
    for i in range(16):
        a = i / 16 * 2 * math.pi
        flower(d, cx + math.cos(a) * rx * .84, cy + math.sin(a) * ry * .84, 15, "e9d6a6", accent)
    for sx in (-1, 1):
        for sy in (-1, 1):
            x0, y0 = cx + sx * (W / 2 - b - 18), cy + sy * (H / 2 - b - 18)
            q = min(rx, ry) * .55
            d.polygon([(x0, y0), (x0 - sx * q, y0), (x0 - sx * q * .6, y0 - sy * q * .6), (x0, y0 - sy * q)], fill=hexc(border))
            flower(d, x0 - sx * q * .3, y0 - sy * q * .3, q * .2, accent, "e9d6a6")
    save(name, weave(im, seed=seed))


def checker():
    S, n = 768, 8
    im = Image.new("RGB", (S, S), hexc("2d2430"))
    d = ImageDraw.Draw(im)
    m, c = 40, (S - 80) / n
    for y in range(n):
        for x in range(n):
            x0, y0 = m + x * c, m + y * c
            pale = (x + y) % 2 == 0
            d.rectangle((x0, y0, x0 + c, y0 + c), fill=hexc("e6d6b4" if pale else "3a3038"))
            motif(d, x0 + c / 2, y0 + c / 2, c * .28, ["b9534a", "e6d6b4"] if not pale else ["c79a52", "3a3038"])
    d.rectangle((14, 14, S - 15, S - 15), outline=hexc("c79a52"), width=8)
    save("rugChecker", weave(im, seed=3))


def runner():
    """One tile of the hallway carpet; repeats along its length (down the picture)."""
    W, H = 768, 512
    im = Image.new("RGB", (W, H), hexc("8c2c33"))
    d = ImageDraw.Draw(im)
    for x0, x1, c in ((0, 100, "23454a"), (100, 112, "d9b876"), (0, 14, "d9b876")):
        d.rectangle((x0, 0, x1, H), fill=hexc(c)); d.rectangle((W - x1, 0, W - x0, H), fill=hexc(c))
    for y in range(32, H, 64):
        for x in (57, W - 57):
            flower(d, x, y, 20, "c8695c", "e9d6a6")
    for y in (0, 256, 512):
        motif(d, W / 2, y, 150, ["d9b876", "23454a", "23454a", "d9b876", "8c2c33"])
        flower(d, W / 2, y, 34, "e0a77c", "e9d6a6")
    for y in (128, 384):
        for x in (200, W - 200):
            motif(d, x, y, 62, ["d9b876", "a83c40", "23454a"]); flower(d, x, y, 17, "e9d6a6", "c8695c")
        flower(d, W / 2, y, 22, "c8695c", "e9d6a6")
    save("runner", weave(im, seed=5))


def runner_corner():
    """Where the hallway carpet turns: it comes in from the right and leaves at
    the bottom, so its borders bend and its pattern carries on through both."""
    N = 768
    im = Image.new("RGB", (N, N), hexc("8c2c33"))
    d = ImageDraw.Draw(im)
    # each colour as an outer bend (top and left) and an inner one (bottom right)
    for a, b, c in ((0, 100, "23454a"), (100, 112, "d9b876"), (0, 14, "d9b876")):
        d.rectangle((a, a, N, b), fill=hexc(c)); d.rectangle((a, a, b, N), fill=hexc(c))
        d.rectangle((N - b, N - b, N - a, N), fill=hexc(c)); d.rectangle((N - b, N - b, N, N - a), fill=hexc(c))
    for t in (57 + (736 - 57) * i / 11 for i in range(12)):
        flower(d, 57, t, 20, "c8695c", "e9d6a6")
        flower(d, t, 57, 20, "c8695c", "e9d6a6")
    flower(d, N - 57, N - 57, 20, "c8695c", "e9d6a6")
    bands = ["d9b876", "23454a", "23454a", "d9b876", "8c2c33"]
    for x, y in ((N / 2, N / 2), (N, N / 2), (N / 2, N)):
        motif(d, x, y, 150, bands)
        flower(d, x, y, 34, "e0a77c", "e9d6a6")
    for x, y in ((200, 200), (N - 200, 200), (200, N - 200), (N - 200, N - 200)):
        motif(d, x, y, 62, ["d9b876", "a83c40", "23454a"]); flower(d, x, y, 17, "e9d6a6", "c8695c")
    save("runnerCorner", weave(im, seed=6))


if __name__ == "__main__":
    sofa = load("sofa")
    save("sofaLeather", recolour(sofa, 140, 200, (126, 62, 40)))
    save("sofaRose", recolour(sofa, 140, 200, (190, 92, 96)))
    save("sofaOlive", recolour(sofa, 140, 200, (150, 140, 84)))
    chair = load("chair")
    save("chairMustard", recolour(chair, 345, 12, (214, 160, 50), .55))
    save("chairGreen", recolour(chair, 345, 12, (62, 122, 102), .55))
    dark = (.62, .52, .50)
    for n in ("wallPanel", "door", "table", "bookshelf"):
        save(n + "Dark", darken(load(n), dark))
    for n in ("floorA", "floorB"):
        save(n + "Dark", darken(load(n), (.72, .62, .58)))
    wallpaper()
    persian("rugRed", 1024, 768, "8f2d32", "22363f", "c8695c", 1)
    persian("rugBlue", 1024, 768, "274a5c", "7d2b30", "c98a5a", 2)
    checker()
    runner()
    runner_corner()
    import hud_art
    for n in ("monies", "habloxs"):
        hud_art.x_up(hud_art.ICONS[n], 8).save(os.path.join(OUT, n + ".png"))
