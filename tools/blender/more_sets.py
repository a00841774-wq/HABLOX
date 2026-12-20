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


# ============================================================== ARCHITECTURE
# Pieces that shape a room: columns, arches you walk through, half walls,
# tall windows, a fireplace, a winding stair and low stages.

def arc_band(p, x0, x1, cy, cz, r0, r1, a0=0.0, a1=pi, n=20, gap=0.0):
    """A curved band in the (y, z) plane, from angle a0 to a1."""
    b = bmesh.new()
    rows = []
    for k in range(n + 1):
        a = a0 + gap + (a1 - a0 - 2 * gap) * k / n
        rows.append([b.verts.new((x, cy + r * cos(a), cz + r * sin(a))) for x, r in ((x0, r0), (x1, r0), (x1, r1), (x0, r1))])
    for q0, q1 in zip(rows, rows[1:]):
        for i in range(4):
            j = (i + 1) % 4
            b.faces.new((q0[i], q0[j], q1[j], q1[i]))
    b.faces.new(rows[0][::-1])
    b.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C)
    for f in list(p.bm.faces)[-(4 * n + 2):]:
        f.smooth = False


def arched(y0, y1, z0, spring, n=14):
    """The outline of a window with a round top."""
    cy, r = (y0 + y1) / 2, (y1 - y0) / 2
    return [(y1, z0)] + [(cy + r * cos(pi * k / n), spring + r * sin(pi * k / n)) for k in range(n + 1)] + [(y0, z0)]


def fluted(p, cx, cy, z0, z1, r, flutes=12, top=0.88):
    b = bmesh.new()
    n, rows = flutes * 4, []
    for t in (0.0, 0.35, 0.7, 1.0):
        rr = r * (1 - (1 - top) * t * t)
        rows.append([b.verts.new((cx + rr * (1 - (0.1 if k % 4 in (1, 2) else 0)) * cos(2 * pi * k / n), cy + rr * (1 - (0.1 if k % 4 in (1, 2) else 0)) * sin(2 * pi * k / n), z0 + (z1 - z0) * t)) for k in range(n)])
    for q0, q1 in zip(rows, rows[1:]):
        for k in range(n):
            j = (k + 1) % n
            b.faces.new((q0[k], q0[j], q1[j], q1[k]))
    b.faces.new(rows[-1])
    p._take(b, C)
    for f in list(p.bm.faces)[-(3 * n + 1):]:
        f.smooth = False


def column_foot(p, cx, cy, r):
    e = r * 1.42
    p.box(cx - e, cy - e, 0, cx + e, cy + e, 0.35, C, bevel=0.05)
    p.lathe(cx, cy, [(0, 0.35), (r * 1.3, 0.35), (r * 1.36, 0.5), (r * 1.3, 0.66), (r * 1.08, 0.74), (r * 1.14, 0.9), (r, 1.0), (0, 1.0)], C, n=24)


def column_head(p, cx, cy, r, z):
    p.lathe(cx, cy, [(0, z), (r * 0.9, z), (r * 1.02, z + 0.12), (r * 0.95, z + 0.24), (r * 1.3, z + 0.6), (0, z + 0.6)], C, n=24)
    for s in (-1, 1):  # two scrolls on each side
        for t in (-1, 1):
            spun(p, (cx + s * r * 1.1 - 0.16, cy + t * r * 1.1, z + 0.5), (1, 0, 0), [(0, 0), (r * 0.36, 0), (r * 0.36, 0.32), (0, 0.32)], n=14)
    e = r * 1.45
    p.box(cx - e, cy - e, z + 0.66, cx + e, cy + e, z + 0.95, C, bevel=0.05)


# ---- marble column

@piece("arch", "archcolumnShaft")
def _(p):
    fluted(p, 2.0, 2.0, 0.95, 8.1, 0.95)


@piece("arch", "archcolumnTrim")
def _(p):
    column_foot(p, 2.0, 2.0, 0.95)
    column_head(p, 2.0, 2.0, 0.95, 8.05)


# ---- broken column with ivy and a lost piece on the floor

