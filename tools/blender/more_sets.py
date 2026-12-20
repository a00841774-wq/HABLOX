# The big furniture round: more sets, one after the other.
# Same rules as style_sets.py (plain-colour parts, 1 unit = 1 stud, a piece
# faces +X with its back at x = 0); the game paints the parts.
#
# How to use: exec it with HERE set to this folder and call run("terrace").

import math
import os
import random

import bmesh
import bpy
from mathutils import Matrix, Vector

HERE = globals().get("HERE") or os.path.dirname(os.path.abspath(__file__))
SPACE = {"__name__": "space_set", "HERE": HERE}
with open(os.path.join(HERE, "space_set.py")) as _f:
    exec(compile(_f.read(), "space_set.py", "exec"), SPACE)

C, piece, ball, cushion, slab, ring, run, words, along, spun, flat_disc = (
    SPACE[k] for k in ("C", "piece", "ball", "cushion", "slab", "ring", "run", "words", "along", "spun", "flat_disc"))
pi, sin, cos = math.pi, math.sin, math.cos


# ------------------------------------------------------------------ helpers

def leaf(p, at, direction, length, width, bend=0.25):
    """A pointed leaf, folded along the middle, from `at` towards `direction`."""
    d = Vector(direction).normalized()
    side = d.cross(Vector((0, 0, 1)))
    side = side.normalized() if side.length > 0.01 else Vector((0, 1, 0))
    up = side.cross(d)
    at = Vector(at)
    b = bmesh.new()
    rows = []
    for t, w in ((0.0, 0.12), (0.3, 0.9), (0.6, 1.0), (0.85, 0.55), (1.0, 0.04)):
        mid = at + d * length * t - Vector((0, 0, 1)) * bend * length * t * t
        rows.append([b.verts.new(mid + side * width * w / 2 + up * width * 0.18 * w), b.verts.new(mid), b.verts.new(mid - side * width * w / 2 + up * width * 0.18 * w)])
    for r0, r1 in zip(rows, rows[1:]):
        for i in range(2):
            b.faces.new((r0[i], r0[i + 1], r1[i + 1], r1[i]))
    p._take(b, C)


def posts(p, spots, z0, z1, w=0.22, bevel=0.05):
    for x, y in spots:
        p.box(x - w / 2, y - w / 2, z0, x + w / 2, y + w / 2, z1, C, bevel=bevel)


# =========================================================== ROOFTOP TERRACE
# Outdoor lounge: pale teak slats, thick weatherproof cushions, lantern light.

def teak_seat(p, y0, y1, back=True):
    """A slatted frame that stands on two sledge legs."""
    for y in (y0, y1 - 0.32):
        p.box(0.35, y, 0.0, 3.7, y + 0.32, 0.28, C, bevel=0.06)
        p.box(0.35, y, 0.0, 0.7, y + 0.32, 3.0, C, bevel=0.06)
        p.box(3.35, y, 0.0, 3.7, y + 0.32, 3.0, C, bevel=0.06)
        p.box(0.3, y - 0.06, 2.9, 3.78, y + 0.38, 3.12, C, bevel=0.07)
    for k in range(5):  # the seat slats
        x = 0.75 + k * 0.56
        p.box(x, y0 + 0.2, 1.25, x + 0.42, y1 - 0.2, 1.45, C, bevel=0.04)
    if back:
        for z in (1.9, 2.5, 3.1, 3.7):
            p.box(0.4, y0 + 0.2, z, 0.58, y1 - 0.2, z + 0.4, C, bevel=0.05)
        for y in (y0 + 0.02, y1 - 0.3):
            p.box(0.36, y, 2.9, 0.62, y + 0.28, 4.15, C, bevel=0.05)


@piece("terrace", "terraceSofaWood")
def _(p):
    teak_seat(p, 0.3, 7.7)


@piece("terrace", "terraceSofaFabric")
def _(p):
    for y0 in (0.72, 4.04):
        cushion(p, 0.85, y0, 1.42, 3.72, y0 + 3.24, 2.4, soft=0.35)
        cushion(p, 0.55, y0 + 0.05, 2.2, 1.3, y0 + 3.19, 4.6, soft=0.4, rot=("Y", -9))


@piece("terrace", "terraceSofaPillow")
def _(p):
    cushion(p, 1.2, 0.9, 2.35, 1.85, 2.3, 3.7, soft=0.55, rot=(("Y", -20), ("Z", 12)))
    cushion(p, 1.2, 5.75, 2.35, 1.85, 7.15, 3.7, soft=0.55, rot=(("Y", -20), ("Z", -12)))


