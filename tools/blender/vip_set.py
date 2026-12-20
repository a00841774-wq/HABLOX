# The VIP pieces: royal violet velvet, gold and a little too much of
# everything. They come with the VIP pass, one a month (shared/Robux).
# Same rules as friday_sets.py.
#
# How to use: exec it with HERE set to this folder and call run("vip").

import os

HERE = globals().get("HERE") or os.path.dirname(os.path.abspath(__file__))
GRAND = {"__name__": "grand_set", "HERE": HERE}
with open(os.path.join(HERE, "grand_set.py")) as _f:
    exec(compile(_f.read(), "grand_set.py", "exec"), GRAND)
globals().update({k: GRAND[k] for k in (
    "C", "piece", "ball", "cushion", "slab", "ring", "run", "along", "posts", "puffs", "pi", "sin", "cos", "roll", "bun", "flower", "leaf", "math", "Vector", "Matrix")})


def crown(p, x, y, z, r, h, n=8):
    """A round crown: a band, and points leaning a little outwards."""
    p.lathe(x, y, [(r, z), (r + 0.1, z), (r + 0.1, z + h * 0.16), (r + 0.03, z + h * 0.2), (r + 0.06, z + h * 0.42), (r - 0.06, z + h * 0.42), (r - 0.06, z), (r, z)], C, n=32)
    w = pi * r / n * 1.25
    for k in range(n):
        a = 2 * pi * k / n
        tip = h if k % 2 == 0 else h * 0.8
        m = along(x + r * cos(a), y + r * sin(a), z + h * 0.3, (cos(a) * 0.22, sin(a) * 0.22, 1))
        p.lathe(0, 0, [(0, 0), (w, 0), (0.04, tip * 0.72), (0, tip * 0.72)], C, n=4, matrix=m)


def crown_tips(x, y, z, r, h, n=8):
    for k in range(n):
        a = 2 * pi * k / n
        tip = (h if k % 2 == 0 else h * 0.8) * 0.74
        yield k, x + (r + 0.22 * tip) * cos(a), y + (r + 0.22 * tip) * sin(a), z + h * 0.3 + tip


def crest(y, z, w, h):
    """The outline of a crown seen from the front (for the top of a back)."""
    pts = [(y - w, z), (y + w, z), (y + w * 1.08, z + h * 0.86), (y + w * 0.5, z + h * 0.42), (y, z + h), (y - w * 0.5, z + h * 0.42), (y - w * 1.08, z + h * 0.86)]
    return pts


# ---- Crown Armchair: the back ends in a crown

@piece("vip", "vipchairVelvet")
def _(p):
    p.puff(0.6, 0.55, 0.9, 3.35, 3.45, 1.8, C, e=0.2)
    cushion(p, 0.95, 0.85, 1.55, 3.55, 3.15, 2.75, soft=0.45)
    cushion(p, 0.42, 0.72, 1.6, 1.25, 3.28, 5.7, soft=0.45)
    for y in (0.5, 3.5):
        p.puff(0.9, y - 0.26, 3.05, 3.2, y + 0.26, 3.5, C, e=0.5)


@piece("vip", "vipchairGold")
def _(p):
    # the frame of the back, and the crown on it
    p.box(0.3, 0.45, 1.0, 0.75, 0.75, 5.9, C, bevel=0.1)
    p.box(0.3, 3.25, 1.0, 0.75, 3.55, 5.9, C, bevel=0.1)
    p.box(0.3, 0.45, 5.55, 0.85, 3.55, 6.0, C, bevel=0.1)
    slab(p, crest(2, 5.9, 1.4, 1.75), 0.32, 0.78)
    for y in (0.5, 3.5):
        p.box(0.7, y - 0.2, 2.85, 3.3, y + 0.2, 3.12, C, bevel=0.08)
        p.tube([(3.1, y, 2.95), (3.35, y, 2.3), (3.1, y, 1.6), (3.3, y, 0.9)], 0.16, C, n=10)
        ball(p, 3.32, y, 3.2, 0.32, nu=12, nv=8)
    p.box(0.55, 0.5, 0.75, 3.45, 3.5, 1.0, C, bevel=0.1)
    for x in (0.8, 3.2):
        for y in (0.8, 3.2):
            bun(p, x, y, 0.8)