@piece("arch", "archruinStone")
def _(p):
    column_foot(p, 1.7, 1.8, 0.85)
    fluted(p, 1.7, 1.8, 0.95, 4.0, 0.85, top=0.95)
    for x, y, z, r in ((1.35, 1.6, 4.1, 0.42), (2.0, 2.1, 4.05, 0.36), (1.75, 1.35, 4.0, 0.3)):  # the broken edge
        p.box(x - r, y - r, z - 0.5, x + r, y + r, z + 0.3, C, bevel=0.1, rot=("Y", 18))
    p.box(2.7, 2.85, 0.0, 3.55, 3.6, 0.6, C, bevel=0.12, rot=("Z", 24))
    p.box(3.0, 1.0, 0.0, 3.5, 1.45, 0.36, C, bevel=0.1, rot=("Z", -18))


@piece("arch", "archruinIvy")
def _(p):
    rnd = random.Random(12)
    for k in range(46):
        t = k / 45
        a = 0.4 + t * 5.2
        r = 0.92
        at = (1.7 + r * cos(a), 1.8 + r * sin(a), 0.9 + 3.3 * t)
        leaf(p, at, (cos(a) + rnd.uniform(-0.6, 0.6), sin(a) + rnd.uniform(-0.6, 0.6), rnd.uniform(-0.3, 0.7)), 0.62, 0.46, bend=0.25)


# ---- a round white archway (two tiles wide, you walk through it)

@piece("arch", "archwayWall")
def _(p):
    # the wall around the opening: two sides and a top cut to the arch
    for y0, y1 in ((0.15, 1.0), (7.0, 7.85)):
        p.box(1.45, y0, 0.0, 2.55, y1, 5.4, C, bevel=0.04)
    n = 18
    pts = [(7.85, 5.35)] + [(7.85, 9.3), (0.15, 9.3), (0.15, 5.35)] + [(4 - 3 * cos(pi * k / n), 5.35 + 3 * sin(pi * k / n)) for k in range(n + 1)]
    slab(p, pts, 1.45, 2.55)


@piece("arch", "archwayTrim")
def _(p):
    for s0, s1 in ((1.28, 1.5), (2.5, 2.72)):
        arc_band(p, s0, s1, 4.0, 5.35, 2.95, 3.4)
        for y0, y1 in ((0.6, 1.05), (6.95, 7.4)):
            p.box(s0, y0, 0.0, s1, y1, 5.4, C, bevel=0.03)
        p.box(s0 - 0.04, 3.7, 8.05, s1 + 0.04, 4.3, 9.05, C, bevel=0.06)
    for y0, y1 in ((0.0, 1.12), (6.88, 8.0)):
        p.box(1.2, y0, 0.0, 2.8, y1, 0.55, C, bevel=0.06)
    p.box(1.15, 0.0, 9.2, 2.85, 8.0, 9.5, C, bevel=0.08)
    p.box(1.3, 0.08, 9.0, 2.7, 7.92, 9.25, C, bevel=0.06)


# ---- a brick archway with lanterns

@piece("arch", "archbrickMortar")
def _(p):
    for y0, y1 in ((0.2, 1.0), (7.0, 7.8)):
        p.box(1.35, y0, 0.0, 2.65, y1, 5.2, C, bevel=0.02)
    arc_band(p, 1.35, 2.65, 4.0, 5.1, 3.02, 3.75, n=24)


@piece("arch", "archbrickBricks")
def _(p):
    for y0, y1 in ((0.12, 1.08), (6.92, 7.88)):
        for k in range(10):
            z = 0.06 + k * 0.52
            if k % 2:
                p.box(1.25, y0, z, 2.75, y1, z + 0.44, C, bevel=0.05, seg=1)
            else:
                p.box(1.25, y0, z, 1.96, y1, z + 0.44, C, bevel=0.05, seg=1)
                p.box(2.04, y0, z, 2.75, y1, z + 0.44, C, bevel=0.05, seg=1)
    for k in range(19):  # wedge stones round the top
        a0, a1 = pi * k / 19, pi * (k + 1) / 19
        arc_band(p, 1.2 if k == 9 else 1.28, 2.8 if k == 9 else 2.72, 4.0, 5.15, 2.94, 4.1 if k == 9 else 3.86, a0, a1, n=2, gap=0.012)


@piece("arch", "archbrickIron")
def _(p):
    for y in (0.6, 7.4):
        p.tube([(2.7, y, 4.6), (3.15, y, 4.75), (3.3, y, 4.55)], 0.05, C, n=6)
        p.box(3.08, y - 0.22, 4.4, 3.52, y + 0.22, 4.5, C, bevel=0.02)
        p.box(3.08, y - 0.22, 3.65, 3.52, y + 0.22, 3.75, C, bevel=0.02)
        posts(p, [(3.3 + sx * 0.19, y + sy * 0.19) for sx in (-1, 1) for sy in (-1, 1)], 3.7, 4.45, w=0.06, bevel=0.01)