@piece("terrace", "terraceSofaThrow")
def _(p):
    # a blanket hung over the back, with a fringe
    p.puff(0.36, 3.45, 2.6, 0.62, 4.75, 4.78, C, e=0.25)
    p.puff(0.42, 3.45, 4.5, 1.42, 4.75, 4.86, C, e=0.3)
    p.puff(1.2, 3.45, 2.9, 1.5, 4.75, 4.75, C, e=0.25, rot=("Y", -9))


@piece("terrace", "terraceArmchairWood")
def _(p):
    teak_seat(p, 0.3, 3.7)


@piece("terrace", "terraceArmchairFabric")
def _(p):
    cushion(p, 0.85, 0.7, 1.42, 3.72, 3.3, 2.4, soft=0.35)
    cushion(p, 0.55, 0.75, 2.2, 1.3, 3.25, 4.6, soft=0.4, rot=("Y", -9))


@piece("terrace", "terraceArmchairPillow")
def _(p):
    cushion(p, 1.2, 1.3, 2.35, 1.85, 2.7, 3.7, soft=0.55, rot=(("Y", -20), ("Z", 6)))


# ---- a low table with candles

@piece("terrace", "terraceCoffeeWood")
def _(p):
    for k in range(6):
        y = 0.42 + k * 0.54
        p.box(0.4, y, 1.6, 3.6, y + 0.46, 1.85, C, bevel=0.05)
    for x in (0.6, 3.1):
        p.box(x, 0.45, 1.35, x + 0.3, 3.6, 1.6, C, bevel=0.04)
    posts(p, [(0.75, 0.7), (3.25, 0.7), (0.75, 3.3), (3.25, 3.3)], 0, 1.5, w=0.3)


@piece("terrace", "terraceCoffeeTray")
def _(p):
    p.lathe(2.0, 2.0, [(0, 1.85), (0.85, 1.85), (0.95, 2.05), (0.88, 2.05), (0.8, 1.94), (0, 1.94)], C, n=24)


@piece("terrace", "terraceCoffeeCandles")
def _(p):
    for x, y, r, h in ((1.75, 1.8, 0.2, 0.6), (2.3, 1.75, 0.17, 0.4), (2.05, 2.35, 0.22, 0.8)):
        p.lathe(x, y, [(0, 1.94), (r, 1.94), (r, 1.94 + h), (r * 0.6, 1.9 + h), (0, 1.88 + h)], C, n=14)


@piece("terrace", "terraceCoffeeFlames")
def _(p):
    for x, y, h in ((1.75, 1.8, 0.6), (2.3, 1.75, 0.4), (2.05, 2.35, 0.8)):
        p.puff(x - 0.07, y - 0.07, 1.9 + h, x + 0.07, y + 0.07, 2.2 + h, C, e=0.9, nu=10, nv=8)


# ---- bistro table and chair, folding, in painted metal

@piece("terrace", "terraceTableMetal")
def _(p):
    for s in (-1, 1):
        p.tube([(2 + s * 1.05, 1.1, 0.06), (2 - s * 0.55, 1.1, 3.9)], 0.08, C, n=8)
        p.tube([(2 + s * 1.05, 2.9, 0.06), (2 - s * 0.55, 2.9, 3.9)], 0.08, C, n=8)
        p.tube([(2 + s * 1.05, 1.1, 0.06), (2 + s * 1.05, 2.9, 0.06)], 0.07, C, n=8)
    p.lathe(2.0, 2.0, [(0, 3.9), (1.62, 3.9), (1.7, 3.95), (1.7, 4.1), (1.62, 4.16), (0, 4.16)], C, n=32)


@piece("terrace", "terraceTableGlass")
def _(p):
    # a lantern jar in the middle
    p.lathe(2.0, 2.0, [(0, 4.16), (0.3, 4.16), (0.34, 4.3), (0.34, 4.75), (0.24, 4.9), (0, 4.9)], C, n=16)


@piece("terrace", "terraceTableGlow")
def _(p):
    p.puff(1.88, 1.88, 4.28, 2.12, 2.12, 4.7, C, e=0.9, nu=12, nv=8)