@piece("vip", "vipchairGem")
def _(p):
    for y, z, r in ((2, 7.75, 0.24), (0.5, 7.5, 0.2), (3.5, 7.5, 0.2), (2, 6.35, 0.22), (1.25, 6.25, 0.14), (2.75, 6.25, 0.14)):
        ball(p, 0.72 if z < 7 else 0.55, y, z, r, nu=10, nv=8)
    for y, z in ((1.4, 4.9), (2.6, 4.9), (2, 4.2), (1.4, 3.5), (2.6, 3.5)):
        ball(p, 1.24, y, z, 0.1, nu=8, nv=6)


# ---- Royal Velvet Sofa

@piece("vip", "vipsofaVelvet")
def _(p):
    p.puff(0.5, 0.6, 0.85, 3.35, 7.4, 1.8, C, e=0.2)
    for a, b in ((1.05, 4.0), (4.0, 6.95)):
        cushion(p, 0.95, a, 1.55, 3.6, b, 2.75, soft=0.4)
    cushion(p, 0.35, 0.75, 1.5, 1.25, 7.25, 4.7, soft=0.35)
    cushion(p, 0.35, 1.9, 3.6, 1.22, 6.1, 5.6, soft=0.6)
    for y in (0.72, 7.28):
        p.box(0.65, y - 0.26, 0.9, 3.2, y + 0.26, 3.0, C, bevel=0.1)
        roll(p, 0.55, 3.35, y, 3.2, 0.46)


@piece("vip", "vipsofaGold")
def _(p):
    p.box(0.45, 0.45, 0.65, 3.5, 7.55, 0.95, C, bevel=0.1)
    # a curved rail along the top of the back, with a crown in the middle
    pts = [(0.75, 0.75 + 6.5 * k / 24, 4.75 + 1.0 * math.exp(-((k - 12) / 6.0) ** 2)) for k in range(25)]
    p.tube(pts, 0.17, C, n=10)
    slab(p, crest(4, 5.75, 0.85, 1.25), 0.55, 0.95)
    for y in (0.72, 7.28):
        p.lathe(0, 0, [(0, 0), (0.32, 0), (0.32, 0.07), (0.14, 0.12), (0, 0.14)], C, n=18, matrix=along(3.35, y, 3.2, (1, 0, 0)))
        ball(p, 0.75, y, 4.8, 0.24, nu=10, nv=8)
    for x in (0.85, 3.05):
        for y in (0.9, 4.0, 7.1):
            bun(p, x, y, 0.75)


@piece("vip", "vipsofaGem")
def _(p):
    for y, z, r in ((4, 7.1, 0.18), (3.1, 6.95, 0.15), (4.9, 6.95, 0.15), (4, 6.1, 0.17)):
        ball(p, 0.78 if z > 6.5 else 0.96, y, z, r, nu=10, nv=8)
    for k in range(5):
        ball(p, 1.22, 1.7 + 1.15 * k, 3.7, 0.1, nu=8, nv=6)
    for k in range(4):
        ball(p, 1.22, 2.28 + 1.15 * k, 4.4, 0.1, nu=8, nv=6)


@piece("vip", "vipsofaPillow")
def _(p):
    for y in (1.35, 5.05):
        p.puff(1.15, y, 2.7, 1.8, y + 1.6, 4.15, C, e=0.5, rot=("Y", -14))


# ---- Peacock Lamp: the fan of the tail lights up

FAN = [(i, -1.32 + 2.64 * i / 8) for i in range(9)]