@piece("arch", "archbrickGlow")
def _(p):
    for y in (0.6, 7.4):
        p.box(3.16, y - 0.14, 3.75, 3.44, y + 0.14, 4.38, C, bevel=0.05)


# ---- half wall with panels (two tiles)

@piece("arch", "archhalfWall")
def _(p):
    p.box(1.6, 0.0, 0.0, 2.4, 8.0, 3.6, C, bevel=0.02)
    for x0, x1 in ((1.48, 1.62), (2.38, 2.52)):  # raised frames
        for c in (1.4, 4.0, 6.6):
            y0, y1, z0, z1 = c - 1.02, c + 1.02, 0.95, 3.05
            p.box(x0, y0, z0, x1, y1, z0 + 0.16, C, bevel=0.03)
            p.box(x0, y0, z1 - 0.16, x1, y1, z1, C, bevel=0.03)
            p.box(x0, y0, z0, x1, y0 + 0.16, z1, C, bevel=0.03)
            p.box(x0, y1 - 0.16, z0, x1, y1, z1, C, bevel=0.03)


@piece("arch", "archhalfCap")
def _(p):
    p.box(1.2, 0.0, 3.55, 2.8, 8.0, 3.9, C, bevel=0.08)
    p.box(1.42, 0.0, 0.0, 2.58, 8.0, 0.5, C, bevel=0.05)


# ---- stone balustrade (two tiles)

@piece("arch", "archrailStone")
def _(p):
    p.box(1.5, 0.0, 0.0, 2.5, 8.0, 0.4, C, bevel=0.06)
    p.box(1.45, 0.0, 3.2, 2.55, 8.0, 3.55, C, bevel=0.09)
    for y in (0.45, 7.55):
        p.box(1.55, y - 0.45, 0.3, 2.45, y + 0.45, 3.3, C, bevel=0.05)
    for k in range(7):
        y = 1.45 + k * 0.85
        p.lathe(2.0, y, [(0, 0.4), (0.27, 0.4), (0.27, 0.55), (0.15, 0.68), (0.3, 1.25), (0.3, 1.5), (0.13, 2.3), (0.13, 2.5), (0.24, 2.65), (0.24, 3.2), (0, 3.2)], C, n=12)


@piece("arch", "archrailBalls")
def _(p):
    for y in (0.45, 7.55):
        p.lathe(2.0, y, [(0, 3.55), (0.3, 3.55), (0.18, 3.72), (0, 3.72)], C, n=16)
        ball(p, 2.0, y, 4.1, 0.42, nu=16, nv=10)


# ---- glass wall (two tiles)

@piece("arch", "archglassFrame")
def _(p):
    for y in (0.0, 2.6, 5.2, 7.78):
        p.box(1.85, y, 0.0, 2.15, y + 0.22, 8.6, C, bevel=0.03)
    for z in (0.0, 2.9, 8.4):
        p.box(1.85, 0.0, z, 2.15, 8.0, z + 0.22, C, bevel=0.03)


@piece("arch", "archglassPane")
def _(p):
    p.box(1.96, 0.2, 0.2, 2.04, 7.8, 8.4, C, bevel=0.0)


# ---- tall arched window with evening light behind it (two tiles)

@piece("arch", "archwindowWall")
def _(p):
    n = 16
    y0, y1, z0, spring = 1.3, 6.7, 1.9, 6.0
    r, cy = (y1 - y0) / 2, 4.0
    p.box(0.1, 0.0, 0.0, 1.0, 8.0, z0, C, bevel=0.02)
    p.box(0.1, 0.0, z0 - 0.05, 1.0, y0, spring, C, bevel=0.02)
    p.box(0.1, y1, z0 - 0.05, 1.0, 8.0, spring, C, bevel=0.02)
    slab(p, [(8.0, spring - 0.05), (8.0, 9.4), (0.0, 9.4), (0.0, spring - 0.05)] + [(cy - r * cos(pi * k / n), spring - 0.05 + r * sin(pi * k / n)) for k in range(n + 1)], 0.1, 1.0)


