"""Pixel pictures for the Robux shop: the icons of the passes and products
(512 x 512, ready to upload on create.roblox.com) and the small sprites the
emotes and room effects throw around.

    python3 tools/art/pass_art.py <folder>
"""
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFont

N = 64
INK = (34, 24, 30)


def rgb(h):
    return (h >> 16 & 255, h >> 8 & 255, h & 255)


class Pic:
    """Flat colours on a small grid; light, shade and outline come after."""

    def __init__(self, n=N):
        self.n = n
        self.im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)

    def box(self, x0, y0, x1, y1, c):
        self.d.rectangle((x0, y0, x1, y1), fill=rgb(c))

    def disc(self, x, y, r, c, ry=None):
        ry = ry or r
        self.d.ellipse((x - r, y - ry, x + r, y + ry), fill=rgb(c))

    def poly(self, pts, c):
        self.d.polygon([tuple(p) for p in pts], fill=rgb(c))

    def line(self, pts, c, w=2):
        self.d.line([tuple(p) for p in pts], fill=rgb(c), width=w)

    def star(self, x, y, r, c, k=0.45, n=5, turn=-math.pi / 2):
        self.poly([(x + (r if i % 2 == 0 else r * k) * math.cos(turn + math.pi * i / n), y + (r if i % 2 == 0 else r * k) * math.sin(turn + math.pi * i / n)) for i in range(2 * n)], c)

    def heart(self, x, y, r, c):
        self.disc(x - r * 0.5, y - r * 0.3, r * 0.55, c)
        self.disc(x + r * 0.5, y - r * 0.3, r * 0.55, c)
        self.poly([(x - r, y - r * 0.05), (x + r, y - r * 0.05), (x, y + r)], c)

    def shaded(self, outline=True):
        n, src = self.n, self.im.load()
        out = Image.new("RGBA", (n, n), (0, 0, 0, 0))
        dst = out.load()

        def at(x, y):
            return src[x, y] if 0 <= x < n and 0 <= y < n and src[x, y][3] > 0 else None

        def mix(c, t):
            to = 255 if t > 0 else 0
            return tuple(int(v + (to - v) * abs(t)) for v in c[:3]) + (255,)

        for y in range(n):
            for x in range(n):
                here = at(x, y)
                if here:
                    if at(x, y - 1) != here:
                        dst[x, y] = mix(here, 0.4)
                    elif at(x, y + 1) != here or at(x + 1, y) != here:
                        dst[x, y] = mix(here, -0.25)
                    else:
                        dst[x, y] = here
                elif outline and (at(x - 1, y) or at(x + 1, y) or at(x, y - 1) or at(x, y + 1)):
                    dst[x, y] = INK + (255,)
        return out


GOLD, GOLD2, WHITE, RED, ROSE, SKY, BLUE, GREEN, VIOLET, WOOD, CREAM = 0xFFC83C, 0xD8922A, 0xFFF8E8, 0xD8384C, 0xFF7AB0, 0x7CD0FF, 0x3A7AD8, 0x54CC8E, 0xB068EC, 0xA8683C, 0xF6E6C8


def coin(p, x, y, r, c=GOLD, c2=GOLD2):
    p.disc(x, y, r, c2)
    p.disc(x, y, r - 2, c)
    p.box(x - 1, y - r * 0.5, x + 1, y + r * 0.5, c2)


def gem(p, x, y, r):
    p.poly([(x - r, y - r * 0.3), (x - r * 0.5, y - r * 0.9), (x + r * 0.5, y - r * 0.9), (x + r, y - r * 0.3), (x, y + r)], VIOLET)
    p.poly([(x - r * 0.45, y - r * 0.3), (x + r * 0.45, y - r * 0.3), (x, y + r)], 0xD4A0FF)
    p.poly([(x - r * 0.5, y - r * 0.9), (x + r * 0.5, y - r * 0.9), (x + r * 0.45, y - r * 0.35), (x - r * 0.45, y - r * 0.35)], 0xE8CCFF)


def twinkle(p, spots):
    for x, y, r in spots:
        p.star(x, y, r, WHITE, 0.25, 4)


ICONS = {}


def icon(name, back, back2):
    def keep(f):
        ICONS[name] = (f, back, back2)
        return f
    return keep


@icon("vip", 0x8A2A48, 0x4A1430)
def _(p):
    p.poly([(12, 46), (8, 20), (21, 32), (32, 12), (43, 32), (56, 20), (52, 46)], GOLD)
    p.box(12, 44, 52, 51, GOLD2)
    for x, y, c in ((8, 18, RED), (32, 11, SKY), (56, 18, RED)):
        p.disc(x, y, 4, c)
    for x, c in ((20, SKY), (32, RED), (44, SKY)):
        p.disc(x, 47, 2.6, c)
    twinkle(p, [(14, 10, 4), (50, 8, 4)])