@piece("vip", "viplampGold")
def _(p):
    p.lathe(2, 4, [(0, 0), (1.2, 0), (1.2, 0.2), (0.95, 0.35), (0.9, 0.6), (0.5, 0.75), (0, 0.8)], C, n=28)
    for y in (3.75, 4.25):
        p.tube([(2.15, y, 0.7), (2.1, y, 1.5)], 0.08, C, n=8)
    # the beak and the little crown of feathers
    p.lathe(0, 0, [(0, 0), (0.13, 0), (0, 0.34)], C, n=8, matrix=along(3.05, 4, 4.42, (1, 0, -0.25)))
    for k in (-1, 0, 1):
        p.tube([(2.72, 4, 4.7), (2.6, 4 + 0.26 * k, 5.2)], 0.035, C, n=6)
        ball(p, 2.6, 4 + 0.26 * k, 5.25, 0.1, nu=8, nv=6)
    # the rim round every feather of the tail
    for i, a in FAN:
        x, y, z = 1.2, 4 + 3.15 * sin(a), 2.1 + 3.6 * cos(a)
        p.lathe(0, 0, [(0.4, 0), (0.54, 0), (0.54, 0.16), (0.4, 0.16), (0.4, 0)], C, n=18, matrix=along(x, y, z, (1, 0, 0)))


@piece("vip", "viplampBlue")
def _(p):
    p.puff(1.35, 3.35, 1.35, 2.95, 4.65, 2.75, C, e=0.8)
    p.tube([(2.45, 4, 2.1), (2.75, 4, 2.9), (2.62, 4, 3.7), (2.75, 4, 4.3)], 0.34, C, n=14)
    ball(p, 2.78, 4, 4.45, 0.4, nu=14, nv=10)


@piece("vip", "viplampGreen")
def _(p):
    # one long feather for each light
    for i, a in FAN:
        d = Vector((0, sin(a), cos(a)))
        side = Vector((0, cos(a), -sin(a)))
        base, tip = Vector((0, 4, 2.1)), Vector((0, 4 + 3.2 * sin(a), 2.1 + 3.65 * cos(a)))
        pts = [base - side * 0.16, base + side * 0.16, base + d * 2.2 + side * 0.5, tip + side * 0.62, tip + d * 0.62 + side * 0.3, tip + d * 0.62 - side * 0.3, tip - side * 0.62, base + d * 2.2 - side * 0.5]
        slab(p, [(v.y, v.z) for v in pts], 1.0 + 0.05 * (i % 2), 1.2 + 0.05 * (i % 2))


@piece("vip", "viplampGlow")
def _(p):
    for i, a in FAN:
        p.lathe(0, 0, [(0, 0), (0.41, 0), (0.41, 0.1), (0.2, 0.2), (0, 0.22)], C, n=18, matrix=along(1.2, 4 + 3.15 * sin(a), 2.1 + 3.6 * cos(a), (1, 0, 0)))


@piece("vip", "viplampEye")
def _(p):
    for y in (3.66, 4.34):
        ball(p, 2.95, y, 4.52, 0.08, nu=8, nv=6)
    for i, a in FAN:
        p.lathe(0, 0, [(0, 0), (0.17, 0), (0.17, 0.06), (0, 0.08)], C, n=14, matrix=along(1.4, 4 + 3.15 * sin(a), 2.1 + 3.6 * cos(a), (1, 0, 0)))


# ---- Golden Swan Table: two swans carry the glass