@piece("arch", "archwindowTrim")
def _(p):
    arc_band(p, 0.95, 1.18, 4.0, 6.0, 2.62, 3.05)
    for a, b in ((0.95, 1.38), (6.62, 7.05)):
        p.box(0.95, a, 1.9, 1.18, b, 6.05, C, bevel=0.03)
    p.box(0.9, 0.7, 1.55, 1.75, 7.3, 1.95, C, bevel=0.07)  # the sill
    p.box(0.95, 0.0, 0.0, 1.12, 8.0, 0.55, C, bevel=0.04)
    p.box(0.0, 0.0, 9.3, 1.3, 8.0, 9.6, C, bevel=0.07)
    # the bars
    for y in (2.65, 3.95, 5.25):
        top = 6.0 + (max(0, 2.7 ** 2 - (y + 0.05 - 4) ** 2)) ** 0.5
        p.box(0.6, y, 1.9, 0.8, y + 0.12, top, C, bevel=0.02)
    for z in (3.3, 4.7, 6.0):
        p.box(0.6, 1.3, z, 0.8, 6.7, z + 0.12, C, bevel=0.02)


@piece("arch", "archwindowSky")
def _(p):
    slab(p, arched(1.25, 6.75, 1.85, 6.0), 0.5, 0.62)


@piece("arch", "archwindowPot")
def _(p):
    for y in (2.2, 5.8):
        p.lathe(1.42, y, [(0, 1.95), (0.2, 1.95), (0.28, 2.4), (0.33, 2.4), (0.33, 2.52), (0, 2.52)], C, n=14)


@piece("arch", "archwindowLeaf")
def _(p):
    rnd = random.Random(2)
    for y in (2.2, 5.8):
        for k in range(16):
            a = rnd.uniform(0, 2 * pi)
            leaf(p, (1.42, y, 2.5), (cos(a) * 0.6, sin(a) * 0.6, rnd.uniform(0.5, 1.3)), rnd.uniform(0.6, 0.95), 0.28, bend=0.3)


# ---- stained glass, a sun over water (two tiles)

@piece("arch", "archstainStone")
def _(p):
    arc_band(p, 1.5, 2.5, 4.0, 6.0, 2.75, 3.45)
    for a, b in ((0.55, 1.25), (6.75, 7.45)):
        p.box(1.5, a, 0.0, 2.5, b, 6.05, C, bevel=0.05)
    p.box(1.3, 0.3, 0.0, 2.7, 7.7, 1.0, C, bevel=0.08)
    p.box(1.4, 3.6, 8.65, 2.6, 4.4, 9.75, C, bevel=0.1)


SUN = (4.0, 5.4)


def clipped_ray(a0, a1, r0):
    """A slice between two angles, cut by the window's outline."""
    def far(a):
        d = (cos(a), sin(a))
        t = 0.0
        while t < 9:
            y, z = SUN[0] + d[0] * t, SUN[1] + d[1] * t
            if z < 3.6 or abs(y - 4) > 2.78 or (z > 6 and (y - 4) ** 2 + (z - 6) ** 2 > 2.78 ** 2):
                break
            t += 0.03
        return (SUN[0] + d[0] * t, SUN[1] + d[1] * t)
    n = 5
    inner = [(SUN[0] + r0 * cos(a0 + (a1 - a0) * k / n), SUN[1] + r0 * sin(a0 + (a1 - a0) * k / n)) for k in range(n + 1)]
    outer = [far(a0 + (a1 - a0) * k / n) for k in range(n + 1)]
    return inner[::-1] + outer


def rays(p, odd):
    lo, hi = -0.58, pi + 0.58
    n = 13
    for k in range(n):
        if k % 2 == odd:
            g = 0.02
            slab(p, clipped_ray(lo + (hi - lo) * k / n + g, lo + (hi - lo) * (k + 1) / n - g, 1.15), 1.92, 2.08)


@piece("arch", "archstainSun")
def _(p):
    slab(p, [(SUN[0] + 1.05 * cos(2 * pi * k / 26), SUN[1] + 1.05 * sin(2 * pi * k / 26)) for k in range(26)], 1.9, 2.1)


@piece("arch", "archstainRayA")
def _(p):
    rays(p, 0)


@piece("arch", "archstainRayB")
def _(p):
    rays(p, 1)
    slab(p, arched(1.25, 6.75, 2.5, 6.0), 1.97, 2.03)  # one warm pane behind it all