@piece("terrace", "terraceChairMetal")
def _(p):
    for y in (1.0, 3.0):
        p.tube([(3.1, y, 0.06), (0.95, y, 2.6), (0.75, y, 4.9)], 0.08, C, n=8)
        p.tube([(0.95, y, 0.06), (2.95, y, 2.3)], 0.08, C, n=8)
    for x, z in ((3.1, 0.06), (0.95, 0.06)):
        p.tube([(x, 1.0, z), (x, 3.0, z)], 0.07, C, n=8)


@piece("terrace", "terraceChairSlats")
def _(p):
    for k in range(5):
        x = 1.0 + k * 0.42
        p.box(x, 0.85, 2.3, x + 0.34, 3.15, 2.48, C, bevel=0.05)
    for z in (3.5, 4.1, 4.65):
        p.box(0.72, 0.85, z, 0.9, 3.15, z + 0.42, C, bevel=0.05, rot=("Y", -6))


# ---- parasol

@piece("terrace", "terraceParasolPole")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0), (1.05, 0), (1.1, 0.12), (1.0, 0.4), (0.25, 0.5), (0.25, 0.9), (0, 0.9)], C, n=24)
    p.tube([(2.0, 2.0, 0.5), (2.0, 2.0, 9.0)], 0.11, C, n=10)
    ball(p, 2.0, 2.0, 9.12, 0.2, nu=12, nv=8)
    for k in range(8):
        a = 2 * pi * k / 8
        p.tube([(2.0, 2.0, 6.7), (2 + 1.75 * cos(a), 2 + 1.75 * sin(a), 7.75)], 0.035, C, n=5)


def parasol(p, odd):
    n, R = 8, 3.1
    for k in range(n):
        if k % 2 != odd:
            continue
        a0, a1 = 2 * pi * k / n, 2 * pi * (k + 1) / n
        b = bmesh.new()
        rows = []
        for r, z in ((0.12, 9.0), (R * 0.5, 8.25), (R, 7.2), (R + 0.02, 6.8)):
            row = []
            for j in range(5):
                a = a0 + (a1 - a0) * j / 4
                sag = 0.14 * sin(pi * j / 4) * r / R  # the cloth dips between the ribs
                rr = r * (1 - 0.03 * sin(pi * j / 4))
                row.append(b.verts.new((2 + rr * cos(a), 2 + rr * sin(a), z - sag)))
            rows.append(row)
        for r0, r1 in zip(rows, rows[1:]):
            for j in range(4):
                b.faces.new((r0[j], r0[j + 1], r1[j + 1], r1[j]))
        p._take(b, C)


@piece("terrace", "terraceParasolA")
def _(p):
    parasol(p, 0)


@piece("terrace", "terraceParasolB")
def _(p):
    parasol(p, 1)


# ---- three lanterns

LANTERNS = ((1.45, 1.3, 1.05, 2.7), (2.75, 1.75, 0.85, 1.9), (1.75, 2.85, 0.75, 1.4))


@piece("terrace", "terraceLanternFrame")
def _(p):
    for x, y, w, h in LANTERNS:
        e = w / 2
        p.box(x - e, y - e, 0, x + e, y + e, 0.14, C, bevel=0.04)
        p.box(x - e, y - e, h, x + e, y + e, h + 0.14, C, bevel=0.04)
        posts(p, [(x + sx * (e - 0.06), y + sy * (e - 0.06)) for sx in (-1, 1) for sy in (-1, 1)], 0.1, h + 0.05, w=0.11, bevel=0.02)
        p.lathe(x, y, [(e * 0.95, h + 0.12), (e * 0.5, h + 0.42), (0.14, h + 0.5), (0, h + 0.5)], C, n=4)
        pts = [(x, y + 0.24 * cos(a), h + 0.5 + 0.34 * sin(a)) for a in [pi * k / 8 for k in range(9)]]
        p.tube(pts, 0.035, C, n=6)


@piece("terrace", "terraceLanternCandle")
def _(p):
    for x, y, w, h in LANTERNS:
        p.lathe(x, y, [(0, 0.14), (w * 0.24, 0.14), (w * 0.24, h * 0.45), (0, h * 0.45)], C, n=14)


@piece("terrace", "terraceLanternFlame")
def _(p):
    for x, y, w, h in LANTERNS:
        p.puff(x - w * 0.13, y - w * 0.13, h * 0.43, x + w * 0.13, y + w * 0.13, h * 0.43 + w * 0.55, C, e=0.9, nu=12, nv=8)


# ---- olive tree in a square planter