@piece("vip", "viptableGold")
def _(p):
    for s, y in ((-1, 2.3), (1, 5.7)):
        p.puff(1.0, y - 1.15, 0.25, 3.0, y + 1.15, 1.35, C, e=0.7)
        # the neck stands up at the end of the table and bends over
        pts = [(2, y + s * 0.7, 0.9), (2, y + s * 1.2, 1.2), (2, y + s * 1.42, 1.9), (2, y + s * 1.12, 2.7), (2, y + s * 1.0, 3.4), (2, y + s * 1.2, 3.95), (2, y + s * 1.48, 3.95)]
        p.tube(pts, 0.23, C, n=12)
        ball(p, 2, y + s * 1.45, 3.95, 0.32, nu=12, nv=9)
        # wings, lifted to hold the table
        for w in (-1, 1):
            p.puff(2 + w * 0.95 - 0.16, y - 0.95, 0.7, 2 + w * 0.95 + 0.16, y + 0.7, 2.1, C, e=0.6)
            for k in range(3):
                p.lathe(2 + w * 0.95, y - s * (0.55 - 0.45 * k), [(0, 1.7), (0.24, 1.75), (0.1, 2.32), (0, 2.36)], C, n=10)
    p.box(1.5, 2.0, 0, 2.5, 6.0, 0.3, C, bevel=0.1)
    for y0, y1 in ((1.75, 1.95), (6.05, 6.25)):
        p.box(0.6, y0, 2.36, 3.4, y1, 2.62, C, bevel=0.06)
    for x0, x1 in ((0.5, 0.7), (3.3, 3.5)):
        p.box(x0, 1.75, 2.36, x1, 6.25, 2.62, C, bevel=0.06)


@piece("vip", "viptableGlass")
def _(p):
    p.box(0.66, 1.9, 2.42, 3.34, 6.1, 2.6, C, bevel=0.03)


@piece("vip", "viptableRed")
def _(p):
    for s, y in ((-1, 2.3), (1, 5.7)):
        p.lathe(0, 0, [(0, 0), (0.14, 0), (0, 0.36)], C, n=8, matrix=along(2, y + s * 1.72, 3.92, (0, s, -0.25)))
    for y, x in ((3.65, 2.0), (4.15, 1.75), (4.2, 2.3)):
        ball(p, x, y, 2.98, 0.3, nu=12, nv=9)


@piece("vip", "viptableWhite")
def _(p):
    p.lathe(2, 3.95, [(0, 2.6), (0.4, 2.6), (0.3, 2.68), (0.8, 2.8), (0.84, 2.86), (0.3, 2.78), (0, 2.76)], C, n=24)


# ---- Chocolate Fountain

@piece("vip", "vipfountGold")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.25, 0), (1.25, 0.18), (0.55, 0.4), (0.3, 0.9), (0.3, 1.5), (0.6, 1.9), (1.6, 2.15), (1.72, 2.5), (1.6, 2.5), (1.45, 2.28), (0, 2.25)], C, n=32)
    p.lathe(2, 2, [(0, 2.3), (0.22, 2.3), (0.2, 3.5), (1.0, 3.62), (1.08, 3.85), (1.0, 3.85), (0.2, 3.75), (0.16, 4.7), (0.6, 4.8), (0.66, 4.98), (0.6, 4.98), (0.12, 4.95), (0.1, 5.5), (0, 5.5)], C, n=28)
    ball(p, 2, 2, 5.75, 0.26, nu=12, nv=9)


@piece("vip", "vipfountChoc")
def _(p):
    def sheet(r, top, low, waves, n=48):
        # the chocolate falls in soft folds
        for k in range(waves):
            a = 2 * pi * k / waves
            x, y = 2 + r * cos(a), 2 + r * sin(a)
            p.tube([(2 + (r - 0.22) * cos(a), 2 + (r - 0.22) * sin(a), top + 0.06), (x, y, top - 0.05), (x, y, low)], 2 * pi * r / waves * 0.62, C, n=8)
    p.lathe(2, 2, [(0, 2.36), (1.5, 2.36), (1.5, 2.44), (0, 2.46)], C, n=32)
    p.lathe(2, 2, [(0, 3.7), (1.06, 3.78), (1.06, 3.9), (0, 3.95)], C, n=28)
    p.lathe(2, 2, [(0, 4.85), (0.64, 4.92), (0.64, 5.04), (0, 5.12)], C, n=24)
    sheet(1.1, 3.85, 2.4, 14)
    sheet(0.67, 4.98, 3.85, 9)
    p.lathe(2, 2, [(0, 5.3), (0.3, 5.36), (0.24, 5.5), (0, 5.52)], C, n=16)