def waves(p, row):
    z0 = 1.0 + row * 0.88
    n = 24
    def line(z, ph):
        return [(1.25 + 5.5 * k / n, z + 0.16 * sin(2 * pi * 2.5 * k / n + ph)) for k in range(n + 1)]
    low = [(1.25, 1.0), (6.75, 1.0)][::1] if row == 0 else None
    top = line(z0 + 0.82, row * 1.9)
    bottom = [(6.75, 1.0), (1.25, 1.0)] if row == 0 else line(z0 + 0.0, (row - 1) * 1.9)[::-1]
    slab(p, top + bottom, 1.92, 2.08)


@piece("arch", "archstainWaveA")
def _(p):
    waves(p, 0)
    waves(p, 2)


@piece("arch", "archstainWaveB")
def _(p):
    waves(p, 1)


# ---- grand fireplace (two tiles)

@piece("arch", "archfireStone")
def _(p):
    for y0, y1 in ((0.35, 2.0), (6.0, 7.65)):
        p.box(0.0, y0, 0.3, 2.2, y1, 4.6, C, bevel=0.06)
        p.box(2.1, y0 + 0.3, 0.9, 2.36, y1 - 0.3, 3.9, C, bevel=0.08)
    p.box(0.0, 0.35, 4.0, 2.2, 7.65, 4.6, C, bevel=0.06)
    p.box(0.0, 0.0, 4.55, 2.75, 8.0, 5.0, C, bevel=0.1)
    p.box(0.0, 0.1, 0.0, 3.4, 7.9, 0.32, C, bevel=0.06)
    p.box(0.0, 1.5, 4.95, 1.3, 6.5, 9.2, C, bevel=0.05)
    p.box(0.0, 1.25, 9.1, 1.6, 6.75, 9.5, C, bevel=0.08)
    ball(p, 2.25, 4.0, 4.3, 0.4, squash=0.8)


@piece("arch", "archfireDark")
def _(p):
    p.box(0.05, 1.95, 0.3, 0.35, 6.05, 4.05, C, bevel=0.0)
    for y in (2.9, 5.1):  # fire dogs
        p.tube([(2.15, y, 0.32), (2.15, y, 1.3)], 0.07, C, n=6)
        ball(p, 2.15, y, 1.4, 0.14, nu=8, nv=6)
        p.tube([(0.7, y, 0.62), (2.15, y, 0.62)], 0.06, C, n=6)


@piece("arch", "archfireLogs")
def _(p):
    for a, b in (((1.0, 2.6, 0.85), (1.0, 5.4, 0.85)), ((1.65, 2.7, 0.85), (1.65, 5.3, 0.85)), ((1.1, 3.0, 1.3), (1.6, 5.0, 1.35))):
        p.tube([a, b], 0.24, C, n=10)


@piece("arch", "archfireFlameA")
def _(p):
    for y, h, r in ((3.2, 1.5, 0.36), (4.0, 2.3, 0.48), (4.75, 1.6, 0.38)):
        p.lathe(1.35, y, [(0, 1.0), (r, 1.25), (r * 1.05, 1.2 + h * 0.25), (r * 0.55, 1.2 + h * 0.65), (0, 1.2 + h)], C, n=12)


@piece("arch", "archfireFlameB")
def _(p):
    for y, h, r in ((3.55, 1.0, 0.28), (4.35, 1.25, 0.32), (4.0, 1.1, 0.34)):
        p.lathe(1.72, y, [(0, 1.0), (r, 1.2), (r, 1.2 + h * 0.3), (r * 0.5, 1.2 + h * 0.65), (0, 1.2 + h)], C, n=12)


@piece("arch", "archfireFrame")
def _(p):
    p.box(1.3, 2.4, 5.6, 1.48, 5.6, 8.5, C, bevel=0.05)
    for y in (0.85, 7.15):  # candlesticks on the shelf
        p.lathe(1.5, y, [(0, 5.0), (0.3, 5.0), (0.3, 5.08), (0.08, 5.2), (0.08, 5.8), (0.2, 5.9), (0.2, 5.98), (0, 5.98)], C, n=14)


@piece("arch", "archfirePicture")
def _(p):
    p.box(1.46, 2.65, 5.85, 1.53, 5.35, 8.25, C, bevel=0.0)


@piece("arch", "archfireHills")
def _(p):
    n = 12
    slab(p, [(2.65 + 2.7 * k / n, 6.75 + 0.45 * sin(1.2 + 4.4 * k / n)) for k in range(n + 1)] + [(5.35, 5.85), (2.65, 5.85)], 1.5, 1.57)