@piece("terrace", "terraceTreePot")
def _(p):
    p.box(0.95, 0.95, 0.0, 3.05, 3.05, 0.2, C, bevel=0.04)
    for k in range(5):
        z = 0.22 + k * 0.4
        p.box(0.85, 0.85, z, 3.15, 3.15, z + 0.35, C, bevel=0.06)


@piece("terrace", "terraceTreeSoil")
def _(p):
    p.box(1.05, 1.05, 1.9, 2.95, 2.95, 2.28, C, bevel=0.08)


@piece("terrace", "terraceTreeTrunk")
def _(p):
    p.tube([(2.0, 2.0, 2.1), (1.85, 2.1, 3.2), (2.1, 2.0, 4.4), (2.0, 1.9, 5.4)], 0.17, C, n=8)
    p.tube([(2.05, 2.0, 4.1), (2.6, 2.4, 5.2)], 0.1, C, n=7)
    p.tube([(1.95, 2.05, 3.9), (1.35, 1.6, 5.0)], 0.1, C, n=7)


@piece("terrace", "terraceTreeLeaf")
def _(p):
    rnd = random.Random(4)
    for x, y, z, r in ((2.0, 1.9, 6.1, 1.05), (2.75, 2.5, 5.6, 0.85), (1.25, 1.55, 5.45, 0.85), (2.4, 1.2, 5.6, 0.75), (1.5, 2.7, 5.75, 0.8)):
        p.puff(x - r * 0.5, y - r * 0.5, z - r * 0.42, x + r * 0.5, y + r * 0.5, z + r * 0.42, C, e=0.95, nu=10, nv=6)
        for k in range(34):
            a, e = rnd.uniform(0, 2 * pi), rnd.uniform(-0.5, 1.2)
            d = (cos(a) * cos(e), sin(a) * cos(e), sin(e))
            leaf(p, (x + d[0] * r * 0.55, y + d[1] * r * 0.45, z + d[2] * r * 0.38), d, 0.8, 0.42, bend=0.2)


# ---- a lattice screen with a climbing vine (one tile wide, two long)

@piece("terrace", "terraceScreenWood")
def _(p):
    posts(p, [(2.0, 0.3), (2.0, 7.7)], 0, 7.4, w=0.34)
    for z in (0.5, 6.9):
        p.box(1.86, 0.3, z, 2.14, 7.7, z + 0.3, C, bevel=0.05)
    for y in (0.3, 7.7):
        p.box(1.3, y - 0.2, 0, 2.7, y + 0.2, 0.22, C, bevel=0.06)
        ball(p, 2.0, y, 7.52, 0.22, nu=12, nv=8)
    z0, z1, y0, y1 = 0.75, 6.95, 0.45, 7.55
    step = 1.02
    for s in (1, -1):
        k = -7
        while k < 15:
            # a slat at 45 degrees, cut to the frame
            base = k * step
            lo = max(y0, (base if s > 0 else base - (z1 - z0)))
            hi = min(y1, (base + (z1 - z0) if s > 0 else base))
            if hi - lo > 0.3:
                zlo = z0 + (lo - base if s > 0 else base - lo)
                zhi = z0 + (hi - base if s > 0 else base - hi)
                p.tube([(2.0 + 0.04 * s, lo, zlo), (2.0 + 0.04 * s, hi, zhi)], 0.065, C, n=4)
            k += 1


VINE = [(0.7, 0.4), (1.1, 1.8), (0.8, 3.1), (1.7, 4.2), (2.7, 5.3), (4.1, 6.3), (5.4, 6.5), (6.6, 6.2)]


@piece("terrace", "terraceScreenVine")
def _(p):
    rnd = random.Random(9)
    p.tube([(2.18, y, z) for y, z in VINE], 0.06, C, n=6)
    for (y0, z0), (y1, z1) in zip(VINE, VINE[1:]):
        for k in range(6):
            t = (k + 0.5) / 6
            a = rnd.uniform(0, 2 * pi)
            for side in (1, -1):
                leaf(p, (2.0 + side * 0.16, y0 + (y1 - y0) * t, z0 + (z1 - z0) * t), (side * 0.7, cos(a), sin(a) * 0.8), 0.72, 0.5, bend=0.2)