@piece("vip", "vipfountBerry")
def _(p):
    for k in range(9):
        a = 2 * pi * k / 9 + 0.2
        p.lathe(2 + 1.62 * cos(a), 2 + 1.62 * sin(a), [(0, 2.42), (0.1, 2.48), (0.22, 2.75), (0.16, 2.9), (0, 2.92)], C, n=10)


@piece("vip", "vipfountLeaf")
def _(p):
    for k in range(9):
        a = 2 * pi * k / 9 + 0.2
        x, y = 2 + 1.62 * cos(a), 2 + 1.62 * sin(a)
        p.lathe(x, y, [(0, 2.88), (0.19, 2.9), (0.05, 3.0), (0, 3.08)], C, n=6)


# ---- Crown Display: the hotel's own crown, under glass

@piece("vip", "vipcrownWood")
def _(p):
    p.box(0.55, 0.55, 0, 3.45, 3.45, 0.4, C, bevel=0.1)
    p.box(0.8, 0.8, 0.35, 3.2, 3.2, 2.6, C, bevel=0.1)
    p.box(0.55, 0.55, 2.5, 3.45, 3.45, 2.85, C, bevel=0.1)


@piece("vip", "vipcrownCushion")
def _(p):
    p.puff(0.95, 0.95, 2.8, 3.05, 3.05, 3.55, C, e=0.5)


@piece("vip", "vipcrownGold")
def _(p):
    crown(p, 2, 2, 3.45, 0.72, 1.35)
    ring(p, 2, 2, 2.9, 1.36, 0.07, n=32)
    ball(p, 2, 2, 5.86, 0.16, nu=10, nv=8)
    for x, y in ((0.98, 0.98), (0.98, 3.02), (3.02, 0.98), (3.02, 3.02)):
        ball(p, x, y, 3.14, 0.11, nu=8, nv=6)
    slab(p, crest(2, 1.2, 0.62, 0.95), 3.16, 3.3)


@piece("vip", "vipcrownGem")
def _(p):
    for k, x, y, z in crown_tips(2, 2, 3.45, 0.72, 1.35):
        ball(p, x, y, z, 0.11 if k % 2 else 0.14, nu=8, nv=6)
    for k in range(8):
        a = 2 * pi * (k + 0.5) / 8
        ball(p, 2 + 0.84 * cos(a), 2 + 0.84 * sin(a), 3.62, 0.1, nu=8, nv=6)


@piece("vip", "vipcrownGlass")
def _(p):
    prof = [(1.34, 2.88), (1.34, 4.5)] + [(1.34 * cos(a), 4.5 + 1.3 * sin(a)) for a in [pi / 2 * k / 8 for k in range(1, 9)]]
    p.lathe(2, 2, [(1.34, 2.88)] + prof[1:-1] + [(0, 5.8)], C, n=32)


# ---- the velvet rope of the corner (the hotel's own, not for rooms)

@piece("vip", "vipropeGold")
def _(p):
    for y in (0.5, 7.5):
        p.lathe(2, y, [(0, 0), (0.75, 0), (0.75, 0.15), (0.3, 0.35), (0.16, 0.6), (0.16, 3.6), (0.3, 3.7), (0.3, 3.95), (0.14, 4.05), (0, 4.05)], C, n=20)
        ball(p, 2, y, 4.25, 0.3, nu=12, nv=9)


@piece("vip", "vipropeRope")
def _(p):
    pts = [(2, 0.6 + 6.8 * k / 20, 3.75 - 1.25 * sin(pi * k / 20)) for k in range(21)]
    p.tube(pts, 0.2, C, n=10)