@piece("arch", "archfireCandle")
def _(p):
    for y in (0.85, 7.15):
        p.lathe(1.5, y, [(0, 5.98), (0.11, 5.98), (0.11, 6.7), (0, 6.7)], C, n=10)


# ---- winding stair (two by two tiles)

STEPS = 15


def stair_angle(k):
    return -0.35 + 1.62 * pi * k / STEPS


@piece("arch", "archstairSteps")
def _(p):
    for k in range(STEPS):
        a0, a1 = stair_angle(k), stair_angle(k + 1) + 0.05
        z = 0.35 + k * 0.62
        b = bmesh.new()
        pts = [(0.4, a0), (3.45, a0), (3.45, (a0 + a1) / 2), (3.45, a1), (0.4, a1)]
        lo = [b.verts.new((4 + r * cos(a), 4 + r * sin(a), z)) for r, a in pts]
        hi = [b.verts.new((4 + r * cos(a), 4 + r * sin(a), z + 0.22)) for r, a in pts]
        b.faces.new(hi)
        b.faces.new(lo[::-1])
        for i in range(5):
            j = (i + 1) % 5
            b.faces.new((lo[i], lo[j], hi[j], hi[i]))
        p._take(b, C)
        for f in list(p.bm.faces)[-7:]:
            f.smooth = False


@piece("arch", "archstairIron")
def _(p):
    p.lathe(4, 4, [(0, 0), (0.9, 0), (0.95, 0.1), (0.85, 0.28), (0.42, 0.4), (0.42, 10.9), (0.55, 11.0), (0.55, 11.15), (0.3, 11.3), (0, 11.35)], C, n=18)
    ball(p, 4, 4, 11.6, 0.4, nu=14, nv=8)
    rail = []
    for k in range(STEPS):
        a = (stair_angle(k) + stair_angle(k + 1)) / 2
        x, y, z = 4 + 3.3 * cos(a), 4 + 3.3 * sin(a), 0.5 + k * 0.62
        p.tube([(x, y, z), (x, y, z + 2.5)], 0.055, C, n=6)
        rail.append((x, y, z + 2.5))
    p.tube([(rail[0][0] + 0.1, rail[0][1] - 0.5, rail[0][2] - 0.25)] + rail, 0.11, C, n=8)


# ---- round stage with a step (two by two tiles)

@piece("arch", "archstageBody")
def _(p):
    p.lathe(4, 4, [(0, 0), (3.9, 0), (3.9, 0.55), (3.6, 0.6), (3.6, 1.1), (0, 1.1)], C, n=44)


@piece("arch", "archstageTop")
def _(p):
    p.lathe(4, 4, [(0, 1.1), (3.72, 1.1), (3.78, 1.18), (3.72, 1.28), (0, 1.28)], C, n=44)


@piece("arch", "archstageLights")
def _(p):
    for k in range(20):
        a = 2 * pi * k / 20
        ball(p, 4 + 3.64 * cos(a), 4 + 3.64 * sin(a), 0.84, 0.12, nu=8, nv=6)


# ---- flower arch (two tiles wide, you walk through it)

@piece("arch", "archflowerFrame")
def _(p):
    for x in (1.35, 2.65):
        pts = [(x, 0.55, 0.0), (x, 0.55, 4.6)] + [(x, 4 - 3.45 * cos(pi * k / 14), 4.9 + 3.45 * sin(pi * k / 14)) for k in range(15)] + [(x, 7.45, 4.6), (x, 7.45, 0.0)]
        p.tube(pts, 0.09, C, n=7)
    for y in (0.55, 7.45):
        for z in (0.6, 1.7, 2.8, 3.9):
            p.tube([(1.35, y, z), (2.65, y, z)], 0.06, C, n=5)


def along_arch(t):
    """A point on the flower arch, t from 0 to 1."""
    if t < 0.28:
        return 0.55, 4.9 * t / 0.28
    if t > 0.72:
        return 7.45, 4.9 * (1 - t) / 0.28
    a = pi * (t - 0.28) / 0.44
    return 4 - 3.45 * cos(a), 4.9 + 3.45 * sin(a)