@icon("monies2", 0x2C7A5A, 0x124434)
def _(p):
    coin(p, 22, 25, 16)
    coin(p, 42, 35, 18)
    f = ImageFont.load_default(size=22)
    p.d.fontmode = "1"
    p.box(27, 40, 57, 59, RED)
    p.d.text((42, 48), "2x", fill=rgb(WHITE), font=f, anchor="mm", stroke_width=1, stroke_fill=rgb(WHITE))


@icon("boots", 0x2A78B8, 0x143C6C)
def _(p):
    p.poly([(22, 10), (40, 10), (40, 34), (56, 40), (58, 50), (22, 50)], RED)
    p.box(20, 8, 42, 14, WHITE)
    p.box(20, 50, 59, 55, GOLD)
    p.poly([(22, 18), (4, 12), (9, 20), (3, 22), (10, 27), (6, 31), (22, 34)], WHITE)
    for y in (22, 29):
        p.line([(32, y), (41, y)], GOLD, 2)
    for x, y, w in ((4, 42, 10), (8, 48, 9), (3, 54, 12)):
        p.box(x, y, x + w, y + 1, SKY)


@icon("fx", 0x3A2A7A, 0x16103C)
def _(p):
    for cx, cy, r, c, n in ((25, 24, 19, ROSE, 10), (45, 40, 14, GOLD, 8), (14, 49, 9, SKY, 8)):
        for k in range(n):
            a = 2 * math.pi * k / n
            p.line([(cx + r * 0.3 * math.cos(a), cy + r * 0.3 * math.sin(a)), (cx + r * 0.75 * math.cos(a), cy + r * 0.75 * math.sin(a))], c, 2)
            p.disc(cx + r * math.cos(a), cy + r * math.sin(a), 1.8, WHITE if k % 2 else c)
        p.disc(cx, cy, 2, WHITE)


@icon("emotes", 0xD0486E, 0x7A1E48)
def _(p):
    p.disc(32, 34, 20, GOLD)
    p.box(22, 26, 26, 33, INKC)
    p.box(38, 26, 42, 33, INKC)
    p.d.pieslice((20, 28, 44, 50), 0, 180, fill=rgb(0x8A2430))
    p.box(25, 39, 39, 41, WHITE)
    p.heart(11, 14, 8, RED)
    p.star(53, 13, 9, SKY)
    p.star(54, 52, 6, WHITE)
    p.heart(10, 52, 5, ROSE)


INKC = 0x3A2430


@icon("rooms", 0x3A8A8A, 0x164A52)
def _(p):
    p.box(10, 8, 38, 57, WOOD)
    p.box(14, 12, 34, 57, 0xD89858)
    for y in (16, 35):
        p.box(18, y, 30, y + 14, WOOD)
    p.disc(31, 33, 2, GOLD)
    p.disc(45, 43, 14, GREEN)
    p.box(43, 34, 47, 52, WHITE)
    p.box(36, 41, 54, 45, WHITE)


@icon("dj", 0x4A3AB0, 0x20185C)
def _(p):
    p.disc(29, 36, 22, 0x2C2838)
    p.disc(29, 36, 17, 0x443E58)
    p.disc(29, 36, 13, 0x2C2838)
    p.disc(29, 36, 8, RED)
    p.disc(29, 36, 2, WHITE)
    p.line([(54, 8), (54, 30), (42, 44)], CREAM, 3)
    p.disc(54, 9, 5, GOLD)
    p.box(39, 42, 45, 48, GOLD)
    p.disc(10, 12, 4, SKY)
    p.line([(13, 12), (13, 2), (20, 4)], SKY, 2)