@piece("terrace", "terraceScreenFlower")
def _(p):
    rnd = random.Random(3)
    for (y0, z0), (y1, z1) in zip(VINE, VINE[1:]):
        for t in (0.3, 0.75):
            y, z = y0 + (y1 - y0) * t + rnd.uniform(-0.35, 0.35), z0 + (z1 - z0) * t + rnd.uniform(-0.3, 0.3)
            for side in (1, -1):
                for k in range(3):
                    a = 2 * pi * k / 3
                    ball(p, 2.0 + side * 0.5, y + 0.14 * cos(a), z + 0.14 * sin(a), 0.16, nu=6, nv=4)


# ---- striped outdoor rug

@piece("terrace", "terraceRugBase")
def _(p):
    p.box(0.3, 0.3, 0.0, 7.7, 7.7, 0.12, C, bevel=0.03)


@piece("terrace", "terraceRugStripes")
def _(p):
    for k in range(6):
        y = 0.75 + k * 1.2
        p.box(0.3, y, 0.1, 7.7, y + 0.5, 0.15, C, bevel=0.0)
    for k in range(24):  # the fringe
        y = 0.4 + k * 0.307
        for x in (0.02, 7.7):
            p.box(x, y, 0.0, x + 0.28, y + 0.12, 0.06, C, bevel=0.0)


# ---- woven pouf

@piece("terrace", "terracePoufWeave")
def _(p):
    prof = [(0, 0)]
    for k in range(9):
        z = 0.1 + k * 0.23
        r = 1.2 + 0.32 * sin(pi * (k + 0.6) / 9.2)
        prof += [(r - 0.06, z), (r + 0.04, z + 0.06), (r + 0.04, z + 0.16), (r - 0.06, z + 0.21)]
    prof += [(1.0, 2.2), (0, 2.2)]
    p.lathe(2.0, 2.0, prof, C, n=26)


@piece("terrace", "terracePoufCushion")
def _(p):
    p.puff(0.78, 0.78, 2.05, 3.22, 3.22, 2.65, C, e=0.75, nu=28, nv=10)


# ---- hammock on a stand (two tiles long)

@piece("terrace", "terraceHammockStand")
def _(p):
    pts = []
    for k in range(17):  # a long bow of bent wood
        t = k / 16
        y = 0.25 + 7.5 * t
        pts.append((2.0, y, 0.35 + 3.7 * abs(2 * t - 1) ** 2.3))
    p.tube(pts, 0.17, C, n=10)
    for y in (3.1, 4.9):
        p.tube([(0.7, y, 0.18), (3.3, y, 0.18)], 0.18, C, n=8)


@piece("terrace", "terraceHammockRope")
def _(p):
    for s, y, yb in ((-1, 0.4, 1.5), (1, 7.6, 6.5)):
        for k in range(7):
            x = 0.95 + k * 0.35
            p.tube([(2.0, y, 3.85), (x, yb, 2.75 + 0.1 * abs(k - 3))], 0.025, C, n=4)
        p.tube([(0.8, yb, 2.9), (3.2, yb, 2.9)], 0.08, C, n=8)


def hammock(p, lanes):
    nx, ny = 12, 14
    for lane in lanes:
        b = bmesh.new()
        grid = {}
        for i in (lane, lane + 1):
            for j in range(ny + 1):
                u, t = i / nx, j / ny
                x = 0.85 + 2.3 * u
                y = 1.5 + 5.0 * t
                z = 2.85 - 1.05 * sin(pi * t) - 0.45 * sin(pi * u) * sin(pi * t)
                for k, dz in enumerate((0.05, -0.05)):
                    grid[i, j, k] = b.verts.new((x, y, z + dz))
        i, n = lane, lane + 1
        for j in range(ny):
            b.faces.new((grid[i, j, 0], grid[n, j, 0], grid[n, j + 1, 0], grid[i, j + 1, 0]))
            b.faces.new((grid[i, j, 1], grid[i, j + 1, 1], grid[n, j + 1, 1], grid[n, j, 1]))
            b.faces.new((grid[i, j, 0], grid[i, j + 1, 0], grid[i, j + 1, 1], grid[i, j, 1]))
            b.faces.new((grid[n, j, 0], grid[n, j, 1], grid[n, j + 1, 1], grid[n, j + 1, 0]))
        p._take(b, C)


@piece("terrace", "terraceHammockClothA")
def _(p):
    hammock(p, [k for k in range(12) if k % 4 < 2])


@piece("terrace", "terraceHammockClothB")
def _(p):
    hammock(p, [k for k in range(12) if k % 4 >= 2])