@piece("arch", "archflowerLeaf")
def _(p):
    rnd = random.Random(21)
    for k in range(230):
        y, z = along_arch(rnd.random())
        d = (rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-0.7, 0.9))
        x = rnd.uniform(1.3, 2.7)
        leaf(p, (x, y + rnd.uniform(-0.15, 0.15), z), d, 0.75, 0.5, bend=0.25)


def blossoms(p, seed, n, r):
    rnd = random.Random(seed)
    for k in range(n):
        y, z = along_arch(0.04 + 0.92 * (k + rnd.random()) / n)
        x = rnd.choice((1.15, 2.0, 2.85)) + rnd.uniform(-0.15, 0.15)
        nrm = Vector((x - 2.0, (y - 4) * 0.25, 0.3 if z > 5 else 0.0)).normalized()
        at = Vector((x, y, z)) + nrm * 0.22
        up = nrm.orthogonal().normalized()
        side = nrm.cross(up)
        for j in range(5):
            a = 2 * pi * j / 5
            q = at + (up * cos(a) + side * sin(a)) * r * 0.8
            ball(p, q.x, q.y, q.z, r * 0.62, squash=0.8, nu=6, nv=4)


@piece("arch", "archflowerPink")
def _(p):
    blossoms(p, 5, 20, 0.32)


@piece("arch", "archflowerWhite")
def _(p):
    blossoms(p, 6, 17, 0.26)


# ---- wall niche with a bust

@piece("arch", "archnicheWall")
def _(p):
    p.box(0.1, 0.3, 0.0, 1.5, 3.7, 3.2, C, bevel=0.04)
    p.box(0.1, 0.3, 3.1, 1.5, 0.75, 6.4, C, bevel=0.03)
    p.box(0.1, 3.25, 3.1, 1.5, 3.7, 6.4, C, bevel=0.03)
    n = 12
    slab(p, [(3.7, 6.35), (3.7, 8.1), (0.3, 8.1), (0.3, 6.35)] + [(2 - 1.27 * cos(pi * k / n), 6.35 + 1.27 * sin(pi * k / n)) for k in range(n + 1)], 0.1, 1.5)


@piece("arch", "archnicheTrim")
def _(p):
    p.box(0.1, 0.1, 3.0, 2.2, 3.9, 3.3, C, bevel=0.07)
    p.box(0.1, 0.15, 0.0, 1.75, 3.85, 0.5, C, bevel=0.05)
    p.box(0.05, 0.1, 8.0, 1.8, 3.9, 8.3, C, bevel=0.07)
    arc_band(p, 1.45, 1.66, 2.0, 6.35, 1.2, 1.5, n=14)


@piece("arch", "archnicheBack")
def _(p):
    p.box(0.15, 0.7, 3.2, 0.5, 3.3, 7.65, C, bevel=0.0)


@piece("arch", "archnicheBust")
def _(p):
    x, y = 1.15, 2.0
    p.lathe(x, y, [(0, 3.3), (0.42, 3.3), (0.42, 3.45), (0.22, 3.6), (0.22, 3.95), (0, 3.95)], C, n=16)
    p.puff(x - 0.42, y - 0.85, 3.85, x + 0.42, y + 0.85, 5.0, C, e=0.8)
    p.lathe(x, y, [(0, 4.7), (0.26, 4.7), (0.22, 5.3), (0, 5.3)], C, n=12)
    p.puff(x - 0.42, y - 0.36, 5.1, x + 0.42, y + 0.36, 6.15, C, e=0.95)
    for k in range(10):  # curls
        a = 2 * pi * k / 10
        ball(p, x - 0.05 + 0.32 * cos(a), y + 0.32 * sin(a), 5.95, 0.2, nu=8, nv=6)
    ball(p, x - 0.05, y, 6.15, 0.28, nu=10, nv=6)
    ball(p, x + 0.42, y, 5.55, 0.09, nu=8, nv=6)


# ---- one rug for the rooftop fire (four by four tiles)

@piece("arch", "rbigrugBase")
def _(p):
    p.box(0.4, 0.3, 0.0, 15.6, 15.7, 0.12, C, bevel=0.03)


@piece("arch", "rbigrugStripes")
def _(p):
    for k in range(10):
        y = 0.9 + k * 1.5
        p.box(0.4, y, 0.1, 15.6, y + 0.62, 0.15, C, bevel=0.0)
    for k in range(40):
        y = 0.42 + k * 0.385
        for x in (0.1, 15.6):
            p.box(x, y, 0.0, x + 0.3, y + 0.16, 0.06, C, bevel=0.0)