def gems(n):
    def draw(p):
        spots = {1: [(32, 34, 15)], 2: [(22, 40, 13), (43, 38, 15)], 3: [(17, 42, 11), (47, 42, 11), (32, 28, 16)], 4: [(13, 30, 9), (51, 30, 9), (32, 20, 13)]}[n]
        for x, y, r in spots:
            gem(p, x, y, r)
        if n == 4:
            p.box(8, 38, 56, 57, GOLD)
            p.box(8, 38, 56, 42, GOLD2)
            p.box(28, 40, 36, 49, RED)
            p.box(8, 48, 24, 49, GOLD2)
            p.box(40, 48, 56, 49, GOLD2)
        twinkle(p, [(10, 12, 4), (54, 12, 3 + n // 2)])
    return draw


for k in range(1, 5):
    ICONS["habloxs%d" % k] = (gems(k), 0x6A3A9A, 0x301650)


@icon("style", 0x2A6A8A, 0x103450)
def _(p):
    p.box(10, 20, 54, 38, GOLD2)
    p.box(13, 16, 31, 36, GOLD)
    p.box(33, 16, 51, 36, GOLD)
    p.box(12, 36, 52, 45, 0xFFE08A)
    p.box(5, 28, 13, 47, GOLD)
    p.box(51, 28, 59, 47, GOLD)
    p.box(9, 47, 13, 52, WOOD)
    p.box(51, 47, 55, 52, WOOD)
    twinkle(p, [(12, 9, 5), (52, 8, 6), (33, 6, 3), (58, 56, 4)])


@icon("season", 0x2F4A78, 0x14244A)
def _(p):
    for k in range(6):
        a = math.pi * k / 3 + math.pi / 6
        x, y = 32 + 25 * math.cos(a), 32 + 25 * math.sin(a)
        p.line([(32, 32), (x, y)], GOLD, 4)
        for s in (-0.6, 0.6):
            p.line([(32 + 15 * math.cos(a), 32 + 15 * math.sin(a)), (32 + 15 * math.cos(a) + 9 * math.cos(a + s), 32 + 15 * math.sin(a) + 9 * math.sin(a + s))], GOLD, 3)
    p.disc(32, 32, 5, WHITE)
    twinkle(p, [(8, 10, 4), (56, 54, 4)])


@icon("welcome", 0xD8923A, 0x8A4A1C)
def _(p):
    p.box(12, 28, 52, 56, 0xF0505E)
    p.box(9, 21, 55, 30, 0xF87480)
    p.box(28, 21, 36, 56, GOLD)
    for s in (-1, 1):
        p.disc(32 + s * 9, 14, 8, GOLD, 6)
        p.disc(32 + s * 9, 14, 4, 0xD8922A, 2.6)
    p.disc(32, 17, 4, GOLD)
    twinkle(p, [(8, 10, 4), (56, 10, 4), (20, 42, 3), (44, 44, 3)])


SPRITES = {
    "heart": lambda p: p.heart(16, 15, 11, 0xFF5A7E),
    "star": lambda p: p.star(16, 17, 14, GOLD, 0.5),
    "coin": lambda p: coin(p, 16, 16, 12),
    "bit": lambda p: p.box(7, 11, 24, 20, 0xFFFFFF),
    "flake": lambda p: [p.line([(16 - 12 * math.cos(math.pi * k / 3 + 0.52), 16 - 12 * math.sin(math.pi * k / 3 + 0.52)), (16 + 12 * math.cos(math.pi * k / 3 + 0.52), 16 + 12 * math.sin(math.pi * k / 3 + 0.52))], 0xE8F6FF, 3) for k in range(3)],
    "note": lambda p: [p.disc(10, 23, 5, SKY), p.box(13, 6, 15, 23, SKY), p.box(13, 6, 23, 10, SKY), p.box(21, 6, 23, 18, SKY), p.disc(19, 19, 4, SKY)],
}


def main(folder):
    os.makedirs(folder, exist_ok=True)
    sheet = Image.new("RGBA", (1024, 1024)) # all of them without a back, 4 x 4 (client/Perks reads it in this order)
    for i, (name, (draw, c1, c2)) in enumerate(ICONS.items()):
        p = Pic()
        draw(p)
        back = Image.new("RGBA", (N, N))
        b = back.load()
        a1, a2 = rgb(c1), rgb(c2)
        for y in range(N):
            for x in range(N):
                t = min(1, math.hypot(x - 32, y - 28) / 44)
                ray = 0.10 if int((math.atan2(y - 30, x - 32) + math.pi) / (math.pi / 8)) % 2 == 0 else 0
                b[x, y] = tuple(min(255, int(u + (v - u) * t + 255 * ray * (1 - t))) for u, v in zip(a1, a2)) + (255,)
        pic = p.shaded()
        back.alpha_composite(pic)
        back.resize((512, 512), Image.NEAREST).convert("RGB").save(os.path.join(folder, "icon_%s.png" % name))
        sheet.paste(pic.resize((256, 256), Image.NEAREST), (i % 4 * 256, i // 4 * 256))
    sheet.save(os.path.join(folder, "sheet.png"))
    print(list(ICONS))
    for name, draw in SPRITES.items():
        p = Pic(32)
        draw(p)
        p.shaded(outline=name in ("heart", "star", "coin")).resize((128, 128), Image.NEAREST).save(os.path.join(folder, "sprite_%s.png" % name))
    # a soap bubble is a soft ring, so it isn't drawn from pixels
    im = Image.new("RGBA", (128, 128))
    px = im.load()
    for y in range(128):
        for x in range(128):
            r = math.hypot(x - 64, y - 64) / 60
            if r < 1:
                edge = max(0, (r - 0.72) / 0.28) ** 1.5
                shine = max(0, 1 - math.hypot(x - 42, y - 40) / 14)
                px[x, y] = (215 + int(40 * shine), 240, 255, int(255 * min(1, 0.10 + edge * 0.75 + shine)))
    im.save(os.path.join(folder, "sprite_bubble.png"))


if __name__ == "__main__":
    main(sys.argv[1])
