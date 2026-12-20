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


# Second pass on the stone pieces: the game's light is flat, so grooves and
# panels need a colour of their own to be seen.

def ribs(p, cx, cy, z0, z1, r, n=12, top=0.88):
    """The raised strips of a column; a darker core shows between them."""
    for k in range(n):
        a = 2 * pi * k / n
        b = bmesh.new()
        rows = []
        for z, s in ((z0, 1.0), (z1, top)):
            rows.append([b.verts.new((cx + rr * s * cos(a + da), cy + rr * s * sin(a + da), z)) for rr, da in ((r * 0.82, -0.17), (r, -0.15), (r * 1.03, 0), (r, 0.15), (r * 0.82, 0.17))])
        for i in range(4):
            b.faces.new((rows[0][i], rows[0][i + 1], rows[1][i + 1], rows[1][i]))
        p._take(b, C)
        for f in list(p.bm.faces)[-4:]:
            f.smooth = False


@piece("velvet", "archcolumnRibs")
def _(p):
    ribs(p, 2.0, 2.0, 0.95, 8.1, 0.95)


@piece("velvet", "archcolumnGroove")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.95), (0.84, 0.95), (0.74, 8.1), (0, 8.1)], C, n=24)
    p.lathe(2.0, 2.0, [(0, 0.64), (1.26, 0.64), (1.26, 0.76), (0, 0.76)], C, n=24)


@piece("velvet", "archruinRibs")
def _(p):
    ribs(p, 1.7, 1.8, 0.95, 3.9, 0.87, top=0.95)


@piece("velvet", "archruinGroove")
def _(p):
    p.lathe(1.7, 1.8, [(0, 0.95), (0.8, 0.95), (0.76, 4.0), (0, 4.1)], C, n=20)


@piece("velvet", "archruinBase")
def _(p):
    column_foot(p, 1.7, 1.8, 0.85)
    for x, y, z, r in ((1.35, 1.6, 3.95, 0.4), (2.0, 2.1, 3.85, 0.36), (1.75, 1.35, 3.8, 0.3)):
        p.box(x - r, y - r, z - 0.4, x + r, y + r, z + 0.3, C, bevel=0.1, rot=("Y", 18))
    p.box(2.7, 2.85, 0.0, 3.55, 3.6, 0.6, C, bevel=0.12, rot=("Z", 24))
    p.box(3.0, 1.0, 0.0, 3.5, 1.45, 0.36, C, bevel=0.1, rot=("Z", -18))


@piece("velvet", "archfirePanels")
def _(p):
    for y0, y1 in ((0.7, 1.65), (6.35, 7.3)):
        p.box(2.3, y0, 1.05, 2.42, y1, 3.75, C, bevel=0.03)
    p.box(2.15, 0.3, 4.4, 2.5, 7.7, 4.58, C, bevel=0.03)
    p.box(1.25, 1.9, 8.75, 1.36, 6.1, 8.95, C, bevel=0.02)
    p.box(2.1, 2.2, 4.1, 2.26, 5.8, 4.3, C, bevel=0.02)


# ============================================================= VELVET LOUNGE
# The juice lounge's own furniture: channelled emerald velvet, brass, dark
# marble and a little 1930s glamour.

def channels(p, cx, cy, r, z0, z1, a0, a1, n, thick=0.5, dip=0.0):
    """A curved back made of soft upright rolls."""
    for k in range(n):
        a = a0 + (a1 - a0) * (k + 0.5) / n
        w = r * (a1 - a0) / n * 0.54
        top = z1 - dip * abs(2 * (k + 0.5) / n - 1) ** 2
        x, y = cx + r * cos(a), cy + r * sin(a)
        p.puff(x - thick / 2, y - w, z0, x + thick / 2, y + w, top, C, e=0.6, rot=("Z", math.degrees(a)), nu=12, nv=8)


@piece("velvet", "velvetsofaSeat")
def _(p):
    p.puff(0.75, 0.75, 1.0, 3.75, 7.25, 2.45, C, e=0.35)


@piece("velvet", "velvetsofaBack")
def _(p):
    n = 11
    for k in range(n):  # a shell: the middle rolls are the tallest
        t = (k + 0.5) / n * 2 - 1
        y = 4 + 3.45 * t
        x = 0.55 + 0.75 * abs(t) ** 3
        z = 5.4 - 1.5 * abs(t) ** 2.2
        p.puff(x - 0.35, y - 0.37, 1.0, x + 0.4, y + 0.37, z, C, e=0.6, rot=("Z", -18 * t ** 3), nu=12, nv=8)
    for s, y in ((1, 0.55), (-1, 7.45)):
        p.puff(1.1, y - 0.38, 1.0, 3.3, y + 0.38, 3.5, C, e=0.55, nu=16, nv=8)


@piece("velvet", "velvetsofaBrass")
def _(p):
    p.box(0.75, 0.55, 0.72, 3.65, 7.45, 1.08, C, bevel=0.08)
    for x in (0.95, 3.4):
        for y in (0.85, 7.15):
            p.lathe(x, y, [(0, 0), (0.12, 0), (0.2, 0.75), (0, 0.75)], C, n=10)


@piece("velvet", "velvetsofaPillow")
def _(p):
    for y in (1.75, 6.25):
        p.tube([(1.75, y - 0.55, 2.85), (1.75, y + 0.55, 2.85)], 0.42, C, n=14)


@piece("velvet", "velvetchairSeat")
def _(p):
    p.lathe(2.1, 2.0, [(0, 1.0), (1.25, 1.0), (1.4, 1.3), (1.4, 2.0), (1.2, 2.4), (0, 2.5)], C, n=26)


@piece("velvet", "velvetchairBack")
def _(p):
    channels(p, 2.1, 2.0, 1.45, 0.95, 4.5, pi * 0.42, pi * 1.58, 9, dip=1.3)


@piece("velvet", "velvetchairBrass")
def _(p):
    p.lathe(2.1, 2.0, [(0, 0), (1.05, 0), (1.1, 0.1), (1.05, 0.2), (0.25, 0.3), (0.2, 0.75), (1.35, 0.8), (1.42, 0.92), (1.35, 1.05), (0, 1.05)], C, n=28)


@piece("velvet", "velvetstoolSeat")
def _(p):
    p.lathe(2.0, 2.0, [(0, 2.9), (0.9, 2.9), (1.05, 3.05), (1.05, 3.35), (0.85, 3.55), (0, 3.6)], C, n=24)
    n = 7
    for k in range(n):
        a = pi * 0.55 + pi * 0.9 * (k + 0.5) / n
        x, y = 2 + 1.0 * cos(a), 2 + 1.0 * sin(a)
        p.puff(x - 0.18, y - 0.26, 3.2, x + 0.18, y + 0.26, 4.7 - 0.5 * abs(2 * (k + 0.5) / n - 1) ** 2, C, e=0.6, rot=("Z", math.degrees(a)), nu=10, nv=7)


@piece("velvet", "velvetstoolBrass")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0), (0.95, 0), (1.0, 0.1), (0.9, 0.2), (0.14, 0.4), (0.12, 2.75), (0.85, 2.85), (0.92, 2.95), (0, 2.95)], C, n=24)
    p.tube([(2 + 0.72 * cos(2 * pi * k / 20), 2 + 0.72 * sin(2 * pi * k / 20), 1.15) for k in range(21)], 0.07, C, n=6)
    for k in range(3):
        a = 2 * pi * k / 3
        p.tube([(2, 2, 1.15), (2 + 0.72 * cos(a), 2 + 0.72 * sin(a), 1.15)], 0.05, C, n=5)


@piece("velvet", "velvettableTop")
def _(p):
    p.lathe(2.0, 2.0, [(0, 3.35), (1.55, 3.35), (1.62, 3.45), (1.62, 3.6), (1.55, 3.68), (0, 3.68)], C, n=32)


@piece("velvet", "velvettableBrass")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0), (1.0, 0), (1.05, 0.1), (0.95, 0.22), (0.3, 0.4), (0.16, 0.9), (0.16, 2.7), (0.5, 3.2), (1.5, 3.3), (1.7, 3.36), (1.7, 3.5), (1.55, 3.36), (0, 3.36)], C, n=32)
    p.lathe(2.0, 2.0, [(0, 3.68), (0.36, 3.68), (0.38, 3.76), (0.1, 3.82), (0.08, 4.2), (0, 4.2)], C, n=16)


@piece("velvet", "velvettableLamp")
def _(p):
    p.lathe(2.0, 2.0, [(0.5, 4.15), (0.52, 4.2), (0.34, 4.85), (0.1, 5.05), (0, 5.05), (0, 4.95), (0.3, 4.8), (0.48, 4.15)], C, n=18)


@piece("velvet", "velvetcoffeeTop")
def _(p):
    p.lathe(0, 0, [(0, 1.75), (1.5, 1.75), (1.56, 1.83), (1.56, 1.97), (1.5, 2.05), (0, 2.05)], C, n=32, matrix=Matrix.Translation((2, 4, 0)) @ Matrix.Diagonal((1, 1.9, 1, 1)))


@piece("velvet", "velvetcoffeeBrass")
def _(p):
    for y in (2.4, 5.6):
        for k in range(10):
            a = 2 * pi * k / 10
            p.tube([(2 + 0.72 * cos(a), y + 0.72 * sin(a), 0.1), (2 + 0.72 * cos(a), y + 0.72 * sin(a), 1.75)], 0.07, C, n=6)
        p.lathe(2.0, y, [(0, 0), (0.85, 0), (0.85, 0.14), (0, 0.14)], C, n=22)


@piece("velvet", "velvetcoffeeGlass")
def _(p):
    for x, y, h in ((1.8, 3.1, 0.8), (2.3, 3.5, 0.7), (1.9, 4.9, 0.75)):
        p.lathe(x, y, [(0, 2.05), (0.17, 2.05), (0.24, 2.05 + h), (0, 2.05 + h)], C, n=12)


@piece("velvet", "velvetcoffeeFlower")
def _(p):
    p.lathe(2.0, 4.2, [(0, 2.05), (0.2, 2.05), (0.3, 2.4), (0.14, 2.75), (0.2, 2.9), (0, 2.9)], C, n=14)
    for k in range(7):
        a = 2 * pi * k / 7
        ball(p, 2 + 0.26 * cos(a), 4.2 + 0.26 * sin(a), 3.1, 0.2, nu=8, nv=6)
    ball(p, 2, 4.2, 3.3, 0.24, nu=8, nv=6)


# ---- floor lamp with a fringe

@piece("velvet", "velvetlampBrass")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0), (0.95, 0), (1.0, 0.12), (0.8, 0.3), (0.2, 0.5), (0.1, 0.7), (0.1, 3.0), (0.2, 3.1), (0.1, 3.2), (0.09, 6.4), (0, 6.4)], C, n=22)
    ball(p, 2, 2, 8.55, 0.17, nu=10, nv=6)
    p.lathe(2.0, 2.0, [(1.52, 6.28), (1.6, 6.28), (1.6, 6.46), (1.52, 6.46)], C, n=28)


@piece("velvet", "velvetlampShade")
def _(p):
    n, rows = 32, []
    b = bmesh.new()
    for t in (0, 0.25, 0.5, 0.75, 1.0):  # a scalloped bell
        r = 0.35 + 1.2 * t ** 1.6
        rows.append([b.verts.new((2 + r * (1 + 0.05 * cos(8 * 2 * pi * k / n)) * cos(2 * pi * k / n), 2 + r * (1 + 0.05 * cos(8 * 2 * pi * k / n)) * sin(2 * pi * k / n), 8.4 - 2.0 * t)) for k in range(n)])
    for q0, q1 in zip(rows, rows[1:]):
        for k in range(n):
            j = (k + 1) % n
            b.faces.new((q0[k], q1[k], q1[j], q0[j]))
    b.faces.new(rows[0])
    p._take(b, C)


@piece("velvet", "velvetlampFringe")
def _(p):
    for k in range(40):
        a = 2 * pi * k / 40
        p.tube([(2 + 1.54 * cos(a), 2 + 1.54 * sin(a), 6.35), (2 + 1.54 * cos(a), 2 + 1.54 * sin(a), 5.75)], 0.05, C, n=4)


@piece("velvet", "velvetlampGlow")
def _(p):
    ball(p, 2, 2, 6.75, 0.42, nu=14, nv=8)


# ---- fan pattern rug (two by two)

def fans(p):
    for i in range(7):  # rows of fans, each row half a fan to the side
        x0 = 0.42 + i * 1.02
        for j in range(5 if i % 2 else 4):
            y0 = 0.45 + (j + (0.0 if i % 2 else 0.5)) * 1.775
            for r0, r1 in ((0.0, 0.2), (0.4, 0.5), (0.74, 0.86)):
                n = 12
                b = bmesh.new()
                q = [[b.verts.new((x0 + r * sin(pi * k / n), min(7.6, max(0.4, y0 - r * cos(pi * k / n))), 0.16)) for k in range(n + 1)] for r in (r0, r1)]
                for k in range(n):
                    b.faces.new((q[0][k], q[1][k], q[1][k + 1], q[0][k + 1]))
                p._take(b, C)


@piece("velvet", "velvetrugBase")
def _(p):
    p.box(0.2, 0.2, 0.0, 7.8, 7.8, 0.12, C, bevel=0.03)


@piece("velvet", "velvetrugGold")
def _(p):
    fans(p)
    for a, b, c, d in ((0.2, 0.2, 7.8, 0.36), (0.2, 7.64, 7.8, 7.8), (0.2, 0.2, 0.36, 7.8), (7.64, 0.2, 7.8, 7.8)):
        p.box(a, b, 0.1, c, d, 0.17, C, bevel=0)


# ---- folding screen with scalloped tops (two tiles)

def panels():
    return [(0.35 + k * 1.83, 1.55 if k % 2 else 2.35, 2.35 if k % 2 else 1.55) for k in range(4)]


def panel(p, y, xa, xb, w, pts, t0, t1):
    ang = math.atan2(xb - xa, w)
    m = Matrix.Translation((xa, y, 0)) @ Matrix.Rotation(-ang, 4, "Z")
    b = bmesh.new()
    f = [b.verts.new(m @ Vector((t1, yy, z))) for yy, z in pts]
    g = [b.verts.new(m @ Vector((t0, yy, z))) for yy, z in pts]
    b.faces.new(f)
    b.faces.new(g[::-1])
    for i in range(len(pts)):
        j = (i + 1) % len(pts)
        b.faces.new((f[j], f[i], g[i], g[j]))
    p._take(b, C)
    for q in list(p.bm.faces)[-(len(pts) + 2):]:
        q.smooth = False


def fan_top(m, w, z):
    n = 12
    cy, r = w / 2, w / 2 - m
    return [(w - m, 0.35 + m)] + [(cy + r * cos(pi * k / n), z + r * sin(pi * k / n)) for k in range(n + 1)] + [(m, 0.35 + m)]


@piece("velvet", "velvetscreenFrame")
def _(p):
    for y, xa, xb in panels():
        panel(p, y, xa, xb, 1.83, fan_top(0.03, 1.9, 6.0), -0.07, 0.07)
        for yy, xx in ((y + 0.15, xa), (y + 1.7, xb)):
            p.box(xx - 0.1, yy - 0.1, 0, xx + 0.1, yy + 0.1, 0.45, C, bevel=0.02)


@piece("velvet", "velvetscreenCloth")
def _(p):
    for y, xa, xb in panels():
        panel(p, y, xa, xb, 1.83, fan_top(0.2, 1.9, 6.0), -0.1, 0.1)


@piece("velvet", "velvetscreenFan")
def _(p):
    for y, xa, xb in panels():
        for k in range(7):
            a = pi * (k + 0.5) / 7
            d = 0.07
            c = (0.95, 5.9)
            e = (c[0] + 0.7 * cos(a), c[1] + 0.7 * sin(a))
            nrm = (-sin(a) * d / 2, cos(a) * d / 2)
            panel(p, y, xa, xb, 1.83, [(c[0] + nrm[0], c[1] + nrm[1]), (c[0] - nrm[0], c[1] - nrm[1]), (e[0] - nrm[0], e[1] - nrm[1]), (e[0] + nrm[0], e[1] + nrm[1])], -0.13, 0.13)


# ---- juice cart

@piece("velvet", "velvetcartBrass")
def _(p):
    posts(p, [(0.8, 0.8), (3.2, 0.8), (0.8, 3.2), (3.2, 3.2)], 0.5, 3.9, w=0.14, bevel=0.03)
    for z in (1.2, 3.1):
        p.lathe(2, 2, [(0, z - 0.24), (1.72, z - 0.24), (1.72, z), (0, z)], C, n=30)
    for x, y in ((0.8, 0.8), (3.2, 0.8), (0.8, 3.2), (3.2, 3.2)):
        spun(p, (x, y - 0.1, 0.34), (0, 1, 0), [(0, 0), (0.34, 0), (0.34, 0.2), (0, 0.2)], n=16)
    p.tube([(0.8, 3.2, 3.85), (0.8, 3.75, 4.2), (3.2, 3.75, 4.2), (3.2, 3.2, 3.85)], 0.08, C, n=8)


@piece("velvet", "velvetcartShelf")
def _(p):
    for z in (1.2, 3.1):
        p.lathe(2, 2, [(0, z - 0.04), (1.62, z - 0.04), (1.62, z + 0.06), (0, z + 0.06)], C, n=30)


def jugs(p, spots):
    for x, y, z, s in spots:
        p.lathe(x, y, [(0, z), (0.27 * s, z), (0.33 * s, z + 0.35 * s), (0.2 * s, z + 0.9 * s), (0.26 * s, z + 1.1 * s), (0, z + 1.1 * s)], C, n=14)


@piece("velvet", "velvetcartOrange")
def _(p):
    jugs(p, [(1.5, 1.5, 3.16, 1.2), (2.6, 2.7, 1.26, 1.1)])


@piece("velvet", "velvetcartBerry")
def _(p):
    jugs(p, [(2.5, 1.6, 3.16, 1.0), (1.4, 2.5, 1.26, 1.1)])


@piece("velvet", "velvetcartFruit")
def _(p):
    p.lathe(2.0, 2.7, [(0, 3.16), (0.3, 3.16), (0.6, 3.5), (0.55, 3.52), (0.28, 3.24), (0, 3.24)], C, n=18)
    for x, y, z in ((1.8, 2.6, 3.5), (2.2, 2.65, 3.5), (2.0, 2.95, 3.5), (2.0, 2.72, 3.75)):
        ball(p, x, y, z, 0.22, nu=10, nv=7)


# ---- parlour palm in a brass pot

@piece("velvet", "velvetpalmPot")
def _(p):
    p.lathe(2, 2, [(0, 0.3), (0.7, 0.3), (1.0, 0.9), (1.02, 1.6), (0.85, 2.1), (0.98, 2.3), (0.8, 2.3), (0.7, 2.05), (0, 2.05)], C, n=24)
    for k in range(3):
        a = 2 * pi * k / 3 + 0.4
        ball(p, 2 + 0.6 * cos(a), 2 + 0.6 * sin(a), 0.22, 0.22, nu=10, nv=6)


@piece("velvet", "velvetpalmStem")
def _(p):
    for k in range(9):
        a = 2 * pi * k / 9
        r = 1.3 + 0.35 * (k % 3)
        p.tube([(2 + 0.2 * cos(a), 2 + 0.2 * sin(a), 2.0), (2 + 0.45 * cos(a), 2 + 0.45 * sin(a), 4.4), (2 + r * 0.8 * cos(a), 2 + r * 0.8 * sin(a), 6.2 - 0.3 * (k % 3)), (2 + r * 1.3 * cos(a), 2 + r * 1.3 * sin(a), 6.2 - 0.5 * (k % 3))], 0.06, C, n=5)


@piece("velvet", "velvetpalmLeaf")
def _(p):
    for k in range(9):
        a = 2 * pi * k / 9
        r = 1.3 + 0.35 * (k % 3)
        p0 = Vector((2 + 0.45 * cos(a), 2 + 0.45 * sin(a), 4.4))
        p1 = Vector((2 + r * 0.8 * cos(a), 2 + r * 0.8 * sin(a), 6.2 - 0.3 * (k % 3)))
        p2 = Vector((2 + r * 1.3 * cos(a), 2 + r * 1.3 * sin(a), 6.2 - 0.5 * (k % 3)))
        side = Vector((-sin(a), cos(a), 0))
        for j in range(8):
            t = j / 7
            at = p0.lerp(p1, t * 1.6) if t < 0.625 else p1.lerp(p2, (t - 0.625) / 0.375)
            out = Vector((cos(a), sin(a), 0.2)) * (0.5 + t)
            for s in (-1, 1):
                leaf(p, at, side * s + out, 1.05 - 0.35 * abs(t - 0.5), 0.2, bend=0.35)


# ---- jukebox

def juke_outline(m):
    n = 16
    r = 1.45 - m
    return [(2 + r, 0.3 + m)] + [(2 + r * cos(pi * k / n), 4.2 + r * sin(pi * k / n)) for k in range(n + 1)] + [(2 - r, 0.3 + m)]


@piece("velvet", "velvetjukeBody")
def _(p):
    slab(p, juke_outline(0.0), 0.4, 2.6)
    p.box(0.3, 0.45, 0, 2.8, 3.55, 0.5, C, bevel=0.08)


@piece("velvet", "velvetjukeTube")
def _(p):
    n = 18
    for r in (1.22,):
        pts = [(2.68, 2 - r, 0.7)] + [(2.68, 2 - r * cos(pi * k / n), 4.2 + r * sin(pi * k / n)) for k in range(n + 1)] + [(2.68, 2 + r, 0.7)]
        p.tube(pts, 0.14, C, n=8)


@piece("velvet", "velvetjukeGold")
def _(p):
    for k in range(5):
        y = 1.3 + k * 0.35
        p.box(2.58, y - 0.06, 0.8, 2.72, y + 0.06, 2.3, C, bevel=0.02)
    p.box(2.55, 1.0, 2.45, 2.95, 3.0, 2.75, C, bevel=0.06)
    for k in range(6):
        p.box(2.9, 1.15 + k * 0.3, 2.55, 3.0, 1.35 + k * 0.3, 2.7, C, bevel=0.02)


@piece("velvet", "velvetjukeGlass")
def _(p):
    n = 14
    r = 0.95
    slab(p, [(2 + r, 3.0)] + [(2 + r * cos(pi * k / n), 4.2 + r * sin(pi * k / n)) for k in range(n + 1)] + [(2 - r, 3.0)], 2.55, 2.64)


@piece("velvet", "velvetjukeDisc")
def _(p):
    spun(p, (2.62, 2.0, 4.1), (1, 0, 0), [(0, 0), (0.72, 0), (0.72, 0.06), (0, 0.06)], n=26)


@piece("velvet", "velvetjukeLabel")
def _(p):
    spun(p, (2.68, 2.0, 4.1), (1, 0, 0), [(0, 0), (0.26, 0), (0.26, 0.04), (0, 0.04)], n=16)
    for k in range(4):
        p.box(2.62, 1.2 + k * 0.42, 3.05, 2.7, 1.52 + k * 0.42, 3.2, C, bevel=0)


# ================================================================= GAME ROOM
# The arcade's own furniture: buttons, pixels and bright plastic.

def pixels(p, rows, at, size, depth, key, flat=False):
    """Little cubes from a picture in letters. Standing (facing +X) or flat."""
    x0, y0, z0 = at
    for i, row in enumerate(rows):
        j = 0
        while j < len(row):
            if row[j] not in key:
                j += 1
                continue
            e = j
            while e + 1 < len(row) and row[e + 1] in key:
                e += 1
            y1, y2 = y0 + j * size, y0 + (e + 1) * size
            if flat:
                p.box(x0 + i * size, y1, z0, x0 + (i + 1) * size, y2, z0 + depth, C, bevel=0)
            else:
                z = z0 + (len(rows) - 1 - i) * size
                p.box(x0, y1, z, x0 + depth, y2, z + size, C, bevel=0)
            j = e + 1


# ---- stool: a giant arcade button

@piece("play", "playstoolBase")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.15, 0), (1.2, 0.12), (1.05, 0.3), (0.4, 0.5), (0.34, 1.6), (1.15, 1.8), (1.35, 1.95), (1.35, 2.35), (1.2, 2.45), (0, 2.45)], C, n=28)


@piece("play", "playstoolButton")
def _(p):
    p.lathe(2, 2, [(0, 2.4), (1.08, 2.4), (1.08, 2.7), (0.95, 2.9), (0.5, 3.0), (0, 3.02)], C, n=28)


@piece("play", "playstoolRing")
def _(p):
    p.lathe(2, 2, [(1.3, 2.02), (1.42, 2.02), (1.42, 2.22), (1.3, 2.22)], C, n=28)


# ---- bean bag with a star patch

@piece("play", "playbagBody")
def _(p):
    p.puff(0.35, 0.4, 0.0, 3.75, 3.6, 2.5, C, e=0.8, nu=28, nv=14)
    p.puff(0.25, 0.5, 0.0, 2.5, 3.5, 4.1, C, e=0.8, nu=28, nv=14, rot=("Y", -8))


@piece("play", "playbagPatch")
def _(p):
    for k in range(6):  # seams
        a = -1.1 + 2.2 * k / 5
        p.tube([(2.2 + 1.5 * cos(a) * t, 2 + 1.45 * sin(a) * t, 2.52 - 0.95 * t ** 3) for t in (0.3, 0.6, 0.85, 0.97)], 0.045, C, n=5)
    ball(p, 1.1, 2.0, 4.12, 0.24, nu=10, nv=6)


# ---- bench shaped like a game controller (two tiles)

@piece("play", "playbenchBody")
def _(p):
    p.puff(0.6, 0.5, 0.9, 3.5, 7.5, 2.4, C, e=0.4, nu=32, nv=10)
    for y in (1.35, 6.65):
        p.puff(0.75, y - 0.95, 0.0, 3.7, y + 0.95, 2.35, C, e=0.65, nu=20, nv=10)


@piece("play", "playbenchDark")
def _(p):
    p.box(1.75, 1.0, 2.3, 2.25, 2.5, 2.52, C, bevel=0.06)
    p.box(1.25, 1.5, 2.3, 2.75, 2.0, 2.52, C, bevel=0.06)
    for y in (3.5, 4.25):
        p.box(1.85, y, 2.3, 2.1, y + 0.45, 2.48, C, bevel=0.05)


def dots(p, spots, r, z0, z1):
    for x, y in spots:
        p.lathe(x, y, [(0, z0), (r, z0), (r, z1 - 0.06), (r * 0.8, z1), (0, z1)], C, n=16)


@piece("play", "playbenchRed")
def _(p):
    dots(p, [(2.55, 6.2)], 0.3, 2.28, 2.55)


@piece("play", "playbenchBlue")
def _(p):
    dots(p, [(2.0, 5.65)], 0.3, 2.28, 2.55)


@piece("play", "playbenchYellow")
def _(p):
    dots(p, [(2.0, 6.75)], 0.3, 2.28, 2.55)


@piece("play", "playbenchGreen")
def _(p):
    dots(p, [(1.45, 6.2)], 0.3, 2.28, 2.55)


# ---- round table with a game board under glass

@piece("play", "playtableFrame")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.1, 0), (1.15, 0.12), (1.0, 0.3), (0.35, 0.5), (0.3, 2.9), (0.9, 3.2), (1.6, 3.3), (1.7, 3.4), (1.7, 3.62), (1.6, 3.7), (0, 3.7)], C, n=32)


@piece("play", "playtableGlow")
def _(p):
    p.lathe(2, 2, [(1.62, 3.42), (1.76, 3.42), (1.76, 3.58), (1.62, 3.58)], C, n=32)
    p.lathe(2, 2, [(0.28, 1.5), (0.4, 1.5), (0.4, 1.75), (0.28, 1.75)], C, n=20)


@piece("play", "playtableSnake")
def _(p):
    pixels(p, ["..........", ".######...", ".#....#...", ".#.##.#...", ".#.#..#.#.", "...#..###.", "...#......", "...#####..", "..........", ".........."], (0.9, 0.9, 3.7), 0.22, 0.06, "#", flat=True)


@piece("play", "playtableFood")
def _(p):
    pixels(p, ["..........", ".......##.", ".......##.", "..........", "..........", "..........", "..........", "..........", ".##.......", ".........."], (0.9, 0.9, 3.7), 0.22, 0.06, "#", flat=True)


# ---- claw machine

@piece("play", "playclawBody")
def _(p):
    p.box(0.3, 0.3, 0.0, 3.7, 3.7, 3.2, C, bevel=0.12)
    p.box(0.3, 0.3, 7.2, 3.7, 3.7, 8.6, C, bevel=0.14)
    posts(p, [(0.45, 0.45), (0.45, 3.55), (3.55, 0.45), (3.55, 3.55)], 3.1, 7.3, w=0.26)


@piece("play", "playclawTrim")
def _(p):
    p.box(3.55, 0.6, 2.3, 4.0, 3.4, 2.9, C, bevel=0.1)
    p.box(3.66, 0.7, 0.5, 3.78, 1.9, 1.7, C, bevel=0.05)
    for z in (0.15, 3.15, 7.12):
        p.box(0.22, 0.22, z, 3.78, 3.78, z + 0.14, C, bevel=0.03)


@piece("play", "playclawSign")
def _(p):
    pixels(p, ["..##.##..", ".#######.", ".#######.", "..#####..", "...###...", "....#...."], (3.68, 1.28, 7.45), 0.16, 0.08, "#")


@piece("play", "playclawStick")
def _(p):
    p.tube([(3.8, 1.2, 2.8), (3.84, 1.2, 3.4)], 0.05, C, n=6)
    ball(p, 3.84, 1.2, 3.5, 0.2, nu=12, nv=8)
    p.lathe(3.8, 2.5, [(0, 2.88), (0.24, 2.88), (0.2, 3.02), (0, 3.04)], C, n=14)


@piece("play", "playclawGlass")
def _(p):
    p.box(0.42, 0.5, 3.2, 0.5, 3.5, 7.2, C, bevel=0)
    for a in ((3.5, 0.5, 3.58, 3.5), (0.5, 0.42, 3.5, 0.5), (0.5, 3.5, 3.5, 3.58)):
        p.box(a[0], a[1], 3.2, a[2], a[3], 7.2, C, bevel=0)


@piece("play", "playclawArm")
def _(p):
    p.box(0.6, 1.85, 6.9, 3.4, 2.15, 7.1, C, bevel=0.03)
    p.box(1.7, 1.7, 6.6, 2.3, 2.3, 7.0, C, bevel=0.05)
    p.tube([(2, 2, 6.7), (2, 2, 5.9)], 0.06, C, n=6)
    ball(p, 2, 2, 5.85, 0.26, nu=12, nv=8)
    for k in range(3):
        a = 2 * pi * k / 3
        p.tube([(2 + 0.15 * cos(a), 2 + 0.15 * sin(a), 5.8), (2 + 0.55 * cos(a), 2 + 0.55 * sin(a), 5.45), (2 + 0.28 * cos(a), 2 + 0.28 * sin(a), 5.0)], 0.06, C, n=6)


def toys(p, spots):
    for x, y, z in spots:  # round bears
        ball(p, x, y, z, 0.42, nu=12, nv=8)
        ball(p, x + 0.08, y, z + 0.5, 0.33, nu=12, nv=8)
        for s in (-1, 1):
            ball(p, x, y + s * 0.24, z + 0.78, 0.13, nu=8, nv=6)


@piece("play", "playclawToyA")
def _(p):
    toys(p, [(1.1, 1.1, 3.55), (2.8, 2.6, 3.55)])


@piece("play", "playclawToyB")
def _(p):
    toys(p, [(1.2, 2.9, 3.55), (2.0, 2.0, 3.6)])


@piece("play", "playclawToyC")
def _(p):
    toys(p, [(2.85, 1.2, 3.55), (0.95, 2.0, 3.7)])


# ---- air hockey (two tiles long)

@piece("play", "playhockeyBody")
def _(p):
    p.box(0.4, 0.2, 1.7, 3.6, 7.8, 2.9, C, bevel=0.25)
    for y in (1.2, 6.8):
        p.box(1.0, y - 0.5, 0, 3.0, y + 0.5, 1.8, C, bevel=0.15)


@piece("play", "playhockeyTop")
def _(p):
    p.box(0.65, 0.45, 2.85, 3.35, 7.55, 2.96, C, bevel=0.03)


@piece("play", "playhockeyRail")
def _(p):
    for x0, x1 in ((0.4, 0.66), (3.34, 3.6)):
        p.box(x0, 0.2, 2.85, x1, 7.8, 3.2, C, bevel=0.08)
    for y0, y1 in ((0.2, 0.46), (7.54, 7.8)):
        for x0, x1 in ((0.4, 1.35), (2.65, 3.6)):
            p.box(x0, y0, 2.85, x1, y1, 3.2, C, bevel=0.08)


@piece("play", "playhockeyLines")
def _(p):
    p.box(0.66, 3.95, 2.95, 3.34, 4.05, 2.98, C, bevel=0)
    p.tube([(2 + 0.65 * cos(2 * pi * k / 24), 4 + 0.65 * sin(2 * pi * k / 24), 2.96) for k in range(25)], 0.04, C, n=4)
    for y in (0.5, 7.5):
        n, s = 14, 1 if y < 4 else -1
        p.tube([(2 + 0.75 * cos(pi * k / n), y + s * 0.75 * sin(pi * k / n), 2.96) for k in range(n + 1)], 0.035, C, n=4)


def mallet(p, x, y):
    p.lathe(x, y, [(0, 2.97), (0.34, 2.97), (0.36, 3.1), (0.26, 3.18), (0.14, 3.2), (0.14, 3.4), (0.2, 3.48), (0.12, 3.58), (0, 3.6)], C, n=18)


@piece("play", "playhockeyRed")
def _(p):
    mallet(p, 1.7, 1.5)
    p.lathe(2.3, 3.2, [(0, 2.97), (0.24, 2.97), (0.24, 3.06), (0, 3.06)], C, n=16)


@piece("play", "playhockeyBlue")
def _(p):
    mallet(p, 2.2, 6.4)


# ---- basketball hoops (one tile wide, against a wall)

@piece("play", "playhoopFrame")
def _(p):
    for y in (0.35, 3.65):
        p.box(0.2, y - 0.12, 0, 0.5, y + 0.12, 8.8, C, bevel=0.04)
        p.box(0.2, y - 0.12, 0, 3.7, y + 0.12, 1.4, C, bevel=0.06)
        p.tube([(3.55, y, 1.3), (3.55, y, 2.1), (0.4, y, 6.4)], 0.08, C, n=6)
    p.box(0.25, 0.4, 0.8, 3.7, 3.6, 1.0, C, bevel=0.04, rot=("Y", 8))


@piece("play", "playhoopBoard")
def _(p):
    p.box(0.3, 0.45, 5.6, 0.5, 3.55, 8.2, C, bevel=0.05)
    p.box(0.2, 0.3, 8.2, 0.75, 3.7, 9.2, C, bevel=0.1)


@piece("play", "playhoopRed")
def _(p):
    for a, b, c, d in ((1.35, 6.1, 2.65, 6.22), (1.35, 7.1, 2.65, 7.22), (1.35, 6.1, 1.47, 7.22), (2.53, 6.1, 2.65, 7.22)):
        p.box(0.48, a, b, 0.55, c, d, C, bevel=0)
    p.tube([(1.2 + 0.65 * cos(2 * pi * k / 20), 2 + 0.65 * sin(2 * pi * k / 20), 5.9) for k in range(21)], 0.06, C, n=6)


@piece("play", "playhoopScore")
def _(p):
    pixels(p, ["###.###", "#.#.#.#", "#.#.#.#", "#.#.#.#", "###.###"], (0.74, 1.4, 8.36), 0.16, 0.05, "#")


@piece("play", "playhoopNet")
def _(p):
    for k in range(12):
        a, b = 2 * pi * k / 12, 2 * pi * (k + 1) / 12
        for u, v in ((a, b), (b, a)):
            p.tube([(1.2 + 0.64 * cos(u), 2 + 0.64 * sin(u), 5.88), (1.2 + 0.4 * cos(v), 2 + 0.4 * sin(v), 4.9)], 0.025, C, n=4)


@piece("play", "playhoopBall")
def _(p):
    for x, y in ((3.0, 1.0), (3.05, 2.0), (2.95, 3.0), (2.1, 1.5), (2.1, 2.6)):
        ball(p, x, y, 1.5 - (x - 2.1) * 0.12, 0.46, nu=16, nv=10)


# ---- pixel star lamp

STAR = [".....#.....", "....###....", "....###....", "###########", ".#########.", "..#######..", "..#######..", ".####.####.", ".##.....##."]


@piece("play", "playlampStar")
def _(p):
    pixels(p, STAR, (1.7, 0.35, 2.6), 0.3, 0.6, "#")


@piece("play", "playlampBase")
def _(p):
    p.box(1.0, 1.0, 0, 3.0, 3.0, 0.3, C, bevel=0.05)
    p.box(1.4, 1.4, 0.3, 2.6, 2.6, 0.6, C, bevel=0.05)
    p.box(1.85, 1.85, 0.5, 2.15, 2.15, 3.4, C, bevel=0.03)


@piece("play", "playlampShine")
def _(p):
    pixels(p, ["...........", "...........", ".....#.....", "..###......", "...##......", "...#.......", "...........", "...........", "..........."], (2.28, 0.35, 2.6), 0.3, 0.06, "#")


# ---- token machine

@piece("play", "playtokenBody")
def _(p):
    p.box(0.3, 0.5, 0, 2.5, 3.5, 6.4, C, bevel=0.15)
    p.box(0.3, 0.35, 6.3, 2.7, 3.65, 7.4, C, bevel=0.2)


@piece("play", "playtokenPanel")
def _(p):
    p.box(2.44, 0.85, 3.3, 2.58, 3.15, 5.9, C, bevel=0.04)
    p.box(2.44, 1.1, 0.9, 2.6, 2.9, 2.1, C, bevel=0.05)


@piece("play", "playtokenGold")
def _(p):
    spun(p, (2.55, 2, 4.95), (1, 0, 0), [(0, 0), (0.7, 0), (0.7, 0.12), (0.55, 0.12), (0.55, 0.08), (0, 0.08)], n=24)
    p.box(2.4, 1.0, 0.75, 3.2, 3.0, 0.95, C, bevel=0.05)
    for y, z in ((1.4, 1.02), (1.9, 1.0), (2.4, 1.04), (2.1, 1.12)):
        p.lathe(2.9, y, [(0, z - 0.06), (0.26, z - 0.06), (0.26, z + 0.04), (0, z + 0.04)], C, n=14)


@piece("play", "playtokenStamp")
def _(p):
    pixels(p, ["..#..", "#####", ".###.", ".#.#."], (2.6, 1.6, 4.63), 0.16, 0.1, "#")


@piece("play", "playtokenGlow")
def _(p):
    for k in range(6):
        ball(p, 2.72, 0.75 + k * 0.5, 6.85, 0.14, nu=8, nv=6)
    p.box(2.56, 1.4, 3.6, 2.64, 2.6, 3.85, C, bevel=0)


# ---- race seat

@piece("play", "playracerShell")
def _(p):
    p.box(0.3, 0.7, 0.0, 3.9, 3.3, 0.5, C, bevel=0.15)
    p.box(3.2, 0.6, 0.4, 3.9, 3.4, 2.3, C, bevel=0.2)
    p.box(3.35, 0.5, 2.2, 3.9, 3.5, 4.1, C, bevel=0.15)


@piece("play", "playracerSeat")
def _(p):
    p.puff(0.5, 0.75, 0.6, 2.5, 3.25, 1.9, C, e=0.4)
    p.puff(0.25, 0.75, 1.2, 1.0, 3.25, 5.4, C, e=0.4, rot=("Y", -8))


@piece("play", "playracerStripe")
def _(p):
    for y in (1.55, 2.2):
        p.puff(0.32, y, 1.3, 1.08, y + 0.25, 5.46, C, e=0.4, rot=("Y", -8), nu=12, nv=10)
    for y in (0.62, 3.2):
        p.puff(0.6, y - 0.05, 0.9, 2.4, y + 0.25, 2.4, C, e=0.5, nu=14, nv=8)


@piece("play", "playracerScreen")
def _(p):
    p.box(3.27, 0.75, 2.45, 3.39, 3.25, 3.9, C, bevel=0.03)


@piece("play", "playracerRoad")
def _(p):
    slab(p, [(1.1, 2.5), (2.9, 2.5), (2.12, 3.3), (1.88, 3.3)], 3.22, 3.28)


@piece("play", "playracerWheel")
def _(p):
    spun_pts = [(2.95 - 0.16 * sin(2 * pi * k / 20), 2 + 0.5 * cos(2 * pi * k / 20), 2.35 + 0.42 * sin(2 * pi * k / 20)) for k in range(21)]
    p.tube(spun_pts, 0.09, C, n=8)
    p.tube([(2.95, 1.55, 2.35), (2.95, 2.45, 2.35)], 0.07, C, n=6)
    p.tube([(2.95, 2, 2.35), (3.3, 2, 2.1)], 0.1, C, n=8)


# ---- pixel carpet: a winding road through the levels

@piece("play", "playrugBase")
def _(p):
    p.box(0.2, 0.2, 0, 7.8, 7.8, 0.12, C, bevel=0.02)


HEART_RUG = ["................", "..###......###..", ".#...#....#...#.", "#.....#..#.....#", "#......##......#", "#..............#", "#..............#", ".#............#.", "..#..........#..", "...#........#...", "....#......#....", ".....#....#.....", "......#..#......", ".......##.......", "................", "................"]


@piece("play", "playrugLine")
def _(p):
    pixels(p, HEART_RUG, (0.8, 0.8, 0.1), 0.4, 0.06, "#", flat=True)
    for a, b, c, d in ((0.2, 0.2, 7.8, 0.5), (0.2, 7.5, 7.8, 7.8), (0.2, 0.2, 0.5, 7.8), (7.5, 0.2, 7.8, 7.8)):
        p.box(a, b, 0.1, c, d, 0.16, C, bevel=0)


@piece("play", "playrugFill")
def _(p):
    rows = []
    for row in HEART_RUG:
        on = [k for k, c in enumerate(row) if c == "#"]
        out = ["."] * 16
        if on:
            for k in range(on[0], on[-1] + 1):
                if row[k] == ".":
                    out[k] = "o"
        rows.append("".join(out))
    rows[1] = "." * 16
    rows[2] = "..ooo......ooo.."
    rows[3] = ".ooooo....ooooo."
    pixels(p, rows, (0.8, 0.8, 0.1), 0.4, 0.05, "o", flat=True)


# ---- shelf of game cartridges and a helmet-free robot toy (two tiles)

@piece("play", "playshelfFrame")
def _(p):
    for y in (0.2, 7.5):
        p.box(0.2, y, 0, 1.9, y + 0.3, 7.6, C, bevel=0.05)
    for z in (0.2, 2.6, 5.0, 7.3):
        p.box(0.2, 0.2, z, 1.9, 7.8, z + 0.28, C, bevel=0.05)
    p.box(0.2, 0.3, 0.3, 0.35, 7.7, 7.5, C, bevel=0)


def carts(p, want):
    rnd = random.Random(8)
    for z in (0.48, 2.88):
        y, k = 0.65, 0
        while y < 7.2:
            w = rnd.choice((0.3, 0.36, 0.42))
            h = rnd.choice((1.45, 1.6, 1.75))
            if k % 3 == want and not (z > 2 and 3.2 < y < 5.0):
                p.box(0.5, y, z, 1.65, y + w - 0.04, z + h, C, bevel=0.04)
            y += w
            k += 1


@piece("play", "playshelfA")
def _(p):
    carts(p, 0)


@piece("play", "playshelfB")
def _(p):
    carts(p, 1)


@piece("play", "playshelfC")
def _(p):
    carts(p, 2)
    # a little console with its pad on the middle shelf
    p.box(0.6, 3.5, 2.88, 1.7, 4.9, 3.35, C, bevel=0.08)


@piece("play", "playshelfCup")
def _(p):
    for y, s in ((1.5, 1.0), (4.0, 1.25), (6.5, 1.0)):
        z = 5.28
        p.lathe(1.05, y, [(0, z), (0.4 * s, z), (0.4 * s, z + 0.22 * s), (0.12 * s, z + 0.32 * s), (0.12 * s, z + 0.6 * s), (0.42 * s, z + 0.9 * s), (0.5 * s, z + 1.4 * s), (0.42 * s, z + 1.4 * s), (0, z + 0.9 * s)], C, n=18)
        for q in (-1, 1):
            p.tube([(1.05, y + q * 0.45 * s, z + 1.3 * s), (1.05, y + q * 0.75 * s, z + 1.2 * s), (1.05, y + q * 0.4 * s, z + 0.85 * s)], 0.05 * s, C, n=6)


# =================================================================== COTTAGE
# Flowers, ruffles, painted wood and a kettle that is always warm.

def daisy(p, at, nrm, r, part):
    """A flat flower on a surface; part = "petal" or "heart"."""
    n = Vector(nrm).normalized()
    u = n.orthogonal().normalized()
    v = n.cross(u)
    at = Vector(at)
    if part == "heart":
        q = at + n * r * 0.12
        ball(p, q.x, q.y, q.z, r * 0.34, squash=0.9, nu=8, nv=5)
        return
    for k in range(6):
        a = 2 * pi * k / 6
        d = u * cos(a) + v * sin(a)
        b = bmesh.new()
        m = at + d * r * 0.6
        s = n.cross(d)
        pts = [at + d * r * 0.15, m + s * r * 0.26, at + d * r, m - s * r * 0.26]
        f = [b.verts.new(q + n * 0.05) for q in pts]
        g = [b.verts.new(q - n * 0.03) for q in pts]
        b.faces.new(f)
        b.faces.new(g[::-1])
        for i in range(4):
            b.faces.new((f[(i + 1) % 4], f[i], g[i], g[(i + 1) % 4]))
        bmesh.ops.recalc_face_normals(b, faces=b.faces)
        p._take(b, C)


def ruffle(p, pts, z0, z1, out=0.16, waves=1.0):
    """A wavy skirt that follows a line of points (closed)."""
    path = []
    for i in range(len(pts)):
        a, b = Vector(pts[i]), Vector(pts[(i + 1) % len(pts)])
        n = max(2, int((b - a).length / 0.16))
        for k in range(n):
            path.append((a.lerp(b, k / n), (b - a).normalized()))
    bm = bmesh.new()
    top, low = [], []
    for i, (q, d) in enumerate(path):
        nrm = Vector((d.y, -d.x))
        w = out * (0.55 + 0.45 * sin(i * pi / 2 * waves))
        top.append(bm.verts.new((q.x, q.y, z1)))
        low.append(bm.verts.new((q.x + nrm.x * w, q.y + nrm.y * w, z0)))
    for i in range(len(path)):
        j = (i + 1) % len(path)
        bm.faces.new((low[i], low[j], top[j], top[i]))
    p._take(bm, C)


# ---- flowered sofa with a ruffled skirt (two tiles)

@piece("cottage", "cottagesofaBody")
def _(p):
    p.puff(0.35, 0.4, 0.7, 3.7, 7.6, 2.0, C, e=0.3)
    for y0 in (0.95, 4.03):
        cushion(p, 0.95, y0, 1.75, 3.75, y0 + 3.02, 2.65, soft=0.45)
    p.puff(0.2, 0.5, 1.0, 1.25, 4.1, 5.0, C, e=0.5, rot=("Y", -6))
    p.puff(0.2, 3.9, 1.0, 1.25, 7.5, 5.0, C, e=0.5, rot=("Y", -6))
    for y in (0.5, 7.5):
        p.puff(0.5, y - 0.45, 0.8, 3.6, y + 0.45, 3.3, C, e=0.6)


@piece("cottage", "cottagesofaSkirt")
def _(p):
    ruffle(p, [(0.4, 0.3), (3.65, 0.3), (3.65, 7.7), (0.4, 7.7)], 0.05, 1.05)


SOFA_FLOWERS = [((3.82, 1.4, 1.35), (1, 0, 0)), ((3.82, 2.9, 1.35), (1, 0, 0)), ((3.82, 4.6, 1.35), (1, 0, 0)), ((3.82, 6.3, 1.35), (1, 0, 0)),
                ((1.6, 1.6, 2.68), (0, 0, 1)), ((2.9, 2.3, 2.68), (0, 0, 1)), ((1.9, 3.2, 2.68), (0, 0, 1)), ((3.0, 4.8, 2.68), (0, 0, 1)), ((1.9, 5.5, 2.68), (0, 0, 1)), ((2.8, 6.3, 2.68), (0, 0, 1)),
                ((1.3, 1.3, 3.6), (1, 0, 0.1)), ((1.28, 2.5, 4.2), (1, 0, 0.1)), ((1.3, 3.3, 3.4), (1, 0, 0.1)), ((1.3, 4.8, 3.6), (1, 0, 0.1)), ((1.28, 5.8, 4.2), (1, 0, 0.1)), ((1.3, 6.8, 3.5), (1, 0, 0.1)),
                ((2.2, 0.05, 2.1), (0, -1, 0)), ((2.2, 7.95, 2.1), (0, 1, 0)), ((1.6, 0.45, 3.32), (0, 0, 1)), ((2.8, 0.45, 3.28), (0, 0, 1)), ((1.6, 7.5, 3.32), (0, 0, 1)), ((2.8, 7.5, 3.28), (0, 0, 1))]


@piece("cottage", "cottagesofaPetal")
def _(p):
    for at, n in SOFA_FLOWERS:
        daisy(p, at, n, 0.36, "petal")


@piece("cottage", "cottagesofaHeart")
def _(p):
    for at, n in SOFA_FLOWERS:
        daisy(p, at, n, 0.36, "heart")


# ---- painted ladder-back chair with a tied cushion

@piece("cottage", "cottagechairWood")
def _(p):
    for y in (0.85, 3.15):
        p.tube([(0.75, y, 0), (0.75, y, 2.4), (0.5, y, 5.2)], 0.14, C, n=8)
        ball(p, 0.48, y, 5.35, 0.2, nu=10, nv=6)
        p.tube([(3.1, y, 0), (3.1, y, 2.3)], 0.14, C, n=8)
        p.tube([(0.75, y, 0.9), (3.1, y, 0.9)], 0.08, C, n=6)
    p.tube([(3.1, 0.85, 1.2), (3.1, 3.15, 1.2)], 0.08, C, n=6)
    for z, x in ((3.2, 0.68), (4.0, 0.6), (4.75, 0.54)):
        n = 8
        b = []
        for k in range(n + 1):
            t = k / n
            b.append((0.85 + 2.3 * t, z + 0.3 * sin(pi * t)))
        slab(p, b + [(q[0], q[1] - 0.42) for q in b[::-1]], x - 0.06, x + 0.08)
    p.box(0.6, 0.7, 2.15, 3.3, 3.3, 2.4, C, bevel=0.08)


@piece("cottage", "cottagechairCushion")
def _(p):
    cushion(p, 0.85, 0.85, 2.38, 3.2, 3.15, 2.85, soft=0.5)
    ruffle(p, [(0.95, 0.95), (3.1, 0.95), (3.1, 3.05), (0.95, 3.05)], 2.3, 2.6, out=0.28)


@piece("cottage", "cottagechairHeart")
def _(p):
    n = 24
    pts = []
    for k in range(n):
        t = 2 * pi * k / n
        pts.append((2 + 0.026 * 16 * sin(t) ** 3, 4.2 + 0.026 * (13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t))))
    slab(p, pts, 0.64, 0.78)


# ---- round table with a lace cloth and tea for two

@piece("cottage", "cottagetableCloth")
def _(p):
    n = 48
    b = bmesh.new()
    rows = []
    for r, z, w in ((0.0, 3.5, 0), (1.5, 3.5, 0), (1.62, 3.42, 0), (1.75, 2.6, 0.06), (1.9, 1.5, 0.13)):
        if r == 0:
            mid = b.verts.new((2, 2, z))
            continue
        rows.append([b.verts.new((2 + (r + w * sin(12 * 2 * pi * k / n)) * cos(2 * pi * k / n), 2 + (r + w * sin(12 * 2 * pi * k / n)) * sin(2 * pi * k / n), z)) for k in range(n)])
    for k in range(n):
        b.faces.new((mid, rows[0][k], rows[0][(k + 1) % n]))
    for q0, q1 in zip(rows, rows[1:]):
        for k in range(n):
            j = (k + 1) % n
            b.faces.new((q0[k], q1[k], q1[j], q0[j]))
    p._take(b, C)


@piece("cottage", "cottagetableLace")
def _(p):
    n = 48
    for k in range(24):
        a = 2 * pi * k / 24
        r = 1.92
        ball(p, 2 + r * cos(a), 2 + r * sin(a), 1.45, 0.16, nu=8, nv=5)
    p.lathe(2, 2, [(0, 3.5), (1.1, 3.5), (1.1, 3.54), (0, 3.54)], C, n=30)
    for x, y in ((2.95, 1.2), (1.1, 2.9)):  # saucers
        p.lathe(x, y, [(0, 3.5), (0.2, 3.5), (0.36, 3.6), (0, 3.58)], C, n=16)


@piece("cottage", "cottagetableLeg")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.1, 0), (1.1, 0.15), (0.35, 0.4), (0.2, 0.7), (0.2, 3.4), (0, 3.4)], C, n=18)


@piece("cottage", "cottagetableTea")
def _(p):
    p.puff(1.6, 1.6, 3.54, 2.4, 2.4, 4.25, C, e=0.85, nu=18, nv=10)
    p.lathe(2, 2, [(0, 4.2), (0.25, 4.2), (0.2, 4.3), (0.06, 4.33), (0, 4.45)], C, n=12)
    p.tube([(2.35, 2.0, 3.8), (2.65, 2.0, 3.95), (2.75, 2.0, 4.2)], 0.07, C, n=7)
    p.tube([(1.65, 2, 4.1), (1.35, 2, 4.1), (1.35, 2, 3.75), (1.65, 2, 3.7)], 0.05, C, n=6)
    for x, y in ((2.95, 1.2), (1.1, 2.9)):
        p.lathe(x, y, [(0, 3.58), (0.14, 3.58), (0.24, 3.9), (0, 3.86)], C, n=14)


@piece("cottage", "cottagetableCake")
def _(p):
    p.lathe(2.75, 2.75, [(0, 3.54), (0.42, 3.54), (0.42, 3.95), (0, 3.95)], C, n=20)
    for k in range(7):
        a = 2 * pi * k / 7
        ball(p, 2.75 + 0.3 * cos(a), 2.75 + 0.3 * sin(a), 4.0, 0.09, nu=7, nv=5)


# ---- white garden bench (two tiles)

@piece("cottage", "cottagebenchWood")
def _(p):
    for y in (0.4, 7.6):
        for x in (0.8, 3.2):
            p.box(x - 0.16, y - 0.16, 0, x + 0.16, y + 0.16, 3.3 if x > 2 else 4.6, C, bevel=0.04)
        p.box(0.6, y - 0.2, 3.2, 3.5, y + 0.2, 3.42, C, bevel=0.06)
    for k in range(5):
        x = 0.95 + k * 0.5
        p.box(x, 0.3, 1.95, x + 0.4, 7.7, 2.12, C, bevel=0.04)
    for k in range(13):
        y = 0.95 + k * 0.51
        p.box(0.72, y - 0.12, 2.1, 0.86, y + 0.12, 4.4, C, bevel=0.02)
    n = 14
    top = [(0.25 + 7.5 * k / n, 4.45 + 0.75 * sin(pi * k / n)) for k in range(n + 1)]
    slab(p, top + [(y, z - 0.4) for y, z in top[::-1]], 0.64, 0.94)


@piece("cottage", "cottagebenchPillow")
def _(p):
    cushion(p, 0.95, 0.75, 2.1, 1.6, 2.4, 3.6, soft=0.55, rot=("Y", -14))
    cushion(p, 0.95, 5.6, 2.1, 1.6, 7.25, 3.6, soft=0.55, rot=("Y", -14))


@piece("cottage", "cottagebenchFlower")
def _(p):
    for y in (1.2, 1.95, 6.05, 6.8):
        for z in (2.6, 3.2):
            daisy(p, (1.72 - (z - 2.6) * 0.25, y + (0.2 if z > 3 else 0), z), (1, 0, 0.25), 0.24, "petal")


# ---- plate dresser (two tiles)

@piece("cottage", "cottagehutchWood")
def _(p):
    p.box(0.1, 0.3, 0.3, 2.3, 7.7, 3.4, C, bevel=0.06)
    p.box(0.1, 0.5, 3.4, 0.3, 7.5, 8.0, C, bevel=0.02)
    for y in (0.45, 7.3):
        p.box(0.1, y, 3.4, 1.4, y + 0.25, 8.0, C, bevel=0.04)
    for z in (5.0, 6.5):
        p.box(0.1, 0.5, z, 1.4, 7.5, z + 0.16, C, bevel=0.03)
    p.box(0.0, 0.25, 7.9, 1.6, 7.75, 8.2, C, bevel=0.08)
    n = 24
    edge = [(0.35 + 7.3 * k / n, 7.7 - 0.22 * abs(sin(pi * 6 * k / n))) for k in range(n + 1)]
    slab(p, edge + [(7.65, 8.0), (0.35, 8.0)], 1.36, 1.46)
    for x, y in ((0.4, 0.6), (2.0, 0.6), (0.4, 7.4), (2.0, 7.4)):
        ball(p, x, y, 0.22, 0.24, nu=10, nv=6)


@piece("cottage", "cottagehutchTop")
def _(p):
    p.box(0.0, 0.1, 3.35, 2.55, 7.9, 3.6, C, bevel=0.07)
    for k in range(3):
        y = 0.55 + k * 2.36
        p.box(2.26, y, 2.6, 2.38, y + 2.18, 3.2, C, bevel=0.04)
        p.box(2.26, y, 0.55, 2.38, y + 2.18, 2.45, C, bevel=0.04)


@piece("cottage", "cottagehutchKnob")
def _(p):
    for k in range(3):
        y = 0.55 + k * 2.36
        ball(p, 2.46, y + 1.09, 2.9, 0.12, nu=8, nv=6)
        ball(p, 2.46, y + 1.9, 1.5, 0.12, nu=8, nv=6)


@piece("cottage", "cottagehutchPlate")
def _(p):
    for z in (5.2, 6.7):
        for k in range(5):
            spun(p, (0.45, 1.2 + k * 1.4, z + 0.52), (1, 0, 0.2), [(0, 0), (0.5, 0.05), (0.54, 0.12), (0, 0.06)], n=20)
    for k in range(4):
        y = 1.3 + k * 1.8
        p.lathe(1.0, y, [(0, 3.6), (0.2, 3.6), (0.34, 4.1), (0, 4.05)], C, n=14)


@piece("cottage", "cottagehutchBlue")
def _(p):
    for z in (5.2, 6.7):
        for k in range(5):
            at = Vector((0.45, 1.2 + k * 1.4, z + 0.52)) + Vector((1, 0, 0.2)).normalized() * 0.1
            spun(p, tuple(at), (1, 0, 0.2), [(0, 0), (0.26, 0.0), (0.26, 0.04), (0, 0.04)], n=14)
    p.lathe(1.1, 6.9, [(0, 3.6), (0.25, 3.6), (0.42, 4.0), (0.3, 4.5), (0.36, 4.7), (0, 4.7)], C, n=16)


@piece("cottage", "cottagehutchFlower")
def _(p):
    rnd = random.Random(3)
    for k in range(9):
        a = rnd.uniform(0, 2 * pi)
        r = rnd.uniform(0.0, 0.4)
        ball(p, 1.1 + r * cos(a), 6.9 + r * sin(a), 4.95 - r * 0.3 + rnd.uniform(0, 0.15), 0.18, nu=8, nv=5)


# ---- tulip lamp

@piece("cottage", "cottagelampStem")
def _(p):
    p.tube([(2, 2, 0.8), (2.1, 2, 3.0), (1.95, 2, 5.4), (2.0, 2, 5.9)], 0.11, C, n=8)
    leaf(p, (2.05, 2, 1.2), (0.6, 0.5, 1.2), 2.4, 0.75, bend=0.15)
    leaf(p, (2.05, 2, 1.2), (-0.3, -0.8, 1.2), 2.1, 0.7, bend=0.15)


@piece("cottage", "cottagelampPot")
def _(p):
    p.lathe(2, 2, [(0, 0), (0.75, 0), (1.0, 1.0), (1.1, 1.0), (1.1, 1.3), (0.92, 1.3), (0.9, 1.15), (0, 1.15)], C, n=24)


@piece("cottage", "cottagelampPetal")
def _(p):
    for k in range(6):
        a = 2 * pi * k / 6
        o = 0.12 if k % 2 else 0.0
        b = bmesh.new()
        rows = []
        for t in range(7):
            u = t / 6
            r = 0.15 + (0.95 - o) * sin(pi * min(1, u * 0.95 + 0.04) * 0.72)
            z = 5.7 + 2.3 * u
            w = 0.72 * sin(pi * (0.12 + 0.86 * u)) + 0.05
            rows.append([b.verts.new((2 + r * cos(a + da * w), 2 + r * sin(a + da * w), z)) for da in (-0.8, -0.4, 0, 0.4, 0.8)])
        for q0, q1 in zip(rows, rows[1:]):
            for i in range(4):
                b.faces.new((q0[i], q0[i + 1], q1[i + 1], q1[i]))
        p._take(b, C)


@piece("cottage", "cottagelampGlow")
def _(p):
    p.puff(1.55, 1.55, 6.2, 2.45, 2.45, 7.7, C, e=0.9, nu=14, nv=10)


# ---- round daisy rug

def daisy_disc(p, R, z0, z1, n=96, petals=12, deep=0.12):
    b = bmesh.new()
    top, low = [], []
    for k in range(n):
        a = 2 * pi * k / n
        r = R * (1 - deep + deep * abs(cos(petals * a / 2)) ** 0.7)
        top.append(b.verts.new((4 + r * cos(a), 4 + r * sin(a), z1)))
        low.append(b.verts.new((4 + r * cos(a), 4 + r * sin(a), z0)))
    b.faces.new(top)
    for k in range(n):
        j = (k + 1) % n
        b.faces.new((low[k], low[j], top[j], top[k]))
    p._take(b, C)
    for f in list(p.bm.faces)[-(n + 1):]:
        f.smooth = False


@piece("cottage", "cottagerugPetal")
def _(p):
    daisy_disc(p, 3.85, 0, 0.12)


@piece("cottage", "cottagerugLine")
def _(p):
    for k in range(12):
        a = 2 * pi * (k + 0.5) / 12
        p.tube([(4 + 1.5 * cos(a), 4 + 1.5 * sin(a), 0.12), (4 + 3.25 * cos(a), 4 + 3.25 * sin(a), 0.12)], 0.05, C, n=4)


@piece("cottage", "cottagerugHeart")
def _(p):
    p.lathe(4, 4, [(0, 0), (1.4, 0), (1.4, 0.17), (0, 0.17)], C, n=36)


# ---- wheelbarrow full of flowers

@piece("cottage", "cottagebarrowWood")
def _(p):
    for y in (1.1, 2.9):
        p.tube([(0.15, y, 1.9), (1.4, y, 1.35), (3.4, 2 + (y - 2) * 0.3, 0.75)], 0.1, C, n=7)
        p.tube([(1.2, y, 1.3), (1.0, y, 0.0)], 0.1, C, n=7)
    b = bmesh.new()
    lo = [b.verts.new(q) for q in ((1.2, 1.1, 1.3), (2.9, 1.4, 1.2), (2.9, 2.6, 1.2), (1.2, 2.9, 1.3))]
    hi = [b.verts.new(q) for q in ((0.75, 0.65, 2.5), (3.5, 0.95, 2.4), (3.5, 3.05, 2.4), (0.75, 3.35, 2.5))]
    b.faces.new(lo[::-1])
    b.faces.new(hi)
    for i in range(4):
        j = (i + 1) % 4
        b.faces.new((lo[i], lo[j], hi[j], hi[i]))
    p._take(b, C)


@piece("cottage", "cottagebarrowWheel")
def _(p):
    p.tube([(3.3 + 0.62 * cos(2 * pi * k / 20), 2, 0.68 + 0.62 * sin(2 * pi * k / 20)) for k in range(21)], 0.09, C, n=6)
    for k in range(6):
        a = pi * k / 3
        p.tube([(3.3, 2, 0.68), (3.3 + 0.6 * cos(a), 2, 0.68 + 0.6 * sin(a))], 0.04, C, n=5)
    for y in (1.1, 2.9):
        p.tube([(0.1, y, 1.92), (0.5, y, 1.74)], 0.14, C, n=8)


@piece("cottage", "cottagebarrowLeaf")
def _(p):
    rnd = random.Random(5)
    for k in range(60):
        x, y = rnd.uniform(1.0, 3.2), rnd.uniform(1.0, 3.0)
        leaf(p, (x, y, 2.45), (rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(0.4, 1.4)), rnd.uniform(0.6, 1.0), 0.35, bend=0.2)


def bouquet(p, seed, n, r=0.26):
    rnd = random.Random(seed)
    for k in range(n):
        x, y = rnd.uniform(1.0, 3.2), rnd.uniform(0.95, 3.05)
        z = 3.0 + rnd.uniform(0, 0.55) - 0.25 * abs(y - 2)
        for j in range(5):
            a = 2 * pi * j / 5
            ball(p, x + r * 0.7 * cos(a), y + r * 0.7 * sin(a), z, r * 0.55, nu=7, nv=5)
        ball(p, x, y, z + 0.08, r * 0.5, nu=7, nv=5)


@piece("cottage", "cottagebarrowPink")
def _(p):
    bouquet(p, 1, 8)


@piece("cottage", "cottagebarrowYellow")
def _(p):
    bouquet(p, 2, 6)


@piece("cottage", "cottagebarrowBlue")
def _(p):
    bouquet(p, 4, 6, 0.22)


# ---- wood stove with a kettle

@piece("cottage", "cottagestoveIron")
def _(p):
    p.puff(0.7, 0.6, 0.7, 3.2, 3.4, 3.3, C, e=0.35)
    p.lathe(1.95, 2, [(0, 3.2), (1.35, 3.2), (1.4, 3.32), (1.3, 3.45), (0, 3.45)], C, n=26)
    p.tube([(1.2, 2, 3.4), (1.2, 2, 8.8)], 0.32, C, n=14)
    p.lathe(1.2, 2, [(0.3, 5.9), (0.42, 5.9), (0.42, 6.15), (0.3, 6.15)], C, n=16)
    for x, y in ((1.0, 0.95), (2.9, 0.95), (1.0, 3.05), (2.9, 3.05)):
        p.tube([(x, y, 0.9), (x + (0.15 if x > 2 else -0.1), y + (0.12 if y > 2 else -0.12), 0)], 0.15, C, n=7)


@piece("cottage", "cottagestoveDoor")
def _(p):
    arc_band(p, 3.12, 3.3, 2, 1.95, 0.72, 0.9, 0, 2 * pi, n=24)
    p.box(3.14, 1.92, 1.25, 3.28, 2.08, 2.65, C, bevel=0.02)
    p.box(3.14, 1.3, 1.87, 3.28, 2.7, 2.03, C, bevel=0.02)
    p.tube([(3.3, 2.95, 1.8), (3.5, 2.95, 1.8), (3.5, 2.95, 2.2)], 0.06, C, n=6)


@piece("cottage", "cottagestoveFire")
def _(p):
    spun(p, (3.14, 2, 1.95), (1, 0, 0), [(0, 0), (0.75, 0), (0.75, 0.1), (0, 0.1)], n=24)


@piece("cottage", "cottagestoveKettle")
def _(p):
    p.lathe(2.45, 2, [(0, 3.45), (0.5, 3.45), (0.58, 3.7), (0.42, 4.1), (0.2, 4.2), (0.08, 4.35), (0, 4.4)], C, n=18)
    p.tube([(2.85, 2, 3.75), (3.2, 2, 3.95), (3.3, 2, 4.15)], 0.08, C, n=7)
    p.tube([(2.45, 2 + 0.42 * cos(pi * k / 8), 4.1 + 0.6 * sin(pi * k / 8)) for k in range(9)], 0.05, C, n=6)


# ---- birdhouse on a post

@piece("cottage", "cottagebirdWood")
def _(p):
    p.tube([(2, 2, 0), (2, 2, 4.6)], 0.16, C, n=8)
    p.lathe(2, 2, [(0, 0), (0.8, 0), (0.7, 0.25), (0.2, 0.4), (0, 0.4)], C, n=16)
    slab(p, [(1.1, 4.6), (2.9, 4.6), (2.9, 6.2), (2.0, 7.1), (1.1, 6.2)], 1.2, 2.8)
    p.box(0.95, 0.9, 4.5, 3.25, 3.1, 4.7, C, bevel=0.05)


@piece("cottage", "cottagebirdRoof")
def _(p):
    for s in (-1, 1):
        for k in range(4):  # shingles
            t0, t1 = k / 4, (k + 1) / 4 + 0.06
            y0, y1 = 2 + s * 1.3 * t0, 2 + s * 1.3 * t1
            z0, z1 = 7.38 - 1.3 * t0, 7.38 - 1.3 * t1
            b = bmesh.new()
            h = 0.16
            v = [b.verts.new(q) for q in ((1.0, y0, z0), (3.0, y0, z0), (3.0, y1, z1), (1.0, y1, z1), (1.0, y0, z0 - h), (3.0, y0, z0 - h), (3.0, y1, z1 - h), (1.0, y1, z1 - h))]
            for f in ((0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)):
                b.faces.new([v[i] for i in f])
            bmesh.ops.recalc_face_normals(b, faces=b.faces)
            p._take(b, C)


@piece("cottage", "cottagebirdHole")
def _(p):
    spun(p, (2.78, 2, 5.75), (1, 0, 0), [(0, 0), (0.33, 0), (0.33, 0.06), (0, 0.06)], n=18)


@piece("cottage", "cottagebirdBird")
def _(p):
    ball(p, 3.0, 2.55, 5.05, 0.32, nu=12, nv=8)
    ball(p, 3.12, 2.5, 5.45, 0.23, nu=12, nv=8)
    p.box(2.4, 2.45, 4.95, 2.85, 2.7, 5.05, C, bevel=0.03, rot=("Y", 14))


@piece("cottage", "cottagebirdBeak")
def _(p):
    spun(p, (3.3, 2.48, 5.45), (1, 0, 0), [(0.08, 0), (0, 0.2)], n=8)
    p.tube([(2.75, 2, 5.15), (3.2, 2, 5.15)], 0.06, C, n=6)


# ---- wishing well (two by two)

@piece("cottage", "cottagewellStone")
def _(p):
    rnd = random.Random(7)
    for row in range(3):
        n = 14
        for k in range(n):
            a0 = 2 * pi * (k + (0.5 if row % 2 else 0)) / n
            b = bmesh.new()
            g, r0, r1 = 0.035, 1.75, 2.5 + rnd.uniform(-0.07, 0.07)
            z0, z1 = row * 0.8, row * 0.8 + 0.75
            a1, a2 = a0 + g, a0 + 2 * pi / n - g
            am = (a1 + a2) / 2
            lo, hi = [], []
            for r, a in ((r0, a1), (r1, a1), (r1 + 0.06, am), (r1, a2), (r0, a2)):
                lo.append(b.verts.new((4 + r * cos(a), 4 + r * sin(a), z0)))
                hi.append(b.verts.new((4 + r * cos(a), 4 + r * sin(a), z1)))
            b.faces.new(hi)
            b.faces.new(lo[::-1])
            for i in range(5):
                j = (i + 1) % 5
                b.faces.new((lo[i], lo[j], hi[j], hi[i]))
            p._take(b, C)
            for f in list(p.bm.faces)[-7:]:
                f.smooth = False


@piece("cottage", "cottagewellMortar")
def _(p):
    p.lathe(4, 4, [(0, 0), (2.42, 0), (2.42, 1.9), (0, 1.9)], C, n=36)


@piece("cottage", "cottagewellWater")
def _(p):
    p.lathe(4, 4, [(0, 1.88), (1.76, 1.88), (1.76, 1.98), (0, 1.98)], C, n=30)


@piece("cottage", "cottagewellWood")
def _(p):
    for y in (1.85, 6.15):
        p.box(3.8, y - 0.2, 0.0, 4.2, y + 0.2, 7.4, C, bevel=0.05)
    p.tube([(4, 1.6, 5.2), (4, 6.4, 5.2)], 0.2, C, n=10)
    p.tube([(4, 6.4, 5.2), (4, 6.8, 5.2), (4.6, 6.8, 5.2), (4.6, 7.1, 5.2)], 0.08, C, n=6)
    # the bucket
    p.lathe(4, 4, [(0, 3.1), (0.4, 3.1), (0.55, 3.9), (0.46, 3.9), (0.36, 3.2), (0, 3.2)], C, n=16)


@piece("cottage", "cottagewellRope")
def _(p):
    p.lathe(0, 0, [(0.2, -0.8), (0.32, -0.75), (0.32, 0.75), (0.2, 0.8)], C, n=14, matrix=along(4, 4, 5.2, (0, 1, 0)))
    p.tube([(4.3, 4, 5.2), (4.3, 4, 4.5), (4, 4, 4.4)], 0.05, C, n=5)
    p.tube([(4, 4 + 0.5 * cos(pi * k / 8), 3.85 + 0.55 * sin(pi * k / 8)) for k in range(9)], 0.04, C, n=5)


@piece("cottage", "cottagewellRoof")
def _(p):
    for s in (-1, 1):
        for k in range(5):
            t0, t1 = k / 5, (k + 1) / 5 + 0.05
            x0, x1 = 4 + s * 2.6 * t0, 4 + s * 2.6 * t1
            z0, z1 = 8.9 - 2.0 * t0, 8.9 - 2.0 * t1
            for j in range(7):
                y0 = 1.2 + j * 0.8 + (0.0)
                b = bmesh.new()
                h, g = 0.16, 0.03
                v = [b.verts.new(q) for q in ((x0, y0 + g, z0), (x0, y0 + 0.8 - g, z0), (x1, y0 + 0.8 - g, z1), (x1, y0 + g, z1), (x0, y0 + g, z0 - h), (x0, y0 + 0.8 - g, z0 - h), (x1, y0 + 0.8 - g, z1 - h), (x1, y0 + g, z1 - h))]
                for f in ((0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)):
                    b.faces.new([v[i] for i in f])
                bmesh.ops.recalc_face_normals(b, faces=b.faces)
                p._take(b, C)


@piece("cottage", "cottagewellVine")
def _(p):
    rnd = random.Random(11)
    for k in range(70):
        t = rnd.random()
        a = -0.6 + 1.9 * t
        z = 0.3 + rnd.uniform(0, 1) * (2.2 - 1.2 * abs(2 * t - 1))
        leaf(p, (4 + 2.5 * cos(a), 4 + 2.5 * sin(a), z), (cos(a) + rnd.uniform(-0.8, 0.8), sin(a) + rnd.uniform(-0.8, 0.8), rnd.uniform(-0.3, 0.6)), 0.55, 0.4, bend=0.25)
    for k in range(30):
        z = 0.4 + 5.5 * k / 30
        a = k * 1.3
        leaf(p, (4 + 0.25 * cos(a), 6.15 + 0.25 * sin(a), z), (cos(a), sin(a), 0.2), 0.5, 0.36, bend=0.25)


# The tulip's petals, seen from both sides (goes out with the next set).

@piece("tiki", "cottagelampPetals")
def _(p):
    for k in range(6):
        a = 2 * pi * k / 6
        o = 0.12 if k % 2 else 0.0
        b = bmesh.new()
        shells = []
        for off in (0.0, -0.06):
            rows = []
            for t in range(7):
                u = t / 6
                r = 0.15 + off + (0.95 - o) * sin(pi * min(1, u * 0.95 + 0.04) * 0.72)
                w = 0.72 * sin(pi * (0.12 + 0.86 * u)) + 0.05
                rows.append([b.verts.new((2 + r * cos(a + da * w), 2 + r * sin(a + da * w), 5.7 + 2.3 * u)) for da in (-0.8, -0.4, 0, 0.4, 0.8)])
            shells.append(rows)
        for s, rows in enumerate(shells):
            for q0, q1 in zip(rows, rows[1:]):
                for i in range(4):
                    f = (q0[i], q0[i + 1], q1[i + 1], q1[i])
                    b.faces.new(f if s == 0 else f[::-1])
        p._take(b, C)


# ================================================================== TROPICAL
# Bamboo, rattan, big leaves and a sea breeze.

def bamboo(p, a, b, r=0.14, joints=None):
    """A cane with its knots."""
    a, b = Vector(a), Vector(b)
    L = (b - a).length
    n = joints if joints is not None else max(1, int(L / 1.3))
    p.tube([tuple(a), tuple(b)], r, C, n=8)
    d = (b - a).normalized()
    for k in range(n):
        q = a + (b - a) * ((k + 0.5) / n)
        m = along(q.x, q.y, q.z, d)
        p.lathe(0, 0, [(0, -0.06), (r * 1.25, -0.04), (r * 1.25, 0.04), (0, 0.06)], C, n=8, matrix=m)


def thick_leaf(p, at, direction, length, width, bend=0.25, fold=0.18):
    """A leaf you can see from above and from below."""
    d = Vector(direction).normalized()
    side = d.cross(Vector((0, 0, 1)))
    side = side.normalized() if side.length > 0.01 else Vector((0, 1, 0))
    up = side.cross(d)
    at = Vector(at)
    b = bmesh.new()
    skins = []
    for off in (0.03, -0.03):
        rows = []
        for t, w in ((0.0, 0.15), (0.2, 0.75), (0.45, 1.0), (0.7, 0.85), (0.9, 0.4), (1.0, 0.05)):
            mid = at + d * length * t - Vector((0, 0, 1)) * bend * length * t * t + up * off
            rows.append([b.verts.new(mid + side * width * w / 2 + up * width * fold * w), b.verts.new(mid), b.verts.new(mid - side * width * w / 2 + up * width * fold * w)])
        skins.append(rows)
    for s, rows in enumerate(skins):
        for r0, r1 in zip(rows, rows[1:]):
            for i in range(2):
                f = (r0[i], r0[i + 1], r1[i + 1], r1[i])
                b.faces.new(f if s == 0 else f[::-1])
    p._take(b, C)


# ---- bamboo sofa (two tiles)

@piece("tiki", "tikisofaCane")
def _(p):
    for y in (0.4, 7.6):
        bamboo(p, (0.6, y, 0), (0.6, y, 4.6), 0.16)
        bamboo(p, (3.4, y, 0), (3.4, y, 3.0), 0.16)
        bamboo(p, (0.45, y, 3.0), (3.65, y, 3.0), 0.15)
        bamboo(p, (0.6, y, 1.2), (3.4, y, 1.2), 0.13)
        bamboo(p, (0.6, y, 3.0), (3.4, y, 1.2), 0.08, 2)
    for z in (1.2, 4.5):
        bamboo(p, (0.6, 0.3, z), (0.6, 7.7, z), 0.16)
    bamboo(p, (3.4, 0.3, 1.2), (3.4, 7.7, 1.2), 0.16)
    for k in range(9):
        y = 1.0 + k * 0.75
        bamboo(p, (0.6, y, 1.2), (0.6, y, 4.5), 0.08, 2)


@piece("tiki", "tikisofaCushion")
def _(p):
    for y0 in (0.62, 4.04):
        cushion(p, 0.85, y0, 1.35, 3.65, y0 + 3.34, 2.35, soft=0.45)
        cushion(p, 0.72, y0 + 0.1, 2.2, 1.4, y0 + 3.24, 4.3, soft=0.5, rot=("Y", -8))


@piece("tiki", "tikisofaLeaf")
def _(p):
    for y0 in (0.62, 4.04):
        for dy, tilt in ((0.9, 0.35), (2.3, -0.3)):
            thick_leaf(p, (3.45, y0 + dy, 2.4), (-1, tilt, 0.02), 1.7, 0.8, bend=0.0, fold=0.06)
        for dy in (0.85, 2.4):
            thick_leaf(p, (1.62, y0 + dy, 2.55), (-0.14, 0.25 if dy < 1 else -0.25, 1), 1.5, 0.75, bend=0.0, fold=0.0)


# ---- peacock chair

@piece("tiki", "tikichairRattan")
def _(p):
    n = 20
    cz, R = 4.3, 2.35
    for rr, t in ((1.0, 0.13), (0.72, 0.07)):  # the big round back
        pts = []
        for k in range(n + 1):
            a = -0.55 + (pi + 1.1) * k / n
            pts.append((0.65 - 0.35 * sin(a) * rr, 2 + R * 0.8 * rr * cos(a), cz + R * 0.92 * rr * sin(a)))
        p.tube(pts, t, C, n=7)
    for k in range(13):  # the rays
        a = -0.4 + (pi + 0.8) * k / 12
        p.tube([(0.75, 2 + 0.55 * cos(a), 3.2 + 0.35 * sin(a)), (0.65 - 0.35 * sin(a), 2 + R * 0.8 * cos(a), cz + R * 0.92 * sin(a))], 0.05, C, n=5)
    p.lathe(2.2, 2, [(0, 0), (1.2, 0), (1.25, 0.15), (0.75, 1.0), (1.35, 1.9), (1.4, 2.1), (0, 2.1)], C, n=26)
    for s in (-1, 1):
        p.tube([(0.75, 2 + s * 1.55, 3.4), (1.9, 2 + s * 1.5, 3.3), (2.9, 2 + s * 1.1, 2.9), (3.1, 2 + s * 0.9, 2.1)], 0.11, C, n=7)


@piece("tiki", "tikichairWeave")
def _(p):
    n = 18
    cz, R = 4.3, 2.35
    b = bmesh.new()
    skins = []
    for off in (0.0, -0.08):
        rows = []
        for rr in (0.25, 0.5, 0.7):
            rows.append([b.verts.new((0.68 + off - 0.35 * max(0, sin(a)) * rr, 2 + R * 0.8 * rr * cos(a), cz - 0.4 * (1 - rr) + R * 0.92 * rr * sin(a))) for a in [2 * pi * k / n for k in range(n)]])
        mid = b.verts.new((0.7 + off, 2, cz - 0.5))
        skins.append((mid, rows))
    for s, (mid, rows) in enumerate(skins):
        for k in range(n):
            j = (k + 1) % n
            f = (mid, rows[0][k], rows[0][j])
            b.faces.new(f if s == 0 else f[::-1])
            for q0, q1 in zip(rows, rows[1:]):
                f = (q0[k], q1[k], q1[j], q0[j])
                b.faces.new(f if s == 0 else f[::-1])
    p._take(b, C)
    for z in (0.5, 1.4):
        p.lathe(2.2, 2, [(0.85, z - 0.08), (1.08 if z > 1 else 1.06, z - 0.08), (1.08 if z > 1 else 1.06, z + 0.08), (0.85, z + 0.08)], C, n=24)


@piece("tiki", "tikichairCushion")
def _(p):
    p.puff(1.0, 0.8, 2.0, 3.4, 3.2, 2.7, C, e=0.7, nu=26, nv=10)
    p.puff(0.75, 1.2, 2.6, 1.35, 2.8, 4.0, C, e=0.6, rot=("Y", -12), nu=18, nv=10)


# ---- drum stool

@piece("tiki", "tikistoolWood")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.15, 0), (1.2, 0.2), (0.9, 1.2), (1.2, 2.3), (1.2, 2.45), (0, 2.45)], C, n=26)


@piece("tiki", "tikistoolSkin")
def _(p):
    p.lathe(2, 2, [(0, 2.4), (1.22, 2.4), (1.26, 2.5), (1.2, 2.65), (0.9, 2.72), (0, 2.74)], C, n=26)
    p.lathe(2, 2, [(0, 0.28), (1.2, 0.28), (1.18, 0.42), (0, 0.42)], C, n=26)


@piece("tiki", "tikistoolRope")
def _(p):
    n = 12
    for k in range(n):
        a, m, c = 2 * pi * k / n, 2 * pi * (k + 0.5) / n, 2 * pi * (k + 1) / n
        for u, v in ((a, m), (c, m)):
            um = (u + v) / 2
            p.tube([(2 + 1.22 * cos(u), 2 + 1.22 * sin(u), 2.4), (2 + 0.99 * cos(um), 2 + 0.99 * sin(um), 1.3), (2 + 1.2 * cos(v), 2 + 1.2 * sin(v), 0.4)], 0.045, C, n=5)


# ---- surfboard table (two tiles)

def board_outline(L, W, n=18, cut=0.0):
    pts = []
    for k in range(n + 1):
        t = -1 + 2 * k / n
        pts.append((t * L / 2, W / 2 * (1 - abs(t) ** 2.4) ** 0.6 if abs(t) < 1 else 0.0))
    return pts


def flat_board(p, cx, cy, z0, z1, L, W, band=None):
    pts = board_outline(L, W, 120 if band else 20)
    if band:
        pts = [(y, x) for y, x in pts if band[0] <= y <= band[1]]
    loop = [(cx + x, cy + y) for y, x in pts] + [(cx - x, cy + y) for y, x in pts[::-1] if x > 0.001]
    if band:
        loop = [(cx + x, cy + y) for y, x in pts] + [(cx - x, cy + y) for y, x in pts[::-1]]
    b = bmesh.new()
    lo = [b.verts.new((x, y, z0)) for x, y in loop]
    hi = [b.verts.new((x, y, z1)) for x, y in loop]
    b.faces.new(hi)
    b.faces.new(lo[::-1])
    for i in range(len(loop)):
        j = (i + 1) % len(loop)
        b.faces.new((lo[i], lo[j], hi[j], hi[i]))
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C)
    for f in list(p.bm.faces)[-(len(loop) + 2):]:
        f.smooth = False


@piece("tiki", "tikitableBoard")
def _(p):
    flat_board(p, 2, 4, 1.75, 2.0, 7.4, 2.7)


@piece("tiki", "tikitableStripe")
def _(p):
    for a, b in ((-2.5, -2.0), (-1.75, -1.5), (2.0, 2.5)):
        flat_board(p, 2, 4, 1.99, 2.04, 7.4, 2.7, band=(a, b))
    p.box(1.95, 0.5, 1.99, 2.05, 7.5, 2.03, C, bevel=0)


@piece("tiki", "tikitableLegs")
def _(p):
    for y in (2.3, 5.7):
        bamboo(p, (1.1, y, 0), (2.7, y, 1.75), 0.13, 2)
        bamboo(p, (2.9, y, 0), (1.3, y, 1.75), 0.13, 2)
    bamboo(p, (2, 2.3, 0.95), (2, 5.7, 0.95), 0.1)


@piece("tiki", "tikitableCoconut")
def _(p):
    for x, y in ((1.7, 3.3), (2.3, 4.6)):
        p.lathe(x, y, [(0, 2.0), (0.3, 2.05), (0.42, 2.35), (0.34, 2.68), (0.28, 2.68), (0, 2.6)], C, n=16)


@piece("tiki", "tikitableMilk")
def _(p):
    for x, y in ((1.7, 3.3), (2.3, 4.6)):
        p.lathe(x, y, [(0, 2.6), (0.29, 2.6), (0.29, 2.66), (0, 2.66)], C, n=14)
        p.tube([(x + 0.1, y, 2.6), (x + 0.3, y + 0.1, 3.25)], 0.045, C, n=5)


@piece("tiki", "tikitableFlower")
def _(p):
    for x, y in ((1.7, 3.3), (2.3, 4.6)):
        for k in range(5):
            a = 2 * pi * k / 5
            ball(p, x - 0.22 + 0.13 * cos(a), y - 0.1 + 0.13 * sin(a), 2.74, 0.1, nu=7, nv=5)


# ---- juice hut with a thatched roof (two tiles)

@piece("tiki", "tikihutCane")
def _(p):
    for k in range(18):  # the counter's front of upright canes
        y = 0.45 + k * 0.418
        p.tube([(2.95, y, 0.1), (2.95, y, 3.0)], 0.2, C, n=8)
    for x, y in ((0.5, 0.45), (0.5, 7.55), (3.0, 0.3), (3.0, 7.7)):
        bamboo(p, (x, y, 0), (x, y, 6.9), 0.17)
    for y in (0.4, 7.6):
        for k in range(5):
            p.tube([(0.75 + k * 0.45, y, 0.1), (0.75 + k * 0.45, y, 3.0)], 0.2, C, n=7)


@piece("tiki", "tikihutTop")
def _(p):
    p.box(0.4, 0.1, 3.0, 3.65, 7.9, 3.3, C, bevel=0.1)
    p.box(0.5, 0.5, 1.4, 2.6, 7.5, 1.55, C, bevel=0.03)
    for z in (0.5, 2.3):
        p.box(3.08, 0.3, z, 3.2, 7.7, z + 0.2, C, bevel=0.03)


@piece("tiki", "tikihutThatch")
def _(p):
    rnd = random.Random(6)
    for layer, (r0, z0, r1, z1) in enumerate(((1.3, 8.0, 2.4, 6.5), (0.65, 8.7, 1.7, 7.5), (0.0, 9.3, 1.0, 8.3))):
        for s in (-1, 1):
            n = 26
            for k in range(n):
                y = -0.15 + 8.3 * (k + 0.5) / n
                q = rnd.uniform(-0.12, 0.12)
                b = bmesh.new()
                w = 0.2
                pts = [(2 + s * r0, y - w, z0), (2 + s * r0, y + w, z0), (2 + s * (r1 + q), y + w * 0.6 + q, z1 - q), (2 + s * (r1 + q), y - w * 0.6 + q, z1 - q)]
                hi = [b.verts.new(v) for v in pts]
                lo = [b.verts.new((v[0], v[1], v[2] - 0.14)) for v in pts]
                for f in ((0, 1, 2, 3),):
                    b.faces.new([hi[i] for i in f])
                    b.faces.new([lo[i] for i in f[::-1]])
                for i in range(4):
                    j = (i + 1) % 4
                    b.faces.new((lo[i], lo[j], hi[j], hi[i]))
                bmesh.ops.recalc_face_normals(b, faces=b.faces)
                p._take(b, C)


@piece("tiki", "tikihutRidge")
def _(p):
    bamboo(p, (2, -0.2, 9.3), (2, 8.2, 9.3), 0.2)
    for y in (0.3, 7.7):
        bamboo(p, (0.3, y, 6.75), (3.2, y, 6.75), 0.13, 2)
        p.tube([(0.3, y, 6.7), (2, y, 9.15), (3.6, y, 6.9)], 0.1, C, n=6)


@piece("tiki", "tikihutFruit")
def _(p):
    for y, z in ((1.3, 3.3),):
        ball(p, 2.6, y, z + 0.5, 0.46, squash=1.25, nu=14, nv=10)
    p.lathe(2.5, 6.4, [(0, 3.3), (0.3, 3.3), (0.36, 4.5), (0, 4.5)], C, n=14)


@piece("tiki", "tikihutLeaf")
def _(p):
    for k in range(9):
        a = 2 * pi * k / 9
        thick_leaf(p, (2.6, 1.3, 4.25), (cos(a) * 0.5, sin(a) * 0.5, 1.0 + 0.3 * (k % 2)), 0.85, 0.2, bend=0.1)
    ball(p, 2.7, 4.0, 3.62, 0.36, nu=14, nv=8)
    ball(p, 2.9, 4.6, 3.55, 0.28, nu=12, nv=8)


# ---- torch

@piece("tiki", "tikitorchCane")
def _(p):
    bamboo(p, (2, 2, 0.2), (2, 2, 5.6), 0.17, 4)
    for k in range(3):
        a = 2 * pi * k / 3
        bamboo(p, (2 + 0.95 * cos(a), 2 + 0.95 * sin(a), 0), (2, 2, 1.6), 0.1, 1)
    for k in range(10):
        a = 2 * pi * k / 10
        p.tube([(2 + 0.15 * cos(a), 2 + 0.15 * sin(a), 5.2), (2 + 0.52 * cos(a), 2 + 0.52 * sin(a), 6.5)], 0.07, C, n=5)


@piece("tiki", "tikitorchBand")
def _(p):
    for r, z in ((0.24, 5.4), (0.4, 5.95), (0.54, 6.4)):
        p.lathe(2, 2, [(0, z), (r + 0.06, z), (r + 0.08, z + 0.16), (0, z + 0.16)], C, n=18)


@piece("tiki", "tikitorchFlameA")
def _(p):
    p.lathe(2, 2, [(0, 6.45), (0.36, 6.6), (0.46, 7.0), (0.3, 7.6), (0.1, 8.1), (0, 8.3)], C, n=14)


@piece("tiki", "tikitorchFlameB")
def _(p):
    for s in (-1, 1):
        p.lathe(2.1, 2 + s * 0.28, [(0, 6.5), (0.22, 6.65), (0.24, 6.9), (0.1, 7.3), (0, 7.5)], C, n=10)


# ---- two surfboards in a stand

def upright_board(p, y, x0, L, W, band=None, th=0.2, lean=0.12):
    pts = board_outline(L, W, 120 if band else 20)
    if band:
        pts = [(z, q) for z, q in pts if band[0] <= z <= band[1]]
    loop = [(y + q, z) for z, q in pts] + [(y - q, z) for z, q in pts[::-1] if band or q > 0.001]
    b = bmesh.new()
    c = 0.5 + L / 2
    f = [b.verts.new((x0 + th - lean * (z + L / 2), yy, c + z)) for yy, z in loop]
    g = [b.verts.new((x0 - lean * (z + L / 2), yy, c + z)) for yy, z in loop]
    b.faces.new(f)
    b.faces.new(g[::-1])
    for i in range(len(loop)):
        j = (i + 1) % len(loop)
        b.faces.new((f[j], f[i], g[i], g[j]))
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C)
    for q in list(p.bm.faces)[-(len(loop) + 2):]:
        q.smooth = False


@piece("tiki", "tikisurfStand")
def _(p):
    p.box(0.9, 0.2, 0, 2.9, 3.8, 0.3, C, bevel=0.06)
    for y in (0.2, 1.9, 3.5):
        bamboo(p, (2.7, y + 0.1, 0.3), (2.7, y + 0.1, 1.5), 0.1, 1)
    bamboo(p, (2.7, 0.2, 1.5), (2.7, 3.8, 1.5), 0.1, 3)
    for y in (0.3, 3.7):
        bamboo(p, (0.9, y, 0.3), (0.9, y, 5.0), 0.12, 3)
    bamboo(p, (0.9, 0.2, 5.0), (0.9, 3.8, 5.0), 0.12, 3)


@piece("tiki", "tikisurfA")
def _(p):
    upright_board(p, 1.1, 2.1, 8.0, 1.5)


@piece("tiki", "tikisurfAStripe")
def _(p):
    for band in ((-1.6, -0.8), (-0.4, 0.0), (0.4, 1.8)):
        upright_board(p, 1.1, 2.11, 8.0, 1.52, band=band, th=0.23)


@piece("tiki", "tikisurfB")
def _(p):
    upright_board(p, 2.9, 2.1, 7.0, 1.5)


@piece("tiki", "tikisurfBFlower")
def _(p):
    for z, r in ((2.6, 0.5), (4.0, 0.62), (5.5, 0.48)):
        x = 2.36 - 0.12 * (z - 0.5)
        for k in range(5):
            a = 2 * pi * k / 5 + z
            spun(p, (x, 2.9 + r * 0.52 * cos(a), z + r * 0.52 * sin(a)), (1, 0, 0.12), [(0, 0), (r * 0.36, 0), (r * 0.36, 0.06), (0, 0.06)], n=12)


# ---- coconut palm

def palm_trunk(t):
    return Vector((2 + 0.75 * sin(t * 1.5), 2 - 0.35 * t, 1.6 + 6.4 * t))


@piece("tiki", "tikipalmTrunk")
def _(p):
    for k in range(13):
        t = k / 13
        a, b = palm_trunk(t), palm_trunk((k + 1) / 13 + 0.01)
        d = (b - a)
        r = 0.36 - 0.14 * t
        p.lathe(0, 0, [(0, 0), (r * 0.85, 0), (r * 1.12, d.length), (0, d.length)], C, n=12, matrix=along(a.x, a.y, a.z, d))


@piece("tiki", "tikipalmPot")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.0, 0), (1.35, 0.8), (1.3, 1.5), (1.4, 1.75), (1.15, 1.75), (1.1, 1.6), (0, 1.6)], C, n=26)


@piece("tiki", "tikipalmSand")
def _(p):
    p.lathe(2, 2, [(0, 1.55), (1.16, 1.55), (0.9, 1.75), (0, 1.85)], C, n=24)


@piece("tiki", "tikipalmLeaf")
def _(p):
    top = palm_trunk(1.0)
    for k in range(7):
        a = 2 * pi * k / 7 + 0.2
        up = 0.75 if k % 2 else 0.35
        L = 3.0 if k % 2 else 2.8
        d = Vector((cos(a), sin(a), up)).normalized()
        side = Vector((-sin(a), cos(a), 0))
        spine = [top + d * L * t - Vector((0, 0, 1)) * 1.6 * t * t for t in [j / 7 for j in range(8)]]
        p.tube([tuple(q) for q in spine], 0.05, C, n=5)
        for j in range(1, 8):
            t = j / 7
            fwd = (spine[j] - spine[j - 1]).normalized()
            w = 1.05 * sin(pi * (0.18 + 0.78 * t)) + 0.1
            for s in (-1, 1):
                thick_leaf(p, spine[j], side * s + fwd * 0.75 - Vector((0, 0, 0.25)), w, 0.42, bend=0.25, fold=0.1)


@piece("tiki", "tikipalmNut")
def _(p):
    top = palm_trunk(0.97)
    for k in range(3):
        a = 2 * pi * k / 3 + 0.5
        ball(p, top.x + 0.36 * cos(a), top.y + 0.36 * sin(a), top.z - 0.15, 0.32, nu=12, nv=8)


# ---- parrot on a ring

@piece("tiki", "tikiparrotStand")
def _(p):
    p.lathe(2, 2, [(0, 0), (0.95, 0), (0.95, 0.14), (0.3, 0.35), (0.12, 0.5), (0.1, 3.0), (0, 3.0)], C, n=20)
    p.tube([(2, 2 + 1.5 * cos(2 * pi * k / 26), 4.5 + 1.5 * sin(2 * pi * k / 26)) for k in range(27)], 0.1, C, n=7)
    p.tube([(2, 0.95, 3.45), (2, 3.05, 3.45)], 0.09, C, n=7)


@piece("tiki", "tikiparrotBody")
def _(p):
    p.puff(1.55, 1.55, 3.5, 2.45, 2.45, 5.1, C, e=0.95, rot=("Y", 10))
    ball(p, 2.2, 2, 5.15, 0.42, nu=16, nv=10)
    for k in range(3):
        thick_leaf(p, (2.05, 2, 5.5), (-0.5 - 0.2 * k, 0, 1 - 0.2 * k), 0.5, 0.2, bend=0.2)


@piece("tiki", "tikiparrotWing")
def _(p):
    for s in (-1, 1):
        for k in range(3):
            thick_leaf(p, (2.05 - 0.05 * k, 2 + s * (0.42 + 0.02 * k), 4.75 - 0.25 * k), (-0.35, s * 0.1, -1), 1.35, 0.55, bend=0.0)


@piece("tiki", "tikiparrotTail")
def _(p):
    for s in (-0.15, 0, 0.15):
        thick_leaf(p, (1.75, 2 + s, 3.7), (-0.35, s, -1), 1.7, 0.3, bend=0.0)


@piece("tiki", "tikiparrotFace")
def _(p):
    for s in (-1, 1):
        ball(p, 2.42, 2 + s * 0.22, 5.2, 0.2, nu=10, nv=7)


@piece("tiki", "tikiparrotBeak")
def _(p):
    p.tube([(2.5, 2, 5.15), (2.78, 2, 5.12), (2.82, 2, 4.88)], 0.12, C, n=8)
    for s in (-1, 1):
        ball(p, 2.56, 2 + s * 0.3, 5.26, 0.07, nu=7, nv=5)


# ---- giant clam with a pearl

def clam(p, top):
    """A scalloped bowl with a thick rim; the lid is the same bowl, opened."""
    n, m = 54, 7
    b = bmesh.new()

    def ringed(off):
        rows = []
        for i in range(1, m + 1):
            t = i / m
            row = []
            for k in range(n):
                a = 2 * pi * k / n
                wav = cos(a * 9) * t
                r = (1.7 - off) * t * (1 + 0.07 * wav)
                z = 1.05 * t ** 2.2 + 0.1 * wav + off
                q = Vector((r * cos(a), r * sin(a), z))
                if top:
                    q = Matrix.Rotation(math.radians(-72), 4, "Y") @ Vector((q.x + 1.6, q.y, 1.05 - q.z + 1.05))
                    q = Vector((q.x + 2.2, q.y + 2, q.z + 1.15 - 0.3))
                else:
                    q = q + Vector((2.1, 2, 0.15))
                row.append(b.verts.new(q))
            rows.append(row)
        mid = b.verts.new(rows[0][0].co.lerp(rows[0][n // 2].co, 0.5))
        return mid, rows

    (ma, ra), (mb, rb) = ringed(0.0), ringed(0.16)
    for mid, rows in ((ma, ra), (mb, rb)):
        for k in range(n):
            b.faces.new((mid, rows[0][k], rows[0][(k + 1) % n]))
            for q0, q1 in zip(rows, rows[1:]):
                b.faces.new((q0[k], q1[k], q1[(k + 1) % n], q0[(k + 1) % n]))
    for k in range(n):
        j = (k + 1) % n
        b.faces.new((ra[-1][k], rb[-1][k], rb[-1][j], ra[-1][j]))
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C)


@piece("tiki", "tikiclamShell")
def _(p):
    clam(p, False)
    clam(p, True)


@piece("tiki", "tikiclamBed")
def _(p):
    p.puff(1.1, 0.95, 0.5, 3.1, 3.05, 1.35, C, e=0.8)


@piece("tiki", "tikiclamPearl")
def _(p):
    ball(p, 2.15, 2, 1.75, 0.55, nu=22, nv=14)


# ---- rug: one huge monstera leaf (two by two)

def monstera(scale, notch):
    pts = []
    n = 72
    for k in range(n):
        a = 2 * pi * k / n  # 0 = the tip
        r = 3.6 * (0.78 + 0.22 * cos(a)) * (1 - 0.35 * max(0, -cos(a)) ** 6)
        c = abs(((a * 11 / (2 * pi)) % 1) - 0.5) * 2
        if notch and 0.4 < a < 2 * pi - 0.4 and not (2.7 < a < 3.6):
            r *= 1 - 0.38 * max(0, 1 - c * 3.2)
        if abs(a - pi) < 0.2:
            r *= 0.45
        pts.append((4.35 + r * cos(a) * scale, 4 + r * sin(a) * 1.08 * scale))
    return pts


@piece("tiki", "tikirugLeaf")
def _(p):
    pts = monstera(1.0, True)
    b = bmesh.new()
    for z, rev in ((0.12, False), (0.0, True)):
        mid = b.verts.new((4.0, 4, z))
        v = [b.verts.new((x, y, z)) for x, y in pts]
        for i in range(len(v)):
            f = (mid, v[i], v[(i + 1) % len(v)])
            b.faces.new(f[::-1] if rev else f)
    p._take(b, C)
    for f in list(p.bm.faces)[-2 * len(pts):]:
        f.smooth = False


@piece("tiki", "tikirugVein")
def _(p):
    p.tube([(2.2, 4, 0.1), (7.4, 4, 0.1)], 0.08, C, n=4)
    for k, (x, L) in enumerate(((2.9, 1.9), (3.8, 2.3), (4.7, 2.1), (5.6, 1.6))):
        for s in (-1, 1):
            p.tube([(x, 4, 0.1), (x + 0.45 * L * 0.6, 4 + s * L, 0.1)], 0.05, C, n=4)


# ---- an upright canoe with shelves

@piece("tiki", "tikicanoeHull")
def _(p):
    n = 22
    b = bmesh.new()
    L, W, D = 9.0, 1.65, 1.55
    skins = []
    for off in (0.0, 0.14):
        rows = []
        for k in range(n + 1):
            t = -1 + 2 * k / n
            w = (W - off) * max(0.0, 1 - abs(t) ** 2.6) ** 0.75 + 0.02
            d = (D - off) * max(0.0, 1 - abs(t) ** 3.5) ** 0.8 + 0.02
            rows.append([b.verts.new((2.05 - d * sin(a), 2 - w * cos(a), 4.55 + t * (L / 2 - off))) for a in [pi * j / 10 for j in range(11)]])
        skins.append(rows)
    for rows in skins:
        for q0, q1 in zip(rows, rows[1:]):
            for j in range(10):
                b.faces.new((q0[j], q0[j + 1], q1[j + 1], q1[j]))
    for k in range(n):
        for j in (0, 10):
            b.faces.new((skins[0][k][j], skins[1][k][j], skins[1][k + 1][j], skins[0][k + 1][j]))
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C)
    p.box(0.7, 1.0, 0, 2.5, 3.0, 0.35, C, bevel=0.08)


@piece("tiki", "tikicanoeShelf")
def _(p):
    for z, w in ((1.7, 1.0), (3.6, 1.42), (5.5, 1.42), (7.2, 1.0)):
        slabs = [(2.1, 2 - w), (2.1, 2 + w), (1.2, 2 + w * 0.82), (0.8, 2 + w * 0.45), (0.8, 2 - w * 0.45), (1.2, 2 - w * 0.82)]
        b = bmesh.new()
        hi = [b.verts.new((x, y, z + 0.15)) for x, y in slabs]
        lo = [b.verts.new((x, y, z)) for x, y in slabs]
        b.faces.new(hi)
        b.faces.new(lo[::-1])
        for i in range(6):
            b.faces.new((lo[i], lo[(i + 1) % 6], hi[(i + 1) % 6], hi[i]))
        p._take(b, C)


@piece("tiki", "tikicanoeA")
def _(p):
    p.lathe(1.6, 1.3, [(0, 3.75), (0.3, 3.75), (0.42, 4.2), (0.24, 4.7), (0.32, 4.85), (0, 4.85)], C, n=16)
    for k in range(3):
        p.box(1.2, 2.15 + k * 0.26, 5.65, 2.0, 2.37 + k * 0.26, 6.6 - 0.12 * k, C, bevel=0.03)


@piece("tiki", "tikicanoeB")
def _(p):
    ball(p, 1.6, 2.7, 4.15, 0.42, nu=16, nv=10)
    for k in range(3):
        p.box(1.0, 1.2 + k * 0.24, 1.85, 1.9, 1.4 + k * 0.24, 2.95 - 0.1 * k, C, bevel=0.03)
    p.lathe(1.6, 2, [(0, 7.35), (0.3, 7.35), (0.36, 7.75), (0, 7.75)], C, n=14)


@piece("tiki", "tikicanoeLeaf")
def _(p):
    rnd = random.Random(4)
    for k in range(12):
        a = 2 * pi * k / 12
        thick_leaf(p, (1.6, 2, 7.7), (cos(a) * 0.8, sin(a) * 0.7, rnd.uniform(0.2, 0.9)), 0.75, 0.26, bend=0.35)
        if k < 7:
            thick_leaf(p, (1.6, 1.45, 6.05), (cos(a) * 0.8, sin(a) * 0.5, rnd.uniform(0.3, 1.0)), 0.6, 0.3, bend=0.3)
    p.lathe(1.6, 1.45, [(0, 5.65), (0.25, 5.65), (0.32, 6.1), (0, 6.1)], C, n=12)


# ==================================================================== MUSEUM
# Things with a little card next to them, and benches to look at them from.

# ---- T-rex skeleton on a plinth (two by two)

def spine_at(t):
    """The dinosaur's back, from the tip of the tail (0) to the neck (1)."""
    pts = [Vector(q) for q in ((0.35, 4, 3.5), (1.5, 4, 3.55), (2.7, 4, 4.1), (3.7, 4, 4.75), (4.6, 4, 5.3), (5.2, 4, 6.1), (5.5, 4, 6.9))]
    u = t * (len(pts) - 1)
    i = min(int(u), len(pts) - 2)
    return pts[i].lerp(pts[i + 1], u - i)


@piece("museum", "museumdinoBone")
def _(p):
    n = 22
    for k in range(n):  # the backbone, one knuckle at a time
        t = k / (n - 1)
        q = spine_at(t)
        r = 0.1 + 0.17 * min(1, t * 1.9)
        ball(p, q.x, q.y, q.z, r, nu=8, nv=6)
        if 0.15 < t < 0.95:
            p.box(q.x - 0.06, 3.95, q.z + r * 0.6, q.x + 0.06, 4.05, q.z + r + 0.22, C, bevel=0)
    p.tube([tuple(spine_at(t / 12)) for t in range(13)], 0.09, C, n=6)
    for k in range(6):  # ribs
        q = spine_at(0.52 + 0.055 * k)
        big = 0.75 + 0.25 * sin(pi * k / 5)
        for s in (-1, 1):
            p.tube([(q.x, 4, q.z), (q.x + 0.1, 4 + s * 0.72 * big, q.z - 0.3), (q.x + 0.3, 4 + s * 0.78 * big, q.z - 0.95 * big), (q.x + 0.5, 4 + s * 0.3, q.z - 1.45 * big)], 0.075, C, n=6)
    p.tube([(4.0, 4, 3.45), (5.0, 4, 3.75), (5.75, 4, 4.75)], 0.1, C, n=6)  # breastbone
    for s in (-1, 1):
        y = 4 + s * 0.62
        p.puff(3.0, min(4, 4 + s * 0.5), 3.95, 4.1, max(4, 4 + s * 0.5), 4.85, C, e=0.8, nu=12, nv=8)
        front = 0.75 if s > 0 else -0.35  # one foot forward
        knee = (3.95 + front, y + s * 0.15, 2.9)
        heel = (3.25 + front, y + s * 0.15, 1.65)
        toe = (3.75 + front, y + s * 0.15, 0.95)
        p.tube([(3.5, y, 4.3), knee], 0.19, C, n=8)
        p.tube([knee, heel], 0.14, C, n=8)
        p.tube([heel, toe], 0.12, C, n=8)
        for at, r in ((knee, 0.25), (heel, 0.19), (toe, 0.18)):
            ball(p, *at, r, nu=9, nv=6)
        for a in (-0.5, 0, 0.5):
            p.tube([toe, (toe[0] + 0.75 * cos(a), toe[1] + 0.75 * sin(a), 0.86)], 0.09, C, n=6)
        # the famous little arms
        p.tube([(5.0, 4 + s * 0.6, 4.6), (5.35, 4 + s * 0.75, 4.1), (5.85, 4 + s * 0.65, 4.2)], 0.08, C, n=6)
        for a in (-0.2, 0.2):
            p.tube([(5.85, 4 + s * 0.65, 4.2), (6.1, 4 + s * 0.65 + a, 4.05)], 0.05, C, n=5)
    # skull: brow, snout and jaw, with holes between the bars
    p.puff(5.0, 3.35, 6.75, 6.3, 4.65, 8.0, C, e=0.55, nu=18, nv=10)
    p.puff(5.9, 3.5, 6.85, 7.75, 4.5, 7.65, C, e=0.5, nu=18, nv=10)
    p.puff(5.5, 3.55, 5.95, 7.45, 4.45, 6.35, C, e=0.5, nu=18, nv=8, rot=("Y", 10))


@piece("museum", "museumdinoTooth")
def _(p):
    for s in (-1, 1):
        for k in range(6):
            x = 6.2 + k * 0.26
            p.lathe(0, 0, [(0.09, 0), (0, 0.34)], C, n=6, matrix=along(x, 4 + s * 0.4, 6.95, (0, 0, -1)))
            if k < 5:
                p.lathe(0, 0, [(0.07, 0), (0, 0.25)], C, n=6, matrix=along(x, 4 + s * 0.36, 6.22 - 0.045 * k, (0, 0, 1)))


@piece("museum", "museumdinoEye")
def _(p):
    for s in (-1, 1):
        spun(p, (5.85, 4 + s * 0.6, 7.5), (0.25, s, 0), [(0, 0), (0.25, 0), (0.25, 0.07), (0, 0.07)], n=14)
        spun(p, (7.35, 4 + s * 0.43, 7.4), (0.1, s, 0), [(0, 0), (0.1, 0), (0.1, 0.06), (0, 0.06)], n=10)


@piece("museum", "museumdinoPlinth")
def _(p):
    p.box(0.3, 0.9, 0, 7.7, 7.1, 0.3, C, bevel=0.08)
    p.box(0.55, 1.15, 0.3, 7.45, 6.85, 0.78, C, bevel=0.08)


@piece("museum", "museumdinoBrass")
def _(p):
    p.box(7.42, 3.0, 0.4, 7.52, 5.0, 0.7, C, bevel=0.02)
    p.tube([(2.6, 4, 0.78), (2.6, 4, 4.0)], 0.07, C, n=6)
    p.tube([(5.1, 4, 0.78), (5.1, 4, 3.8)], 0.07, C, n=6)


# ---- bench with a buttoned top (two tiles)

@piece("museum", "museumbenchWood")
def _(p):
    p.box(0.6, 0.35, 1.2, 3.4, 7.65, 1.55, C, bevel=0.06)
    for y in (0.8, 7.2):
        for x in (0.95, 3.05):
            p.lathe(x, y, [(0, 0), (0.14, 0), (0.2, 0.2), (0.13, 0.35), (0.26, 0.9), (0.2, 1.2), (0, 1.2)], C, n=14)


@piece("museum", "museumbenchLeather")
def _(p):
    for k in range(4):
        for i in range(2):
            x, y = 0.55 + i * 1.45, 0.3 + k * 1.85
            p.puff(x, y, 1.5, x + 1.48, y + 1.88, 2.5, C, e=0.5, nu=18, nv=8)


@piece("museum", "museumbenchButton")
def _(p):
    for k in range(1, 4):
        ball(p, 2.0, 0.3 + k * 1.85, 2.38, 0.13, nu=8, nv=6)
    for x in (0.5, 3.5):
        for k in range(19):
            ball(p, x + (0.1 if x < 1 else -0.1), 0.5 + k * 0.39, 1.55, 0.07, nu=6, nv=4)


# ---- rope and two posts

@piece("museum", "museumropeBrass")
def _(p):
    for y in (0.45, 3.55):
        p.lathe(2, y, [(0, 0), (0.45, 0), (0.45, 0.1), (0.15, 0.25), (0.09, 0.4), (0.09, 2.9), (0.17, 2.95), (0.17, 3.15), (0.06, 3.2), (0, 3.25)], C, n=18)
        ball(p, 2, y, 3.4, 0.2, nu=12, nv=8)


@piece("museum", "museumropeRope")
def _(p):
    pts = [(2, 0.45 + 3.1 * k / 12, 2.9 - 1.0 * sin(pi * k / 12)) for k in range(13)]
    p.tube(pts, 0.14, C, n=8)


# ---- a crown under glass

@piece("museum", "museumcaseWood")
def _(p):
    p.box(0.7, 0.7, 0, 3.3, 3.3, 0.35, C, bevel=0.06)
    p.box(0.95, 0.95, 0.35, 3.05, 3.05, 2.9, C, bevel=0.05)
    p.box(0.75, 0.75, 2.9, 3.25, 3.25, 3.15, C, bevel=0.06)


@piece("museum", "museumcaseBrass")
def _(p):
    for x in (0.9, 3.1):
        for y in (0.9, 3.1):
            p.box(x - 0.06, y - 0.06, 3.15, x + 0.06, y + 0.06, 5.6, C, bevel=0)
    for a, b in ((0.84, 0.96), (3.04, 3.16)):
        p.box(a, 0.84, 5.55, b, 3.16, 5.67, C, bevel=0)
        p.box(0.84, a, 5.55, 3.16, b, 5.67, C, bevel=0)
    p.box(3.04, 1.5, 1.9, 3.12, 2.5, 2.3, C, bevel=0.02)


@piece("museum", "museumcaseGlass")
def _(p):
    p.box(0.9, 0.9, 3.15, 3.1, 3.1, 5.6, C, bevel=0)


@piece("museum", "museumcasePillow")
def _(p):
    cushion(p, 1.15, 1.15, 3.12, 2.85, 2.85, 3.75, soft=0.5)


@piece("museum", "museumcaseCrown")
def _(p):
    n = 30
    b = bmesh.new()
    skins = []
    for r in (0.68, 0.6):
        lo = [b.verts.new((2 + r * cos(2 * pi * k / n), 2 + r * sin(2 * pi * k / n), 3.65)) for k in range(n)]
        hi = [b.verts.new((2 + (r + 0.1) * cos(2 * pi * k / n), 2 + (r + 0.1) * sin(2 * pi * k / n), 4.1 + 0.55 * (1 - abs((k % 6) - 3) / 3))) for k in range(n)]
        skins.append((lo, hi))
    for k in range(n):
        j = (k + 1) % n
        (l0, h0), (l1, h1) = skins
        b.faces.new((l0[k], l0[j], h0[j], h0[k]))
        b.faces.new((l1[k], h1[k], h1[j], l1[j]))
        b.faces.new((h0[k], h0[j], h1[j], h1[k]))
        b.faces.new((l0[k], l1[k], l1[j], l0[j]))
    p._take(b, C)
    for k in range(5):
        a = 2 * pi * (k * 6 + 3) / n
        ball(p, 2 + 0.75 * cos(a), 2 + 0.75 * sin(a), 4.72, 0.12, nu=8, nv=6)


@piece("museum", "museumcaseGem")
def _(p):
    for k in range(5):
        a = 2 * pi * (k * 6 + 3) / 30
        ball(p, 2 + 0.72 * cos(a), 2 + 0.72 * sin(a), 4.05, 0.14, nu=8, nv=6)


# ---- knight's armour

@piece("museum", "museumknightSteel")
def _(p):
    for s in (-1, 1):
        y = 2 + s * 0.42
        p.puff(1.7, y - 0.28, 0.4, 2.75, y + 0.28, 0.85, C, e=0.7, nu=14, nv=8)
        p.lathe(2, y, [(0, 0.55), (0.27, 0.55), (0.33, 1.3), (0.24, 1.85), (0.36, 2.0), (0.36, 2.2), (0.28, 2.3), (0.36, 3.1), (0, 3.2)], C, n=16)
        ball(p, 2, 2 + s * 1.05, 4.95, 0.46, squash=0.85, nu=16, nv=10)  # shoulders
        p.tube([(2, 2 + s * 1.15, 4.7), (2.05, 2 + s * 1.25, 3.95)], 0.22, C, n=10)
        ball(p, 2.08, 2 + s * 1.25, 3.85, 0.27, nu=12, nv=8)
        p.tube([(2.08, 2 + s * 1.25, 3.85), (2.45, 2 + s * 1.1, 3.35)], 0.2, C, n=10)
        ball(p, 2.55, 2 + s * 1.08, 3.25, 0.26, nu=12, nv=8)
    p.lathe(2, 2, [(0, 2.95), (0.95, 2.95), (0.78, 3.5), (0.72, 3.7), (0.98, 4.5), (0.85, 5.1), (0.35, 5.3), (0, 5.3)], C, n=24)
    p.lathe(2, 2, [(0, 5.2), (0.42, 5.2), (0.55, 5.5), (0.58, 6.0), (0.45, 6.45), (0.2, 6.65), (0, 6.7)], C, n=22)
    p.puff(2.2, 1.55, 5.45, 2.95, 2.45, 6.1, C, e=0.8, nu=16, nv=10)  # visor
    p.box(1.97, 1.97, 6.5, 2.03, 2.03, 6.85, C, bevel=0)


@piece("museum", "museumknightDark")
def _(p):
    p.box(2.4, 1.68, 6.02, 2.66, 2.32, 6.12, C, bevel=0.02)
    for k in range(3):
        for s in (-1, 1):
            ball(p, 2.88, 2 + s * (0.12 + 0.0 * k), 5.6 + k * 0.14, 0.045, nu=6, nv=4)
    p.lathe(2, 2, [(0, 3.55), (0.8, 3.55), (0.8, 3.75), (0, 3.75)], C, n=24)


@piece("museum", "museumknightBase")
def _(p):
    p.box(0.7, 0.6, 0, 3.4, 3.4, 0.4, C, bevel=0.1)


@piece("museum", "museumknightPlume")
def _(p):
    p.puff(1.2, 1.8, 6.45, 2.35, 2.2, 7.45, C, e=0.8, nu=16, nv=10, rot=("Y", -22))
    p.puff(0.95, 1.83, 5.8, 1.65, 2.17, 7.1, C, e=0.9, nu=14, nv=10, rot=("Y", 14))


@piece("museum", "museumknightSword")
def _(p):
    p.box(2.72, 1.9, 0.45, 2.82, 2.1, 3.0, C, bevel=0.02)


@piece("museum", "museumknightGold")
def _(p):
    p.box(2.64, 1.45, 2.95, 2.9, 2.55, 3.12, C, bevel=0.04)
    p.tube([(2.77, 2, 3.1), (2.77, 2, 3.6)], 0.09, C, n=8)
    ball(p, 2.77, 2, 3.72, 0.15, nu=10, nv=6)
    spun(p, (2.92, 2, 4.4), (1, 0, 0.15), [(0, 0), (0.28, 0), (0.22, 0.08), (0, 0.1)], n=16)


# ---- globe

GLOBE = (2.0, 2.0, 3.5)


@piece("museum", "museumglobeSea")
def _(p):
    ball(p, *GLOBE, 1.4, nu=30, nv=20)


@piece("museum", "museumglobeLand")
def _(p):
    lands = [(20, 35, 34), (52, 48, 24), (5, 5, 22), (-2, -18, 17), (100, 40, 30), (80, 18, 17), (135, -25, 17), (-100, 45, 26), (-85, 25, 14), (-60, -10, 21), (-65, -33, 13), (-42, 70, 13), (160, 55, 16)]
    for lon, lat, size in lands:
        c = Vector((cos(math.radians(lat)) * cos(math.radians(lon)), cos(math.radians(lat)) * sin(math.radians(lon)), sin(math.radians(lat))))
        u = c.orthogonal().normalized()
        v = c.cross(u)
        rnd = random.Random(lon * 7 + lat)
        n = 14
        b = bmesh.new()
        mid = b.verts.new(Vector(GLOBE) + c * 1.435)
        rim = []
        for k in range(n):
            a = 2 * pi * k / n
            s = math.radians(size * 0.78) * rnd.uniform(0.65, 1.15)
            d = (c * cos(s) + (u * cos(a) + v * sin(a)) * sin(s)).normalized()
            rim.append(b.verts.new(Vector(GLOBE) + d * 1.43))
        half = [b.verts.new(Vector(GLOBE) + ((q.co - Vector(GLOBE)).normalized() + c).normalized() * 1.435) for q in rim]
        low = [b.verts.new(Vector(GLOBE) + (q.co - Vector(GLOBE)).normalized() * 1.36) for q in rim]
        for k in range(n):
            j = (k + 1) % n
            b.faces.new((mid, half[k], half[j]))
            b.faces.new((half[k], rim[k], rim[j], half[j]))
            b.faces.new((rim[k], low[k], low[j], rim[j]))
        p._take(b, C)


@piece("museum", "museumglobeWood")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.15, 0), (1.15, 0.18), (0.5, 0.45), (0.22, 0.7), (0.3, 1.1), (0.16, 1.4), (0.16, 1.95), (0, 1.95)], C, n=24)


@piece("museum", "museumglobeBrass")
def _(p):
    tilt = 0.4
    pts = []
    for k in range(21):
        a = -pi / 2 - tilt + pi * k / 20
        pts.append((2, 2 + 1.62 * cos(a), 3.5 + 1.62 * sin(a)))
    p.tube(pts, 0.09, C, n=7)
    for s in (-1, 1):
        ball(p, 2, 2 + s * 1.62 * sin(tilt), 3.5 + s * 1.62 * cos(tilt), 0.15, nu=8, nv=6)
    p.tube([(2, 2, 1.85), (2, 2, 1.95)], 0.2, C, n=8)


# ---- Greek vase on a stand

VASE = [(0, 2.6), (0.42, 2.6), (0.46, 2.7), (0.25, 2.85), (0.5, 3.3), (0.95, 4.1), (1.0, 4.6), (0.78, 5.1), (0.35, 5.45), (0.3, 5.85), (0.5, 6.05), (0.5, 6.15), (0, 6.12)]


def vase_r(z):
    for (r0, z0), (r1, z1) in zip(VASE[1:], VASE[2:]):
        if z0 <= z <= z1 and z1 > z0:
            return r0 + (r1 - r0) * (z - z0) / (z1 - z0)
    return 0.5


@piece("museum", "museumvaseClay")
def _(p):
    p.lathe(2, 2, VASE, C, n=30)


@piece("museum", "museumvaseBlack")
def _(p):
    for z0, z1 in ((2.86, 3.15), (3.62, 3.74), (4.86, 5.0), (5.42, 5.86)):
        p.lathe(2, 2, [(0, z0), (vase_r(z0) + 0.04, z0), (vase_r(z1) + 0.04, z1), (0, z1)], C, n=30)
    for k in range(14):  # a running key pattern round the belly
        a = 2 * pi * k / 14
        for da, z0, z1, w in ((0.0, 4.0, 4.6, 0.05), (0.11, 4.5, 4.62, 0.16), (0.2, 4.2, 4.6, 0.05), (0.13, 4.16, 4.28, 0.1)):
            b = bmesh.new()
            q = []
            for z in (z0, z1):
                for aa in (a + da - w, a + da + w):
                    for o in (0.05, -0.05):
                        r = vase_r(z) + o
                        q.append(b.verts.new((2 + r * cos(aa), 2 + r * sin(aa), z)))
            for f in ((0, 2, 6, 4), (1, 5, 7, 3), (0, 4, 5, 1), (2, 3, 7, 6), (4, 6, 7, 5), (0, 1, 3, 2)):
                b.faces.new([q[i] for i in f])
            bmesh.ops.recalc_face_normals(b, faces=b.faces)
            p._take(b, C)
    for s in (-1, 1):
        p.tube([(2, 2 + s * 0.45, 5.85), (2, 2 + s * 0.95, 5.8), (2, 2 + s * 1.05, 5.3), (2, 2 + s * 0.8, 4.95)], 0.08, C, n=7)


@piece("museum", "museumvaseStone")
def _(p):
    p.box(0.8, 0.8, 0, 3.2, 3.2, 0.35, C, bevel=0.06)
    p.box(1.05, 1.05, 0.35, 2.95, 2.95, 2.3, C, bevel=0.05)
    p.box(0.85, 0.85, 2.3, 3.15, 3.15, 2.6, C, bevel=0.07)


# ---- bust with headphones

@piece("museum", "museumbustStone")
def _(p):
    p.box(0.8, 0.8, 0, 3.2, 3.2, 0.35, C, bevel=0.06)
    p.box(1.05, 1.05, 0.35, 2.95, 2.95, 2.1, C, bevel=0.05)
    p.box(0.85, 0.85, 2.1, 3.15, 3.15, 2.4, C, bevel=0.07)


@piece("museum", "museumbustMarble")
def _(p):
    p.lathe(2, 2, [(0, 2.4), (0.55, 2.4), (0.45, 2.6), (0.3, 2.75), (0, 2.8)], C, n=20)
    p.puff(1.5, 0.85, 2.7, 2.6, 3.15, 4.0, C, e=0.7, nu=22, nv=12)  # shoulders
    p.tube([(2.0, 2, 3.7), (2.1, 2, 4.5)], 0.34, C, n=14)
    p.puff(1.45, 1.42, 4.2, 2.65, 2.58, 5.75, C, e=0.85, nu=22, nv=14)  # head
    p.puff(2.5, 1.86, 4.75, 2.86, 2.14, 5.2, C, e=0.8, nu=10, nv=8)  # nose
    p.box(2.45, 1.6, 5.15, 2.68, 2.4, 5.27, C, bevel=0.05)  # brow
    p.puff(2.48, 1.78, 4.48, 2.7, 2.22, 4.62, C, e=0.8, nu=10, nv=6)  # lips
    rnd = random.Random(12)
    for k in range(46):  # curls
        a, e = rnd.uniform(0, 2 * pi), rnd.uniform(0.25, 1.5)
        d = Vector((cos(a) * cos(e) - 0.35, sin(a) * cos(e), sin(e))).normalized()
        ball(p, 2.02 + d.x * 0.58, 2 + d.y * 0.56, 5.0 + d.z * 0.74, 0.2, nu=7, nv=5)


@piece("museum", "museumbustPhones")
def _(p):
    p.tube([(2.05, 2 + 0.74 * cos(pi * k / 14), 5.05 + 0.98 * sin(pi * k / 14)) for k in range(15)], 0.1, C, n=8)
    for s in (-1, 1):
        spun(p, (2.05, 2 + s * 0.54, 5.0), (0, s, 0), [(0, 0), (0.4, 0), (0.42, 0.15), (0.33, 0.32), (0, 0.34)], n=18)


@piece("museum", "museumbustShine")
def _(p):
    for s in (-1, 1):
        spun(p, (2.05, 2 + s * 0.87, 5.0), (0, s, 0), [(0, 0), (0.2, 0), (0.2, 0.06), (0, 0.06)], n=16)


# ---- easel with an unfinished picture

@piece("museum", "museumeaselWood")
def _(p):
    for y0, y1 in ((0.7, 1.75), (3.3, 2.25)):
        p.tube([(2.75, y0, 0), (1.55, y1, 6.9)], 0.11, C, n=7)
    p.tube([(0.5, 2, 0), (1.55, 2, 6.7)], 0.11, C, n=7)
    p.box(2.1, 0.6, 2.15, 2.75, 3.4, 2.32, C, bevel=0.04)
    p.box(1.5, 1.6, 6.35, 1.75, 2.4, 6.55, C, bevel=0.03)


def canvas_bit(p, y0, z0, y1, z1, lift):
    """A patch of paint on the leaning canvas (y, z across the picture)."""
    lean = math.radians(-10)
    b = bmesh.new()
    q = []
    for x in (0, lift):
        for y, z in ((y0, z0), (y1, z0), (y1, z1), (y0, z1)):
            q.append(b.verts.new((2.48 + x * cos(lean) + z * sin(lean), y, 2.32 + z * cos(lean) - x * sin(lean))))
    for f in ((4, 5, 6, 7), (3, 2, 1, 0), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
        b.faces.new([q[i] for i in f])
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C)


@piece("museum", "museumeaselCanvas")
def _(p):
    canvas_bit(p, 0.45, 0, 3.55, 3.9, 0.14)


@piece("museum", "museumeaselSky")
def _(p):
    canvas_bit(p, 0.65, 1.6, 3.35, 3.7, 0.17)


@piece("museum", "museumeaselHill")
def _(p):
    for k in range(11):
        y = 0.65 + 2.7 * k / 11
        canvas_bit(p, y, 0.9, y + 2.7 / 11 + 0.001, 1.65 + 0.2 * round(3 * sin(0.4 + k * 0.5)), 0.2)


@piece("museum", "museumeaselSun")
def _(p):
    for dy, h in ((-2, 1), (-1, 2), (0, 2), (1, 1)):
        canvas_bit(p, 1.4 + dy * 0.2, 2.85 - h * 0.2, 1.6 + dy * 0.2, 2.85 + h * 0.2, 0.19)
    for y, c in ((1.2, 0), (2.6, 0)):  # tubes of paint on the ledge
        p.tube([(2.65, y, 2.4), (2.65, y + 0.45, 2.4)], 0.08, C, n=7)


# ---- glowing meteor

METEOR_DENTS = []
for _k in range(15):  # spread evenly, like the seeds of a sunflower
    _z = 1 - 2 * (_k + 0.5) / 15
    METEOR_DENTS.append((Vector((math.sqrt(1 - _z * _z) * cos(_k * 2.4), math.sqrt(1 - _z * _z) * sin(_k * 2.4), _z)), (0.5, 0.34, 0.42)[_k % 3]))


@piece("museum", "museummeteorRock")
def _(p):
    b = bmesh.new()
    bmesh.ops.create_icosphere(b, subdivisions=4, radius=1.0)
    dents = METEOR_DENTS
    for v in b.verts:
        d = v.co.normalized()
        r = 1.35 + 0.12 * sin(d.x * 4 + 1) * cos(d.y * 5) + 0.1 * d.z
        for c, w in dents:
            t = (d - c).length / w
            if t < 1:
                r -= 0.26 * (1 - t * t)
        v.co = Vector((2, 2, 3.5)) + d * r * Vector((1, 1.08, 0.92)).length / 1.734
    p._take(b, C)


@piece("museum", "museummeteorGlow")
def _(p):
    dents = METEOR_DENTS
    for k, (c, w) in enumerate(dents):
        q = Vector((2, 2, 3.5)) + c * 0.93
        ball(p, q.x, q.y, q.z, 0.16 + w * 0.35, nu=12, nv=9)


@piece("museum", "museummeteorStand")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.5, 0), (1.5, 0.25), (1.2, 0.4), (1.1, 1.0), (1.3, 1.15), (1.3, 1.35), (0, 1.35)], C, n=28)
    for k in range(4):
        a = pi / 4 + pi * k / 2
        p.tube([(2 + 0.75 * cos(a), 2 + 0.75 * sin(a), 1.3), (2 + 1.2 * cos(a), 2 + 1.2 * sin(a), 2.0), (2 + 1.22 * cos(a), 2 + 1.22 * sin(a), 2.9)], 0.09, C, n=7)


# ---- long red rug with a gold pattern (two by two)

@piece("museum", "museumrugRed")
def _(p):
    p.box(0.3, 0.3, 0, 7.7, 7.7, 0.1, C, bevel=0)


@piece("museum", "museumrugGold")
def _(p):
    for a, b, w in ((0.6, 7.4, 0.18), (1.25, 6.75, 0.1)):
        p.box(a, a, 0.05, b, a + w, 0.14, C, bevel=0)
        p.box(a, b - w, 0.05, b, b, 0.14, C, bevel=0)
        p.box(a, a, 0.05, a + w, b, 0.14, C, bevel=0)
        p.box(b - w, a, 0.05, b, b, 0.14, C, bevel=0)
    for k in range(8):
        a = pi / 4 * k
        L = 2.3 if k % 2 == 0 else 1.5
        b = bmesh.new()
        c = Vector((4, 4, 0.14))
        d, s = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
        v = [b.verts.new(q) for q in (c + d * 0.35, c + d * 0.9 - s * 0.32, c + d * L, c + d * 0.9 + s * 0.32)]
        b.faces.new(v)
        p._take(b, C)
    for x in (1.9, 6.1):
        for y in (1.9, 6.1):
            p.lathe(x, y, [(0, 0.05), (0.32, 0.05), (0.32, 0.14), (0, 0.14)], C, n=4)


@piece("museum", "museumrugFringe")
def _(p):
    for y in (0.1, 7.7):
        for k in range(19):
            p.box(0.4 + k * 0.395, y, 0, 0.55 + k * 0.395, y + 0.2, 0.05, C, bevel=0)


# ---- brass picture light on a stand

@piece("museum", "museumlampBrass")
def _(p):
    p.lathe(2, 2, [(0, 0), (0.85, 0), (0.85, 0.12), (0.3, 0.3), (0.1, 0.45), (0.1, 6.2), (0, 6.2)], C, n=22)
    p.tube([(2, 2, 6.1), (2.05, 2, 6.9), (2.5, 2, 7.2), (2.9, 2, 6.95)], 0.09, C, n=8)
    ball(p, 2, 2, 6.15, 0.17, nu=10, nv=6)


@piece("museum", "museumlampShade")
def _(p):
    spun(p, (2.9, 2, 7.15), (0.35, 0, -1), [(0, 0), (0.22, 0), (0.75, 0.75), (0.68, 0.75), (0.18, 0.08), (0, 0.08)], n=24)


@piece("museum", "museumlampBulb")
def _(p):
    ball(p, 3.1, 2, 6.55, 0.33, nu=14, nv=9)


# ================================================================== DINER
# An old roadside diner: red vinyl, chrome edges, milkshakes and neon.

def chrome_edge(p, x0, y0, x1, y1, z0, z1, rings=3):
    """A ribbed metal band round a table top."""
    h = (z1 - z0) / rings
    for k in range(rings):
        p.box(x0 - 0.06, y0 - 0.06, z0 + k * h + 0.02, x1 + 0.06, y1 + 0.06, z0 + (k + 1) * h - 0.02, C, bevel=0.03)


def burger(p, x, y, z, part):
    if part == "bun":
        p.lathe(x, y, [(0, z), (0.36, z), (0.4, z + 0.08), (0.38, z + 0.15), (0, z + 0.15)], C, n=16)
        p.lathe(x, y, [(0, z + 0.33), (0.41, z + 0.33), (0.41, z + 0.42), (0.3, z + 0.6), (0.13, z + 0.68), (0, z + 0.69)], C, n=16)
    elif part == "meat":
        p.lathe(x, y, [(0, z + 0.15), (0.42, z + 0.15), (0.42, z + 0.26), (0, z + 0.26)], C, n=16)
    else:
        p.lathe(x, y, [(0, z + 0.26), (0.47, z + 0.26), (0.45, z + 0.34), (0, z + 0.34)], C, n=9)


def shake(p, x, y, z, s, part):
    """A tall milkshake glass: s is its size."""
    def at(prof, n=16):
        p.lathe(x, y, [(r * s, z + h * s) for r, h in prof], C, n=n)
    if part == "glass":
        at([(0, 0), (0.3, 0), (0.3, 0.06), (0.1, 0.12), (0.1, 0.22), (0.24, 0.34), (0.4, 1.3), (0.34, 1.3), (0.2, 0.4), (0, 0.36)])
    elif part == "milk":
        at([(0, 0.3), (0.21, 0.34), (0.37, 1.26), (0, 1.26)])
    elif part == "cream":
        at([(0, 1.22), (0.39, 1.24), (0.44, 1.36), (0.34, 1.48), (0.36, 1.56), (0.24, 1.68), (0.22, 1.76), (0.05, 1.95), (0, 1.95)])
    elif part == "cherry":
        ball(p, x, y, z + 2.02 * s, 0.15 * s, nu=12, nv=8)
        p.tube([(x, y, z + 2.1 * s), (x + 0.04 * s, y + 0.1 * s, z + 2.42 * s)], 0.025 * s, C, n=5)
    else:
        p.tube([(x + 0.1 * s, y - 0.12 * s, z + 1.2 * s), (x + 0.22 * s, y - 0.42 * s, z + 2.5 * s)], 0.06 * s, C, n=7)


# ---- a booth for two

@piece("diner", "dinerboothRed")
def _(p):
    p.puff(0.95, 0.5, 1.25, 3.75, 7.5, 2.45, C, e=0.25)
    for k in range(9):  # upright rolls down the back
        y = 0.55 + k * 6.9 / 9
        p.puff(0.35, y, 1.3, 1.15, y + 0.76, 5.0, C, e=0.5, nu=12, nv=8)


@piece("diner", "dinerboothWhite")
def _(p):
    p.puff(0.25, 0.4, 4.75, 1.25, 7.6, 5.4, C, e=0.45)
    p.puff(3.2, 0.45, 1.55, 3.84, 7.55, 2.1, C, e=0.3)


@piece("diner", "dinerboothChrome")
def _(p):
    p.box(0.3, 0.45, 0, 3.6, 7.55, 1.3, C, bevel=0.06)
    p.box(0.22, 0.4, 0, 0.5, 7.6, 4.9, C, bevel=0.04)  # a plain back
    for y in (0.3, 7.5):
        p.box(0.2, y, 0, 3.75, y + 0.2, 2.2, C, bevel=0.08)
        p.box(0.2, y, 0, 1.2, y + 0.2, 5.0, C, bevel=0.08)
    for z in (0.35, 0.65, 0.95):
        p.box(3.58, 0.5, z, 3.68, 7.5, z + 0.16, C, bevel=0.03)


# ---- counter stool

@piece("diner", "dinerstoolChrome")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.15, 0), (1.15, 0.12), (0.9, 0.28), (0.3, 0.45), (0.2, 0.7), (0.2, 2.3), (0.5, 2.55), (0, 2.55)], C, n=26)
    for z in (2.5, 2.66, 2.82):
        ring(p, 2, 2, z, 1.2, 0.08, n=28, m=6)
    ring(p, 2, 2, 1.0, 0.75, 0.07, n=22, m=6)
    for k in range(3):
        a = 2 * pi * k / 3
        p.tube([(2, 2, 1.0), (2 + 0.75 * cos(a), 2 + 0.75 * sin(a), 1.0)], 0.06, C, n=6)


@piece("diner", "dinerstoolRed")
def _(p):
    p.lathe(2, 2, [(0, 2.5), (1.18, 2.5), (1.22, 2.9), (1.1, 3.12), (0.6, 3.2), (0, 3.2)], C, n=28)


# ---- table with lunch on it

@piece("diner", "dinertableTop")
def _(p):
    p.box(0.45, 0.45, 3.35, 3.55, 7.55, 3.62, C, bevel=0.1)


@piece("diner", "dinertableChrome")
def _(p):
    chrome_edge(p, 0.42, 0.42, 3.58, 7.58, 3.2, 3.5)
    for y in (2.0, 6.0):
        p.lathe(2, y, [(0, 0), (1.1, 0), (1.1, 0.12), (0.4, 0.35), (0.2, 0.6), (0.2, 3.0), (0.7, 3.2), (0, 3.2)], C, n=22)
    p.box(1.65, 3.8, 3.6, 2.35, 4.2, 4.15, C, bevel=0.04)  # napkin holder


@piece("diner", "dinertablePlate")
def _(p):
    for x, y in ((2.6, 2.1), (1.5, 6.0)):
        p.lathe(x, y, [(0, 3.62), (0.45, 3.62), (0.72, 3.74), (0.68, 3.78), (0.42, 3.68), (0, 3.68)], C, n=22)
    shake(p, 1.35, 2.5, 3.62, 0.62, "cream")
    shake(p, 2.7, 5.4, 3.62, 0.62, "cream")
    p.box(1.75, 3.7, 4.1, 2.25, 4.3, 4.2, C, bevel=0.02)


@piece("diner", "dinertableBun")
def _(p):
    burger(p, 2.6, 2.0, 3.68, "bun")
    burger(p, 1.5, 6.1, 3.68, "bun")


@piece("diner", "dinertableMeat")
def _(p):
    burger(p, 2.6, 2.0, 3.68, "meat")
    burger(p, 1.5, 6.1, 3.68, "meat")
    shake(p, 2.7, 5.4, 3.62, 0.62, "milk")


@piece("diner", "dinertableLettuce")
def _(p):
    burger(p, 2.6, 2.0, 3.68, "leaf")
    burger(p, 1.5, 6.1, 3.68, "leaf")


@piece("diner", "dinertableRed")
def _(p):
    shake(p, 1.35, 2.5, 3.62, 0.62, "milk")
    shake(p, 1.35, 2.5, 3.62, 0.62, "cherry")
    shake(p, 2.7, 5.4, 3.62, 0.62, "cherry")
    p.lathe(2.0, 4.55, [(0, 3.62), (0.16, 3.62), (0.18, 4.05), (0.05, 4.3), (0, 4.45)], C, n=12)  # ketchup


# ---- the counter with a cake dome

@piece("diner", "dinercounterRed")
def _(p):
    p.box(0.7, 0.15, 0.4, 3.2, 7.85, 3.6, C, bevel=0.04)


@piece("diner", "dinercounterChrome")
def _(p):
    for k in range(13):  # upright ribs
        y = 0.35 + k * 0.6
        p.box(3.16, y, 0.4, 3.34, y + 0.26, 3.5, C, bevel=0.05)
    p.box(0.75, 0.2, 0, 3.1, 7.8, 0.42, C, bevel=0.03)
    chrome_edge(p, 0.45, 0.05, 3.75, 7.95, 3.55, 3.9)
    p.tube([(3.75, 0.4, 0.75), (3.75, 7.6, 0.75)], 0.11, C, n=8)
    for y in (0.7, 4.0, 7.3):
        p.tube([(3.2, y, 0.75), (3.75, y, 0.75)], 0.07, C, n=6)
    p.lathe(2.0, 2.0, [(0, 3.98), (0.5, 3.98), (0.12, 4.12), (0.12, 4.4), (0.95, 4.5), (0.95, 4.58), (0, 4.58)], C, n=24)


@piece("diner", "dinercounterTop")
def _(p):
    p.box(0.45, 0.05, 3.88, 3.75, 7.95, 4.02, C, bevel=0.06)
    p.lathe(2.0, 2.0, [(0, 5.15), (0.74, 5.15), (0.76, 5.3), (0.6, 5.36), (0, 5.38)], C, n=24)
    for k in range(3):  # coffee cups
        p.lathe(2.6, 4.6 + k * 0.95, [(0, 4.02), (0.2, 4.02), (0.3, 4.42), (0.25, 4.42), (0.17, 4.1), (0, 4.1)], C, n=14)


@piece("diner", "dinercounterCake")
def _(p):
    p.lathe(2.0, 2.0, [(0, 4.58), (0.74, 4.58), (0.74, 5.16), (0, 5.16)], C, n=24)


@piece("diner", "dinercounterCherry")
def _(p):
    for k in range(6):
        a = 2 * pi * k / 6
        ball(p, 2 + 0.5 * cos(a), 2 + 0.5 * sin(a), 5.44, 0.12, nu=9, nv=6)


@piece("diner", "dinercounterDome")
def _(p):
    p.lathe(2.0, 2.0, [(0.92, 4.58), (0.92, 5.4), (0.75, 5.75), (0.4, 5.95), (0.12, 6.0), (0.12, 6.15), (0, 6.2)], C, n=26)


# ---- a soda fountain machine

@piece("diner", "dinerfountainRed")
def _(p):
    p.box(0.7, 0.5, 0, 3.0, 3.5, 2.9, C, bevel=0.2)
    p.box(0.7, 0.5, 4.0, 2.9, 3.5, 6.4, C, bevel=0.35)


@piece("diner", "dinerfountainChrome")
def _(p):
    p.box(0.6, 0.4, 2.85, 3.4, 3.6, 3.15, C, bevel=0.08)
    p.box(0.8, 0.7, 3.1, 1.3, 3.3, 4.1, C, bevel=0.05)
    for y in (1.1, 2.0, 2.9):
        p.tube([(2.85, y, 4.55), (3.2, y, 4.5), (3.22, y, 4.1)], 0.09, C, n=7)
        p.tube([(3.0, y, 4.6), (3.15, y, 5.05)], 0.05, C, n=6)
    p.box(0.6, 0.4, 0, 3.1, 3.6, 0.25, C, bevel=0.05)
    for z in (6.0, 6.2):
        p.box(0.68, 0.48, z, 2.95, 3.52, z + 0.08, C, bevel=0.03)


@piece("diner", "dinerfountainWhite")
def _(p):
    p.box(2.88, 0.8, 4.95, 2.98, 3.2, 5.85, C, bevel=0.1)
    for y in (1.1, 2.0, 2.9):
        p.lathe(3.0, y, [(0, 3.15), (0.2, 3.15), (0.28, 3.75), (0.24, 3.75), (0.17, 3.2), (0, 3.2)], C, n=14)


@piece("diner", "dinerfountainTaps")
def _(p):
    for y in (1.1, 2.0, 2.9):
        ball(p, 3.17, y, 5.14, 0.15, nu=10, nv=7)
    for k in range(3):  # bubbles on its badge
        ball(p, 2.98, 1.35 + k * 0.65, 5.32 + (k % 2) * 0.22, 0.16, nu=10, nv=7)


# ---- giant milkshake

@piece("diner", "dinershakeGlass")
def _(p):
    shake(p, 2, 2, 0, 3.4, "glass")


@piece("diner", "dinershakeMilk")
def _(p):
    shake(p, 2, 2, 0, 3.4, "milk")


@piece("diner", "dinershakeCream")
def _(p):
    shake(p, 2, 2, 0, 3.4, "cream")


@piece("diner", "dinershakeCherry")
def _(p):
    shake(p, 2, 2, 0, 3.4, "cherry")


@piece("diner", "dinershakeStraw")
def _(p):
    shake(p, 2, 2, 0, 3.4, "straw")


@piece("diner", "dinershakeSprinkle")
def _(p):
    rnd = random.Random(5)
    for k in range(26):
        a, t = rnd.random() * 2 * pi, rnd.random()
        r, z = (1.5 - 0.75 * t), 4.45 + 1.3 * t
        c = Vector((2 + r * cos(a), 2 + r * sin(a), z))
        d = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-0.3, 0.6))).normalized() * 0.16
        p.tube([tuple(c - d), tuple(c + d)], 0.06, C, n=5)


# ---- gumball machine

GUM = [[], [], [], []]
_rnd = random.Random(12)
for _k in range(95):
    while True:
        _q = Vector((_rnd.uniform(-1, 1), _rnd.uniform(-1, 1), _rnd.uniform(-1, 0.45)))
        if 0.62 < _q.length < 0.9:
            break
    GUM[_k % 4].append((2 + _q.x * 1.18, 2 + _q.y * 1.18, 4.85 + _q.z * 1.18))


def gum(p, k):
    for x, y, z in GUM[k]:
        ball(p, x, y, z, 0.2, nu=8, nv=5)


for _i, _n in enumerate("ABCD"):
    piece("diner", "dinergum" + _n)(lambda p, _i=_i: gum(p, _i))


@piece("diner", "dinergumRed")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.15, 0), (1.15, 0.2), (0.6, 0.45), (0.35, 0.8), (0.35, 1.9), (0.75, 2.2), (1.0, 2.3), (1.1, 3.6), (0, 3.6)], C, n=24)
    p.lathe(2, 2, [(0.85, 5.85), (0.85, 6.05), (0.6, 6.3), (0.16, 6.4), (0.16, 6.6), (0, 6.65)], C, n=24)


@piece("diner", "dinergumChrome")
def _(p):
    ring(p, 2, 2, 3.65, 1.08, 0.1, n=26, m=6)
    spun(p, (3.02, 2, 2.95), (1, 0, 0), [(0, 0), (0.36, 0), (0.36, 0.12), (0.12, 0.14), (0.12, 0.28), (0, 0.28)], n=18)
    p.box(3.2, 1.72, 2.88, 3.34, 2.28, 3.02, C, bevel=0.03)
    p.box(2.85, 1.65, 2.28, 3.3, 2.35, 2.5, C, bevel=0.05)


@piece("diner", "dinergumGlass")
def _(p):
    p.lathe(2, 2, [(1.0, 3.6), (1.22, 4.0), (1.36, 4.6), (1.32, 5.15), (1.1, 5.65), (0.85, 5.9)], C, n=28)


# ---- EAT sign on a pole, with an arrow of bulbs

@piece("diner", "dinersignRed")
def _(p):
    b = [(0.5, 5.0), (3.2, 5.0), (3.2, 8.6), (0.5, 8.6)]
    slab(p, b, 1.75, 2.25)
    slab(p, [(0.35, 8.6), (3.4, 8.6), (3.9, 9.3), (0.9, 9.3)], 1.7, 2.3)


@piece("diner", "dinersignYellow")
def _(p):
    # the arrow that curls over the top and points down at the door
    pts = [(3.35, 9.1), (3.85, 9.1), (3.85, 5.0), (4.2, 5.0), (3.6, 4.1), (3.0, 5.0), (3.35, 5.0)]
    slab(p, pts, 1.8, 2.2)


@piece("diner", "dinersignLetters")
def _(p):
    rows = {"E": ["111", "1..", "11.", "1..", "111"], "A": [".1.", "1.1", "111", "1.1", "1.1"], "T": ["111", ".1.", ".1.", ".1.", ".1."]}
    # one word down the board, one letter a line (read from the front)
    for i, ch in enumerate("EAT"):
        for r, line in enumerate(rows[ch]):
            for c, on in enumerate(line):
                if on == "1":
                    y = 2.45 - c * 0.5
                    z = 8.35 - i * 1.16 - r * 0.17
                    p.box(2.25, y - 0.22, z - 0.17, 2.36, y + 0.28, z, C, bevel=0.0)


@piece("diner", "dinersignBulbs")
def _(p):
    for z in [5.3 + k * 0.55 for k in range(7)]:
        ball(p, 2.24, 3.6, z, 0.13, nu=8, nv=6)
    for y in (0.95, 1.5, 2.05, 2.6, 3.15):
        ball(p, 2.34, y, 8.95, 0.13, nu=8, nv=6)
    ball(p, 2.24, 3.6, 4.6, 0.13, nu=8, nv=6)


@piece("diner", "dinersignPole")
def _(p):
    p.lathe(2, 1.85, [(0, 0), (1.2, 0), (1.2, 0.15), (0.5, 0.4), (0.2, 0.6), (0.2, 5.1), (0, 5.1)], C, n=22)


# ---- jukebox-red soda fridge with bottles

@piece("diner", "dinerfridgeRed")
def _(p):
    p.box(0.5, 0.35, 0.3, 3.1, 0.7, 7.6, C, bevel=0.12)
    p.box(0.5, 3.3, 0.3, 3.1, 3.65, 7.6, C, bevel=0.12)
    p.box(0.5, 0.35, 0.3, 0.9, 3.65, 7.6, C, bevel=0.1)
    p.box(0.5, 0.35, 6.4, 3.1, 3.65, 7.7, C, bevel=0.3)
    p.box(0.5, 0.35, 0.2, 3.1, 3.65, 1.2, C, bevel=0.12)


@piece("diner", "dinerfridgeChrome")
def _(p):
    for z in (2.75, 4.2, 5.6):
        p.box(0.9, 0.7, z, 2.85, 3.3, z + 0.1, C, bevel=0.02)
    for a, b, c, d in ((0.62, 1.15, 3.38, 1.32), (0.62, 6.25, 3.38, 6.42), (0.62, 1.15, 0.8, 6.42), (3.2, 1.15, 3.38, 6.42)):
        p.box(3.06, a, b, 3.2, c, d, C, bevel=0.04)
    p.tube([(3.2, 0.95, 3.2), (3.42, 0.95, 3.3), (3.42, 0.95, 4.4), (3.2, 0.95, 4.5)], 0.07, C, n=7)
    p.box(0.7, 0.5, 0, 2.9, 3.5, 0.25, C, bevel=0.02)


@piece("diner", "dinerfridgeLight")
def _(p):
    p.box(0.9, 0.7, 1.2, 0.98, 3.3, 6.4, C, bevel=0)
    p.box(3.08, 0.8, 6.65, 3.16, 3.2, 7.35, C, bevel=0.12)


def bottle(p, x, y, z):
    p.lathe(x, y, [(0, z), (0.21, z), (0.22, z + 0.5), (0.18, z + 0.62), (0.09, z + 0.82), (0.09, z + 1.02), (0, z + 1.02)], C, n=10)


for _i, _n in enumerate("ABC"):
    @piece("diner", "dinerfridgeSoda" + _n)
    def _(p, _i=_i):
        for r, z in enumerate((1.2, 2.85, 4.3)):
            for c in range(5):
                if (c + r) % 3 == _i:
                    bottle(p, 2.3, 0.98 + c * 0.51, z)
                    bottle(p, 1.6, 0.98 + c * 0.51, z)


# ---- the sofa made from an old car's tail

@piece("diner", "dinercarPaint")
def _(p):
    # the tail of the car, with a fin on each side
    p.puff(0.2, 0.5, 0.7, 1.9, 7.5, 3.4, C, e=0.25)
    for y0, y1 in ((0.2, 1.05), (6.95, 7.8)):
        p.puff(0.2, y0, 0.6, 3.8, y1, 2.7, C, e=0.25)
        m = (y0 + y1) / 2
        b = bmesh.new()
        prof = [(0.05, 2.3), (3.7, 2.3), (3.5, 2.75), (1.6, 3.5), (0.0, 5.1)]
        l = [b.verts.new((x, m - 0.3 * (1 if z < 3 else 0.45), z)) for x, z in prof]
        r = [b.verts.new((x, m + 0.3 * (1 if z < 3 else 0.45), z)) for x, z in prof]
        b.faces.new(l)
        b.faces.new(r[::-1])
        for i in range(5):
            j = (i + 1) % 5
            b.faces.new((l[j], l[i], r[i], r[j]))
        p._take(b, C)


@piece("diner", "dinercarSeat")
def _(p):
    p.puff(1.2, 1.1, 1.2, 3.85, 6.9, 2.45, C, e=0.3)
    for k in range(7):
        y = 1.12 + k * 5.76 / 7
        p.puff(1.05, y, 2.0, 1.95, y + 0.82, 4.5, C, e=0.5, nu=12, nv=8)


@piece("diner", "dinercarChrome")
def _(p):
    p.puff(3.5, 0.1, 0.55, 4.0, 7.9, 1.15, C, e=0.4)
    p.puff(0.0, 0.4, 0.6, 0.35, 7.6, 1.2, C, e=0.4)
    for y in (0.16, 7.72):
        p.box(0.4, y, 2.0, 3.5, y + 0.12, 2.18, C, bevel=0.04)
    for y in (0.62, 7.38):
        spun(p, (1.1, y + (-0.38 if y < 4 else 0.38), 0.85), (0, -1 if y < 4 else 1, 0), [(0, 0), (0.42, 0), (0.4, 0.12), (0.15, 0.2), (0, 0.22)], n=18)


@piece("diner", "dinercarTyre")
def _(p):
    for y in (0.35, 7.65):
        spun(p, (1.1, y, 0.85), (0, 1, 0), [(0, -0.28), (0.8, -0.28), (0.85, -0.15), (0.85, 0.15), (0.8, 0.28), (0, 0.28)], n=24)


@piece("diner", "dinercarLight")
def _(p):
    for y in (0.62, 7.38):
        for z in (3.1, 3.7):
            spun(p, (3.15 - (z - 3.1) * 1.9, y, z - 0.05), (1, 0, 0.6), [(0.24, 0), (0.22, 0.12), (0, 0.5), (0, 0)], n=14)
        spun(p, (3.72, y, 1.75), (1, 0, 0), [(0, 0), (0.32, 0), (0.3, 0.14), (0, 0.22)], n=18)


# ---- checkerboard rug

@piece("diner", "dinerrugRed")
def _(p):
    flat_disc(p, 4, 4, 3.85, 0, 0.1, 56)


@piece("diner", "dinerrugWhite")
def _(p):
    p.lathe(4, 4, [(3.2, 0.08), (3.5, 0.08), (3.5, 0.14), (3.2, 0.14), (3.2, 0.08)], C, n=56)
    b = bmesh.new()
    flat_disc(p, 4, 4, 3.05, 0.05, 0.12, 48)
    b.free()


@piece("diner", "dinerrugBlack")
def _(p):
    s = 0.76
    for i in range(-4, 4):
        for j in range(-4, 4):
            if (i + j) % 2 == 0 and max(abs(i), abs(i + 1)) ** 2 + max(abs(j), abs(j + 1)) ** 2 <= 15.6:
                p.box(4 + i * s, 4 + j * s, 0.1, 4 + (i + 1) * s, 4 + (j + 1) * s, 0.15, C, bevel=0)


# ---- a lamp made of fries

@piece("diner", "dinerfriesBox")
def _(p):
    b = bmesh.new()
    rows = []
    for z, r in ((0.15, 0.95), (3.1, 1.35)):
        rows.append([(2 + r * 0.72 * sx, 2 + r * sy, z) for sx, sy in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
    lo, hi = [[b.verts.new(v) for v in row] for row in rows]
    b.faces.new(lo[::-1])
    for i in range(4):
        j = (i + 1) % 4
        b.faces.new((lo[i], lo[j], hi[j], hi[i]))
    p._take(b, C)
    # the tall back and the dipped front of the carton
    p.box(1.0, 0.66, 3.0, 1.14, 3.34, 4.1, C, bevel=0.04)


@piece("diner", "dinerfriesStripe")
def _(p):
    for y in (1.15, 2.0, 2.85):
        t = (y - 2) * 0.16
        slab(p, [(y - 0.2 - t * 0.6, 0.25), (y + 0.2 - t * 0.6, 0.25), (y + 0.26 + t, 3.05), (y - 0.26 + t, 3.05)], 2.72, 3.02)


@piece("diner", "dinerfriesGlow")
def _(p):
    rnd = random.Random(3)
    for i in range(4):
        for j in range(6):
            x, y = 1.28 + i * 0.46, 0.92 + j * 0.43
            h = 4.6 + rnd.uniform(-0.5, 1.2) - i * 0.32
            lean = (rnd.uniform(-7, 7) + (j - 2.5) * 3)
            p.box(x - 0.15, y - 0.15, 2.6, x + 0.15, y + 0.15, h, C, bevel=0.03, rot=("X", -lean))


# =============================================================== MOROCCAN
# A courtyard in the desert sun: carved screens, brass lanterns, deep jewel
# cushions and star tiles.

def star(cx, cy, r, inner=0.62, points=8, turn=0.0):
    """The outline of a star, as (y, z) or (x, y) points."""
    out = []
    for k in range(points * 2):
        a = turn + pi * k / points
        q = r if k % 2 == 0 else r * inner
        out.append((cx + q * cos(a), cy + q * sin(a)))
    return out


def flat_star(p, x, y, z0, z1, r, inner=0.62, points=8, turn=0.0):
    b = bmesh.new()
    pts = star(x, y, r, inner, points, turn)
    hi = [b.verts.new((u, v, z1)) for u, v in pts]
    lo = [b.verts.new((u, v, z0)) for u, v in pts]
    top, bot = b.verts.new((x, y, z1)), b.verts.new((x, y, z0))
    for i in range(len(pts)):
        j = (i + 1) % len(pts)
        b.faces.new((hi[i], hi[j], top))
        b.faces.new((lo[j], lo[i], bot))
        b.faces.new((lo[i], lo[j], hi[j], hi[i]))
    p._take(b, C)
    for f in list(p.bm.faces)[-len(pts) * 3:]:
        f.smooth = False


def horseshoe(y0, y1, spring, r_extra=0.22, n=20):
    """The inside edge of a keyhole arch, from the foot on one side to the
    other: straight legs, then a circle a little wider than they are."""
    c = (y0 + y1) / 2
    half = (y1 - y0) / 2
    R = half * (1 + r_extra)
    dip = math.acos(half / R)
    pts = [(y0, 0.0), (y0, spring)]
    for k in range(n + 1):
        a = pi + dip - (pi + 2 * dip) * k / n
        pts.append((c + R * cos(a), spring + R * sin(dip) + R * sin(a)))
    pts += [(y1, spring), (y1, 0.0)]
    return pts


def wall_with_hole(p, hole, y0, y1, top, x0, x1):
    """A flat wall from y0 to y1 and up to `top`, with `hole` cut out."""
    for (ya, za), (yb, zb) in zip(hole, hole[1:]):
        if abs(ya - yb) < 1e-4:
            continue
    b = bmesh.new()
    rows = []
    for x in (x1, x0):
        inner = [b.verts.new((x, y, z)) for y, z in hole]
        outer = []
        n = len(hole) - 1
        for k, (y, z) in enumerate(hole):
            t = k / n
            # walk round the outside: up the left, along the top, down the right
            total = top * 2 + (y1 - y0)
            s = t * total
            if s < top:
                outer.append(b.verts.new((x, y0, s)))
            elif s < top + y1 - y0:
                outer.append(b.verts.new((x, y0 + s - top, top)))
            else:
                outer.append(b.verts.new((x, y1, max(0.0, total - s))))
        rows.append((inner, outer))
    for i in range(len(hole) - 1):
        (fi, fo), (bi, bo) = rows
        b.faces.new((fi[i], fi[i + 1], fo[i + 1], fo[i]))
        b.faces.new((bi[i + 1], bi[i], bo[i], bo[i + 1]))
        b.faces.new((fi[i + 1], fi[i], bi[i], bi[i + 1]))
        b.faces.new((fo[i], fo[i + 1], bo[i + 1], bo[i]))
    p._take(b, C)
    for f in list(p.bm.faces)[-4 * (len(hole) - 1):]:
        f.smooth = False


def tassel(p, x, y, z, s=1.0):
    ball(p, x, y, z, 0.1 * s, nu=8, nv=6)
    p.lathe(x, y, [(0, z - 0.5 * s), (0.13 * s, z - 0.5 * s), (0.07 * s, z - 0.08 * s), (0, z - 0.06 * s)], C, n=8)


# ---- low majlis sofa

@piece("morocco", "marosofaBase")
def _(p):
    p.box(0.3, 0.3, 0, 3.7, 7.7, 0.9, C, bevel=0.08)


@piece("morocco", "marosofaGold")
def _(p):
    p.box(0.25, 0.25, 0.78, 3.76, 7.75, 0.95, C, bevel=0.04)
    for k in range(9):
        slab(p, star(0.75 + k * 0.81, 0.42, 0.22), 3.68, 3.76)


@piece("morocco", "marosofaSeat")
def _(p):
    p.puff(0.35, 0.3, 0.9, 3.75, 7.7, 2.3, C, e=0.25)


@piece("morocco", "marosofaBack")
def _(p):
    for y in (0.4, 2.85, 5.3):
        p.puff(0.3, y, 2.0, 1.25, y + 2.32, 4.5, C, e=0.35, rot=("Y", -8))


@piece("morocco", "marosofaPillowA")
def _(p):
    cushion(p, 1.3, 0.6, 2.25, 1.9, 2.1, 3.75, soft=0.5, rot=(("Y", -18), ("Z", 10)))
    p.tube([(2.6, 6.9, 2.75), (2.6, 4.95, 2.75)], 0.48, C, n=14)
    ball(p, 2.6, 6.9, 2.75, 0.48)
    ball(p, 2.6, 4.95, 2.75, 0.48)


@piece("morocco", "marosofaPillowB")
def _(p):
    cushion(p, 1.3, 2.7, 2.25, 1.9, 4.1, 3.65, soft=0.5, rot=(("Y", -18), ("Z", -8)))
    for y in (5.2, 5.92, 6.64):
        p.lathe(0, 0, [(0.505, -0.1), (0.505, 0.1), (0.45, 0.1), (0.45, -0.1), (0.505, -0.1)], C, n=18, matrix=along(2.6, y, 2.75, (0, 1, 0)))


# ---- leather pouf

@piece("morocco", "maropoufLeather")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.2, 0), (1.55, 0.35), (1.65, 0.9), (1.5, 1.6), (1.1, 1.95), (0, 2.05)], C, n=32)


@piece("morocco", "maropoufStitch")
def _(p):
    for k in range(8):
        a = pi * k / 4
        p.tube([(2 + r * cos(a), 2 + r * sin(a), z) for r, z in ((0.5, 2.05), (1.1, 1.98), (1.52, 1.62), (1.68, 0.9), (1.57, 0.35))], 0.045, C, n=5)
    flat_star(p, 2, 2, 2.0, 2.1, 0.75)


# ---- brass tray table with tea

@piece("morocco", "maroteaWood")
def _(p):
    for k in range(4):  # folding legs
        a = pi * k / 4 + 0.2
        dx, dy = cos(a) * 1.1, sin(a) * 1.1
        p.tube([(2 - dx, 2 - dy, 0), (2 + dx * 0.85, 2 + dy * 0.85, 1.75)], 0.1, C, n=7)
        p.tube([(2 + dx, 2 + dy, 0), (2 - dx * 0.85, 2 - dy * 0.85, 1.75)], 0.1, C, n=7)


@piece("morocco", "maroteaBrass")
def _(p):
    p.lathe(2, 2, [(0, 1.72), (1.55, 1.72), (1.78, 1.95), (1.7, 1.97), (1.5, 1.82), (0, 1.82)], C, n=36)
    # the tall teapot
    p.lathe(1.7, 1.75, [(0, 1.82), (0.28, 1.82), (0.22, 1.92), (0.45, 2.2), (0.46, 2.45), (0.25, 2.75), (0.2, 2.95), (0.3, 3.0), (0.16, 3.25), (0.05, 3.38), (0.08, 3.46), (0, 3.52)], C, n=20)
    p.tube([(2.1, 1.75, 2.3), (2.45, 1.75, 2.45), (2.55, 1.75, 2.8), (2.75, 1.75, 2.95)], 0.07, C, n=7)
    p.tube([(1.35, 1.75, 2.85), (0.95, 1.75, 2.8), (0.95, 1.75, 2.35), (1.28, 1.75, 2.2)], 0.06, C, n=7)


@piece("morocco", "maroteaStar")
def _(p):
    flat_star(p, 2, 2, 1.8, 1.85, 1.25)


@piece("morocco", "maroteaGlass")
def _(p):
    for x, y in ((2.75, 2.5), (2.1, 2.95), (1.3, 2.8)):
        p.lathe(x, y, [(0, 1.85), (0.16, 1.85), (0.14, 2.05), (0.21, 2.32), (0, 2.32)], C, n=12)


# ---- hanging lanterns on a stand

def lantern(p, x, y, z, s, part):
    if part == "frame":
        p.lathe(x, y, [(0, z + 0.95 * s), (0.62 * s, z + 0.95 * s), (0.5 * s, z + 1.15 * s), (0.2 * s, z + 1.5 * s), (0.05 * s, z + 1.75 * s), (0, z + 1.75 * s)], C, n=8)
        p.lathe(x, y, [(0, z - 0.3 * s), (0.1 * s, z - 0.2 * s), (0.45 * s, z), (0.45 * s, z + 0.08 * s), (0, z + 0.08 * s)], C, n=8)
        for k in range(8):
            a = 2 * pi * k / 8
            p.tube([(x + 0.43 * s * cos(a), y + 0.43 * s * sin(a), z + 0.05 * s), (x + 0.6 * s * cos(a), y + 0.6 * s * sin(a), z + 0.55 * s), (x + 0.57 * s * cos(a), y + 0.57 * s * sin(a), z + 0.97 * s)], 0.05 * s, C, n=5)
    else:
        p.lathe(x, y, [(0, z + 0.05 * s), (0.38 * s, z + 0.05 * s), (0.54 * s, z + 0.55 * s), (0.5 * s, z + 0.96 * s), (0, z + 0.96 * s)], C, n=8)


LAMPS = [(2.0, 0.75, 5.1, 0.95, "A"), (2.0, 3.25, 4.3, 1.15, "B"), (2.0, 2.0, 3.0, 0.85, "C")]


@piece("morocco", "marolampBrass")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.1, 0), (1.1, 0.12), (0.5, 0.3), (0.14, 0.5), (0.11, 1.0), (0, 1.0)], C, n=24)
    # a hoop on a foot; the lanterns hang inside it
    pts = [(2, 2 - 0.0, 0.5)]
    p.tube([(2, 2 + 1.75 * sin(a), 5.6 + 2.6 * -cos(a)) for a in [2 * pi * k / 32 for k in range(33)]], 0.1, C, n=7)
    p.tube([(2, 2, 0.4), (2, 2, 3.02)], 0.12, C, n=8)
    for x, y, z, s, _n in LAMPS:
        t = 5.6 + 2.6 * math.sqrt(max(0, 1 - ((y - 2) / 1.75) ** 2))
        p.tube([(x, y, z + 1.7 * s), (x, y, t)], 0.03, C, n=5)
        lantern(p, x, y, z, s, "frame")


for _x, _y, _z, _s, _n in LAMPS:
    piece("morocco", "marolampGlow" + _n)(lambda p, _x=_x, _y=_y, _z=_z, _s=_s: lantern(p, _x, _y, _z, _s, "glass"))


# ---- keyhole arch

KEY = horseshoe(1.75, 6.25, 4.6)


@piece("morocco", "maroarchWall")
def _(p):
    wall_with_hole(p, KEY, 0.35, 7.65, 9.4, 1.5, 2.5)


@piece("morocco", "maroarchTrim")
def _(p):
    p.box(1.4, 0.25, 9.3, 2.6, 7.75, 9.6, C, bevel=0.05)
    for k in range(8):  # steps along the top
        y = 0.45 + k * 0.93
        p.box(1.6, y, 9.55, 2.4, y + 0.6, 10.0, C, bevel=0.03)
        p.box(1.6, y + 0.15, 9.95, 2.4, y + 0.45, 10.3, C, bevel=0.03)
    for (ya, za), (yb, zb) in zip(KEY, KEY[1:]):
        p.tube([(2.52, ya, za), (2.52, yb, zb)], 0.13, C, n=6)
    for y in (1.75, 6.25):
        p.box(1.42, y - 0.28, 4.35, 2.68, y + 0.28, 4.65, C, bevel=0.05)


@piece("morocco", "maroarchTileA")
def _(p):
    for y in (1.05, 6.95):
        for k in range(5):
            slab(p, star(y, 0.75 + k * 0.82, 0.36), 2.48, 2.58)
    for y in (0.95, 7.05):
        slab(p, star(y, 8.35, 0.5), 2.48, 2.58)


@piece("morocco", "maroarchTileB")
def _(p):
    for y in (1.05, 6.95):
        for k in range(5):
            slab(p, star(y, 0.75 + k * 0.82, 0.17, turn=pi / 8), 2.57, 2.64)
    for y in (0.95, 7.05):
        slab(p, star(y, 8.35, 0.24, turn=pi / 8), 2.57, 2.64)
    for k in range(6):  # tall panels at the foot
        pass


# ---- folding screen of carved stars

@piece("morocco", "maroscreenWood")
def _(p):
    for i in range(3):
        y0 = 0.25 + i * 2.52
        x = 2.1 + (0.35 if i == 1 else 0.0)
        w = 2.42
        for y in (y0, y0 + w - 0.22):
            p.box(x - 0.14, y, 0, x + 0.14, y + 0.22, 6.2, C, bevel=0.04)
        for z in (0.3, 1.75, 5.95):
            p.box(x - 0.12, y0, z, x + 0.12, y0 + w, z + 0.2, C, bevel=0.03)
        c = y0 + w / 2
        slab(p, [(y0, 6.1), (y0 + w, 6.1), (y0 + w, 6.4), (c + 0.5, 6.85), (c, 7.45), (c - 0.5, 6.85), (y0, 6.4)], x - 0.12, x + 0.12)
        # the lattice: stars joined by thin bars
        for r in range(4):
            for q in range(2):
                yy, zz = y0 + 0.66 + q * 1.1, 2.42 + r * 0.99
                pts = star(yy, zz, 0.42, inner=0.72) + star(yy, zz, 0.42, inner=0.72)[:1]
                p.tube([(x, u, v) for u, v in pts], 0.055, C, n=5)
                p.tube([(x, yy, zz - 0.5), (x, yy, zz - 0.4)], 0.05, C, n=5)
                p.tube([(x, yy, zz + 0.4), (x, yy, zz + 0.5)], 0.05, C, n=5)
                p.tube([(x, yy - 0.55, zz), (x, yy - 0.4, zz)], 0.05, C, n=5)
                p.tube([(x, yy + 0.4, zz), (x, yy + 0.55, zz)], 0.05, C, n=5)


@piece("morocco", "maroscreenPanel")
def _(p):
    for i in range(3):
        y0 = 0.25 + i * 2.52
        x = 2.1 + (0.35 if i == 1 else 0.0)
        p.box(x - 0.08, y0 + 0.2, 0.45, x + 0.08, y0 + 2.24, 1.8, C, bevel=0.02)


@piece("morocco", "maroscreenGold")
def _(p):
    for i in range(3):
        y0 = 0.25 + i * 2.52
        x = 2.1 + (0.35 if i == 1 else 0.0)
        slab(p, star(y0 + 1.21, 1.12, 0.5), x + 0.06, x + 0.14)
        ball(p, x, y0 + 1.21, 7.55, 0.16, nu=10, nv=7)
        for r in range(4):
            for q in range(2):
                ball(p, x, y0 + 0.66 + q * 1.1, 2.42 + r * 0.99, 0.13, nu=8, nv=6)


# ---- tiled fountain (two by two)

@piece("morocco", "marofountWall")
def _(p):
    p.lathe(4, 4, [(0, 0), (3.6, 0), (3.6, 0.3), (3.4, 0.35), (3.4, 1.35), (2.95, 1.35), (2.95, 0.5), (0, 0.5)], C, n=8)
    p.lathe(4, 4, [(0, 0.4), (0.6, 0.4), (0.42, 0.7), (0.3, 1.2), (0.38, 2.1), (0.6, 2.35), (1.5, 2.75), (1.62, 3.0), (1.45, 3.0), (0.6, 2.6), (0.25, 2.65), (0.2, 3.4), (0.55, 3.75), (0.62, 3.9), (0.5, 3.9), (0, 3.7)], C, n=24)


@piece("morocco", "marofountRim")
def _(p):
    p.lathe(4, 4, [(2.85, 1.32), (3.6, 1.32), (3.66, 1.42), (3.6, 1.56), (2.85, 1.56), (2.85, 1.32)], C, n=8)


@piece("morocco", "marofountTileA")
def _(p):
    R = 3.4 * cos(pi / 8)
    for k in range(8):
        a = pi / 8 + pi * k / 4
        n, t = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
        for u in (-0.75, 0.0, 0.75):
            b = bmesh.new()
            c = Vector((4, 4, 0.84)) + n * (R + 0.03) + t * u
            vs = [b.verts.new(c + t * y + Vector((0, 0, z))) for y, z in star(0, 0, 0.36)]
            mid = b.verts.new(c + n * 0.06)
            for i in range(16):
                b.faces.new((vs[i], vs[(i + 1) % 16], mid))
            p._take(b, C)


@piece("morocco", "marofountWater")
def _(p):
    p.lathe(4, 4, [(0, 1.1), (3.0, 1.1), (0, 1.12)], C, n=8)
    p.lathe(4, 4, [(0, 2.88), (1.5, 2.88), (0, 2.9)], C, n=24)
    for k in range(8):  # thin falls off the bowl
        a = 2 * pi * k / 8
        p.tube([(4 + r * cos(a), 4 + r * sin(a), z) for r, z in ((1.5, 2.95), (1.72, 2.8), (1.86, 2.2), (1.95, 1.1))], 0.07, C, n=6)
    p.tube([(4, 4, 3.7), (4, 4, 4.5)], 0.1, C, n=7)


@piece("morocco", "marofountPetal")
def _(p):
    rnd = random.Random(8)
    for k in range(16):
        a, r = rnd.random() * 2 * pi, rnd.uniform(0.9, 2.6)
        p.puff(4 + r * cos(a) - 0.16, 4 + r * sin(a) - 0.12, 1.1, 4 + r * cos(a) + 0.16, 4 + r * sin(a) + 0.12, 1.2, C, e=0.9, nu=8, nv=5, rot=("Z", rnd.uniform(0, 180)))


# ---- carved chair with a keyhole back

@piece("morocco", "marochairWood")
def _(p):
    for y in (0.5, 3.2):
        p.box(0.5, y, 0, 0.8, y + 0.3, 2.2, C, bevel=0.05)
        p.box(3.1, y, 0, 3.4, y + 0.3, 2.2, C, bevel=0.05)
        p.box(0.5, y - 0.02, 3.2, 3.5, y + 0.32, 3.45, C, bevel=0.07)
        p.box(3.1, y, 2.2, 3.4, y + 0.3, 3.3, C, bevel=0.05)
    p.box(0.5, 0.5, 1.75, 3.45, 3.5, 2.1, C, bevel=0.06)
    hole = [(y + 0.0, z + 2.1) for y, z in horseshoe(1.15, 2.85, 1.5)]
    b = [(q, r - 2.1) for q, r in hole]
    # back board, moved up to the seat
    start = len(p.bm.verts)
    wall_with_hole(p, b, 0.5, 3.5, 4.3, 0.5, 0.75)
    p.bm.verts.ensure_lookup_table()
    for v in list(p.bm.verts)[start:]:
        v.co.z += 2.0
    slab(p, [(0.5, 6.2), (3.5, 6.2), (2.6, 6.75), (2, 7.35), (1.4, 6.75)], 0.5, 0.75)


@piece("morocco", "marochairCushion")
def _(p):
    cushion(p, 0.8, 0.65, 2.0, 3.4, 3.35, 2.75, soft=0.4)
    p.box(0.56, 1.0, 2.1, 0.66, 3.0, 5.6, C, bevel=0.0)


@piece("morocco", "marochairGold")
def _(p):
    for y in (0.65, 3.35):
        ball(p, 3.25, y, 3.6, 0.17, nu=10, nv=7)
        ball(p, 0.62, y, 6.35, 0.17, nu=10, nv=7)
    slab(p, star(2.0, 6.55, 0.3), 0.74, 0.82)
    for y in (1.0, 2.0, 3.0):
        slab(p, star(y, 1.92, 0.17), 3.44, 3.52)


# ---- stacked cushions and rugs in a basket

@piece("morocco", "marorollBasket")
def _(p):
    prof = [(0, 0), (1.15, 0), (1.45, 0.7), (1.5, 1.5), (1.35, 2.3), (1.22, 2.3), (1.3, 1.5), (1.2, 0.8), (0, 0.4)]
    p.lathe(2, 2, prof, C, n=28)
    for z, r in ((0.4, 1.32), (0.9, 1.5), (1.4, 1.53), (1.9, 1.46), (2.3, 1.32)):
        ring(p, 2, 2, z, r, 0.09, n=28, m=5)


def roll(p, x, y, h, r, lean, part):
    q = Vector((lean[0], lean[1], 1)).normalized()
    if part == "cloth":
        p.lathe(0, 0, [(0, 0), (r, 0), (r, h), (r * 0.7, h), (r * 0.7, h - 0.1), (r * 0.5, h - 0.1), (r * 0.5, h), (0, h)], C, n=16, matrix=along(x, y, 0.45, q))
    else:
        for z in (h - 0.55, h - 1.1, h - 1.65):
            p.lathe(0, 0, [(r, z), (r + 0.03, z), (r + 0.03, z + 0.22), (r, z + 0.22), (r, z)], C, n=16, matrix=along(x, y, 0.45, q))


ROLLS = [(1.5, 1.6, 4.6, 0.42, (-0.12, -0.12)), (2.5, 1.5, 4.0, 0.4, (0.12, -0.14)), (2.05, 2.6, 5.1, 0.45, (0.02, 0.12))]

for _i, _n in enumerate("ABC"):
    piece("morocco", "maroroll" + _n)(lambda p, _i=_i: roll(p, *ROLLS[_i], "cloth"))


@piece("morocco", "marorollStripe")
def _(p):
    for r in ROLLS:
        roll(p, *r, "stripe")


# ---- camel

@piece("morocco", "marocamelBody")
def _(p):
    p.puff(0.75, 1.2, 2.2, 3.35, 2.8, 4.1, C, e=0.8)
    p.puff(1.2, 1.4, 3.3, 2.5, 2.6, 4.85, C, e=0.9)
    for x, y in ((1.1, 1.5), (1.1, 2.5), (2.95, 1.5), (2.95, 2.5)):
        p.tube([(x, y, 3.0), (x + 0.04, y, 1.5), (x, y, 0.15)], 0.2, C, n=9)
        p.lathe(x + 0.03, y, [(0, 0), (0.28, 0), (0.28, 0.14), (0.18, 0.3), (0, 0.3)], C, n=12)
    p.tube([(3.0, 2, 3.2), (3.45, 2, 3.25), (3.6, 2, 3.9), (3.5, 2, 4.9), (3.45, 2, 5.4)], 0.3, C, n=10)
    p.puff(3.0, 1.62, 5.15, 4.1, 2.38, 5.85, C, e=0.8)
    p.puff(3.6, 1.68, 5.05, 4.35, 2.32, 5.6, C, e=0.8)
    for y in (1.62, 2.38):
        ball(p, 3.2, y, 5.85, 0.15, squash=1.3, nu=8, nv=6)
    p.tube([(0.85, 2, 3.3), (0.6, 2, 2.9), (0.62, 2, 2.2)], 0.07, C, n=6)


@piece("morocco", "marocamelSaddle")
def _(p):
    for y0, y1 in ((1.05, 1.3), (2.7, 2.95)):
        p.box(1.15, y0, 2.35, 2.6, y1, 3.9, C, bevel=0.08)
    p.puff(1.08, 1.12, 3.5, 2.66, 2.88, 4.95, C, e=0.75)
    p.tube([(3.28, 1.68, 5.3), (3.28, 2, 5.12), (3.28, 2.32, 5.3)], 0.06, C, n=5)


@piece("morocco", "marocamelGold")
def _(p):
    for y in (1.0, 3.0):
        for x in (1.25, 1.65, 2.1, 2.5):
            tassel(p, x, y, 2.4, 0.8)
    for x in (1.2, 1.87, 2.55):
        for y in (1.04, 2.96):
            ball(p, x, y, 3.0, 0.1, nu=8, nv=6)
    tassel(p, 0.62, 2, 2.2, 1.1)
    p.puff(1.5, 1.5, 4.75, 2.25, 2.5, 5.08, C, e=0.6)


@piece("morocco", "marocamelFace")
def _(p):
    for y in (1.72, 2.28):
        ball(p, 3.78, y, 5.62, 0.1, nu=8, nv=6)
    for y in (1.9, 2.1):
        ball(p, 4.32, y, 5.4, 0.05, nu=6, nv=4)


# ---- star rug

@piece("morocco", "marorugBase")
def _(p):
    p.box(0.35, 0.3, 0, 7.65, 7.7, 0.1, C, bevel=0)


@piece("morocco", "marorugStar")
def _(p):
    flat_star(p, 4, 4, 0.05, 0.15, 2.3)
    for x in (1.45, 6.55):
        for y in (1.4, 6.6):
            flat_star(p, x, y, 0.05, 0.15, 0.72)
    for a, b2 in ((0.6, 0.78),):
        p.box(a, a, 0.05, 8 - a, b2, 0.14, C, bevel=0)
        p.box(a, 8 - b2, 0.05, 8 - a, 8 - a, 0.14, C, bevel=0)
        p.box(a, a, 0.05, b2, 8 - a, 0.14, C, bevel=0)
        p.box(8 - b2, a, 0.05, 8 - a, 8 - a, 0.14, C, bevel=0)


@piece("morocco", "marorugGold")
def _(p):
    flat_star(p, 4, 4, 0.1, 0.18, 1.35, turn=pi / 8)
    for x in (1.45, 6.55):
        for y in (1.4, 6.6):
            flat_star(p, x, y, 0.1, 0.18, 0.35)
    for k in range(5):
        for x in (1.45, 6.55):
            p.lathe(x, 2.6 + k * 0.7, [(0, 0.05), (0.2, 0.05), (0.2, 0.14), (0, 0.14)], C, n=4)
            p.lathe(2.6 + k * 0.7, x, [(0, 0.05), (0.2, 0.05), (0.2, 0.14), (0, 0.14)], C, n=4)
    for y in (0.08, 7.7):
        for k in range(18):
            p.box(0.5 + k * 0.4, y, 0, 0.66 + k * 0.4, y + 0.22, 0.05, C, bevel=0)


# ---- olive tree in a painted pot

@piece("morocco", "marotreePot")
def _(p):
    p.lathe(2, 2, [(0, 0), (0.85, 0), (0.95, 0.2), (1.35, 1.3), (1.4, 1.8), (1.55, 1.9), (1.55, 2.15), (1.25, 2.15), (1.2, 1.9), (0, 1.9)], C, n=28)


@piece("morocco", "marotreeTile")
def _(p):
    for k in range(7):
        a = 2 * pi * k / 7
        n, t = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
        b = bmesh.new()
        c = Vector((2, 2, 1.12)) + n * 1.31
        up = Vector((0.3 * cos(a), 0.3 * sin(a), 1)).normalized()
        vs = [b.verts.new(c + t * y + up * z) for y, z in star(0, 0, 0.42)]
        mid = b.verts.new(c + n * 0.06)
        for i in range(16):
            b.faces.new((vs[i], vs[(i + 1) % 16], mid))
        p._take(b, C)


@piece("morocco", "marotreeTrunk")
def _(p):
    p.tube([(2, 2, 1.8), (2.15, 1.9, 3.0), (1.85, 2.05, 4.1), (2.0, 2.0, 5.2)], 0.26, C, n=9)
    p.tube([(2.0, 2.0, 3.8), (2.5, 2.4, 4.7), (2.7, 2.6, 5.6)], 0.14, C, n=7)
    p.tube([(1.95, 2.0, 4.1), (1.4, 1.5, 4.9), (1.2, 1.3, 5.7)], 0.14, C, n=7)


@piece("morocco", "marotreeLeaf")
def _(p):
    rnd = random.Random(6)
    for x, y, z, r in ((2.0, 2.0, 6.6, 1.25), (2.75, 2.75, 6.0, 0.95), (1.15, 1.2, 6.1, 1.0), (2.7, 1.2, 6.1, 0.85), (1.2, 2.7, 6.0, 0.85)):
        ball(p, x, y, z, r * 0.8, squash=0.85, nu=12, nv=8)
        for k in range(26):
            d = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-0.6, 1))).normalized()
            c = Vector((x, y, z)) + Vector((d.x, d.y, d.z * 0.85)) * r * 0.72
            leaf(p, c, d + Vector((0, 0, 0.25)), 0.55, 0.2, 0.2)


@piece("morocco", "marotreeFruit")
def _(p):
    rnd = random.Random(9)
    for k in range(18):
        x, y, z, r = rnd.choice(((2.0, 2.0, 6.6, 1.25), (2.75, 2.75, 6.0, 0.95), (1.15, 1.2, 6.1, 1.0), (2.7, 1.2, 6.1, 0.85)))
        d = Vector((rnd.uniform(-0.2, 1), rnd.uniform(-1, 1), rnd.uniform(-0.8, 0.8))).normalized() * r * 0.98
        ball(p, x + d.x, y + d.y, z + d.z * 0.85, 0.15, squash=1.2, nu=8, nv=6)


# ================================================================= CASTLE
# A toy castle: grey stone, red banners, gold, and a friendly dragon.

def stones(p, y0, y1, z0, z1, x, row=0.62, w=1.15, seed=1, gone=0.45):
    """A few stones that stand out of a wall, on the side at x."""
    rnd = random.Random(seed)
    k = 0
    z = z0
    while z + row * 0.8 <= z1:
        y = y0 - (w / 2 if k % 2 else 0)
        while y < y1 - 0.2:
            a, b = max(y0, y) + 0.04, min(y1, y + w) - 0.04
            if b - a > 0.3 and rnd.random() > gone:
                p.box(x - 0.05, a, z + 0.04, x + 0.07, b, z + row - 0.04, C, bevel=0.04)
            y += w
        z += row
        k += 1


def merlons(p, spots, z, size=0.7, h=0.75):
    for x, y in spots:
        p.box(x - size / 2, y - size / 2, z, x + size / 2, y + size / 2, z + h, C, bevel=0.06)


# ---- throne

@piece("castle", "castlethroneStone")
def _(p):
    p.box(0.2, 0.2, 0, 3.9, 3.8, 0.5, C, bevel=0.1)
    p.box(0.45, 0.45, 0.5, 3.4, 3.55, 1.9, C, bevel=0.08)
    p.box(0.45, 0.45, 1.8, 1.0, 3.55, 6.4, C, bevel=0.08)
    for y in (0.4, 3.0):
        p.box(0.5, y, 1.8, 3.3, y + 0.6, 3.1, C, bevel=0.1)
    slab(p, [(0.45, 6.3), (3.55, 6.3), (2.6, 7.1), (2, 7.5), (1.4, 7.1)], 0.5, 0.95)


@piece("castle", "castlethroneCloth")
def _(p):
    p.puff(0.9, 1.0, 1.8, 3.45, 3.0, 2.45, C, e=0.35)
    p.puff(0.9, 0.95, 2.6, 1.2, 3.05, 5.9, C, e=0.3)
    p.box(3.38, 1.15, 0.52, 3.46, 2.85, 2.1, C, bevel=0.02)
    p.box(3.38, 1.15, 0.5, 3.92, 2.85, 0.56, C, bevel=0.02)


@piece("castle", "castlethroneGold")
def _(p):
    for y in (0.7, 3.3):
        ball(p, 3.2, y, 3.3, 0.3, nu=12, nv=8)
        p.lathe(0.72, y, [(0, 6.35), (0.28, 6.35), (0.2, 6.6), (0.3, 6.85), (0.1, 7.25), (0, 7.4)], C, n=12)
    crown_at(p, 0.98, 2.0, 6.5, 0.42)
    for z in (2.65, 5.85):
        p.box(1.1, 0.85, z, 1.24, 3.15, z + 0.12, C, bevel=0.03)


def crown_at(p, x, y, z, r):
    pts = [(y - r, z), (y + r, z), (y + r * 1.15, z + r * 1.1), (y + r * 0.5, z + r * 0.6), (y, z + r * 1.35), (y - r * 0.5, z + r * 0.6), (y - r * 1.15, z + r * 1.1)]
    slab(p, pts, x - 0.05, x + 0.1)


@piece("castle", "castlethroneGem")
def _(p):
    ball(p, 1.1, 2.0, 6.72, 0.13, nu=8, nv=6)
    for y in (0.7, 3.3):
        ball(p, 3.44, y, 3.3, 0.13, nu=8, nv=6)
    for a, b in ((1.5, 3.4), (2.5, 3.4), (2.0, 4.2), (1.5, 5.0), (2.5, 5.0)):
        ball(p, 1.22, a, b, 0.11, nu=8, nv=6)


# ---- round table of the knights (two by two)

@piece("castle", "castletableWood")
def _(p):
    p.lathe(4, 4, [(0, 2.95), (3.5, 2.95), (3.55, 3.1), (3.5, 3.35), (0, 3.35)], C, n=48)
    p.lathe(4, 4, [(0, 0), (1.9, 0), (1.9, 0.3), (1.0, 0.6), (0.7, 1.2), (0.7, 2.2), (1.4, 2.9), (0, 2.95)], C, n=24)


@piece("castle", "castletableRed")
def _(p):
    for k in range(6):
        a0, a1 = 2 * pi * k / 6, 2 * pi * (k + 0.5) / 6
        n = 6
        b = bmesh.new()
        inner = [b.verts.new((4 + 1.05 * cos(a0 + (a1 - a0) * i / n), 4 + 1.05 * sin(a0 + (a1 - a0) * i / n), 3.39)) for i in range(n + 1)]
        outer = [b.verts.new((4 + 3.25 * cos(a0 + (a1 - a0) * i / n), 4 + 3.25 * sin(a0 + (a1 - a0) * i / n), 3.39)) for i in range(n + 1)]
        for i in range(n):
            b.faces.new((inner[i], outer[i], outer[i + 1], inner[i + 1]))
        p._take(b, C)


@piece("castle", "castletableGold")
def _(p):
    p.lathe(4, 4, [(3.5, 2.98), (3.6, 2.98), (3.6, 3.36), (3.4, 3.41), (3.25, 3.36), (3.5, 2.98)], C, n=48)
    flat_star(p, 4, 4, 3.3, 3.44, 0.95, inner=0.5, points=6)
    for k in range(6):  # goblets
        a = pi / 6 + 2 * pi * k / 6
        p.lathe(4 + 2.5 * cos(a), 4 + 2.5 * sin(a), [(0, 3.36), (0.2, 3.36), (0.05, 3.48), (0.05, 3.65), (0.2, 3.8), (0.24, 4.1), (0.18, 4.1), (0, 3.85)], C, n=12)


# ---- stone wall with a torch

def wall_slit(p, y0, y1, top, part):
    if part == "wall":
        p.box(1.4, y0, 0, 2.6, y1, top, C, bevel=0.05)


@piece("castle", "castlewallStone")
def _(p):
    p.box(1.4, 0.0, 0, 2.6, 8.0, 6.6, C, bevel=0.04)
    merlons(p, [(2.0, 0.5 + k * 1.75) for k in range(5)], 6.75, size=0.95, h=0.95)


@piece("castle", "castlewallLight")
def _(p):
    stones(p, 0.1, 7.9, 0.3, 6.5, 2.6, seed=4)
    stones(p, 0.1, 7.9, 0.3, 6.5, 1.4, seed=9)
    p.box(1.25, 0.0, 6.5, 2.75, 8.0, 6.85, C, bevel=0.08)
    p.box(1.25, 0.0, 0, 2.75, 8.0, 0.35, C, bevel=0.08)


@piece("castle", "castlewallBanner")
def _(p):
    slab(p, [(2.7, 1.6), (4.0, 0.9), (5.3, 1.6), (5.3, 6.0), (2.7, 6.0)], 2.7, 2.8)


@piece("castle", "castlewallGold")
def _(p):
    p.tube([(2.75, 2.5, 6.05), (2.75, 5.5, 6.05)], 0.1, C, n=8)
    ball(p, 2.75, 2.5, 6.05, 0.18, nu=10, nv=7)
    ball(p, 2.75, 5.5, 6.05, 0.18, nu=10, nv=7)
    crown_at(p, 2.82, 4.0, 3.6, 0.75)
    for a, b in (((2.75, 1.75), (4.0, 1.07)), ((4.0, 1.07), (5.25, 1.75))):
        p.tube([(2.8, *a), (2.8, *b)], 0.06, C, n=6)


# ---- wall torch on an iron stand

@piece("castle", "castletorchIron")
def _(p):
    for k in range(3):
        a = 2 * pi * k / 3
        p.tube([(2 + 0.95 * cos(a), 2 + 0.95 * sin(a), 0), (2 + 0.5 * cos(a), 2 + 0.5 * sin(a), 0.6), (2, 2, 1.1)], 0.1, C, n=7)
    p.tube([(2, 2, 0.9), (2, 2, 5.0)], 0.12, C, n=8)
    ring(p, 2, 2, 2.6, 0.26, 0.07, n=14, m=6)
    p.lathe(2, 2, [(0, 4.9), (0.3, 4.95), (0.75, 5.5), (0.8, 5.65), (0.65, 5.65), (0.3, 5.25), (0, 5.2)], C, n=20)
    for k in range(6):
        a = 2 * pi * k / 6
        p.tube([(2 + 0.72 * cos(a), 2 + 0.72 * sin(a), 5.6), (2 + 0.82 * cos(a), 2 + 0.82 * sin(a), 6.05)], 0.06, C, n=5)


def flame(p, x, y, z, r, h, seed=0):
    prof = [(0, 0), (0.7, 0.12), (1.0, 0.32), (0.78, 0.55), (0.4, 0.78), (0, 1.0)]
    p.lathe(x, y, [(r * a, z + h * b) for a, b in prof], C, n=10)


@piece("castle", "castletorchFlameA")
def _(p):
    flame(p, 2, 2, 5.45, 0.6, 1.9)
    flame(p, 2.3, 2.25, 5.45, 0.35, 1.3)
    flame(p, 1.75, 1.7, 5.45, 0.35, 1.25)


@piece("castle", "castletorchFlameB")
def _(p):
    flame(p, 2.36, 2.2, 5.5, 0.3, 1.0)
    flame(p, 2.28, 1.86, 5.5, 0.34, 1.25)


# ---- treasure chest, open

@piece("castle", "castlechestWood")
def _(p):
    p.box(0.8, 0.4, 0, 3.4, 3.6, 1.5, C, bevel=0.06)
    prof = [(1.3 * cos(a), 1.3 * sin(a)) for a in [pi * k / 10 for k in range(11)]]
    b = bmesh.new()
    m = Matrix.Translation((0.8, 0, 1.6)) @ Matrix.Rotation(math.radians(-100), 4, "Y")
    L = [b.verts.new(m @ Vector((1.3 + u, 0.4, v))) for u, v in prof]
    R = [b.verts.new(m @ Vector((1.3 + u, 3.6, v))) for u, v in prof]
    for i in range(10):
        b.faces.new((L[i], L[i + 1], R[i + 1], R[i]))
    b.faces.new((L[10], L[0], R[0], R[10]))
    b.faces.new(L[::-1])
    b.faces.new(R)
    p._take(b, C)


@piece("castle", "castlechestIron")
def _(p):
    for y in (0.36, 1.8, 3.24):
        p.box(0.74, y, 0, 3.46, y + 0.4, 1.54, C, bevel=0.04)
    for z in (0.0, 1.32):
        p.box(0.74, 0.34, z, 3.46, 3.66, z + 0.22, C, bevel=0.04)


@piece("castle", "castlechestGold")
def _(p):
    p.puff(0.95, 0.55, 0.9, 3.25, 3.45, 2.1, C, e=0.8)
    rnd = random.Random(2)
    for k in range(46):
        x, y = rnd.uniform(1.2, 3.0), rnd.uniform(0.75, 3.25)
        z = 1.5 + 0.6 * (1 - ((x - 2.1) / 1.15) ** 2) * (1 - ((y - 2) / 1.45) ** 2)
        d = Vector((rnd.uniform(-0.7, 0.9), rnd.uniform(-0.8, 0.8), 1))
        spun(p, (x, y, z), d, [(0, 0), (0.2, 0), (0.2, 0.07), (0, 0.07)], n=10)
    for x, y in ((3.8, 1.0), (3.75, 2.6), (3.65, 3.0)):
        p.lathe(x, y, [(0, 0), (0.2, 0), (0.2, 0.07), (0, 0.07)], C, n=10)
    p.box(3.44, 1.72, 0.95, 3.56, 2.28, 1.5, C, bevel=0.05)


@piece("castle", "castlechestGem")
def _(p):
    for x, y, z, r in ((2.4, 1.3, 2.15, 0.26), (1.7, 2.6, 2.1, 0.22)):
        p.lathe(x, y, [(0, z - 0.15), (r, z), (r * 0.6, z + 0.18), (0, z + 0.18)], C, n=6)


@piece("castle", "castlechestRuby")
def _(p):
    for x, y, z, r in ((2.6, 2.5, 2.05, 0.28), (1.75, 1.6, 2.2, 0.2), (3.75, 1.75, 0.15, 0.22)):
        p.lathe(x, y, [(0, z - 0.15), (r, z), (r * 0.6, z + 0.18), (0, z + 0.18)], C, n=6)


# ---- small tower with a pointed roof (a lamp)

@piece("castle", "castletowerStone")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.5, 0), (1.5, 0.35), (1.25, 0.5), (1.15, 5.2), (1.5, 5.6), (1.5, 6.1), (0, 6.1)], C, n=24)


@piece("castle", "castletowerLight")
def _(p):
    rnd = random.Random(4)
    for r in range(8):
        for k in range(9):
            if rnd.random() < 0.5:
                continue
            a = 2 * pi * (k + 0.5 * (r % 2)) / 9
            if abs((a + pi) % (2 * pi) - pi) < 0.45 and r in (3, 4, 5):
                continue
            R = 1.24 - 0.02 * r
            z = 0.7 + r * 0.56
            p.box(2 + R - 0.12, 2 - 0.34, z, 2 + R + 0.05, 2 + 0.34, z + 0.46, C, bevel=0.04, rot=None) if False else None
            b = bmesh.new()
            vs = []
            for rr in (R + 0.07,):
                for zz in (z, z + 0.46):
                    for i in range(4):
                        t = a - 0.29 + 0.58 * i / 3
                        vs.append(b.verts.new((2 + rr * cos(t), 2 + rr * sin(t), zz)))
            for i in range(3):
                b.faces.new((vs[i], vs[i + 1], vs[i + 5], vs[i + 4]))
            p._take(b, C)
    for k in range(8):
        a = 2 * pi * k / 8
        c = Vector((2 + 1.3 * cos(a), 2 + 1.3 * sin(a), 0))
        p.box(c.x - 0.28, c.y - 0.28, 6.0, c.x + 0.28, c.y + 0.28, 6.65, C, bevel=0.05)


@piece("castle", "castletowerRoof")
def _(p):
    p.lathe(2, 2, [(0, 6.2), (1.0, 6.2), (1.25, 6.7), (0.65, 8.1), (0.12, 9.5), (0, 9.6)], C, n=20)


@piece("castle", "castletowerGlow")
def _(p):
    for z0, at in ((2.5, 0.0), (3.7, 1.35), (3.4, -1.3)):
        n, t = Vector((cos(at), sin(at), 0)), Vector((-sin(at), cos(at), 0))
        b = bmesh.new()
        pts = [(-0.26, 0), (0.26, 0), (0.26, 0.75), (0.15, 1.0), (0, 1.1), (-0.15, 1.0), (-0.26, 0.75)]
        c = Vector((2, 2, z0)) + n * 1.27
        b.faces.new([b.verts.new(c + t * u + Vector((0, 0, v))) for u, v in pts])
        p._take(b, C)


@piece("castle", "castletowerFlag")
def _(p):
    p.tube([(2, 2, 9.4), (2, 2, 10.6)], 0.05, C, n=6)
    b = bmesh.new()
    for dy in (-0.03, 0.03):
        b.faces.new([b.verts.new(v) for v in ((2, 2 + dy, 10.55), (3.3, 2.1 + dy, 10.2), (2, 2 + dy, 9.85))])
    p._take(b, C)
    for z0, at in ((2.5, 0.0), (3.7, 1.35), (3.4, -1.3)):  # window sills
        n, t = Vector((cos(at), sin(at), 0)), Vector((-sin(at), cos(at), 0))
        c = Vector((2, 2, z0 - 0.08)) + n * 1.28
        p.tube([tuple(c - t * 0.36), tuple(c + t * 0.36)], 0.09, C, n=6)


# ---- baby dragon on a nest of gold

@piece("castle", "castledragonBody")
def _(p):
    p.puff(0.9, 1.0, 0.9, 2.9, 3.0, 3.1, C, e=0.95)
    p.tube([(2.3, 2, 2.6), (2.65, 2, 3.3), (2.7, 2, 3.9)], 0.5, C, n=12)
    p.puff(1.95, 1.15, 3.6, 3.5, 2.85, 5.1, C, e=0.95)
    p.puff(2.8, 1.4, 3.65, 3.95, 2.6, 4.45, C, e=0.85)
    for y in (1.15, 2.85):
        p.puff(2.0, y - 0.35, 0.75, 3.2, y + 0.35, 1.5, C, e=0.9)
        p.tube([(2.5, y, 2.4), (2.95, y * 0.9 + 0.2, 1.95), (3.1, y * 0.8 + 0.4, 1.95)], 0.2, C, n=8)
    p.tube([(1.2, 2, 1.4), (0.7, 2.3, 1.1), (0.55, 3.0, 1.0), (1.1, 3.5, 1.0), (1.9, 3.65, 1.05)], 0.24, C, n=9)


@piece("castle", "castledragonBelly")
def _(p):
    for k in range(5):
        z = 1.15 + k * 0.38
        x = 2.62 + 0.28 * sin(pi * (k + 1) / 6)
        p.puff(x - 0.35, 1.5, z, x + 0.16, 2.5, z + 0.34, C, e=0.8, nu=14, nv=8)
    for k in range(5):  # spines
        x, z = ((2.1, 5.15), (1.85, 4.55), (1.55, 3.3), (1.1, 2.8), (0.85, 2.1))[k]
        spun(p, (x, 2, z - 0.15), (-0.5, 0, 1), [(0, 0), (0.2, 0), (0, 0.5)], n=6)
    for y in (1.5, 2.5):
        spun(p, (2.35, y, 4.85), (-0.5, (y - 2) * 0.4, 1), [(0, 0), (0.17, 0), (0.1, 0.4), (0, 0.65)], n=8)


@piece("castle", "castledragonWing")
def _(p):
    for s in (-1, 1):
        b = bmesh.new()
        pts = [(1.6, 2 + s * 0.8, 2.6), (1.15, 2 + s * 1.35, 4.5), (0.75, 2 + s * 1.95, 4.0), (0.8, 2 + s * 1.8, 3.3), (0.95, 2 + s * 1.75, 2.9), (1.1, 2 + s * 1.5, 2.5), (1.35, 2 + s * 1.1, 2.2)]
        for dx in (-0.05, 0.05):
            b.faces.new([b.verts.new((x + dx, y, z)) for x, y, z in pts])
        p._take(b, C)
        p.tube([pts[0], pts[1], pts[2]], 0.09, C, n=6)
        p.tube([pts[1], pts[4]], 0.06, C, n=5)


@piece("castle", "castledragonEye")
def _(p):
    for y in (1.38, 2.62):
        ball(p, 3.12, y, 4.62, 0.2, squash=1.15, nu=12, nv=8)
    for y in (1.85, 2.15):
        ball(p, 3.93, y, 4.2, 0.06, nu=6, nv=4)


@piece("castle", "castledragonShine")
def _(p):
    for y, d in ((1.3, -1), (2.7, 1)):
        ball(p, 3.24, y - d * 0.0, 4.72, 0.075, nu=8, nv=6)


@piece("castle", "castledragonGold")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.8, 0), (1.65, 0.45), (1.1, 0.95), (0, 1.1)], C, n=20)
    rnd = random.Random(7)
    for k in range(44):
        a, t = rnd.random() * 2 * pi, rnd.random()
        r, z = 1.85 - 0.75 * t, 0.05 + 0.85 * t
        d = Vector((cos(a) * 0.8 + rnd.uniform(-0.4, 0.4), sin(a) * 0.8 + rnd.uniform(-0.4, 0.4), 0.9))
        spun(p, (2 + r * cos(a), 2 + r * sin(a), z), d, [(0, 0), (0.22, 0), (0.22, 0.07), (0, 0.07)], n=9)


# ---- wooden bench with a wolf-grey throw

@piece("castle", "castlebenchWood")
def _(p):
    p.box(0.8, 0.3, 1.9, 3.3, 7.7, 2.25, C, bevel=0.08)
    for y in (0.8, 6.7):
        slab(p, [(y, 0), (y + 0.5, 0), (y + 0.5, 1.95), (y, 1.95)], 1.0, 3.1)
    p.box(1.8, 1.2, 0.8, 2.3, 6.8, 1.15, C, bevel=0.05)
    for y in (0.4, 7.2):
        p.box(0.6, y, 1.9, 0.95, y + 0.4, 4.8, C, bevel=0.06)
    for z in (3.0, 4.0):
        p.box(0.62, 0.4, z, 0.88, 7.6, z + 0.55, C, bevel=0.06)


@piece("castle", "castlebenchFur")
def _(p):
    p.puff(0.95, 1.1, 2.15, 3.45, 5.2, 2.6, C, e=0.4)
    p.puff(3.15, 1.2, 1.3, 3.5, 5.1, 2.5, C, e=0.4)
    for k in range(11):
        y = 1.3 + k * 0.37
        spun(p, (3.32, y, 1.5), (0.1, 0.1 * ((k % 3) - 1), -1), [(0, 0), (0.17, 0), (0.1, 0.35), (0, 0.6)], n=6)


@piece("castle", "castlebenchPillow")
def _(p):
    cushion(p, 1.0, 5.6, 2.2, 1.65, 7.2, 3.8, soft=0.5, rot=("Y", -14))
    for y in (0.6, 7.4):
        ball(p, 0.78, y, 5.0, 0.24, nu=10, nv=7)


# ---- shield with crossed swords, on a stand

def shield_pts(r, dz=0.0):
    out = [(2 - r, 5.6 + dz), (2, 5.95 + dz), (2 + r, 5.6 + dz)]
    for t in (0.25, 0.5, 0.75):
        out.append((2 + r * cos(t * pi / 2) ** 0.8, 5.6 + dz - r * 2.3 * t - 0.1))
    out.append((2, 5.6 + dz - r * 2.45))
    for t in (0.75, 0.5, 0.25):
        out.append((2 - r * cos(t * pi / 2) ** 0.8, 5.6 + dz - r * 2.3 * t - 0.1))
    return out[::-1]


@piece("castle", "castleshieldGold")
def _(p):
    slab(p, shield_pts(1.4), 1.95, 2.2)
    for s in (-1, 1):  # sword handles, at the bottom
        c = Vector((1.8, 2 + s * 1.35, 2.0))
        d = Vector((0, -s * 1.0, 1.35)).normalized()
        q = Vector((0, d.z, -d.y))
        p.tube([tuple(c - q * 0.45), tuple(c + q * 0.45)], 0.11, C, n=7)
        p.tube([tuple(c), tuple(c - d * 0.7)], 0.1, C, n=7)
        ball(p, *(c - d * 0.75), 0.17, nu=10, nv=7)
    crown_at(p, 2.34, 2.0, 4.3, 0.5)


@piece("castle", "castleshieldRed")
def _(p):
    slab(p, shield_pts(1.2, -0.12), 2.15, 2.28)


@piece("castle", "castleshieldSteel")
def _(p):
    for s in (-1, 1):
        c = Vector((1.8, 2 + s * 1.35, 2.0))
        d = Vector((0, -s * 1.0, 1.35)).normalized()
        q = Vector((0, d.z, -d.y))
        b = bmesh.new()
        tip = c + d * 5.9
        for k in (-0.05, 0.05):
            b.faces.new([b.verts.new(v + Vector((k, 0, 0))) for v in (c - q * 0.19, c + q * 0.19, tip - d * 0.4 + q * 0.17, tip, tip - d * 0.4 - q * 0.17)])
        p._take(b, C)
        p.tube([tuple(c), tuple(tip - d * 0.3)], 0.07, C, n=5)


@piece("castle", "castleshieldWood")
def _(p):
    p.box(1.2, 0.8, 0, 2.8, 3.2, 0.35, C, bevel=0.08)
    p.box(1.65, 1.8, 0.3, 1.95, 2.2, 5.0, C, bevel=0.05)


# ---- long runner with a crown (two by two)

@piece("castle", "castlerugRed")
def _(p):
    p.box(0.3, 1.0, 0, 7.7, 7.0, 0.1, C, bevel=0)
    for k in range(6):
        for x, d in ((0.3, -1), (7.7, 1)):
            b = bmesh.new()
            y = 1.0 + k
            b.faces.new([b.verts.new(v) for v in ((x, y, 0.1), (x, y + 1.0, 0.1), (x + d * 0.3, y + 0.5, 0.06))])
            p._take(b, C)


@piece("castle", "castlerugGold")
def _(p):
    for y in (1.25, 6.55):
        p.box(0.3, y, 0.05, 7.7, y + 0.2, 0.14, C, bevel=0)
    for x in (0.6, 7.2):
        p.box(x, 1.25, 0.05, x + 0.2, 6.75, 0.14, C, bevel=0)
    b = bmesh.new()
    r = 1.5
    pts = [(-r, -1.0), (r, -1.0), (r * 1.15, 0.9), (r * 0.5, 0.0), (0, 1.35), (-r * 0.5, 0.0), (-r * 1.15, 0.9)]
    vs = [b.verts.new((4 - v, 4 + u, 0.15)) for u, v in pts]
    b.faces.new(vs)
    bmesh.ops.triangulate(b, faces=b.faces[:])
    p._take(b, C)
    for u, v in ((r * 1.15, 1.05), (0, 1.5), (-r * 1.15, 1.05)):
        p.lathe(4 - v, 4 + u, [(0, 0.05), (0.2, 0.05), (0.2, 0.15), (0, 0.15)], C, n=12)
    for x, y in ((1.5, 2.2), (1.5, 5.8), (6.5, 2.2), (6.5, 5.8)):
        flat_star(p, x, y, 0.05, 0.15, 0.4, inner=0.45, points=4)


# ---- the sword in the stone

@piece("castle", "castleswordRock")
def _(p):
    rnd = random.Random(11)
    for x, y, r, h in ((2, 2, 1.45, 1.9), (3.1, 1.2, 0.6, 0.8), (1.0, 3.0, 0.7, 1.0), (2.9, 2.95, 0.55, 0.6)):
        b = bmesh.new()
        rows = []
        for t, s in ((0, 1.0), (0.45, 0.95), (0.8, 0.75), (1.0, 0.45)):
            rows.append([b.verts.new((x + r * s * rnd.uniform(0.88, 1.08) * cos(2 * pi * k / 8), y + r * s * rnd.uniform(0.88, 1.08) * sin(2 * pi * k / 8), h * t)) for k in range(8)])
        for r0, r1 in zip(rows, rows[1:]):
            for k in range(8):
                j = (k + 1) % 8
                b.faces.new((r0[k], r0[j], r1[j], r1[k]))
        b.faces.new(rows[-1])
        n = len(b.faces)
        p._take(b, C)
        for f in list(p.bm.faces)[-n:]:
            f.smooth = False


@piece("castle", "castleswordMoss")
def _(p):
    for x, y, z, r in ((2.75, 2.7, 1.1, 0.42), (1.1, 1.6, 1.35, 0.4), (3.1, 1.2, 0.72, 0.4), (1.0, 3.0, 0.95, 0.42)):
        ball(p, x, y, z, r, squash=0.4, nu=12, nv=7)
    for k in range(9):
        a = 2 * pi * k / 9
        leaf(p, (2 + 1.45 * cos(a), 2 + 1.45 * sin(a), 0), (cos(a) * 0.4, sin(a) * 0.4, 1), 0.7, 0.2, 0.2)


@piece("castle", "castleswordSteel")
def _(p):
    slab(p, [(1.72, 1.6), (2.28, 1.6), (2.28, 5.2), (1.72, 5.2)], 1.95, 2.05)
    p.box(1.88, 1.92, 1.6, 2.12, 2.08, 5.2, C, bevel=0.03)


@piece("castle", "castleswordGold")
def _(p):
    p.tube([(2, 1.05, 5.4), (2, 1.5, 5.22), (2, 2.5, 5.22), (2, 2.95, 5.4)], 0.17, C, n=9)
    p.tube([(2, 2, 5.2), (2, 2, 6.2)], 0.13, C, n=8)
    ball(p, 2, 2, 6.4, 0.28, nu=12, nv=9)


@piece("castle", "castleswordGlow")
def _(p):
    ball(p, 2.14, 2, 5.25, 0.2, nu=10, nv=7)
    ring(p, 2, 2, 1.9, 0.5, 0.06, n=20, m=6)
    for x, y, z in ((2.9, 1.3, 3.2), (1.2, 2.7, 3.9), (2.6, 2.9, 4.6), (1.4, 1.2, 2.9)):
        for d in ((0, 0.2, 0), (0, 0, 0.2), (0.2, 0, 0)):
            v = Vector(d)
            c = Vector((x, y, z))
            p.tube([tuple(c - v), tuple(c + v)], 0.035, C, n=4)


# ======================================================= JAPANESE GARDEN
# Red lacquer, mossy stone, still water and pink blossom.

def stone_blob(p, x, y, r, h, seed, n=9):
    """A rounded garden stone."""
    rnd = random.Random(seed)
    b = bmesh.new()
    wob = [rnd.uniform(0.86, 1.1) for _ in range(n)]
    rows = []
    for t, s in ((0, 0.95), (0.35, 1.0), (0.7, 0.82), (0.93, 0.45)):
        rows.append([b.verts.new((x + r * s * wob[k] * cos(2 * pi * k / n), y + r * s * wob[k] * sin(2 * pi * k / n), h * t)) for k in range(n)])
    top = b.verts.new((x, y, h))
    for r0, r1 in zip(rows, rows[1:]):
        for k in range(n):
            j = (k + 1) % n
            b.faces.new((r0[k], r0[j], r1[j], r1[k]))
    for k in range(n):
        b.faces.new((rows[-1][k], rows[-1][(k + 1) % n], top))
    p._take(b, C)


# ---- red garden gate, to walk through

@piece("zen", "zengateRed")
def _(p):
    for y in (1.1, 6.9):
        p.lathe(2, y, [(0, 0.7), (0.36, 0.7), (0.32, 7.7), (0, 7.7)], C, n=16)
    p.box(1.75, 0.4, 5.9, 2.25, 7.6, 6.5, C, bevel=0.05)
    p.box(1.8, 3.7, 6.4, 2.2, 4.3, 7.7, C, bevel=0.04)
    # the upper beam curves up at its ends
    n = 14
    for k in range(n):
        y0, y1 = -0.1 + 8.2 * k / n, -0.1 + 8.2 * (k + 1) / n
        z = [7.65 + 0.5 * abs((y - 4) / 4.1) ** 2.4 for y in (y0, y1)]
        slab(p, [(y0, z[0]), (y1, z[1]), (y1, z[1] + 0.5), (y0, z[0] + 0.5)], 1.6, 2.4)


@piece("zen", "zengateDark")
def _(p):
    n = 14
    for k in range(n):
        y0, y1 = -0.35 + 8.7 * k / n, -0.35 + 8.7 * (k + 1) / n
        z = [8.15 + 0.55 * abs((y - 4) / 4.35) ** 2.4 for y in (y0, y1)]
        slab(p, [(y0, z[0]), (y1, z[1]), (y1, z[1] + 0.32), (y0, z[0] + 0.32)], 1.4, 2.6)
    for y in (1.1, 6.9):
        p.lathe(2, y, [(0, 0), (0.55, 0), (0.55, 0.15), (0.44, 0.3), (0.42, 0.85), (0, 0.85)], C, n=16)


@piece("zen", "zengateRope")
def _(p):
    pts = [(2.32, 1.3 + 5.4 * t, 5.85 - 0.7 * sin(pi * t)) for t in [k / 16 for k in range(17)]]
    p.tube(pts, 0.14, C, n=8)
    for t in (0.2, 0.5, 0.8):  # folded paper
        y, z = 1.3 + 5.4 * t, 5.72 - 0.7 * sin(pi * t)
        for k in range(3):
            dy = 0.14 * (1 if k % 2 else -1)
            p.box(2.3, y - 0.16 + dy, z - 0.36 * (k + 1), 2.36, y + 0.16 + dy, z - 0.36 * k, C, bevel=0)


# ---- arched red bridge over a stream

def bow(t):
    """Along the bridge, t from 0 to 1: (y, height)."""
    return 0.35 + 7.3 * t, 0.45 + 1.5 * sin(pi * t)


@piece("zen", "zenbridgeDeck")
def _(p):
    n = 18
    for k in range(n):
        (y0, z0), (y1, z1) = bow(k / n), bow((k + 1) / n)
        g = 0.03
        slab(p, [(y0 + g, z0 - 0.16), (y1 - g, z1 - 0.16), (y1 - g, z1), (y0 + g, z0)], 0.65, 3.35)


@piece("zen", "zenbridgeRed")
def _(p):
    n = 18
    for x0 in (0.42, 3.36):
        for k in range(n):
            (y0, z0), (y1, z1) = bow(k / n), bow((k + 1) / n)
            slab(p, [(y0, z0 - 0.42), (y1, z1 - 0.42), (y1, z1 + 0.1), (y0, z0 + 0.1)], x0, x0 + 0.24)
            slab(p, [(y0, z0 + 1.35), (y1, z1 + 1.35), (y1, z1 + 1.58), (y0, z0 + 1.58)], x0 - 0.02, x0 + 0.26)
            slab(p, [(y0, z0 + 0.7), (y1, z1 + 0.7), (y1, z1 + 0.82), (y0, z0 + 0.82)], x0 + 0.05, x0 + 0.19)
        for t in (0.02, 0.26, 0.5, 0.74, 0.98):
            y, z = bow(t)
            p.box(x0 - 0.03, y - 0.16, z - 0.4, x0 + 0.27, y + 0.16, z + 1.85, C, bevel=0.04)


@piece("zen", "zenbridgeGold")
def _(p):
    for x in (0.54, 3.48):
        for t in (0.02, 0.26, 0.5, 0.74, 0.98):
            y, z = bow(t)
            p.lathe(x, y, [(0, z + 1.85), (0.2, z + 1.85), (0.14, z + 1.95), (0.2, z + 2.1), (0.05, z + 2.32), (0, z + 2.38)], C, n=10)


@piece("zen", "zenbridgeWater")
def _(p):
    p.puff(0.3, 1.6, -0.12, 3.7, 6.4, 0.14, C, e=0.5, nu=28)


@piece("zen", "zenbridgeStone")
def _(p):
    for k, (x, y, r, h) in enumerate(((0.5, 1.5, 0.42, 0.45), (3.5, 1.4, 0.4, 0.4), (0.5, 6.4, 0.4, 0.4), (3.5, 6.5, 0.44, 0.5), (1.9, 1.3, 0.35, 0.25), (2.1, 6.7, 0.36, 0.28))):
        stone_blob(p, x, y, r, h, k)


# ---- koi pond (two by two)

@piece("zen", "zenkoiStone")
def _(p):
    rnd = random.Random(3)
    n = 17
    for k in range(n):
        a = 2 * pi * k / n
        R = 3.2 + 0.25 * sin(3 * a)
        stone_blob(p, 4 + R * cos(a), 4 + R * sin(a) * 0.96, rnd.uniform(0.56, 0.74), rnd.uniform(0.6, 1.15), k)


@piece("zen", "zenkoiWater")
def _(p):
    p.lathe(4, 4, [(0, 0), (3.25, 0), (3.25, 0.5), (0, 0.52)], C, n=36)


KOI = [(2.9, 3.4, 40, 0), (4.6, 5.3, 200, 1), (5.2, 3.0, 120, 2), (3.2, 5.3, 300, 1), (4.1, 4.0, 10, 2)]


def koi(p, x, y, turn, part):
    a = math.radians(turn)
    d, s = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
    o = Vector((x, y, 0.55))
    if part == "body":
        for t, r in ((0.55, 0.13), (0.35, 0.2), (0.1, 0.23), (-0.15, 0.2), (-0.4, 0.13), (-0.6, 0.07)):
            c = o + d * t + s * 0.1 * sin(t * 4)
            p.puff(c.x - 0.2, c.y - r, c.z - 0.1, c.x + 0.2, c.y + r, c.z + 0.09, C, e=0.9, nu=10, nv=6, rot=("Z", turn))
        b = bmesh.new()
        c = o + d * -0.62 + Vector((0, 0, 0.04)) - s * 0.06
        b.faces.new([b.verts.new(v) for v in (c, c - d * 0.42 + s * 0.26, c - d * 0.24, c - d * 0.42 - s * 0.26)])
        c = o + d * 0.2 + Vector((0, 0, 0.03))
        for q in (1, -1):
            b.faces.new([b.verts.new(v) for v in ((c + s * 0.15 * q, c + s * 0.48 * q - d * 0.2, c + s * 0.16 * q - d * 0.2)[::q])])
        p._take(b, C)
    else:
        for t, u, r in ((0.42, 0.02, 0.14), (0.05, -0.05, 0.17), (-0.3, 0.04, 0.11)):
            c = o + d * t + s * (u + 0.1 * sin(t * 4))
            ball(p, c.x, c.y, c.z + 0.055, r, squash=0.35, nu=10, nv=6)


@piece("zen", "zenkoiWhite")
def _(p):
    for x, y, t, k in KOI:
        if k != 2:
            koi(p, x, y, t, "body")


@piece("zen", "zenkoiOrange")
def _(p):
    for x, y, t, k in KOI:
        if k == 2:
            koi(p, x, y, t, "body")
        elif k == 1:
            koi(p, x, y, t, "spot")


@piece("zen", "zenkoiRed")
def _(p):
    for x, y, t, k in KOI:
        if k == 0:
            koi(p, x, y, t, "spot")


def pad(p, x, y, z, r, turn):
    b = bmesh.new()
    n = 20
    mid = b.verts.new((x, y, z))
    rim = [b.verts.new((x + r * cos(turn + 0.28 + (2 * pi - 0.56) * k / n), y + r * sin(turn + 0.28 + (2 * pi - 0.56) * k / n), z + 0.05)) for k in range(n + 1)]
    for k in range(n):
        b.faces.new((mid, rim[k], rim[k + 1]))
    p._take(b, C)


@piece("zen", "zenkoiPad")
def _(p):
    for x, y, r, t in ((2.2, 4.4, 0.5, 0.5), (5.7, 4.4, 0.55, 2.0), (4.2, 6.2, 0.42, 4.0), (4.3, 2.2, 0.48, 5.2), (5.5, 5.3, 0.34, 1.0)):
        pad(p, x, y, 0.56, r, t)
    for k, (x, y) in enumerate(((1.2, 1.7), (6.9, 6.2))):  # tall reeds
        for j in range(8):
            a = 2 * pi * j / 8
            leaf(p, (x + 0.15 * cos(a), y + 0.15 * sin(a), 0.3), (cos(a) * 0.35, sin(a) * 0.35, 1), 2.0 + 0.3 * (j % 3), 0.2, 0.12)


@piece("zen", "zenkoiLotus")
def _(p):
    for x, y, s in ((5.7, 4.4, 1.0), (2.2, 4.4, 0.8)):
        for ring_, m, up in ((0.3, 8, 0.5), (0.18, 6, 1.1)):
            for k in range(m):
                a = 2 * pi * k / m + up
                d = Vector((cos(a), sin(a), up)).normalized()
                c = Vector((x, y, 0.7)) + d * 0.22 * s
                p.puff(c.x - 0.22 * s, c.y - 0.1 * s, c.z - 0.06 * s, c.x + 0.22 * s, c.y + 0.1 * s, c.z + 0.06 * s, C, e=0.9, nu=8, nv=6, rot=(("Y", -math.degrees(math.asin(d.z))), ("Z", math.degrees(a))))


# ---- stone lantern

@piece("zen", "zenlanternStone")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.25, 0), (1.25, 0.3), (0.95, 0.55), (0.5, 0.75), (0.4, 1.2), (0.4, 2.5), (0.6, 2.75), (1.15, 3.0), (1.15, 3.3), (0, 3.3)], C, n=6)
    for k in range(6):
        a = 2 * pi * k / 6
        p.tube([(2 + 0.78 * cos(a), 2 + 0.78 * sin(a), 3.25), (2 + 0.78 * cos(a), 2 + 0.78 * sin(a), 4.45)], 0.14, C, n=6)
    p.lathe(2, 2, [(0, 4.4), (0.95, 4.4), (1.65, 4.55), (1.7, 4.8), (1.0, 5.1), (0.45, 5.55), (0, 5.6)], C, n=6)
    p.lathe(2, 2, [(0, 5.5), (0.3, 5.5), (0.2, 5.65), (0.36, 5.95), (0.08, 6.35), (0, 6.4)], C, n=12)


@piece("zen", "zenlanternMoss")
def _(p):
    for x, y, z, r in ((2.9, 2.5, 4.93, 0.42), (1.3, 1.4, 5.0, 0.36), (2.9, 1.1, 0.3, 0.4), (1.0, 2.6, 0.3, 0.36), (2.2, 2.9, 4.95, 0.3)):
        ball(p, x, y, z, r, squash=0.4, nu=12, nv=7)


@piece("zen", "zenlanternGlow")
def _(p):
    p.lathe(2, 2, [(0, 3.3), (0.66, 3.3), (0.66, 4.42), (0, 4.42)], C, n=6)


# ---- cherry blossom tree

@piece("zen", "zenblossomTrunk")
def _(p):
    def limb(pts, r0, r1):
        n = len(pts) - 1
        for k in range(n):
            p.tube([pts[k], pts[k + 1]], r0 + (r1 - r0) * k / n, C, n=9)
    limb([(2, 2, 0.5), (1.8, 2.15, 1.8), (2.1, 1.95, 3.0), (1.9, 2.2, 4.2), (2.05, 2.3, 5.4)], 0.42, 0.2)
    limb([(2.1, 1.95, 2.9), (2.5, 1.3, 3.8), (2.7, 0.8, 4.9)], 0.22, 0.14)
    limb([(1.9, 2.2, 3.9), (1.6, 3.0, 4.7), (1.7, 3.4, 5.5)], 0.2, 0.12)
    p.lathe(2, 2, [(0, 0.45), (0.75, 0.45), (0.45, 0.9), (0, 1.0)], C, n=12)


@piece("zen", "zenblossomBed")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.6, 0), (1.5, 0.42), (0, 0.62)], C, n=24)


@piece("zen", "zenblossomStone")
def _(p):
    for k in range(11):
        a = 2 * pi * k / 11
        stone_blob(p, 2 + 1.55 * cos(a), 2 + 1.55 * sin(a), 0.4, 0.5 + 0.12 * (k % 3), k, n=7)


TUFTS = [(2.05, 2.35, 6.3, 1.25), (2.75, 0.85, 5.5, 1.0), (1.7, 3.35, 5.9, 0.95), (1.15, 1.6, 5.9, 0.95), (3.0, 2.3, 5.8, 0.85), (2.0, 2.0, 7.2, 0.9)]


@piece("zen", "zenblossomPink")
def _(p):
    rnd = random.Random(4)
    for x, y, z, r in TUFTS:
        for k in range(9):
            d = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-0.6, 0.9))).normalized()
            ball(p, x + d.x * r * 0.55, y + d.y * r * 0.55, z + d.z * r * 0.45, r * 0.55, squash=0.85, nu=10, nv=7)


@piece("zen", "zenblossomPale")
def _(p):
    rnd = random.Random(14)
    for x, y, z, r in TUFTS:
        for k in range(9):
            d = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-0.2, 1))).normalized()
            ball(p, x + d.x * r * 0.95, y + d.y * r * 0.95, z + d.z * r * 0.85, r * 0.24, nu=8, nv=6)
    for k in range(14):  # fallen petals
        a, r = rnd.random() * 2 * pi, rnd.uniform(0.6, 1.9)
        x, y = 2 + r * cos(a), 2 + r * sin(a)
        z = 0.5 if r < 1.2 else 0.02
        p.puff(x - 0.13, y - 0.09, z, x + 0.13, y + 0.09, z + 0.08, C, e=0.9, nu=7, nv=5)


# ---- bamboo water spout

@piece("zen", "zenspoutCane")
def _(p):
    bamboo(p, (1.0, 1.2, 0.3), (1.0, 1.2, 4.6), 0.26)
    bamboo(p, (0.7, 1.2, 4.2), (2.35, 1.2, 3.75), 0.16)
    for y in (1.7, 3.1):
        bamboo(p, (2.0, y, 0.2), (2.0, y, 2.4), 0.16)
    bamboo(p, (0.75, 2.4, 1.35), (3.35, 2.4, 2.55), 0.24)


@piece("zen", "zenspoutPin")
def _(p):
    p.tube([(2.0, 1.55, 1.95), (2.0, 3.25, 1.95)], 0.08, C, n=7)
    for z in (4.3, 3.95):
        ring(p, 1.0, 1.2, z, 0.28, 0.06, n=14, m=5)


@piece("zen", "zenspoutStone")
def _(p):
    p.lathe(2.75, 1.55, [(0, 0), (0.85, 0), (1.05, 0.5), (0.98, 1.15), (0.72, 1.15), (0.68, 0.85), (0, 0.8)], C, n=10)
    for k, (x, y, r, h) in enumerate(((0.9, 1.2, 0.6, 0.5), (0.7, 2.9, 0.55, 0.6), (1.6, 3.4, 0.45, 0.4), (3.2, 3.1, 0.5, 0.45), (2.3, 2.9, 0.4, 0.3))):
        stone_blob(p, x, y, r, h, k + 30)


@piece("zen", "zenspoutWater")
def _(p):
    p.lathe(2.75, 1.55, [(0, 0.98), (0.7, 0.98), (0, 1.0)], C, n=10)
    p.tube([(2.35, 1.2, 3.72), (2.5, 1.25, 3.5), (2.6, 1.35, 2.6), (2.65, 1.4, 1.0)], 0.07, C, n=6)


@piece("zen", "zenspoutLeaf")
def _(p):
    rnd = random.Random(2)
    for x, y, z in ((1.0, 1.2, 4.5), (0.6, 3.2, 0.5), (3.3, 3.3, 0.35)):
        for k in range(9):
            a = 2 * pi * k / 9
            leaf(p, (x, y, z), (cos(a), sin(a), rnd.uniform(0.4, 1.4)), rnd.uniform(0.8, 1.25), 0.24, 0.3)


# ---- raked sand garden (one by two)

@piece("zen", "zensandFrame")
def _(p):
    for a, b, c, d in ((0.2, 0.2, 3.8, 0.5), (0.2, 7.5, 3.8, 7.8), (0.2, 0.2, 0.5, 7.8), (3.5, 0.2, 3.8, 7.8)):
        p.box(a, b, 0, c, d, 0.6, C, bevel=0.05)


@piece("zen", "zensandSand")
def _(p):
    p.box(0.45, 0.45, 0, 3.55, 7.55, 0.35, C, bevel=0)


@piece("zen", "zensandLine")
def _(p):
    # straight lines that bend round the stones
    stones_ = ((1.5, 2.2, 0.75), (2.5, 5.6, 0.95))
    for k in range(9):
        x0 = 0.68 + k * 0.33
        pts = []
        for j in range(41):
            y = 0.5 + 7.0 * j / 40
            x = x0
            for sx, sy, R in stones_:
                dx, dy = x0 - sx, y - sy
                R2 = R + 0.12
                w = math.exp(-(dy / R2) ** 2)
                s = 1 if dx >= 0 else -1
                x += s * max(0.0, (R2 - abs(dx)) * 0.85) * w
            pts.append((min(3.5, max(0.5, x)), y, 0.35))
        p.tube(pts, 0.045, C, n=4)


@piece("zen", "zensandStone")
def _(p):
    stone_blob(p, 1.5, 2.2, 0.62, 1.15, 5)
    stone_blob(p, 2.5, 5.6, 0.8, 1.6, 8)
    stone_blob(p, 2.15, 4.95, 0.4, 0.75, 12)


@piece("zen", "zensandMoss")
def _(p):
    for x, y, z, r in ((2.6, 5.8, 1.5, 0.42), (1.45, 2.3, 1.08, 0.34), (2.0, 5.9, 0.4, 0.38), (2.95, 5.1, 0.4, 0.34), (1.9, 1.8, 0.4, 0.3)):
        ball(p, x, y, z, r, squash=0.45, nu=12, nv=7)


# ---- tea house bench under a paper parasol

@piece("zen", "zenbenchWood")
def _(p):
    p.box(0.7, 0.4, 1.7, 3.4, 7.6, 1.95, C, bevel=0.05)
    for x in (0.9, 2.9):
        for y in (0.7, 6.95):
            p.box(x, y, 0, x + 0.3, y + 0.35, 1.75, C, bevel=0.04)
    p.tube([(0.75, 6.6, 0), (0.75, 6.6, 8.2)], 0.12, C, n=8)
    for k in range(16):
        a = 2 * pi * k / 16
        p.tube([(0.75 + 0.1 * cos(a), 6.6 + 0.1 * sin(a), 8.0), (0.75 + 2.1 * cos(a), 6.6 + 2.1 * sin(a), 7.18)], 0.04, C, n=4)


@piece("zen", "zenbenchCloth")
def _(p):
    p.box(0.62, 0.95, 1.93, 3.48, 7.05, 2.1, C, bevel=0.04)
    p.box(3.38, 0.95, 0.85, 3.5, 7.05, 2.05, C, bevel=0.04)
    p.box(0.6, 0.95, 0.85, 0.72, 7.05, 2.05, C, bevel=0.04)
    b = []
    p.lathe(0.75, 6.6, [(0, 8.3), (0.3, 8.22), (2.2, 7.3), (2.2, 7.22), (0.3, 8.12), (0, 8.2)], C, n=16)


@piece("zen", "zenbenchWhite")
def _(p):
    p.lathe(0.75, 6.6, [(1.3, 7.78), (1.65, 7.61), (1.65, 7.57), (1.3, 7.72), (1.3, 7.78)], C, n=16)
    p.box(1.2, 2.2, 2.1, 2.9, 3.9, 2.2, C, bevel=0.03)
    p.lathe(2.3, 2.7, [(0, 2.2), (0.2, 2.2), (0.3, 2.55), (0.24, 2.55), (0.15, 2.3), (0, 2.3)], C, n=14)


@piece("zen", "zenbenchSweet")
def _(p):
    p.tube([(1.5, 3.1, 2.4), (2.6, 3.5, 2.4)], 0.035, C, n=5)
    for k in range(3):
        ball(p, 1.65 + k * 0.28, 3.155 + k * 0.1, 2.42, 0.17, nu=10, nv=7)


@piece("zen", "zenbenchPillow")
def _(p):
    cushion(p, 1.0, 4.7, 2.08, 3.1, 6.2, 2.45, soft=0.4)
    cushion(p, 1.0, 1.0, 2.08, 3.1, 2.05, 2.4, soft=0.4) if False else None


# ---- floor cushion

@piece("zen", "zencushionCloth")
def _(p):
    p.puff(0.5, 0.5, 0.05, 3.5, 3.5, 0.85, C, e=0.25)


@piece("zen", "zencushionDot")
def _(p):
    for k in range(5):  # a plum flower in the middle
        a = 2 * pi * k / 5
        ball(p, 2 + 0.5 * cos(a), 2 + 0.5 * sin(a), 0.8, 0.36, squash=0.25, nu=12, nv=6)
    for x in (0.6, 3.4):
        for y in (0.6, 3.4):
            tassel(p, x, y, 0.5, 0.9)


# ---- big drum on a stand

@piece("zen", "zendrumWood")
def _(p):
    spun(p, (0.85, 2, 3.6), (1, 0, 0), [(1.35, 0), (1.62, 0.5), (1.72, 1.15), (1.62, 1.8), (1.35, 2.3)], n=32)


@piece("zen", "zendrumSkin")
def _(p):
    spun(p, (0.8, 2, 3.6), (1, 0, 0), [(0, 0), (1.36, 0), (1.42, 0.14)], n=32)
    spun(p, (3.2, 2, 3.6), (-1, 0, 0), [(0, 0), (1.36, 0), (1.42, 0.14)], n=32)


@piece("zen", "zendrumStud")
def _(p):
    for x, R in ((1.02, 1.46), (2.98, 1.46)):
        for k in range(20):
            a = 2 * pi * k / 20
            ball(p, x, 2 + R * cos(a), 3.6 + R * sin(a), 0.085, nu=6, nv=4)
    # three commas on the skin
    for k in range(3):
        a = 2 * pi * k / 3 + 0.4
        pts = [(3.23, 2 + r * cos(a + t), 3.6 + r * sin(a + t)) for r, t in ((0.38, 0.0), (0.58, 0.5), (0.7, 1.0), (0.74, 1.5))]
        spun(p, (3.2, 2 + 0.4 * cos(a), 3.6 + 0.4 * sin(a)), (1, 0, 0), [(0, 0), (0.27, 0), (0.27, 0.05), (0, 0.05)], n=14)
        for (q0, q1, w) in ((pts[0], pts[1], 0.1), (pts[1], pts[2], 0.07), (pts[2], pts[3], 0.04)):
            p.tube([q0, q1], w, C, n=6)


@piece("zen", "zendrumRed")
def _(p):
    for x in (1.05, 2.6):
        p.tube([(x + 0.15, 0.35, 0.1), (x + 0.15, 3.1, 2.3)], 0.17, C, n=8)
        p.tube([(x + 0.15, 3.65, 0.1), (x + 0.15, 0.9, 2.3)], 0.17, C, n=8)
    for y in (0.55, 3.45):
        p.tube([(0.9, y, 0.28), (3.1, y, 0.28)], 0.14, C, n=8)


@piece("zen", "zendrumStick")
def _(p):
    for y, t in ((1.1, 0.3), (2.7, -0.35)):
        p.tube([(2.0, y - t, 5.42 - 0.1 * 0), (3.2, y + t, 5.4)], 0.09, C, n=7)


# ---- lucky cat

@piece("zen", "zencatWhite")
def _(p):
    p.puff(0.85, 0.75, 0.5, 3.1, 3.25, 3.2, C, e=0.85)
    p.puff(0.85, 0.6, 2.6, 3.25, 3.4, 4.9, C, e=0.85)
    for y in (1.05, 2.95):
        spun(p, (1.9, y, 4.45), (0, (y - 2) * 0.28, 1), [(0, 0), (0.45, 0), (0.28, 0.5), (0, 0.85)], n=10)
    # one paw up, one paw on the coin
    p.tube([(2.4, 0.85, 2.3), (2.75, 0.5, 3.2), (2.85, 0.5, 4.2)], 0.32, C, n=10)
    p.puff(2.45, 0.15, 4.0, 3.25, 0.85, 4.8, C, e=0.9)
    p.puff(2.5, 2.35, 1.9, 3.25, 3.05, 2.5, C, e=0.9)
    for y in (1.2, 2.8):
        p.puff(2.3, y - 0.42, 0.45, 3.4, y + 0.42, 1.05, C, e=0.85)


@piece("zen", "zencatRed")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.7, 0), (1.75, 0.15), (1.7, 0.5), (0, 0.5)], C, n=30)
    ring(p, 2.0, 2.0, 2.82, 0.98, 0.14, n=26, m=7)
    for y in (1.05, 2.95):
        spun(p, (2.16, y, 4.5), (0.05, (y - 2) * 0.28, 1), [(0, 0), (0.26, 0.1), (0.15, 0.4), (0, 0.62)], n=8)
    ball(p, 3.27, 2, 3.72, 0.1, nu=8, nv=6)


@piece("zen", "zencatGold")
def _(p):
    ball(p, 3.08, 2, 2.62, 0.26, nu=12, nv=8)
    spun(p, (2.95, 2.25, 1.6), (1, 0, 0.15), [(0, 0), (0.72, 0), (0.72, 0.14), (0, 0.14)], n=24)


@piece("zen", "zencatFace")
def _(p):
    for y in (1.45, 2.55):  # smiling eyes
        p.tube([(3.13, y - 0.24, 3.92), (3.2, y, 4.1), (3.13, y + 0.24, 3.92)], 0.055, C, n=6)
    p.tube([(3.2, 1.7, 3.55), (3.26, 1.85, 3.46), (3.27, 2, 3.6), (3.26, 2.15, 3.46), (3.2, 2.3, 3.55)], 0.04, C, n=5)
    for y, s in ((1.1, -1), (2.9, 1)):
        for k in range(2):
            p.tube([(3.02, y, 3.72 - k * 0.22), (2.85, y + s * 0.5, 3.8 - k * 0.3)], 0.025, C, n=4)
    p.box(3.1, 2.1, 1.35, 3.14, 2.4, 1.95, C, bevel=0)


# ---- straw mats (two by two)

@piece("zen", "zenmatStraw")
def _(p):
    for a, b, c, d in ((0.3, 0.3, 7.7, 3.95), (0.3, 4.05, 3.95, 7.7), (4.05, 4.05, 7.7, 7.7)):
        p.box(a, b, 0, c, d, 0.1, C, bevel=0)


@piece("zen", "zenmatEdge")
def _(p):
    w = 0.28
    for a, b, c, d in ((0.3, 0.3, 7.7, 3.95), ):
        p.box(a, b, 0.03, c, b + w, 0.14, C, bevel=0)
        p.box(a, d - w, 0.03, c, d, 0.14, C, bevel=0)
    for a, b, c, d in ((0.3, 4.05, 3.95, 7.7), (4.05, 4.05, 7.7, 7.7)):
        p.box(a, b, 0.03, a + w, d, 0.14, C, bevel=0)
        p.box(c - w, b, 0.03, c, d, 0.14, C, bevel=0)


@piece("zen", "zenmatGold")
def _(p):
    for k in range(11):
        for y in (0.44, 3.81):
            p.lathe(0.65 + k * 0.67, y, [(0, 0.05), (0.1, 0.05), (0.1, 0.16), (0, 0.16)], C, n=4)
    for k in range(6):
        for x in (0.44, 3.81, 4.19, 7.56):
            p.lathe(x, 4.35 + k * 0.6, [(0, 0.05), (0.1, 0.05), (0.1, 0.16), (0, 0.16)], C, n=4)


# =============================================================== NAUTICAL
# The seaside: a rowing boat to sit in, a lighthouse, rope, brass and gulls.

def rope_loop(p, pts, r=0.11):
    p.tube(pts, r, C, n=7)


def hull(t):
    """Half the width of the rowing boat along y (t from 0 to 1)."""
    return 1.62 * (1 - abs(2 * t - 1) ** 2.6) ** 0.5


# ---- rowing boat sofa

def boat_shell(p, z0, z1, g0, g1, thick=0.14):
    """A strip of the boat's side between two heights (grow g0 to g1)."""
    n = 28
    b = bmesh.new()
    for side in (1, -1):
        rows = []
        for k in range(n + 1):
            t = k / n
            w = hull(t)
            lift = 0.55 * abs(2 * t - 1) ** 3
            y = 0.25 + 7.5 * t
            col = []
            for z, g, inn in ((z0, g0, 0), (z1, g1, 0), (z1, g1, thick), (z0, g0, thick)):
                yy = 4 + (y - 4) * (0.8 + 0.2 * g)
                col.append(b.verts.new((2 + side * max(0.0, w * g - inn), yy, z + lift)))
            rows.append(col)
        for r0, r1 in zip(rows, rows[1:]):
            for i in range(4):
                j = (i + 1) % 4
                f = (r0[i], r1[i], r1[j], r0[j])
                b.faces.new(f if side > 0 else f[::-1])
    p._take(b, C)


@piece("sea", "seaboatWhite")
def _(p):
    boat_shell(p, 0.35, 1.5, 0.62, 0.9)
    boat_shell(p, 2.0, 2.35, 0.97, 1.0)
    p.puff(0.95, 1.2, 0.2, 3.05, 6.8, 0.75, C, e=0.5)


@piece("sea", "seaboatBlue")
def _(p):
    boat_shell(p, 1.45, 2.05, 0.885, 0.98)


@piece("sea", "seaboatWood")
def _(p):
    boat_shell(p, 2.33, 2.52, 0.98, 1.04, thick=0.3)
    p.box(0.7, 1.4, 1.5, 3.3, 6.6, 1.75, C, bevel=0.05)
    for y0, y1, s in ((1.2, 1.5, -1), (6.5, 6.8, 1)):
        pass
    for s, y in ((-1, 2.0), (1, 6.0)):  # oars, leaning over the sides
        a, b = Vector((0.2, y, 3.0)), Vector((1.2, y - s * 3.4, 2.75))
        p.tube([tuple(a), tuple(b)], 0.09, C, n=7) if s < 0 else None
    p.box(0.55, 1.9, 1.75, 0.8, 6.1, 4.0, C, bevel=0.06)
    for y in (2.4, 5.5):  # cradle
        p.box(0.7, y - 0.15, 0, 3.3, y + 0.25, 0.42, C, bevel=0.05)


@piece("sea", "seaboatCushion")
def _(p):
    cushion(p, 0.85, 1.7, 1.7, 3.2, 6.3, 2.45, soft=0.3)
    for k in range(3):
        y = 2.0 + k * 1.36
        cushion(p, 0.75, y, 2.4, 1.35, y + 1.3, 4.1, soft=0.4, rot=("Y", -10))


@piece("sea", "seaboatRope")
def _(p):
    pts = []
    for k in range(17):
        t = 0.1 + 0.8 * k / 16
        pts.append((2 + hull(t) * 1.0 + 0.1, 0.25 + 7.5 * t, 1.95 - 0.28 * abs(sin(k * pi / 4)) + 0.5 * abs(2 * t - 1) ** 3))
    rope_loop(p, pts, 0.08)
    spun(p, (3.45, 6.0, 1.2), (1, 0, 0.15), [(0, 0)], n=4) if False else None


# ---- captain's chair

@piece("sea", "seachairWood")
def _(p):
    p.box(0.7, 0.5, 1.9, 3.4, 3.5, 2.2, C, bevel=0.12)
    for x, y, dx, dy in ((1.0, 0.8, -0.25, -0.2), (1.0, 3.2, -0.25, 0.2), (3.1, 0.8, 0.2, -0.2), (3.1, 3.2, 0.2, 0.2)):
        p.tube([(x, y, 1.95), (x + dx, y + dy, 0)], 0.15, C, n=8)
    p.tube([(1.0, 0.75, 0.9), (3.1, 0.75, 0.9)], 0.08, C, n=6)
    p.tube([(1.0, 3.25, 0.9), (3.1, 3.25, 0.9)], 0.08, C, n=6)
    # the round rail: arms and back in one
    pts = [(2 + 1.5 * cos(a), 2 + 1.6 * sin(a), 3.55) for a in [pi * 0.28 + 2 * pi * 0.72 * k / 18 for k in range(19)]]
    p.tube(pts, 0.2, C, n=9)
    for k in range(1, 18, 2):
        x, y, z = pts[k]
        p.tube([(2 + (x - 2) * 0.82, 2 + (y - 2) * 0.82, 2.15), (x, y, z)], 0.08, C, n=6)
    p.puff(0.35, 0.9, 3.5, 0.75, 3.1, 4.6, C, e=0.4)


@piece("sea", "seachairCushion")
def _(p):
    cushion(p, 0.95, 0.7, 2.15, 3.35, 3.3, 2.7, soft=0.4)


@piece("sea", "seachairAnchor")
def _(p):
    x = 0.77
    p.tube([(x, 2, 4.4), (x, 2, 3.72)], 0.05, C, n=5)
    p.tube([(x, 1.75, 4.22), (x, 2.25, 4.22)], 0.045, C, n=5)
    p.tube([(x, 2 + 0.36 * cos(a), 3.98 + 0.28 * sin(a)) for a in [pi + pi * k / 8 for k in range(9)]], 0.05, C, n=5)


# ---- barrel stool

@piece("sea", "seabarrelWood")
def _(p):
    n = 14
    for k in range(n):
        a0, a1 = 2 * pi * k / n + 0.02, 2 * pi * (k + 1) / n - 0.02
        b = bmesh.new()
        rows = []
        for z, r in ((0, 1.15), (0.6, 1.36), (1.2, 1.42), (1.8, 1.36), (2.4, 1.15)):
            rows.append([b.verts.new((2 + r * cos(a), 2 + r * sin(a), z)) for a in (a0, a1)])
        for r0, r1 in zip(rows, rows[1:]):
            b.faces.new((r0[0], r0[1], r1[1], r1[0]))
        p._take(b, C)
    p.lathe(2, 2, [(0, 0), (1.12, 0), (1.3, 0.8), (1.36, 1.2), (1.3, 1.7), (1.1, 2.36), (0, 2.36)], C, n=20)


@piece("sea", "seabarrelIron")
def _(p):
    for z, r in ((0.3, 1.3), (0.85, 1.44), (1.55, 1.44), (2.1, 1.3)):
        p.lathe(2, 2, [(r - 0.08, z - 0.1), (r, z - 0.1), (r, z + 0.1), (r - 0.08, z + 0.1)], C, n=28)


@piece("sea", "seabarrelCushion")
def _(p):
    p.lathe(2, 2, [(0, 2.35), (1.1, 2.35), (1.22, 2.55), (1.1, 2.8), (0, 2.88)], C, n=28)


# ---- map table

@piece("sea", "seatableWood")
def _(p):
    p.box(0.4, 0.4, 2.6, 3.6, 7.6, 2.95, C, bevel=0.06)
    for y in (0.9, 6.6):  # crates for legs
        p.box(0.8, y, 0, 3.2, y + 0.5, 2.62, C, bevel=0.05)
    p.box(1.8, 1.3, 1.0, 2.2, 6.7, 1.3, C, bevel=0.04)


@piece("sea", "seatableBrass")
def _(p):
    for x in (0.4, 3.6):
        for y in (0.4, 7.6):
            sx, sy = (1 if x < 2 else -1), (1 if y < 4 else -1)
            a, b = min(x - 0.05 * sx, x + 0.55 * sx), max(x - 0.05 * sx, x + 0.55 * sx)
            c, d = min(y - 0.05 * sy, y + 0.55 * sy), max(y - 0.05 * sy, y + 0.55 * sy)
            p.box(a, c, 2.55, b, d, 3.0, C, bevel=0.03)
    p.lathe(2.9, 6.4, [(0, 2.95), (0.45, 2.95), (0.48, 3.15), (0.38, 3.15), (0.36, 3.05), (0, 3.05)], C, n=22)
    p.tube([(1.1, 5.4, 3.12), (1.1, 6.35, 3.12)], 0.17, C, n=10)
    p.tube([(1.1, 6.3, 3.12), (1.1, 7.1, 3.12)], 0.12, C, n=10)


@piece("sea", "seatableMap")
def _(p):
    p.box(0.9, 1.3, 2.94, 3.1, 5.0, 3.0, C, bevel=0)
    for y in (1.3, 5.0):
        p.tube([(0.85, y, 3.06), (3.15, y, 3.06)], 0.13, C, n=8)
    p.lathe(2.9, 6.4, [(0, 3.04), (0.35, 3.04), (0.35, 3.08), (0, 3.08)], C, n=20)


@piece("sea", "seatableInk")
def _(p):
    for x, y, r in ((2.4, 2.2, 0.45), (1.5, 3.4, 0.55), (2.3, 4.2, 0.35)):
        p.lathe(x, y, [(0, 2.98), (r, 2.98), (r * 0.8, 3.03), (0, 3.03)], C, n=7)


@piece("sea", "seatableRed")
def _(p):
    for k in range(6):
        t = k / 6
        p.box(1.4 + 0.9 * t, 1.75 + 1.75 * t, 3.02, 1.52 + 0.9 * t, 1.92 + 1.75 * t, 3.05, C, bevel=0)
    for s in (1, -1):
        p.tube([(2.3 - 0.2, 4.2 - 0.2 * s, 3.06), (2.3 + 0.2, 4.2 + 0.2 * s, 3.06)], 0.05, C, n=5)
    p.tube([(2.65, 6.3, 3.12), (3.15, 6.5, 3.12)], 0.04, C, n=5)


# ---- lighthouse lamp

@piece("sea", "sealightWhite")
def _(p):
    for z0, z1 in ((0.7, 1.8), (2.9, 4.0), (5.1, 5.7)):
        r = lambda z: 1.2 - 0.085 * z
        p.lathe(2, 2, [(r(z0), z0), (r(z1), z1)], C, n=28)
    p.lathe(2, 2, [(0.6, 5.7), (1.05, 5.75), (1.05, 5.92), (0, 5.92)], C, n=28)


@piece("sea", "sealightRed")
def _(p):
    r = lambda z: 1.2 - 0.085 * z
    for z0, z1 in ((1.8, 2.9), (4.0, 5.1)):
        p.lathe(2, 2, [(r(z0), z0), (r(z1), z1)], C, n=28)
    p.lathe(2, 2, [(0, 6.95), (0.85, 6.95), (0.6, 7.35), (0.15, 7.75), (0.1, 8.0), (0.16, 8.12), (0, 8.25)], C, n=24)


@piece("sea", "sealightRock")
def _(p):
    for k, (x, y, r, h) in enumerate(((2, 2, 1.55, 0.8), (3.1, 2.9, 0.6, 0.6), (0.9, 3.0, 0.6, 0.5), (2.9, 1.0, 0.55, 0.45), (1.0, 1.0, 0.55, 0.5))):
        stone_blob(p, x, y, r, h, k + 50)


@piece("sea", "sealightIron")
def _(p):
    for k in range(12):
        a = 2 * pi * k / 12
        p.tube([(2 + 1.0 * cos(a), 2 + 1.0 * sin(a), 5.9), (2 + 1.0 * cos(a), 2 + 1.0 * sin(a), 6.4)], 0.035, C, n=4)
    ring(p, 2, 2, 6.4, 1.0, 0.05, n=28, m=5)
    for k in range(6):
        a = 2 * pi * k / 6
        p.tube([(2 + 0.6 * cos(a), 2 + 0.6 * sin(a), 5.9), (2 + 0.6 * cos(a), 2 + 0.6 * sin(a), 6.98)], 0.06, C, n=5)
    # door and windows
    p.box(2.9, 1.65, 0.6, 3.18, 2.35, 1.6, C, bevel=0.06)
    for z, a in ((2.35, 0.5), (3.45, -0.5), (4.5, 0.4)):
        R = 1.2 - 0.085 * z
        spun(p, (2 + R * cos(a), 2 + R * sin(a), z), (cos(a), sin(a), 0), [(0, 0), (0.2, 0), (0.2, 0.06), (0, 0.06)], n=14)


@piece("sea", "sealightGlow")
def _(p):
    p.lathe(2, 2, [(0, 5.92), (0.52, 5.92), (0.52, 6.94), (0, 6.94)], C, n=18)


# ---- ship's wheel on a stand

@piece("sea", "seawheelWood")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.2, 0), (1.2, 0.2), (0.6, 0.45), (0.45, 0.9), (0.45, 2.9), (0.65, 3.3), (0, 3.3)], C, n=8)
    m = along(2.55, 2, 4.2, (1, 0, 0))
    p.lathe(0, 0, [(1.35, -0.14), (1.65, -0.14), (1.65, 0.14), (1.35, 0.14), (1.35, -0.14)], C, n=36, matrix=m)
    p.lathe(0, 0, [(0, -0.2), (0.42, -0.2), (0.42, 0.2), (0, 0.2)], C, n=20, matrix=m)
    for k in range(8):
        a = 2 * pi * k / 8
        d = Vector((0, cos(a), sin(a)))
        c = Vector((2.55, 2, 4.2))
        p.tube([tuple(c + d * 0.3), tuple(c + d * 2.15)], 0.1, C, n=7)
        ball(p, *(c + d * 2.2), 0.16, nu=9, nv=6)
    p.box(1.7, 1.6, 3.1, 2.4, 2.4, 4.6, C, bevel=0.08)


@piece("sea", "seawheelBrass")
def _(p):
    m = along(2.55, 2, 4.2, (1, 0, 0))
    p.lathe(0, 0, [(1.45, 0.12), (1.55, 0.12), (1.55, 0.18), (1.45, 0.18), (1.45, 0.12)], C, n=36, matrix=m)
    p.lathe(0, 0, [(0, 0.18), (0.28, 0.18), (0.2, 0.32), (0, 0.36)], C, n=18, matrix=m)
    for z, r in ((0.95, 0.52), (2.7, 0.52)):
        p.lathe(2, 2, [(r - 0.1, z - 0.08), (r, z - 0.08), (r, z + 0.08), (r - 0.1, z + 0.08)], C, n=8)


# ---- anchor with a chain

@piece("sea", "seaanchorIron")
def _(p):
    x = 2.0
    p.tube([(x, 2, 0.75), (x, 2, 5.0)], 0.22, C, n=9)
    p.tube([(x, 2 + 1.75 * cos(a), 2.25 + 1.75 * sin(a)) for a in [pi * 1.08 + pi * 0.84 * k / 16 for k in range(17)]], 0.22, C, n=9)
    for s in (1, -1):
        a = pi * (1.92 if s > 0 else 1.08)
        c = Vector((x, 2 + 1.75 * cos(a), 2.25 + 1.75 * sin(a)))
        spun(p, tuple(c - Vector((0, -s * 0.0, 0.15))), (0, s * 0.35, 1), [(0, 0), (0.45, 0), (0.12, 0.6), (0, 0.8)], n=8)
    p.lathe(0, 0, [(0.28, -0.1), (0.42, -0.1), (0.42, 0.1), (0.28, 0.1), (0.28, -0.1)], C, n=20, matrix=along(x, 2, 5.35, (1, 0, 0)))
    p.lathe(2, 2, [(0, 0), (1.3, 0), (1.3, 0.25), (0.9, 0.55), (0, 0.6)], C, n=24)


@piece("sea", "seaanchorWood")
def _(p):
    p.tube([(2, 0.75, 4.35), (2, 3.25, 4.35)], 0.2, C, n=9)
    for y in (0.75, 3.25):
        ball(p, 2, y, 4.35, 0.28, nu=10, nv=7)


@piece("sea", "seaanchorRope")
def _(p):
    pts = []
    for k in range(60):
        t = k / 59
        a = 2 * pi * 2.6 * t
        pts.append((2 + 0.36 * cos(a), 2 + 0.36 * sin(a), 4.95 - 3.6 * t))
    p.tube(pts, 0.1, C, n=6)
    p.tube([(2.36, 2, 5.0), (2.2, 2.2, 5.6), (2.0, 2.35, 5.45)], 0.1, C, n=6)
    for k in range(3):  # a coil on the ground
        ring(p, 3.0, 3.05, 0.1 + k * 0.17, 0.55 - 0.04 * k, 0.1, n=18, m=6)


# ---- porthole fish tank

@piece("sea", "seaportBrass")
def _(p):
    m = along(1.0, 2, 3.4, (1, 0, 0))
    p.lathe(0, 0, [(1.4, 0), (1.85, 0), (1.85, 1.5), (1.7, 1.7), (1.4, 1.7), (1.4, 0)], C, n=40, matrix=m)
    p.lathe(0, 0, [(0, 0), (1.85, 0), (0, 0.02)], C, n=40, matrix=along(1.0, 2, 3.4, (1, 0, 0)))
    for k in range(10):
        a = 2 * pi * k / 10
        ball(p, 2.72, 2 + 1.6 * cos(a), 3.4 + 1.6 * sin(a), 0.11, nu=8, nv=5)


@piece("sea", "seaportWood")
def _(p):
    p.box(0.8, 0.6, 0, 3.0, 3.4, 0.4, C, bevel=0.08)
    for y in (0.85, 2.75):
        p.box(1.2, y, 0.35, 2.5, y + 0.4, 2.4, C, bevel=0.06)


@piece("sea", "seaportWater")
def _(p):
    p.lathe(0, 0, [(0, 0.08), (1.4, 0.08), (0, 0.1)], C, n=36, matrix=along(2.15, 2, 3.4, (1, 0, 0)))


@piece("sea", "seaportFish")
def _(p):
    for y, z, s, d in ((1.5, 3.9, 0.42, 1), (2.6, 3.3, 0.36, -1), (1.7, 2.8, 0.3, 1)):
        p.puff(2.3, y - s, z - s * 0.6, 2.55, y + s, z + s * 0.6, C, e=0.95, nu=12, nv=8)
        b = bmesh.new()
        b.faces.new([b.verts.new(v) for v in ((2.42, y - d * s * 0.8, z), (2.42, y - d * s * 1.6, z + s * 0.6), (2.42, y - d * s * 1.6, z - s * 0.6))][::d])
        p._take(b, C)


@piece("sea", "seaportWeed")
def _(p):
    for y, h in ((1.2, 1.0), (1.5, 0.65), (2.5, 0.8), (2.8, 1.2)):
        p.tube([(2.38, y + 0.1 * sin(k * 1.5), 2.35 + h * k / 5) for k in range(6)], 0.08, C, n=6)
    for y, z in ((2.1, 3.9), (2.15, 4.25), (2.05, 4.5)):
        ball(p, 2.42, y, z, 0.08, nu=8, nv=6)


@piece("sea", "seaportGlass")
def _(p):
    p.lathe(0, 0, [(1.4, 1.42), (1.0, 1.6), (0.5, 1.68), (0, 1.7)], C, n=32, matrix=along(1.0, 2, 3.4, (1, 0, 0)))


# ---- crates, net and buoys

@piece("sea", "seacrateWood")
def _(p):
    def crate(x0, y0, z0, s):
        for a in (0, s - 0.16):
            for b in (0, s - 0.16):
                p.box(x0 + a, y0 + b, z0, x0 + a + 0.16, y0 + b + 0.16, z0 + s, C, bevel=0.02)
        for k in range(4):
            z = z0 + 0.06 + k * (s - 0.1) / 4
            h = (s - 0.1) / 4 - 0.07
            p.box(x0 + 0.04, y0 + 0.04, z, x0 + s - 0.04, y0 + s - 0.04, z + h, C, bevel=0.02)
    crate(0.5, 0.4, 0, 2.1)
    crate(0.7, 0.7, 2.1, 1.6)
    crate(1.6, 2.4, 0, 1.4) if False else None


@piece("sea", "seacrateNet")
def _(p):
    # a net hung over the crates
    def at(u, v):
        x = 0.4 + 2.35 * v if v <= 0.95 else 2.65 + 0.12 * (v - 0.95)
        return (2.66 + 0.06 * sin(u * 9 + v * 5), 0.3 + 2.4 * u, 2.2 - 1.9 * v + 0.15 * sin(u * 6))
    for k in range(8):
        p.tube([at(k / 7, j / 6) for j in range(7)], 0.04, C, n=4)
        p.tube([at(j / 7, k / 7 * 0.98) for j in range(8)], 0.04, C, n=4)


@piece("sea", "seacrateRed")
def _(p):
    ball(p, 1.4, 3.2, 0.62, 0.62, nu=18, nv=12)
    ball(p, 2.75, 0.75, 1.5, 0.28)
    spun(p, (2.9, 3.05, 0.42), (0.3, 0.2, 1), [(0, -0.4), (0.42, -0.2), (0.42, 0.15), (0, 0.5)], n=16)


@piece("sea", "seacrateWhite")
def _(p):
    p.lathe(1.4, 3.2, [(0.58, 0.45), (0.65, 0.62), (0.58, 0.8), (0.5, 0.62), (0.58, 0.45)], C, n=20)
    p.lathe(1.4, 3.2, [(0, 1.18), (0.14, 1.18), (0.14, 1.42), (0, 1.42)], C, n=10)
    ball(p, 2.72, 1.9, 1.15, 0.26)
    p.lathe(1.5, 1.5, [(0.42, 3.72), (0.85, 3.72), (0.85, 4.0), (0.42, 4.0), (0.42, 3.72)], C, n=26)  # life ring on top


@piece("sea", "seacrateBand")
def _(p):
    for k in range(4):
        a = pi / 4 + pi * k / 2
        b = bmesh.new()
        rows = []
        for j in range(5):
            t = a - 0.26 + 0.52 * j / 4
            rows.append([b.verts.new((1.5 + r * cos(t), 1.5 + r * sin(t), z)) for r, z in ((0.88, 3.72), (0.88, 4.03), (0.4, 4.03), (0.4, 3.72))])
        for r0, r1 in zip(rows, rows[1:]):
            for i in range(3):
                b.faces.new((r0[i], r1[i], r1[i + 1], r0[i + 1]))
        p._take(b, C)


# ---- gull on a post

@piece("sea", "seagullPost")
def _(p):
    for x, y, h, r in ((2.0, 2.0, 3.3, 0.42), (2.95, 1.2, 1.9, 0.34), (1.1, 2.9, 2.4, 0.36)):
        p.lathe(x, y, [(0, 0), (r, 0), (r * 0.94, h - 0.1), (r * 0.8, h), (0, h)], C, n=14)


@piece("sea", "seagullRope")
def _(p):
    for k in range(4):
        ring(p, 2, 2, 2.1 + k * 0.17, 0.46, 0.1, n=16, m=6)
    p.tube([(2.4, 1.8, 2.3), (2.75, 1.4, 1.5), (2.95, 1.2, 1.6)], 0.1, C, n=6)
    p.tube([(1.6, 2.2, 2.3), (1.3, 2.6, 1.75), (1.1, 2.9, 1.95)], 0.1, C, n=6)
    for x, y, z, r in ((2.95, 1.2, 1.55, 0.38), (1.1, 2.9, 1.95, 0.4)):
        for k in range(2):
            ring(p, x, y, z + k * 0.17, r, 0.1, n=14, m=6)


@piece("sea", "seagullWhite")
def _(p):
    p.puff(1.15, 1.5, 3.65, 2.95, 2.5, 4.75, C, e=0.95, rot=("Y", -14))
    p.puff(2.3, 1.62, 4.5, 3.1, 2.38, 5.35, C, e=0.95)
    p.tube([(2.45, 2, 4.4), (2.6, 2, 4.8)], 0.32, C, n=10)


@piece("sea", "seagullGrey")
def _(p):
    for y in (1.48, 2.52):
        p.puff(0.75, y - 0.12, 3.85, 2.45, y + 0.12, 4.6, C, e=0.85, rot=("Y", -10))
    p.puff(0.6, 1.75, 3.8, 1.5, 2.25, 4.05, C, e=0.7, rot=("Y", -10))


@piece("sea", "seagullBeak")
def _(p):
    spun(p, (3.0, 2, 4.95), (1, 0, -0.12), [(0, 0), (0.15, 0), (0.1, 0.35), (0, 0.5)], n=9)
    for y in (1.8, 2.2):
        p.tube([(2.05, y, 3.75), (2.08, y, 3.32)], 0.05, C, n=5)
        p.puff(1.95, y - 0.15, 3.28, 2.4, y + 0.15, 3.36, C, e=0.8)


@piece("sea", "seagullEye")
def _(p):
    for y in (1.68, 2.32):
        ball(p, 2.84, y, 5.05, 0.085, nu=8, nv=6)


# ---- ship in a bottle

@piece("sea", "seabottleGlass")
def _(p):
    p.lathe(0, 0, [(0, 0), (1.1, 0.05), (1.3, 0.35), (1.3, 3.9), (1.15, 4.4), (0.55, 4.9), (0.45, 5.2), (0.45, 5.9), (0.55, 5.95), (0.55, 6.15), (0, 6.15)], C, n=30, matrix=along(2, 0.75, 2.25, (0, 1, 0)))


@piece("sea", "seabottleWood")
def _(p):
    for y in (1.8, 4.2):
        slab(p, [(y, 0), (y + 0.4, 0), (y + 0.4, 1.15), (y, 1.15)], 0.9, 3.1)
        for x in (0.95, 2.75):
            p.box(x, y, 1.0, x + 0.3, y + 0.4, 1.75, C, bevel=0.04)
    p.box(1.75, 1.2, 0, 2.25, 5.2, 0.35, C, bevel=0.05)
    spun(p, (2, 6.75, 2.25), (0, 1, 0), [(0, 0), (0.36, 0), (0.42, 0.75), (0, 0.75)], n=14)
    # the little ship's hull and masts
    p.puff(1.65, 1.6, 1.55, 2.35, 4.4, 2.15, C, e=0.6)
    for y, h in ((2.2, 3.2), (3.0, 3.35), (3.75, 3.1)):
        p.tube([(2, y, 1.9), (2, y, h)], 0.04, C, n=5)


@piece("sea", "seabottleSail")
def _(p):
    for y, h in ((2.2, 3.0), (3.0, 3.18), (3.75, 2.9)):
        for z0, z1, w in ((2.2, 2.62, 0.5), (2.66, h, 0.36)):
            p.puff(2.0, y - 0.34 * w / 0.5, z0, 2.14, y + 0.34 * w / 0.5, z1, C, e=0.3, nu=10, nv=6)


@piece("sea", "seabottleSea")
def _(p):
    p.puff(1.15, 1.1, 1.12, 2.85, 4.95, 1.75, C, e=0.5, nu=20)


# ---- compass rug

@piece("sea", "searugBlue")
def _(p):
    flat_disc(p, 4, 4, 3.8, 0, 0.1, 56)


@piece("sea", "searugWhite")
def _(p):
    for r0, r1 in ((3.35, 3.5), (2.55, 2.65)):
        p.lathe(4, 4, [(r0, 0.06), (r1, 0.06), (r1, 0.14), (r0, 0.14), (r0, 0.06)], C, n=56)
    flat_star(p, 4, 4, 0.05, 0.14, 2.9, inner=0.2, points=4)
    for k in range(24):
        a = 2 * pi * k / 24
        c = (4 + 3.0 * cos(a), 4 + 3.0 * sin(a))
        if k % 6:
            p.lathe(c[0], c[1], [(0, 0.05), (0.09, 0.05), (0.09, 0.14), (0, 0.14)], C, n=8)


@piece("sea", "searugRed")
def _(p):
    flat_star(p, 4, 4, 0.05, 0.12, 2.0, inner=0.3, points=4, turn=pi / 4)
    p.lathe(4, 4, [(0, 0.1), (0.4, 0.1), (0.4, 0.17), (0, 0.17)], C, n=20)
    for k in range(4):  # half of each long point
        a = pi * k / 2
        b = bmesh.new()
        d, s = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
        c = Vector((4, 4, 0.16))
        b.faces.new([b.verts.new(v) for v in (c, c + (d * 0.41 - s * 0.41), c + d * 2.9)])
        p._take(b, C)


# ================================================================== CANDY
# A sweet shop you can live in.

def swirl(p, x, y, z, R, x0, x1, arms, turn=0.0, width=0.5, n=14):
    """The coloured arms of a lollipop, on a disc that faces +X."""
    for k in range(arms):
        a0 = turn + 2 * pi * k / arms
        b = bmesh.new()
        rows = []
        for i in range(n + 1):
            t = i / n
            r = R * t
            a = a0 + 2.2 * t
            w = 2 * pi / arms * width
            rows.append([b.verts.new((x1 + 0.04 * (1 - t * t), y + r * cos(a + q), z + r * sin(a + q))) for q in (0, w / 2, w)])
        for r0, r1 in zip(rows, rows[1:]):
            for i in range(2):
                b.faces.new((r0[i], r1[i], r1[i + 1], r0[i + 1]))
        bmesh.ops.remove_doubles(b, verts=b.verts[:], dist=0.0005)
        p._take(b, C)


def disc_x(p, x0, x1, y, z, R, n=36, rim=0.12):
    """A thick round sweet that faces +X."""
    p.lathe(0, 0, [(0, 0), (R - rim, 0), (R, rim), (R, x1 - x0 - rim), (R - rim, x1 - x0), (0, x1 - x0)], C, n=n, matrix=along(x0, y, z, (1, 0, 0)))


# ---- ice cream sandwich sofa

@piece("candy", "candysofaBiscuit")
def _(p):
    p.box(0.5, 0.3, 0.35, 3.8, 7.7, 1.2, C, bevel=0.25)
    p.box(0.25, 0.3, 1.0, 0.95, 7.7, 5.2, C, bevel=0.25)
    for y in (0.8, 7.2):
        for x in (0.9, 3.3):
            p.lathe(x, y, [(0, 0), (0.25, 0), (0.25, 0.4), (0, 0.4)], C, n=12)


@piece("candy", "candysofaCream")
def _(p):
    p.puff(0.75, 0.35, 1.1, 3.85, 7.65, 2.4, C, e=0.35)
    p.puff(0.8, 0.45, 2.0, 1.5, 7.55, 5.0, C, e=0.35)


@piece("candy", "candysofaHole")
def _(p):
    for k in range(9):
        for z in (0.6, 0.95):
            ball(p, 3.8, 0.75 + k * 0.81, z, 0.08, nu=8, nv=5)


@piece("candy", "candysofaSprinkle")
def _(p):
    rnd = random.Random(8)
    for k in range(34):
        if k % 2:
            c, n = Vector((rnd.uniform(1.6, 3.6), rnd.uniform(0.7, 7.3), 2.37)), Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), 0))
        else:
            c, n = Vector((1.49, rnd.uniform(0.8, 7.2), rnd.uniform(2.7, 4.7))), Vector((0, rnd.uniform(-1, 1), rnd.uniform(-1, 1)))
        n = n.normalized() * 0.16
        p.tube([tuple(c - n), tuple(c + n)], 0.07, C, n=6)


# ---- cupcake chair

@piece("candy", "candychairCup")
def _(p):
    n = 22
    b = bmesh.new()
    lo, hi = [], []
    for k in range(n * 2):
        a = pi * k / n
        w = 0.1 if k % 2 else 0.0
        lo.append(b.verts.new((2 + (1.25 - w) * cos(a), 2 + (1.25 - w) * sin(a), 0)))
        hi.append(b.verts.new((2 + (1.68 - w) * cos(a), 2 + (1.68 - w) * sin(a), 1.75)))
    for k in range(n * 2):
        j = (k + 1) % (n * 2)
        b.faces.new((lo[k], lo[j], hi[j], hi[k]))
    b.faces.new(hi)
    p._take(b, C)
    for f in list(p.bm.faces)[-(n * 2 + 1):]:
        f.smooth = False


@piece("candy", "candychairCream")
def _(p):
    p.puff(0.35, 0.3, 1.5, 3.75, 3.7, 2.75, C, e=0.75)
    # the cream climbs up behind you
    for z, r, x in ((2.9, 1.55, 1.15), (3.6, 1.3, 1.05), (4.25, 0.95, 1.0), (4.8, 0.6, 0.95)):
        p.puff(x - 0.62, 2 - r, z - 0.5, x + 0.5, 2 + r, z + 0.45, C, e=0.85)


@piece("candy", "candychairCherry")
def _(p):
    ball(p, 0.95, 2, 5.5, 0.4)
    p.tube([(0.95, 2, 5.8), (1.0, 2.15, 6.3), (1.1, 2.5, 6.6)], 0.05, C, n=5)


@piece("candy", "candychairSprinkle")
def _(p):
    rnd = random.Random(3)
    for k in range(22):
        a = rnd.uniform(-2.4, 2.4)
        c = Vector((2.05 + 1.5 * cos(a), 2 + 1.5 * sin(a), 2.45 + rnd.uniform(-0.1, 0.06)))
        d = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), 0.1)).normalized() * 0.15
        p.tube([tuple(c - d), tuple(c + d)], 0.07, C, n=6)


# ---- macaron stool

@piece("candy", "candystoolShell")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.35, 0), (1.6, 0.25), (1.62, 0.75), (0, 0.75)], C, n=32)
    p.lathe(2, 2, [(0, 1.4), (1.62, 1.4), (1.6, 1.85), (1.3, 2.2), (0.7, 2.36), (0, 2.4)], C, n=32)


@piece("candy", "candystoolCream")
def _(p):
    p.lathe(2, 2, [(0, 0.7), (1.4, 0.7), (1.52, 1.07), (1.4, 1.45), (0, 1.45)], C, n=32)
    for z in (0.75, 1.4):  # the frilly feet
        for k in range(26):
            a = 2 * pi * k / 26
            ball(p, 2 + 1.58 * cos(a), 2 + 1.58 * sin(a), z, 0.13, nu=6, nv=4)


# ---- doughnut table

@piece("candy", "candytableDough")
def _(p):
    prof = [(1.02 + 0.82 * cos(a), 2.3 + 0.5 * sin(a)) for a in [2 * pi * k / 14 for k in range(15)]]
    p.lathe(2, 2, [(r + 0.0, z) for r, z in prof], C, n=36)
    p.lathe(2, 2, [(0, 0), (0.95, 0), (0.8, 0.3), (0.3, 0.6), (0.3, 2.2), (0, 2.2)], C, n=20)


@piece("candy", "candytableIcing")
def _(p):
    n = 44
    b = bmesh.new()
    rows = []
    for k in range(n):
        a = 2 * pi * k / n
        drip = 0.14 * sin(a * 7) + 0.1 * sin(a * 11 + 1)
        row = []
        for t in (0.0, 0.2, 0.4, 0.6, 0.8, 1.0):
            e = -0.12 - drip * 0.8 + (pi + 0.2 + drip * 0.8) * t
            row.append(b.verts.new((2 + (1.02 + 0.87 * cos(e)) * cos(a), 2 + (1.02 + 0.87 * cos(e)) * sin(a), 2.3 + 0.55 * sin(e))))
        rows.append(row)
    for k in range(n):
        j = (k + 1) % n
        for i in range(5):
            b.faces.new((rows[k][i], rows[j][i], rows[j][i + 1], rows[k][i + 1]))
    p._take(b, C)


@piece("candy", "candytableSprinkle")
def _(p):
    rnd = random.Random(6)
    for k in range(32):
        a, e = rnd.random() * 2 * pi, rnd.uniform(0.5, 2.6)
        c = Vector((2 + (1.02 + 0.88 * cos(e)) * cos(a), 2 + (1.02 + 0.88 * cos(e)) * sin(a), 2.31 + 0.56 * sin(e)))
        t = rnd.random() * pi
        d = Vector((cos(t), sin(t), 0)) * 0.15
        p.tube([tuple(c - d), tuple(c + d)], 0.065, C, n=6)


# ---- lollipop lamp

@piece("candy", "candylollyStick")
def _(p):
    p.tube([(2, 2, 0.3), (2, 2, 4.6)], 0.14, C, n=10)
    p.lathe(2, 2, [(0, 0), (1.1, 0), (1.0, 0.25), (0.4, 0.4), (0, 0.4)], C, n=24)


@piece("candy", "candylollyGlow")
def _(p):
    disc_x(p, 1.7, 2.3, 2, 6.0, 1.8, rim=0.18)


@piece("candy", "candylollySwirl")
def _(p):
    swirl(p, 2, 2, 6.0, 1.6, 1.7, 2.31, 6)


@piece("candy", "candylollyBow")
def _(p):
    for s in (1, -1):
        p.puff(2.05, 2 + s * 0.5 - 0.45, 3.65, 2.35, 2 + s * 0.5 + 0.45, 4.3, C, e=0.8, rot=("X", s * 18))
        p.tube([(2.2, 2 + s * 0.1, 3.9), (2.25, 2 + s * 0.45, 3.1)], 0.1, C, n=6)
    ball(p, 2.2, 2, 3.95, 0.2, nu=10, nv=7)


# ---- candy cane arch, to walk through

def flat_tube(p, pts, r, n=14):
    """A round bar along a path that stays in one upright plane (no twist)."""
    pts = [Vector(q) for q in pts]
    b = bmesh.new()
    rows = []
    for i, q in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        u = Vector((1, 0, 0))
        v = d.cross(u)
        rows.append([b.verts.new(q + (u * cos(2 * pi * k / n) + v * sin(2 * pi * k / n)) * r) for k in range(n)])
    for r0, r1 in zip(rows, rows[1:]):
        for k in range(n):
            j = (k + 1) % n
            b.faces.new((r0[k], r0[j], r1[j], r1[k]))
    bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
    p._take(b, C)


def cane_path(t):
    """The arch from foot to foot, t from 0 to 1."""
    if t < 0.3:
        return Vector((2, 0.75, 6.2 * t / 0.3))
    if t > 0.7:
        return Vector((2, 7.25, 6.2 * (1 - t) / 0.3))
    a = pi * (t - 0.3) / 0.4
    return Vector((2, 4 - 3.25 * cos(a), 6.2 + 3.0 * sin(a)))


@piece("candy", "candyarchWhite")
def _(p):
    pts = [cane_path(t) for t in [0.3 * k / 4 for k in range(4)] + [0.3 + 0.4 * k / 26 for k in range(27)] + [0.7 + 0.3 * k / 4 for k in range(1, 5)]]
    flat_tube(p, pts, 0.42)


@piece("candy", "candyarchRed")
def _(p):
    # stripes that wind round the cane
    n, m = 400, 1
    for s in (0.0,):
        b = bmesh.new()
        prev = None
        for k in range(n + 1):
            t = k / n
            c = cane_path(t)
            d = (cane_path(min(1, t + 0.004)) - cane_path(max(0, t - 0.004))).normalized()
            u = Vector((1, 0, 0))
            v = d.cross(u)
            a = 2 * pi * 13 * t
            row = []
            for q in (-0.55, 0.0, 0.55):
                # the band is wide along the cane
                c2 = c + d * q * 0.62
                at = c2 + (u * cos(a) + v * sin(a)) * 0.45
                at.z = max(0.0, at.z)
                row.append(b.verts.new(at))
            if prev:
                for i in range(2):
                    b.faces.new((prev[i], row[i], row[i + 1], prev[i + 1]))
            prev = row
        bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
        two = b.copy()
        bmesh.ops.reverse_faces(two, faces=two.faces[:])
        p._take(b, C)
        p._take(two, C)


@piece("candy", "candyarchSweet")
def _(p):
    for y in (0.75, 7.25):
        p.puff(1.15, y - 0.75, 0, 2.85, y + 0.75, 0.95, C, e=0.8)
    for s in (1, -1):
        p.puff(2.3, 4 + s * 0.75 - 0.7, 8.6, 2.8, 4 + s * 0.75 + 0.7, 9.7, C, e=0.8, rot=("X", s * 15))
    ball(p, 2.6, 4, 9.15, 0.36)


# ---- gingerbread house (a lamp)

@piece("candy", "candyhouseGinger")
def _(p):
    p.box(0.8, 0.7, 0.2, 3.2, 3.3, 3.0, C, bevel=0.06)
    slab(p, [(0.7, 2.95), (3.3, 2.95), (2, 4.8)], 0.8, 3.2)
    p.box(1.2, 2.6, 3.4, 1.7, 3.1, 5.1, C, bevel=0.05)


@piece("candy", "candyhouseIcing")
def _(p):
    for s in (1, -1):  # snowy roof
        y0, y1 = 2, 2 + s * 1.62
        pts = [(y0, 4.95), (y1, 2.65), (y1, 2.95), (y0, 5.25)]
        slab(p, pts if s < 0 else pts[::-1], 0.55, 3.5)
        for k in range(7):
            ball(p, 0.75 + k * 0.42, y1, 2.72, 0.19, nu=8, nv=6)
    p.lathe(2, 2, [(0, 0), (1.95, 0), (1.85, 0.25), (0, 0.32)], C, n=28)
    p.box(1.12, 2.52, 5.0, 1.78, 3.18, 5.25, C, bevel=0.08)
    for y, z in ((1.0, 0.4), (3.0, 0.4)):
        p.tube([(3.2, y, 0.3), (3.2, y, 2.6)], 0.1, C, n=7)


@piece("candy", "candyhouseRed")
def _(p):
    for k in range(6):
        for s in (1, -1):
            t = 0.2 + 0.13 * k
            ball(p, 3.52, 2 + s * 1.62 * t * 1.1, 5.1 - 2.3 * t * 1.1, 0.13, nu=8, nv=6) if k % 2 else None
    for x in (1.1, 1.9, 2.7):
        for s in (1, -1):
            for t in (0.3, 0.72):
                ball(p, x, 2 + s * 1.62 * t, 5.12 - 2.3 * t, 0.22, nu=10, nv=7)
    slab(p, [(1.62, 0.3), (2.38, 0.3), (2.38, 1.35), (2.2, 1.6), (2, 1.68), (1.8, 1.6), (1.62, 1.35)], 3.18, 3.3)


@piece("candy", "candyhouseGreen")
def _(p):
    for x in (1.5, 2.3):
        for s in (1, -1):
            for t in (0.5, 0.92):
                ball(p, x, 2 + s * 1.62 * t, 5.12 - 2.3 * t, 0.22, nu=10, nv=7)
    for y in (0.55, 3.45):
        p.lathe(3.0, y, [(0, 0.2), (0.4, 0.2), (0.28, 0.65), (0.3, 0.65), (0.15, 1.1), (0, 1.4)], C, n=12)


@piece("candy", "candyhouseGlow")
def _(p):
    for y in (1.12, 2.88):
        p.box(3.16, y - 0.24, 1.55, 3.24, y + 0.24, 2.15, C, bevel=0.03)
    disc_x(p, 3.14, 3.26, 2, 3.55, 0.36, n=18, rim=0.03)


# ---- ice cream cone

@piece("candy", "candyconeWafer")
def _(p):
    p.lathe(2, 2, [(0, 0.35), (0.2, 0.35), (1.25, 3.6), (1.35, 3.6), (1.35, 3.95), (0, 3.95)], C, n=24)
    for k in range(9):  # the waffle pattern
        for s in (1, -1):
            pts = []
            for j in range(9):
                t = j / 8
                r = 0.24 + 1.05 * t
                a = 2 * pi * k / 9 + s * 1.1 * t
                pts.append((2 + r * cos(a), 2 + r * sin(a), 0.4 + 3.2 * t))
            p.tube(pts, 0.045, C, n=4)


@piece("candy", "candyconePink")
def _(p):
    p.puff(0.55, 0.55, 3.6, 3.45, 3.45, 5.6, C, e=0.95, nu=22, nv=14)
    for k in range(12):
        a = 2 * pi * k / 12
        ball(p, 2 + 1.3 * cos(a), 2 + 1.3 * sin(a), 3.95, 0.36, nu=10, nv=7)


@piece("candy", "candyconeMint")
def _(p):
    p.puff(0.8, 0.8, 5.0, 3.2, 3.2, 6.9, C, e=0.95, nu=22, nv=14)
    for k in range(10):
        a = 2 * pi * k / 10
        ball(p, 2 + 1.02 * cos(a), 2 + 1.02 * sin(a), 5.4, 0.32, nu=10, nv=7)


@piece("candy", "candyconeChip")
def _(p):
    rnd = random.Random(5)
    for k in range(24):
        a, e = rnd.random() * 2 * pi, rnd.uniform(0.05, 1.2)
        c = Vector((2 + 1.17 * cos(a) * cos(e), 2 + 1.17 * sin(a) * cos(e), 5.95 + 0.92 * sin(e)))
        p.box(c.x - 0.1, c.y - 0.1, c.z - 0.08, c.x + 0.1, c.y + 0.1, c.z + 0.08, C, bevel=0.03)
    p.tube([(2.0, 2.4, 6.4), (2.0, 3.2, 8.4)], 0.17, C, n=10)  # chocolate stick


@piece("candy", "candyconeStand")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.2, 0), (1.2, 0.18), (0.5, 0.4), (0.4, 0.95), (0.5, 0.95), (0.32, 1.1), (0, 1.1)], C, n=24)
    ball(p, 1.75, 1.75, 7.1, 0.34)


# ---- gummy bear

def bear(p):
    p.puff(1.05, 0.95, 0.6, 3.0, 3.05, 3.4, C, e=0.85, nu=24, nv=16)
    p.puff(1.0, 0.9, 2.9, 3.0, 3.1, 4.9, C, e=0.9, nu=24, nv=16)
    for s in (-1, 1):
        ball(p, 1.9, 2 + s * 0.85, 4.75, 0.42)
        p.puff(2.2, 2 + s * 0.85 - 0.4, 1.9, 3.35, 2 + s * 0.85 + 0.4, 2.75, C, e=0.9)
        p.puff(2.1, 2 + s * 0.8 - 0.5, 0.1, 3.6, 2 + s * 0.8 + 0.5, 1.15, C, e=0.9)
    p.puff(2.6, 1.6, 3.4, 3.25, 2.4, 3.95, C, e=0.9)


@piece("candy", "candybearGummy")
def _(p):
    bear(p)


@piece("candy", "candybearBelly")
def _(p):
    p.puff(2.3, 1.35, 1.1, 3.12, 2.65, 2.75, C, e=0.95)
    for s in (-1, 1):
        ball(p, 2.12, 2 + s * 0.87, 4.78, 0.3)
        ball(p, 3.5, 2 + s * 0.8, 0.62, 0.26)


@piece("candy", "candybearFace")
def _(p):
    for s in (-1, 1):
        ball(p, 2.93, 2 + s * 0.42, 4.15, 0.13, nu=10, nv=7)
    ball(p, 3.24, 2, 3.8, 0.13, nu=10, nv=7)


# ---- chocolate fountain

@piece("candy", "candychocoChoc")
def _(p):
    p.lathe(2, 2, [(0, 0.95), (1.5, 0.95), (0, 1.0)], C, n=30)
    for z, r, z2, r2 in ((4.35, 0.6, 3.2, 0.75), (3.15, 1.0, 1.0, 1.18)):
        n = 40
        b = bmesh.new()
        rows = []
        for t in (0, 0.12, 0.5, 1.0):
            rows.append([b.verts.new((2 + (r + (r2 - r) * t + 0.05 * sin(k * 2 * pi / n * 9)) * cos(2 * pi * k / n), 2 + (r + (r2 - r) * t + 0.05 * sin(k * 2 * pi / n * 9)) * sin(2 * pi * k / n), z + (z2 - z) * (t ** 1.4))) for k in range(n)])
        top = b.verts.new((2, 2, z + 0.12))
        for k in range(n):
            j = (k + 1) % n
            b.faces.new((rows[0][k], rows[0][j], top))
            for r0, r1 in zip(rows, rows[1:]):
                b.faces.new((r1[k], r1[j], r0[j], r0[k]))
        p._take(b, C)
    p.lathe(2, 2, [(0, 4.4), (0.22, 4.4), (0.16, 4.8), (0, 5.0)], C, n=14)


@piece("candy", "candychocoSilver")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.2, 0), (1.2, 0.2), (0.7, 0.4), (1.5, 0.75), (1.72, 1.15), (1.62, 1.15), (1.45, 0.9), (0, 0.85)], C, n=32)
    p.lathe(2, 2, [(0, 0.9), (0.24, 0.9), (0.24, 4.4), (0, 4.4)], C, n=14)


@piece("candy", "candychocoBerry")
def _(p):
    for k in range(5):
        a = 2 * pi * k / 5 + 0.3
        spun(p, (2 + 1.52 * cos(a), 2 + 1.52 * sin(a), 1.62), (cos(a) * 0.3, sin(a) * 0.3, -1), [(0, 0), (0.2, 0.03), (0.24, 0.18), (0.1, 0.42), (0, 0.48)], n=12)


@piece("candy", "candychocoLeaf")
def _(p):
    for k in range(5):
        a = 2 * pi * k / 5 + 0.3
        c = (2 + 1.52 * cos(a), 2 + 1.52 * sin(a), 1.64)
        for j in range(5):
            q = 2 * pi * j / 5
            leaf(p, c, (cos(q), sin(q), 0.35), 0.24, 0.14, 0.1)


# ---- peppermint rug

@piece("candy", "candyrugWhite")
def _(p):
    flat_disc(p, 4, 4, 3.75, 0, 0.1, 56)


@piece("candy", "candyrugRed")
def _(p):
    for k in range(8):
        a0 = 2 * pi * k / 8
        b = bmesh.new()
        n = 12
        rows = []
        for i in range(n + 1):
            t = i / n
            r = 0.35 + 3.1 * t
            a = a0 + 0.9 * t
            w = pi / 8
            rows.append([b.verts.new((4 + r * cos(a + q), 4 + r * sin(a + q), 0.14)) for q in (0, w / 2, w)])
        for r0, r1 in zip(rows, rows[1:]):
            for i in range(2):
                b.faces.new((r0[i], r1[i], r1[i + 1], r0[i + 1]))
        p._take(b, C)
    p.lathe(4, 4, [(3.45, 0.06), (3.75, 0.06), (3.75, 0.14), (3.45, 0.14), (3.45, 0.06)], C, n=56)


# =========================================================== FAIRY FOREST
# Mushrooms, moss and fireflies: a wood where something small lives.

def cap(p, x, y, z, r, h, part, seed=1, spots=9, n=26):
    """A mushroom cap. Parts: top, under, spot."""
    if part == "top":
        p.lathe(x, y, [(r * 0.2, z + 0.02), (r * 0.96, z), (r, z + h * 0.12), (r * 0.86, z + h * 0.55), (r * 0.5, z + h * 0.9), (0, z + h)], C, n=n)
    elif part == "under":
        p.lathe(x, y, [(0, z - 0.05), (r * 0.5, z - 0.05), (r * 0.93, z - 0.01), (0, z + 0.02)], C, n=n)
    else:
        rnd = random.Random(seed)
        for k in range(spots):
            a = 2 * pi * k * 0.618
            e = 0.25 + 1.1 * (k + 0.5) / spots
            q = Vector((x + r * 0.97 * cos(a) * cos(e), y + r * 0.97 * sin(a) * cos(e), z + h * (0.1 + 0.86 * sin(e))))
            ball(p, q.x, q.y, q.z, r * rnd.uniform(0.1, 0.17), squash=0.55, nu=9, nv=6)


def stem(p, x, y, z, r, flare=1.4):
    p.lathe(x, y, [(0, 0), (r * flare, 0), (r * 1.05, z * 0.3), (r * 0.85, z * 0.75), (r * 1.0, z), (0, z)], C, n=16)


# ---- mossy log sofa

@piece("fairy", "fairysofaBark")
def _(p):
    n = 18
    b = bmesh.new()
    rows = []
    rnd = random.Random(3)
    for i in range(9):
        y = 0.2 + 7.6 * i / 8
        rows.append([b.verts.new((2.0 + (1.75 + 0.1 * sin(k * 2.3 + i)) * cos(2 * pi * k / n), y, 1.35 + (1.3 + 0.08 * sin(k * 3.1 + i)) * sin(2 * pi * k / n))) for k in range(n)])
    for r0, r1 in zip(rows, rows[1:]):
        for k in range(n):
            j = (k + 1) % n
            b.faces.new((r0[k], r1[k], r1[j], r0[j]))
    bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
    p._take(b, C)
    p.box(0.3, 0.5, 1.4, 1.0, 7.5, 4.2, C, bevel=0.2)
    for y in (0.9, 2.6, 4.4, 6.4):
        p.box(0.28, y, 3.8, 0.95, y + 0.9, 4.2 + 0.35 * sin(y * 2), C, bevel=0.12)


@piece("fairy", "fairysofaRing")
def _(p):
    for y, d in ((0.16, -1), (7.84, 1)):
        for R, t in ((1.62, 0.0), (1.1, 0.05), (0.55, 0.1)):
            p.lathe(0, 0, [(0, 0), (R, 0), (R, 0.05 + t), (0, 0.05 + t)], C, n=20, matrix=along(2.0, y, 1.35, (0, d, 0))) if t != 0.05 else None


@piece("fairy", "fairysofaMoss")
def _(p):
    p.puff(0.8, 0.4, 1.9, 3.65, 7.6, 2.85, C, e=0.5, nu=28)
    for y in (1.3, 3.3, 5.6, 7.0):
        ball(p, 0.75, y, 4.2, 0.5, squash=0.5, nu=12, nv=7)
    for y in (0.9, 2.2, 3.8, 5.3, 6.9):
        ball(p, 3.5, y, 2.15, 0.4, squash=0.9, nu=10, nv=7)


@piece("fairy", "fairysofaCap")
def _(p):
    for x, y, z, r in ((3.6, 1.5, 1.3, 0.4), (3.55, 2.1, 0.9, 0.3), (0.65, 6.2, 4.5, 0.45)):
        cap(p, x, y, z, r, r * 0.8, "top", n=14)


@piece("fairy", "fairysofaDot")
def _(p):
    for x, y, z, r in ((3.6, 1.5, 1.3, 0.4), (3.55, 2.1, 0.9, 0.3), (0.65, 6.2, 4.5, 0.45)):
        cap(p, x, y, z, r, r * 0.8, "spot", spots=6)
        p.tube([(x, y, z - 0.35), (x, y, z + 0.05)], r * 0.35, C, n=8)
    for k in range(7):  # little daisies in the moss
        a = k * 2.1
        ball(p, 2.2 + 1.0 * sin(a), 1.0 + k * 1.0, 2.84, 0.1, squash=0.5, nu=8, nv=5)


# ---- toadstools to sit on

@piece("fairy", "fairystoolStem")
def _(p):
    stem(p, 2, 2, 1.75, 0.62)


@piece("fairy", "fairystoolCap")
def _(p):
    cap(p, 2, 2, 1.6, 1.6, 1.2, "top")


@piece("fairy", "fairystoolDot")
def _(p):
    cap(p, 2, 2, 1.6, 1.6, 1.2, "spot", spots=11)
    cap(p, 2, 2, 1.6, 1.6, 1.2, "under")


# ---- a chair inside a tulip

@piece("fairy", "fairytulipPetal")
def _(p):
    for k, a in enumerate((pi * 0.72, pi * 1.28, pi)):
        c = Vector((2.1 + 1.15 * cos(a), 2 + 1.15 * sin(a), 0))
        top = 5.4 if k == 2 else 4.5
        p.puff(c.x - 0.28, c.y - 0.95, 1.2, c.x + 0.28, c.y + 0.95, top, C, e=0.8, rot=(("Y", -8), ("Z", math.degrees(a) + 180)), nu=18, nv=12)
    for a in (pi * 0.38, pi * 1.62):
        c = Vector((2.1 + 1.2 * cos(a), 2 + 1.2 * sin(a), 0))
        p.puff(c.x - 0.25, c.y - 0.8, 1.1, c.x + 0.25, c.y + 0.8, 3.3, C, e=0.8, rot=("Z", math.degrees(a) + 180), nu=18, nv=12)


@piece("fairy", "fairytulipSeat")
def _(p):
    p.puff(0.95, 0.85, 1.4, 3.4, 3.15, 2.6, C, e=0.7)


@piece("fairy", "fairytulipStem")
def _(p):
    p.lathe(2, 2, [(0, 0), (0.8, 0), (0.4, 0.3), (0.35, 1.0), (1.1, 1.5), (0, 1.6)], C, n=18)
    for a in (0.6, 2.4, 4.4):
        thick_leaf(p, (2 + 0.4 * cos(a), 2 + 0.4 * sin(a), 0.1), (cos(a), sin(a), 0.7), 1.9, 0.8, 0.45)


# ---- tree stump tea table

@piece("fairy", "fairytableBark")
def _(p):
    b = bmesh.new()
    n = 26
    rows = []
    for z, r in ((0, 1.75), (0.35, 1.4), (1.2, 1.25), (2.1, 1.35)):
        rows.append([b.verts.new((2 + (r + (0.22 if z < 0.2 else 0.08) * sin(5 * 2 * pi * k / n)) * cos(2 * pi * k / n), 2 + (r + (0.22 if z < 0.2 else 0.08) * sin(5 * 2 * pi * k / n)) * sin(2 * pi * k / n), z)) for k in range(n)])
    for r0, r1 in zip(rows, rows[1:]):
        for k in range(n):
            j = (k + 1) % n
            b.faces.new((r0[k], r0[j], r1[j], r1[k]))
    b.faces.new(rows[-1])
    p._take(b, C)


@piece("fairy", "fairytableTop")
def _(p):
    p.lathe(2, 2, [(0, 2.08), (1.26, 2.08), (1.26, 2.14), (0, 2.14)], C, n=26)


@piece("fairy", "fairytableRing")
def _(p):
    for r in (0.35, 0.7, 1.05):
        p.lathe(2.05, 1.97, [(r - 0.04, 2.1), (r + 0.04, 2.1), (r + 0.04, 2.17), (r - 0.04, 2.17), (r - 0.04, 2.1)], C, n=24)


@piece("fairy", "fairytableCup")
def _(p):
    # acorn cups and a teapot made from an acorn
    for x, y in ((2.7, 1.5), (2.6, 2.7)):
        p.lathe(x, y, [(0, 2.14), (0.14, 2.14), (0.26, 2.35), (0.24, 2.5), (0.2, 2.5), (0, 2.3)], C, n=12)
    p.lathe(1.55, 2.1, [(0, 2.14), (0.3, 2.16), (0.5, 2.5), (0.45, 2.85), (0, 2.9)], C, n=18)
    p.tube([(1.95, 2.1, 2.45), (2.25, 2.1, 2.6), (2.35, 2.1, 2.85)], 0.07, C, n=6)


@piece("fairy", "fairytableCap")
def _(p):
    p.lathe(1.55, 2.1, [(0, 2.8), (0.56, 2.8), (0.5, 3.0), (0.2, 3.15), (0.07, 3.2), (0.07, 3.4), (0, 3.4)], C, n=18)
    for a, z in ((0.9, 0.9), (2.6, 0.6)):
        cap(p, 2 + 1.5 * cos(a), 2 + 1.5 * sin(a), z, 0.35, 0.28, "top", n=12)


# ---- glowing mushrooms (a lamp)

GLOWS = [(2.0, 2.0, 4.3, 1.35, 1.3), (3.05, 1.1, 2.3, 0.8, 0.75), (1.0, 3.0, 2.9, 0.85, 0.8), (2.95, 3.05, 1.3, 0.55, 0.5)]


@piece("fairy", "fairylampStem")
def _(p):
    for x, y, z, r, h in GLOWS:
        stem(p, x, y, z, r * 0.24, flare=1.7)


@piece("fairy", "fairylampGlow")
def _(p):
    for x, y, z, r, h in GLOWS:
        cap(p, x, y, z, r, h, "top")


@piece("fairy", "fairylampDot")
def _(p):
    for k, (x, y, z, r, h) in enumerate(GLOWS):
        cap(p, x, y, z, r, h, "spot", seed=k, spots=8)


@piece("fairy", "fairylampMoss")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.75, 0), (1.65, 0.28), (0.9, 0.45), (0, 0.48)], C, n=24)
    for k in range(10):
        a = 2 * pi * k / 10
        leaf(p, (2 + 1.5 * cos(a), 2 + 1.5 * sin(a), 0.15), (cos(a) * 0.5, sin(a) * 0.5, 1), 0.75, 0.2, 0.25)


# ---- mushroom house

@piece("fairy", "fairyhouseWall")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.45, 0), (1.35, 0.6), (1.1, 2.2), (1.2, 3.4), (0, 3.4)], C, n=26)


@piece("fairy", "fairyhouseRoof")
def _(p):
    p.lathe(2, 2, [(1.0, 3.2), (1.95, 2.9), (2.0, 3.15), (1.75, 4.2), (1.1, 5.1), (0.45, 5.55), (0, 5.65)], C, n=30)


@piece("fairy", "fairyhouseDot")
def _(p):
    for a, z, r, s in ((0.2, 3.7, 1.86, 0.36), (1.2, 4.0, 1.75, 0.28), (-0.9, 4.1, 1.72, 0.32), (0.5, 4.8, 1.3, 0.28), (-0.4, 5.1, 1.0, 0.22), (2.3, 3.9, 1.8, 0.34), (-2.0, 3.8, 1.82, 0.34), (3.2, 4.4, 1.55, 0.32), (2.2, 5.0, 1.1, 0.24)):
        ball(p, 2 + r * cos(a), 2 + r * sin(a), z, s, squash=0.8, nu=12, nv=8)
    p.lathe(2, 2, [(0.9, 3.15), (1.9, 2.88), (1.0, 3.35)], C, n=30)


@piece("fairy", "fairyhouseWood")
def _(p):
    slab(p, [(1.5, 0.1), (2.5, 0.1), (2.5, 1.15), (2.3, 1.6), (2, 1.78), (1.7, 1.6), (1.5, 1.15)], 3.1, 3.42)
    p.tube([(1.2, 2.9, 4.4), (1.1, 3.0, 5.6)], 0.22, C, n=10)
    for a, z in ((0.95, 2.0), (-0.95, 2.0)):
        c = Vector((2 + 1.12 * cos(a), 2 + 1.12 * sin(a), z))
        p.lathe(0, 0, [(0.26, 0), (0.38, 0), (0.38, 0.14), (0.26, 0.14), (0.26, 0)], C, n=16, matrix=along(*c, (cos(a), sin(a), 0)))
    p.lathe(3.6, 2.0, [(0, 0), (0.35, 0), (0.35, 0.1), (0, 0.1)], C, n=14)


@piece("fairy", "fairyhouseGlow")
def _(p):
    for a, z in ((0.95, 2.0), (-0.95, 2.0)):
        c = Vector((2 + 1.12 * cos(a), 2 + 1.12 * sin(a), z))
        p.lathe(0, 0, [(0, 0), (0.28, 0), (0.28, 0.1), (0, 0.1)], C, n=16, matrix=along(*c, (cos(a), sin(a), 0)))
    ball(p, 3.45, 2.3, 0.9, 0.07, nu=8, nv=6)


@piece("fairy", "fairyhouseLeaf")
def _(p):
    for a0 in (1.3, 2.2, 3.4, 4.4, 5.2):
        for j in range(6):
            q = a0 + 0.35 * (j - 2.5)
            leaf(p, (2 + 1.4 * cos(a0), 2 + 1.4 * sin(a0), 0), (cos(q) * 0.5, sin(q) * 0.5, 1), 0.9, 0.22, 0.3)


# ---- jar of fireflies

@piece("fairy", "fairyjarGlass")
def _(p):
    p.lathe(2, 2, [(0, 0.5), (1.15, 0.5), (1.3, 0.8), (1.3, 3.2), (1.05, 3.7), (0.9, 3.8), (0.9, 4.05)], C, n=28)


@piece("fairy", "fairyjarLid")
def _(p):
    p.lathe(2, 2, [(0, 4.0), (1.02, 4.0), (1.02, 4.4), (0, 4.45)], C, n=28)
    pts = [(2, 2 + 1.1 * cos(a), 4.2 + 1.35 * sin(a)) for a in [pi * k / 14 for k in range(15)]]
    flat_tube(p, pts, 0.07, n=7)
    p.lathe(2, 2, [(0, 0), (1.5, 0), (1.4, 0.3), (1.2, 0.5), (0, 0.5)], C, n=9)


@piece("fairy", "fairyjarFly")
def _(p):
    rnd = random.Random(4)
    for k in range(13):
        a, r = rnd.random() * 2 * pi, rnd.uniform(0.2, 0.95)
        ball(p, 2 + r * cos(a), 2 + r * sin(a), rnd.uniform(1.4, 3.5), rnd.uniform(0.08, 0.14), nu=8, nv=6)


@piece("fairy", "fairyjarFern")
def _(p):
    p.lathe(2, 2, [(0, 0.52), (1.1, 0.52), (1.0, 0.85), (0, 1.0)], C, n=20)
    for k in range(9):
        a = 2 * pi * k / 9
        leaf(p, (2 + 0.3 * cos(a), 2 + 0.3 * sin(a), 0.9), (cos(a) * 0.5, sin(a) * 0.5, 1), 1.0 + 0.3 * (k % 2), 0.2, 0.35)


# ---- wise old tree

@piece("fairy", "fairytreeBark")
def _(p):
    b = bmesh.new()
    n = 22
    rows = []
    for z, r, cx in ((0, 1.6, 2), (0.5, 1.15, 2), (1.8, 0.95, 1.95), (3.4, 0.95, 2.05), (4.6, 1.15, 2)):
        rows.append([b.verts.new((cx + (r + (0.28 if z < 0.2 else 0.06) * sin(5 * 2 * pi * k / n)) * cos(2 * pi * k / n), 2 + (r + (0.28 if z < 0.2 else 0.06) * sin(5 * 2 * pi * k / n)) * sin(2 * pi * k / n), z)) for k in range(n)])
    for r0, r1 in zip(rows, rows[1:]):
        for k in range(n):
            j = (k + 1) % n
            b.faces.new((r0[k], r0[j], r1[j], r1[k]))
    b.faces.new(rows[-1])
    p._take(b, C)
    for s in (1, -1):
        p.tube([(2, 2 + s * 0.8, 3.3), (2.2, 2 + s * 1.5, 3.7), (2.3, 2 + s * 1.75, 4.5)], 0.2, C, n=8)
        p.puff(2.75, 2 + s * 0.42 - 0.36, 3.42, 3.2, 2 + s * 0.42 + 0.36, 3.62, C, e=0.8, rot=("X", s * -12))
    p.puff(2.8, 1.72, 2.4, 3.5, 2.28, 3.1, C, e=0.85)


@piece("fairy", "fairytreeEye")
def _(p):
    for s in (1, -1):
        ball(p, 2.95, 2 + s * 0.42, 3.2, 0.2, nu=12, nv=8)
    p.puff(2.75, 1.55, 1.85, 3.02, 2.45, 2.15, C, e=0.9)


@piece("fairy", "fairytreeLeaf")
def _(p):
    rnd = random.Random(8)
    for x, y, z, r in ((2, 2, 6.2, 1.5), (2.5, 0.8, 5.5, 1.1), (2.4, 3.3, 5.5, 1.1), (1.2, 1.4, 5.8, 1.1), (1.2, 2.8, 5.9, 1.0), (2.2, 2.1, 7.4, 1.0)):
        ball(p, x, y, z, r, squash=0.82, nu=14, nv=9)
    for k in range(26):
        a, e = rnd.random() * 2 * pi, rnd.uniform(-0.3, 1.2)
        d = Vector((cos(a) * cos(e), sin(a) * cos(e), sin(e)))
        leaf(p, Vector((2, 2, 6.1)) + Vector((d.x * 1.5, d.y * 1.6, d.z * 1.5)), d + Vector((0, 0, 0.2)), 0.7, 0.4, 0.2)


@piece("fairy", "fairytreeMoss")
def _(p):
    p.puff(2.75, 1.45, 2.25, 3.3, 2.55, 2.62, C, e=0.8)  # moustache
    for a, z in ((0.9, 0.7), (2.0, 1.6), (4.0, 1.0), (5.4, 0.6)):
        ball(p, 2 + 1.0 * cos(a), 2 + 1.0 * sin(a), z, 0.4, squash=0.6, nu=10, nv=7)
    ball(p, 2.1, 0.35, 4.6, 0.22)


# ---- snail with a house on its back

@piece("fairy", "fairysnailBody")
def _(p):
    p.puff(0.4, 1.4, 0, 3.6, 2.6, 0.75, C, e=0.7)
    p.tube([(3.0, 2, 0.4), (3.35, 2, 0.9), (3.4, 2, 1.7)], 0.42, C, n=12)
    ball(p, 3.42, 2, 1.95, 0.56)
    for s in (1, -1):
        p.tube([(3.5, 2 + s * 0.25, 2.3), (3.65, 2 + s * 0.45, 3.0)], 0.08, C, n=6)


@piece("fairy", "fairysnailShell")
def _(p):
    p.lathe(0, 0, [(0, -0.7), (0.7, -0.68), (1.25, -0.4), (1.4, 0), (1.25, 0.4), (0.7, 0.68), (0, 0.7)], C, n=32, matrix=along(1.6, 2, 1.95, (0, 1, 0)))


@piece("fairy", "fairysnailSwirl")
def _(p):
    for s in (1, -1):
        pts = []
        for k in range(38):
            t = k / 37
            a = 4.4 * pi * t
            r = 0.12 + 1.08 * t
            off = 0.72 - 0.28 * (r / 1.3) ** 2.6
            pts.append((1.6 + r * cos(a), 2 + s * off, 1.95 + r * sin(a)))
        p.tube(pts, 0.075, C, n=6)


@piece("fairy", "fairysnailWindow")
def _(p):
    for s in (1, -1):
        ball(p, 3.9, 2 + s * 0.22, 2.0, 0.1, nu=8, nv=6)
        ball(p, 3.66, 2 + s * 0.46, 3.08, 0.17, nu=10, nv=7)


# ---- moss and flower rug

@piece("fairy", "fairyrugMoss")
def _(p):
    pts = [(4 + (3.45 + 0.3 * sin(5 * a) + 0.15 * sin(9 * a + 1)) * cos(a), 4 + (3.45 + 0.3 * sin(5 * a) + 0.15 * sin(9 * a + 1)) * sin(a)) for a in [2 * pi * k / 72 for k in range(72)]]
    b = bmesh.new()
    top = [b.verts.new((x, y, 0.1)) for x, y in pts]
    bot = [b.verts.new((x, y, 0)) for x, y in pts]
    mid = b.verts.new((4, 4, 0.1))
    for k in range(72):
        j = (k + 1) % 72
        b.faces.new((top[k], top[j], mid))
        b.faces.new((bot[k], bot[j], top[j], top[k]))
    p._take(b, C)


@piece("fairy", "fairyrugDark")
def _(p):
    rnd = random.Random(2)
    for k in range(12):
        a, r = 2 * pi * k * 0.618, 3.0 * ((k + 0.5) / 12) ** 0.5
        flat_disc(p, 4 + r * cos(a), 4 + r * sin(a), rnd.uniform(0.3, 0.55), 0.05, 0.13, 14)


@piece("fairy", "fairyrugFlower")
def _(p):
    rnd = random.Random(5)
    for k in range(11):
        a, r = 2 * pi * (k + 0.5) * 0.618, 3.05 * ((k + 0.5) / 11) ** 0.5
        x, y, t = 4 + r * cos(a), 4 + r * sin(a), rnd.random()
        for j in range(5):
            q = t + 2 * pi * j / 5
            flat_disc(p, x + 0.17 * cos(q), y + 0.17 * sin(q), 0.13, 0.05, 0.16, 10)


@piece("fairy", "fairyrugDot")
def _(p):
    for k in range(11):
        a, r = 2 * pi * (k + 0.5) * 0.618, 3.05 * ((k + 0.5) / 11) ** 0.5
        flat_disc(p, 4 + r * cos(a), 4 + r * sin(a), 0.1, 0.05, 0.19, 10)


# ---- swing hung from a branch

@piece("fairy", "fairyswingWood")
def _(p):
    for y, lean in ((0.6, 0.2), (7.4, -0.2)):
        p.tube([(2.0, y, 0), (1.95, y + lean * 0.5, 3.5), (2.0, y + lean, 7.4)], 0.32, C, n=10)
        p.tube([(2.0, y, 1.4), (3.0, y, 0)], 0.2, C, n=8)
        p.tube([(2.0, y, 1.4), (1.0, y, 0)], 0.2, C, n=8)
    p.tube([(2.0, 0.2, 7.3), (2.05, 2.5, 7.6), (1.95, 5.5, 7.6), (2.0, 7.8, 7.3)], 0.3, C, n=10)
    p.box(1.1, 1.9, 1.95, 3.1, 6.1, 2.2, C, bevel=0.08)


@piece("fairy", "fairyswingVine")
def _(p):
    for y in (2.15, 5.85):
        pts = [(2.05 + 0.08 * sin(k * 1.2), y, 2.1 + 5.3 * k / 12) for k in range(13)]
        p.tube(pts, 0.1, C, n=7)
    rnd = random.Random(6)
    for y in (2.15, 5.85):
        for k in range(15):
            a = rnd.random() * 2 * pi
            leaf(p, (2.05, y, 2.5 + 0.33 * k), (cos(a), sin(a), 0.3), 0.5, 0.28, 0.3)
    for k in range(20):
        a = rnd.random() * 2 * pi
        leaf(p, (2, 0.6 + 6.8 * k / 19, 7.75), (cos(a), sin(a), 0.2), 0.65, 0.36, 0.4)


@piece("fairy", "fairyswingFlower")
def _(p):
    rnd = random.Random(9)
    for k in range(16):
        y, z = (rnd.choice((2.15, 5.85)), rnd.uniform(2.8, 7.2)) if k % 2 else (rnd.uniform(0.7, 7.3), 7.9)
        x = 2.05 + rnd.uniform(0.1, 0.28)
        for j in range(5):
            q = 2 * pi * j / 5
            ball(p, x, y + 0.14 * cos(q), z + 0.14 * sin(q), 0.1, nu=7, nv=5)


@piece("fairy", "fairyswingPillow")
def _(p):
    cushion(p, 1.15, 2.2, 2.15, 3.05, 5.8, 2.6, soft=0.4)


# ========================================================== CREATOR STUDIO
# A room to make videos and music in: dark cases, coloured light.

def hexagon(p, x0, x1, y, z, r, bevel=0.0):
    pts = [(y + r * cos(pi / 6 + pi * k / 3), z + r * sin(pi / 6 + pi * k / 3)) for k in range(6)]
    slab(p, pts, x0, x1)


# ---- streamer desk

@piece("studio", "studiodeskBody")
def _(p):
    p.box(0.3, 0.2, 2.75, 3.7, 7.8, 3.05, C, bevel=0.08)
    for y in (0.5, 7.5):
        p.box(0.5, y - 0.15, 0, 3.4, y + 0.15, 2.75, C, bevel=0.06)
        p.box(0.4, y - 0.2, 0, 3.6, y + 0.2, 0.2, C, bevel=0.05)
    for y, z in ((2.35, 4.75), (5.65, 4.75)):  # screens
        p.box(0.95, y - 1.55, z - 0.95, 1.2, y + 1.55, z + 0.95, C, bevel=0.06)
        p.box(0.75, y - 0.12, 3.05, 0.95, y + 0.12, z, C, bevel=0.04)
        p.box(0.6, y - 0.6, 3.03, 1.5, y + 0.6, 3.13, C, bevel=0.03)
    p.box(0.7, 6.2, 0.05, 3.2, 7.2, 2.5, C, bevel=0.08)  # the computer


@piece("studio", "studiodeskScreen")
def _(p):
    for y in (2.35, 5.65):
        p.box(1.19, y - 1.42, 3.92, 1.23, y + 1.42, 5.58, C, bevel=0.01)


@piece("studio", "studiodeskPicture")
def _(p):
    # a level of a little platform game, and a timeline
    for k, h in enumerate((0.25, 0.25, 0.5, 0.75, 0.5, 0.25, 0.25, 0.6)):
        p.box(1.22, 1.0 + k * 0.335, 3.95, 1.26, 1.0 + k * 0.335 + 0.335, 3.95 + h, C, bevel=0)
    for j, row in enumerate(((0.1, 1.2), (0.5, 0.9), (0.0, 0.7), (1.0, 1.4))):
        p.box(1.22, 4.4 + row[0], 4.15 + j * 0.32, 1.26, 4.4 + row[0] + row[1], 4.37 + j * 0.32, C, bevel=0)


@piece("studio", "studiodeskGlow")
def _(p):
    p.box(3.68, 0.35, 2.83, 3.76, 7.65, 2.97, C, bevel=0.02)
    p.box(3.18, 6.35, 0.3, 3.25, 6.45, 2.3, C, bevel=0.01)
    p.box(3.18, 6.95, 0.3, 3.25, 7.05, 2.3, C, bevel=0.01)
    for z in (0.75, 1.55):
        p.lathe(0, 0, [(0.2, 0), (0.28, 0), (0.28, 0.06), (0.2, 0.06), (0.2, 0)], C, n=18, matrix=along(3.19, 6.7, z, (1, 0, 0)))


@piece("studio", "studiodeskKeys")
def _(p):
    p.box(2.2, 2.9, 3.03, 3.1, 5.1, 3.17, C, bevel=0.04)
    p.puff(2.3, 5.5, 3.02, 2.95, 5.95, 3.3, C, e=0.8)
    for i in range(3):
        for k in range(9):
            p.box(2.3 + i * 0.25, 3.0 + k * 0.225, 3.16, 2.49 + i * 0.25, 3.18 + k * 0.225, 3.23, C, bevel=0.02)


# ---- streamer chair

@piece("studio", "studiochairShell")
def _(p):
    p.box(0.9, 0.75, 1.9, 3.35, 3.25, 2.4, C, bevel=0.2)
    p.puff(0.55, 0.85, 2.3, 1.15, 3.15, 6.1, C, e=0.4, rot=("Y", -6))
    for s in (1, -1):
        p.puff(0.6, 2 + s * 1.15 - 0.28, 4.4, 1.5, 2 + s * 1.15 + 0.28, 5.6, C, e=0.6)
        p.puff(0.75, 2 + s * 1.2 - 0.28, 2.4, 3.2, 2 + s * 1.2 + 0.28, 2.9, C, e=0.6)
        p.box(1.5, 2 + s * 1.4 - 0.16, 3.4, 2.9, 2 + s * 1.4 + 0.16, 3.6, C, bevel=0.08)
        p.box(1.9, 2 + s * 1.4 - 0.1, 2.2, 2.15, 2 + s * 1.4 + 0.1, 3.45, C, bevel=0.04)


@piece("studio", "studiochairColour")
def _(p):
    p.puff(1.2, 1.15, 2.2, 3.3, 2.85, 2.72, C, e=0.45)
    p.puff(0.85, 1.35, 2.6, 1.35, 2.65, 4.4, C, e=0.45, rot=("Y", -6))
    p.puff(0.8, 1.35, 5.1, 1.35, 2.65, 5.8, C, e=0.6)


@piece("studio", "studiochairBase")
def _(p):
    p.lathe(2, 2, [(0, 0.5), (0.2, 0.5), (0.2, 1.95), (0, 1.95)], C, n=12)
    for k in range(5):
        a = 2 * pi * k / 5
        p.tube([(2, 2, 0.6), (2 + 1.4 * cos(a), 2 + 1.4 * sin(a), 0.38)], 0.14, C, n=7)
        ball(p, 2 + 1.42 * cos(a), 2 + 1.42 * sin(a), 0.2, 0.2, nu=10, nv=7)


# ---- sofa with a strip of light underneath

@piece("studio", "studiosofaBody")
def _(p):
    p.box(0.3, 0.2, 0.55, 3.7, 7.8, 1.4, C, bevel=0.15)
    p.box(0.25, 0.2, 1.2, 1.0, 7.8, 3.9, C, bevel=0.22)
    for y in (0.2, 7.2):
        p.box(0.4, y, 1.2, 3.65, y + 0.6, 2.85, C, bevel=0.2)
    p.box(0.7, 0.6, 0, 3.2, 7.4, 0.4, C, bevel=0.05)


@piece("studio", "studiosofaCushion")
def _(p):
    for k in range(2):
        cushion(p, 0.9, 0.85 + k * 3.17, 1.35, 3.75, 3.98 + k * 3.17, 2.15, soft=0.35)
        p.puff(0.85, 0.95 + k * 3.17, 2.1, 1.5, 3.9 + k * 3.17, 3.95, C, e=0.4)


@piece("studio", "studiosofaGlow")
def _(p):
    p.box(0.4, 0.3, 0.4, 3.62, 7.7, 0.54, C, bevel=0.03)


@piece("studio", "studiosofaPillow")
def _(p):
    p.puff(1.45, 0.95, 2.1, 1.95, 2.35, 3.4, C, e=0.5, rot=("Y", -14))
    p.puff(1.45, 5.7, 2.1, 1.95, 7.05, 3.4, C, e=0.5, rot=("Y", -14))


# ---- mixing desk

@piece("studio", "studiomixBody")
def _(p):
    for y in (0.3, 7.4):  # wooden cheeks
        slab(p, [(y, 0), (y + 0.3, 0), (y + 0.3, 3.1), (y, 3.1)], 0.7, 3.4)
        p.box(0.6, y, 2.9, 1.2, y + 0.3, 4.1, C, bevel=0.06)


@piece("studio", "studiomixTop")
def _(p):
    p.box(0.8, 0.6, 2.75, 3.5, 7.4, 3.1, C, bevel=0.06, rot=("Y", 8))
    p.box(0.65, 0.6, 2.9, 1.0, 7.4, 4.0, C, bevel=0.06, rot=("Y", -12))
    p.box(1.0, 0.6, 0.6, 1.2, 7.4, 2.9, C, bevel=0.04)


def mix_z(x):
    return 3.11 + (2.15 - x) * 0.14


@piece("studio", "studiomixKnob")
def _(p):
    for k in range(14):
        y = 0.95 + k * 0.47
        for x in (1.35, 1.75):
            p.lathe(x, y, [(0, mix_z(x)), (0.11, mix_z(x)), (0.09, mix_z(x) + 0.14), (0, mix_z(x) + 0.14)], C, n=8)
        x = 2.35 + 0.5 * (0.5 + 0.5 * sin(k * 1.9))
        p.box(x - 0.14, y - 0.1, mix_z(x), x + 0.14, y + 0.1, mix_z(x) + 0.16, C, bevel=0.03)


@piece("studio", "studiomixLine")
def _(p):
    for k in range(14):
        y = 0.95 + k * 0.47
        p.box(2.15, y - 0.025, 3.0, 3.1, y + 0.025, 3.12, C, bevel=0, rot=("Y", 8))


@piece("studio", "studiomixGlow")
def _(p):
    for k in range(14):  # level meters
        y = 0.95 + k * 0.47
        h = 0.2 + 0.45 * abs(sin(k * 1.3 + 0.6))
        p.box(0.98, y - 0.12, 3.2, 1.08, y + 0.12, 3.2 + h, C, bevel=0, rot=("Y", -12))


# ---- microphone

@piece("studio", "studiomicStand")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.15, 0), (1.15, 0.16), (0.9, 0.28), (0.2, 0.32), (0, 0.32)], C, n=26)
    p.tube([(2, 2, 0.3), (2, 2, 4.6)], 0.1, C, n=8)
    p.tube([(1.3, 2, 4.2), (2, 2, 4.6), (3.0, 2, 5.15)], 0.09, C, n=8)
    p.lathe(0, 0, [(0.5, -0.05), (0.58, -0.05), (0.58, 0.05), (0.5, 0.05), (0.5, -0.05)], C, n=24, matrix=along(3.75, 2, 4.4, (1, 0, 0)))
    p.tube([(3.0, 2.0, 5.1), (3.4, 2.4, 4.9), (3.75, 2.52, 4.65)], 0.05, C, n=6)


@piece("studio", "studiomicBody")
def _(p):
    p.lathe(3.0, 2, [(0, 3.4), (0.36, 3.4), (0.42, 3.5), (0.42, 4.2), (0, 4.2)], C, n=20)
    p.tube([(3.0, 2, 4.9), (3.0, 2, 5.15)], 0.16, C, n=8)


@piece("studio", "studiomicGrill")
def _(p):
    p.lathe(3.0, 2, [(0, 4.2), (0.4, 4.2), (0.42, 4.6), (0.34, 4.88), (0, 5.0)], C, n=20)


@piece("studio", "studiomicFilter")
def _(p):
    p.lathe(0, 0, [(0, -0.03), (0.52, -0.03), (0.52, 0.03), (0, 0.03)], C, n=24, matrix=along(3.75, 2, 4.4, (1, 0, 0)))


# ---- tower speaker

@piece("studio", "studiospeakBox")
def _(p):
    p.box(0.7, 0.8, 0.3, 3.2, 3.2, 6.6, C, bevel=0.16)
    p.box(0.5, 0.6, 0, 3.4, 3.4, 0.3, C, bevel=0.08)


@piece("studio", "studiospeakCone")
def _(p):
    for z, r in ((1.7, 0.9), (3.75, 0.9), (5.55, 0.5)):
        p.lathe(0, 0, [(0, 0.02), (r * 0.3, 0.02), (r * 0.86, 0.12), (0, 0.06)], C, n=26, matrix=along(3.2, 2, z, (1, 0, 0)))


@piece("studio", "studiospeakRing")
def _(p):
    for z, r in ((1.7, 0.9), (3.75, 0.9), (5.55, 0.5)):
        p.lathe(0, 0, [(r * 0.84, 0), (r, 0), (r, 0.16), (r * 0.84, 0.16), (r * 0.84, 0)], C, n=28, matrix=along(3.18, 2, z, (1, 0, 0)))


@piece("studio", "studiospeakCap")
def _(p):
    for z, r in ((1.7, 0.9), (3.75, 0.9), (5.55, 0.5)):
        ball(p, 3.24, 2, z, r * 0.32)


# ---- foam sound panels

@piece("studio", "studiopanelFrame")
def _(p):
    p.box(0.6, 0.2, 0.25, 0.95, 7.8, 7.2, C, bevel=0.06)
    for y in (0.9, 7.1):
        p.box(0.1, y - 0.2, 0, 2.2, y + 0.2, 0.25, C, bevel=0.05)


def foam(p, odd):
    s = 1.7
    for i in range(4):
        for j in range(4):
            if (i + j) % 2 != odd:
                continue
            y, z = 0.6 + i * s, 0.4 + j * s
            for k in range(4):
                b = bmesh.new()
                w = s * 0.94 / 4
                q = k * w
                if odd:
                    v = [(0.95, y, z + q), (0.95, y, z + q + w), (1.35, y, z + q + w / 2), (0.95, y + s * 0.94, z + q), (0.95, y + s * 0.94, z + q + w), (1.35, y + s * 0.94, z + q + w / 2)]
                else:
                    v = [(0.95, y + q, z), (0.95, y + q + w, z), (1.35, y + q + w / 2, z), (0.95, y + q, z + s * 0.94), (0.95, y + q + w, z + s * 0.94), (1.35, y + q + w / 2, z + s * 0.94)]
                vs = [b.verts.new(c) for c in v]
                for f in ((0, 2, 5, 3), (2, 1, 4, 5), (0, 1, 2), (3, 5, 4), (0, 3, 4, 1)):
                    b.faces.new([vs[c] for c in f])
                bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
                p._take(b, C)
                for f in list(p.bm.faces)[-5:]:
                    f.smooth = False


@piece("studio", "studiopanelA")
def _(p):
    foam(p, 0)


@piece("studio", "studiopanelB")
def _(p):
    foam(p, 1)


# ---- ring light with a phone in it

@piece("studio", "studioringStand")
def _(p):
    p.tube([(2, 2, 1.2), (2, 2, 4.6)], 0.11, C, n=8)
    for k in range(3):
        a = 2 * pi * k / 3 + pi
        p.tube([(2, 2, 1.7), (2 + 1.35 * cos(a), 2 + 1.35 * sin(a), 0.05)], 0.1, C, n=7)
    p.lathe(0, 0, [(1.1, -0.16), (1.72, -0.16), (1.72, 0.05), (1.1, 0.05), (1.1, -0.16)], C, n=40, matrix=along(2, 2, 5.9, (1, 0, 0)))
    p.box(1.95, 1.65, 5.25, 2.1, 2.35, 6.55, C, bevel=0.06)
    p.tube([(2, 2, 4.5), (2, 2, 5.3)], 0.07, C, n=6)


@piece("studio", "studioringGlow")
def _(p):
    p.lathe(0, 0, [(1.18, 0.04), (1.64, 0.04), (1.6, 0.16), (1.22, 0.16), (1.18, 0.04)], C, n=40, matrix=along(2, 2, 5.9, (1, 0, 0)))


@piece("studio", "studioringScreen")
def _(p):
    p.box(2.09, 1.71, 5.35, 2.13, 2.29, 6.45, C, bevel=0.01)


# ---- film camera

@piece("studio", "studiocamBody")
def _(p):
    p.box(0.9, 1.45, 4.4, 2.7, 2.55, 5.7, C, bevel=0.12)
    for x in (1.2, 2.3):  # film reels
        p.lathe(0, 0, [(0, -0.16), (0.62, -0.16), (0.62, 0.16), (0, 0.16)], C, n=24, matrix=along(x, 2, 6.25, (0, 1, 0)))
    p.lathe(0, 0, [(0, 0), (0.4, 0), (0.4, 0.45), (0.55, 0.7), (0.55, 0.85), (0.35, 0.85), (0, 0.7)], C, n=20, matrix=along(2.65, 2, 5.05, (1, 0, 0)))


@piece("studio", "studiocamLegs")
def _(p):
    p.lathe(2, 2, [(0, 3.9), (0.35, 3.9), (0.35, 4.4), (0, 4.4)], C, n=14)
    for k in range(3):
        a = 2 * pi * k / 3
        p.tube([(2 + 0.2 * cos(a), 2 + 0.2 * sin(a), 4.1), (2 + 1.45 * cos(a), 2 + 1.45 * sin(a), 0.05)], 0.12, C, n=7)
        ball(p, 2 + 1.45 * cos(a), 2 + 1.45 * sin(a), 0.14, 0.16, nu=8, nv=6)


@piece("studio", "studiocamHole")
def _(p):
    for x in (1.2, 2.3):
        for s in (1, -1):
            for k in range(5):
                a = 2 * pi * k / 5
                p.lathe(0, 0, [(0, 0), (0.14, 0), (0.14, 0.05), (0, 0.05)], C, n=10, matrix=along(x + 0.34 * cos(a), 2 + s * 0.14, 6.25 + 0.34 * sin(a), (0, s, 0)))
    p.lathe(0, 0, [(0, 0), (0.34, 0), (0.2, 0.1), (0, 0.13)], C, n=18, matrix=along(3.42, 2, 5.05, (1, 0, 0)))


@piece("studio", "studiocamLight")
def _(p):
    ball(p, 2.72, 2.35, 5.5, 0.11, nu=10, nv=7)


# ---- on air sign

def letters(p, text, y, z, size, x0, x1):
    """Block letters, read by somebody who looks along -X."""
    font = {"O": "111101101101111", "N": "1001 1101 1011 1001 1001", "A": "010101111101101", "I": "1 1 1 1 1", "R": "110101110101101"}
    for ch in text:
        g = font.get(ch)
        if not g:
            y -= size * 2
            continue
        rows = g.split() if " " in g else [g[i:i + 3] for i in range(0, 15, 3)]
        for r, row in enumerate(rows):
            for c, on in enumerate(row):
                if on == "1":
                    p.box(x0, y - (c + 1) * size, z - (r + 1) * size, x1, y - c * size + 0.002, z - r * size + 0.002, C, bevel=0)
        y -= (len(rows[0]) + 1) * size


@piece("studio", "studiosignBox")
def _(p):
    p.box(1.5, 0.15, 4.2, 2.3, 3.85, 5.9, C, bevel=0.14)
    p.tube([(1.9, 2, 0.2), (1.9, 2, 4.3)], 0.14, C, n=8)
    p.lathe(1.9, 2, [(0, 0), (1.1, 0), (1.05, 0.2), (0, 0.28)], C, n=24)


@piece("studio", "studiosignGlow")
def _(p):
    # seven letter-widths: O N (gap) A I R
    letters(p, "ON AIR", 3.45, 5.44, 0.153, 2.3, 2.42)


@piece("studio", "studiosignRim")
def _(p):
    for z in (4.36, 5.68):
        p.box(2.28, 0.3, z, 2.38, 3.7, z + 0.08, C, bevel=0.02)


# ---- hexagon light wall

HEXES = [(1.4, 1.5), (3.15, 1.5), (4.9, 1.5), (6.65, 1.5), (2.27, 3.02), (4.02, 3.02), (5.77, 3.02), (1.4, 4.54), (3.15, 4.54), (4.9, 4.54), (6.65, 4.54), (2.27, 6.06), (5.77, 6.06)]


@piece("studio", "studiohexFrame")
def _(p):
    for y, z in HEXES:
        hexagon(p, 0.8, 1.25, y, z, 1.0)
    for y in (1.4, 6.65):
        p.box(0.3, y - 0.3, 0, 2.2, y + 0.3, 0.3, C, bevel=0.06)
        p.box(0.6, y - 0.15, 0.2, 0.85, y + 0.15, 4.4, C, bevel=0.03)


def hexlights(p, which):
    for k, (y, z) in enumerate(HEXES):
        if k % 3 == which:
            hexagon(p, 1.2, 1.36, y, z, 0.82)


@piece("studio", "studiohexA")
def _(p):
    hexlights(p, 0)


@piece("studio", "studiohexB")
def _(p):
    hexlights(p, 1)


@piece("studio", "studiohexC")
def _(p):
    hexlights(p, 2)


# ---- synth

@piece("studio", "studiosynthBody")
def _(p):
    p.box(1.0, 0.4, 2.9, 3.4, 7.6, 3.4, C, bevel=0.1)
    p.box(1.0, 0.4, 3.35, 1.9, 7.6, 3.7, C, bevel=0.08)
    for y0, y1 in ((1.2, 6.8), (6.8, 1.2)):
        p.tube([(2.2, y0, 0.05), (2.2, y1, 2.9)], 0.12, C, n=7)
    for y in (1.2, 6.8):
        p.tube([(1.0, y, 0.1), (3.4, y, 0.1)], 0.12, C, n=7)


@piece("studio", "studiosynthWhite")
def _(p):
    for k in range(21):
        y = 0.65 + k * 0.322
        p.box(2.0, y, 3.38, 3.42, y + 0.295, 3.52, C, bevel=0.02)


@piece("studio", "studiosynthBlack")
def _(p):
    for k in range(20):
        if k % 7 in (2, 6):
            continue
        y = 0.65 + (k + 1) * 0.322
        p.box(2.0, y - 0.1, 3.5, 2.85, y + 0.08, 3.64, C, bevel=0.02)


@piece("studio", "studiosynthKnob")
def _(p):
    for k in range(9):
        p.lathe(1.45, 0.9 + k * 0.42, [(0, 3.69), (0.13, 3.69), (0.1, 3.85), (0, 3.85)], C, n=10)


@piece("studio", "studiosynthGlow")
def _(p):
    p.box(1.2, 5.0, 3.69, 1.75, 7.2, 3.74, C, bevel=0.01)


# ---- shelf of records and prizes

@piece("studio", "studioshelfBody")
def _(p):
    for y in (0.2, 3.9, 7.6):
        p.box(0.2, y - 0.1 if y > 1 else y, 0, 2.3, y + 0.2, 6.6, C, bevel=0.04)
    for z in (0.15, 2.2, 4.3, 6.45):
        p.box(0.2, 0.2, z, 2.3, 7.8, z + 0.18, C, bevel=0.04)
    p.box(0.2, 0.3, 0.2, 0.32, 7.7, 6.5, C, bevel=0.01)


def record_rows(p, odd):
    rnd = random.Random(12)
    for y0, z in ((0.5, 0.33), (4.2, 0.33), (0.5, 2.38)):
        y = y0
        k = 0
        while y < y0 + 3.15:
            w = rnd.uniform(0.12, 0.24)
            if k % 3 == odd:
                p.box(0.4, y, z, 2.15, y + w - 0.015, z + 1.68, C, bevel=0.015)
            y += w
            k += 1


@piece("studio", "studioshelfRecA")
def _(p):
    record_rows(p, 0)


@piece("studio", "studioshelfRecB")
def _(p):
    record_rows(p, 1)


@piece("studio", "studioshelfRecC")
def _(p):
    record_rows(p, 2)


@piece("studio", "studioshelfGold")
def _(p):
    # a star plaque, a star, a cup and a golden record
    p.box(0.9, 4.5, 2.4, 1.2, 6.1, 3.85, C, bevel=0.12)
    slab(p, star(1.6, 5.5, 0.75, 0.5, 5, pi / 2), 1.0, 1.25)
    p.lathe(1.2, 1.6, [(0, 4.48), (0.45, 4.48), (0.4, 4.68), (0, 4.7)], C, n=14)
    p.lathe(1.2, 3.1, [(0, 4.48), (0.35, 4.48), (0.1, 4.75), (0.12, 5.0), (0.45, 5.3), (0.5, 5.95), (0.42, 5.95), (0, 5.4)], C, n=18)
    p.lathe(0, 0, [(0, 0), (0.75, 0), (0.75, 0.08), (0, 0.08)], C, n=28, matrix=along(0.75, 5.7, 5.3, (1, 0, 0.12)))


@piece("studio", "studioshelfMark")
def _(p):
    slab(p, star(5.3, 3.12, 0.52, 0.45, 5, pi / 2), 1.18, 1.25)
    p.lathe(0, 0, [(0, 0), (0.25, 0), (0.25, 0.1), (0, 0.1)], C, n=18, matrix=along(0.77, 5.7, 5.3, (1, 0, 0.12)))
    p.box(0.9, 6.7, 4.48, 1.9, 7.3, 5.5, C, bevel=0.08)


# ---- flight case table

@piece("studio", "studiocaseBody")
def _(p):
    p.box(0.45, 0.45, 0.5, 3.55, 3.55, 2.3, C, bevel=0.05)


@piece("studio", "studiocaseMetal")
def _(p):
    for a in (0.4, 3.45):
        for b in (0.4, 3.45):
            p.box(a, b, 0.45, a + 0.15, b + 0.15, 2.35, C, bevel=0.03)
    for z in (0.45, 1.55, 2.22):
        for a in (0.4, 3.48):
            p.box(a, 0.4, z, a + 0.12, 3.6, z + 0.12, C, bevel=0.03)
            p.box(0.4, a, z, 3.6, a + 0.12, z + 0.12, C, bevel=0.03)
    for a in (0.5, 3.5):
        for b in (0.5, 3.5):
            for z in (0.52, 2.3):
                ball(p, a, b, z, 0.2, nu=10, nv=7)
    for y in (1.2, 2.8):
        p.box(3.52, y - 0.2, 1.35, 3.66, y + 0.2, 1.8, C, bevel=0.04)


@piece("studio", "studiocaseWheel")
def _(p):
    for a in (0.85, 3.15):
        for b in (0.85, 3.15):
            p.lathe(0, 0, [(0, -0.12), (0.25, -0.12), (0.25, 0.12), (0, 0.12)], C, n=14, matrix=along(a, b, 0.25, (0, 1, 0)))
    # headphones left on top
    flat_tube(p, [(2, 2 + 0.75 * cos(a), 2.45 + 0.95 * sin(a)) for a in [pi * k / 14 for k in range(15)]], 0.09, n=8)


@piece("studio", "studiocaseEar")
def _(p):
    for s in (1, -1):
        p.lathe(0, 0, [(0, -0.16), (0.38, -0.16), (0.42, 0), (0.38, 0.16), (0, 0.16)], C, n=16, matrix=along(2, 2 + s * 0.72, 2.72, (0, 1, 0)))
    p.box(2.7, 0.9, 2.3, 3.2, 1.9, 2.4, C, bevel=0.03)  # a sticker and a notebook


# ---- sound wave rug

@piece("studio", "studiorugBase")
def _(p):
    p.box(0.3, 0.3, 0, 7.7, 7.7, 0.1, C, bevel=0.05)


def wave_bars(p, odd):
    for k in range(15):
        if k % 2 != odd:
            continue
        h = 0.5 + 2.5 * abs(sin(k * 0.9 + 0.5)) * (1 - abs(k - 7) / 11)
        p.box(4 - h, 0.85 + k * 0.43, 0.05, 4 + h, 0.85 + k * 0.43 + 0.28, 0.14, C, bevel=0.03)


@piece("studio", "studiorugA")
def _(p):
    wave_bars(p, 0)


@piece("studio", "studiorugB")
def _(p):
    wave_bars(p, 1)


# ============================================================ WINTER LODGE
# Log walls, wool and snow: the mountain at the end of the ski run.

def log(p, a, b, r, n=12):
    p.tube([a, b], r, C, n=n)


def log_end(p, at, d, r):
    p.lathe(0, 0, [(0, 0), (r * 0.82, 0), (r * 0.82, 0.04), (0, 0.04)], C, n=14, matrix=along(*at, d))


# ---- log sofa with a plaid blanket

@piece("lodge", "lodgesofaLog")
def _(p):
    for y in (0.45, 7.55):
        log(p, (3.4, y, 0), (3.4, y, 2.75), 0.3)
        log(p, (0.6, y, 0), (0.6, y, 4.3), 0.3)
        log(p, (0.3, y, 2.7), (3.8, y, 2.7), 0.28)
    for z in (0.95,):
        log(p, (3.4, 0.3, z), (3.4, 7.7, z), 0.28)
        log(p, (0.6, 0.3, z), (0.6, 7.7, z), 0.28)
    for z in (2.1, 2.9, 3.7):
        log(p, (0.6, 0.3, z), (0.6, 7.7, z), 0.26)


@piece("lodge", "lodgesofaEnd")
def _(p):
    for y in (0.45, 7.55):
        log_end(p, (3.8, y, 2.7), (1, 0, 0), 0.28)
        log_end(p, (0.6, y, 4.3), (0, 0, 1), 0.3)


@piece("lodge", "lodgesofaCushion")
def _(p):
    for k in range(2):
        cushion(p, 0.75, 0.75 + k * 3.27, 1.1, 3.75, 3.97 + k * 3.27, 2.1, soft=0.4)
        p.puff(0.8, 0.85 + k * 3.27, 2.0, 1.45, 3.9 + k * 3.27, 4.2, C, e=0.45)


@piece("lodge", "lodgesofaPlaid")
def _(p):
    # a blanket over the corner
    p.box(0.75, 5.3, 4.1, 1.55, 7.1, 4.3, C, bevel=0.08)
    p.box(1.42, 5.3, 2.1, 1.6, 7.1, 4.25, C, bevel=0.06)
    p.box(1.5, 5.3, 2.05, 3.85, 7.1, 2.22, C, bevel=0.06)
    p.box(3.72, 5.3, 1.1, 3.88, 7.1, 2.2, C, bevel=0.05)


@piece("lodge", "lodgesofaStripe")
def _(p):
    for y in (5.55, 6.1, 6.65):
        p.box(1.5, y, 2.1, 3.9, y + 0.14, 2.25, C, bevel=0.02)
        p.box(3.8, y, 1.1, 3.91, y + 0.14, 2.24, C, bevel=0.02)
        p.box(1.45, y, 2.1, 1.63, y + 0.14, 4.33, C, bevel=0.02)
    for x in (2.1, 2.75, 3.4):
        p.box(x, 5.28, 2.1, x + 0.14, 7.12, 2.25, C, bevel=0.02)
    for z in (2.7, 3.3, 3.9):
        p.box(1.45, 5.28, z, 1.63, 7.12, z + 0.14, C, bevel=0.02)


# ---- sheepskin armchair

@piece("lodge", "lodgechairWood")
def _(p):
    for y in (0.7, 3.3):
        p.tube([(3.3, y, 0), (3.1, y, 2.6), (1.0, y, 2.9)], 0.2, C, n=8)
        p.tube([(0.5, y, 0), (1.0, y, 2.2), (0.6, y, 5.2)], 0.2, C, n=8)
    for z, x in ((1.25, 3.2), (1.25, 0.8), (5.0, 0.62)):
        p.tube([(x, 0.7, z), (x, 3.3, z)], 0.16, C, n=8)


@piece("lodge", "lodgechairFleece")
def _(p):
    rnd = random.Random(4)
    p.puff(0.9, 0.9, 1.3, 3.4, 3.1, 2.2, C, e=0.55)
    p.puff(0.65, 0.85, 1.9, 1.35, 3.15, 5.0, C, e=0.5, rot=("Y", -5))
    for k in range(26):  # curls of wool
        if k < 13:
            c = (rnd.uniform(1.5, 3.2), rnd.uniform(1.1, 2.9), 2.12)
        else:
            c = (1.3 - 0.05 * (k % 3), rnd.uniform(1.05, 2.95), rnd.uniform(2.6, 4.8))
        ball(p, *c, rnd.uniform(0.25, 0.36), squash=0.7, nu=9, nv=6)


@piece("lodge", "lodgechairPillow")
def _(p):
    p.puff(1.35, 1.35, 2.2, 1.85, 2.65, 3.4, C, e=0.5, rot=("Y", -10))


# ---- log stool

@piece("lodge", "lodgestoolBark")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.35, 0), (1.25, 0.3), (1.2, 1.5), (1.28, 1.85), (0, 1.85)], C, n=18)


@piece("lodge", "lodgestoolWood")
def _(p):
    p.lathe(2, 2, [(0, 1.84), (1.2, 1.84), (1.2, 1.9), (0, 1.9)], C, n=18)


@piece("lodge", "lodgestoolWool")
def _(p):
    p.puff(0.75, 0.75, 1.85, 3.25, 3.25, 2.45, C, e=0.7)
    for k in range(14):
        a = 2 * pi * k / 14
        ball(p, 2 + 1.2 * cos(a), 2 + 1.2 * sin(a), 2.05, 0.26, nu=9, nv=6)


# ---- sled table

@piece("lodge", "lodgesledWood")
def _(p):
    for k in range(5):
        p.box(0.75 + k * 0.52, 0.5, 1.75, 1.2 + k * 0.52, 7.2, 1.95, C, bevel=0.05)


@piece("lodge", "lodgesledRun")
def _(p):
    for x in (1.0, 3.0):
        p.tube([(x, 0.3, 0.15), (x, 5.9, 0.15), (x, 7.0, 0.45), (x, 7.6, 1.2), (x, 7.4, 1.85)], 0.13, C, n=8)
        for y in (1.3, 3.7, 5.9):
            p.tube([(x, y, 0.15), (x, y, 1.8)], 0.1, C, n=7)
    p.tube([(1.0, 7.4, 1.85), (3.0, 7.4, 1.85)], 0.13, C, n=8)


@piece("lodge", "lodgesledMug")
def _(p):
    for x, y in ((1.5, 2.2), (2.5, 3.0)):
        p.lathe(x, y, [(0, 1.95), (0.3, 1.95), (0.32, 2.6), (0.25, 2.6), (0, 2.45)], C, n=16)
        flat = [(x, y + 0.3 + 0.18 * sin(pi * k / 8), 2.08 + 0.4 * k / 8) for k in range(9)]
        p.tube(flat, 0.05, C, n=6)


@piece("lodge", "lodgesledWhite")
def _(p):
    for x, y in ((1.5, 2.2), (2.5, 3.0)):
        for dx, dy in ((0.08, 0.05), (-0.1, 0.06), (0.0, -0.1)):
            p.box(x + dx - 0.08, y + dy - 0.08, 2.5, x + dx + 0.08, y + dy + 0.08, 2.66, C, bevel=0.03)
    p.lathe(2.0, 5.3, [(0, 1.95), (0.75, 1.95), (0.8, 2.05), (0, 2.02)], C, n=22)


@piece("lodge", "lodgesledCookie")
def _(p):
    for k in range(5):
        a = 2 * pi * k / 5
        flat_star(p, 2.0 + 0.4 * cos(a), 5.3 + 0.4 * sin(a), 2.04, 2.16, 0.26, 0.6, 5, a)


# ---- stone hearth

@piece("lodge", "lodgefireStone")
def _(p):
    rnd = random.Random(21)
    p.box(0.1, 0.5, 0.3, 1.6, 1.9, 4.2, C, bevel=0.05)
    p.box(0.1, 6.1, 0.3, 1.6, 7.5, 4.2, C, bevel=0.05)
    p.box(0.1, 0.5, 3.3, 1.6, 7.5, 4.6, C, bevel=0.05)
    p.box(0.1, 1.6, 4.9, 1.4, 6.4, 8.4, C, bevel=0.1)


@piece("lodge", "lodgefireRock")
def _(p):
    rnd = random.Random(22)
    def rows(y0, y1, z0, z1, x):
        z = z0
        while z < z1 - 0.2:
            h = min(rnd.uniform(0.45, 0.65), z1 - z)
            y = y0
            while y < y1 - 0.15:
                w = min(rnd.uniform(0.6, 1.1), y1 - y)
                p.box(x - 0.1, y + 0.03, z + 0.03, x + rnd.uniform(0.1, 0.22), y + w - 0.03, z + h - 0.03, C, bevel=0.1)
                y += w
            z += h
    rows(0.5, 1.9, 0.3, 3.4, 1.6)
    rows(6.1, 7.5, 0.3, 3.4, 1.6)
    rows(0.5, 7.5, 3.35, 4.5, 1.6)
    rows(1.6, 6.4, 5.0, 8.3, 1.4)


@piece("lodge", "lodgefireWood")
def _(p):
    p.box(0.05, 0.2, 4.55, 2.3, 7.8, 4.95, C, bevel=0.08)
    p.box(0.05, 0.3, 0, 3.3, 7.7, 0.32, C, bevel=0.08)
    for y0, y1, z in ((3.0, 5.0, 0.6), (3.1, 4.8, 0.95)):
        log(p, (1.2, y0, z), (1.5, y1, z), 0.22, n=8)
    log(p, (1.5, 3.3, 0.55), (1.1, 4.7, 1.2), 0.2, n=8)


@piece("lodge", "lodgefireDark")
def _(p):
    p.box(0.1, 1.85, 0.3, 0.35, 6.15, 3.35, C, bevel=0.01)


@piece("lodge", "lodgefireFlame")
def _(p):
    for y, r, h in ((4.0, 0.5, 1.8), (3.45, 0.35, 1.2), (4.6, 0.36, 1.35)):
        flame(p, 1.35, y, 0.8, r, h)


@piece("lodge", "lodgefireSock")
def _(p):
    for y in (1.6, 3.2, 4.8, 6.4):  # stockings on the shelf
        p.puff(2.3, y - 0.24, 3.5, 2.6, y + 0.24, 4.6, C, e=0.6)
        p.puff(2.3, y - 0.24, 3.2, 2.62, y + 0.62, 3.72, C, e=0.7)


@piece("lodge", "lodgefireFluff")
def _(p):
    for y in (1.6, 3.2, 4.8, 6.4):
        p.puff(2.25, y - 0.32, 4.4, 2.66, y + 0.32, 4.72, C, e=0.7)
    p.puff(0.2, 0.3, 4.9, 2.1, 1.4, 5.15, C, e=0.8)


# ---- ski rack

@piece("lodge", "lodgeskiRack")
def _(p):
    for y in (0.4, 3.6):
        log(p, (1.6, y, 0), (1.0, y, 5.2), 0.16, n=9)
        log(p, (0.4, y, 0), (1.1, y, 4.0), 0.14, n=9)
    log(p, (1.15, 0.2, 3.9), (1.15, 3.8, 3.9), 0.16, n=9)
    log(p, (1.5, 0.2, 0.8), (1.5, 3.8, 0.8), 0.16, n=9)


def ski(p, y, w, top):
    pts = [(2.1, 0.1), (1.35, top * 0.6), (1.2, top * 0.92), (1.5, top)]
    for (x0, z0), (x1, z1) in zip(pts, pts[1:]):
        b = bmesh.new()
        v = [b.verts.new(c) for c in ((x0, y - w, z0), (x0, y + w, z0), (x1, y + w, z1), (x1, y - w, z1))]
        u = [b.verts.new((c.co.x + 0.1, c.co.y, c.co.z + 0.02)) for c in v]
        b.faces.new(v[::-1]); b.faces.new(u)
        for i in range(4):
            j = (i + 1) % 4
            b.faces.new((v[i], v[j], u[j], u[i]))
        bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
        p._take(b, C)


@piece("lodge", "lodgeskiRed")
def _(p):
    ski(p, 0.85, 0.17, 7.0)
    ski(p, 1.25, 0.17, 7.0)


@piece("lodge", "lodgeskiBlue")
def _(p):
    ski(p, 2.9, 0.45, 6.2)


@piece("lodge", "lodgeskiPole")
def _(p):
    for y in (1.75, 2.1):
        p.tube([(2.2, y, 0.05), (1.2, y, 5.2)], 0.06, C, n=6)
        p.tube([(1.24, y, 5.0), (1.12, y, 5.6)], 0.11, C, n=7)
    for z, h in ((2.3, 0.5), (4.0, 0.5)):
        p.box(1.75 if z < 3 else 1.5, 2.6, z, 1.9 if z < 3 else 1.64, 3.2, z + h, C, bevel=0.06)


# ---- cable car to sit in

@piece("lodge", "lodgecarShell")
def _(p):
    for y in (0.35, 7.35):
        slab(p, [(y, 0.6), (y + 0.3, 0.6), (y + 0.3, 3.4), (y, 3.4)], 0.4, 3.6)
        for x in (0.55, 3.45):
            p.box(x - 0.15, y, 3.3, x + 0.15, y + 0.3, 6.6, C, bevel=0.05)
    p.box(0.3, 0.35, 0.4, 3.7, 7.65, 0.8, C, bevel=0.12)
    p.box(0.3, 0.35, 0.6, 0.6, 7.65, 3.4, C, bevel=0.06)
    p.box(0.2, 0.2, 6.5, 3.8, 7.8, 7.0, C, bevel=0.22)


@piece("lodge", "lodgecarSeat")
def _(p):
    p.box(0.6, 0.65, 0.8, 2.9, 7.35, 1.6, C, bevel=0.05)
    cushion(p, 0.65, 0.75, 1.55, 3.0, 7.25, 2.15, soft=0.3)
    p.puff(0.6, 0.75, 2.1, 1.05, 7.25, 3.5, C, e=0.35)


@piece("lodge", "lodgecarMetal")
def _(p):
    p.tube([(2, 4, 7.0), (2, 4, 8.3)], 0.14, C, n=8)
    for s in (1, -1):
        p.lathe(0, 0, [(0, -0.14), (0.4, -0.14), (0.4, 0.14), (0, 0.14)], C, n=16, matrix=along(2, 4 + s * 0.6, 8.5, (1, 0, 0)))
    p.box(1.85, 3.0, 8.15, 2.15, 5.0, 8.45, C, bevel=0.05)
    p.tube([(2, 0.1, 8.95), (2, 7.9, 8.95)], 0.07, C, n=6)


@piece("lodge", "lodgecarStripe")
def _(p):
    for y in (0.3, 7.6):
        p.box(0.38, y, 2.4, 3.62, y + 0.1, 2.9, C, bevel=0.02)
    p.puff(0.4, 0.5, 6.85, 3.6, 7.5, 7.3, C, e=0.5)  # snow on the roof


# ---- igloo (two by two)

@piece("lodge", "lodgeiglooSnow")
def _(p):
    # rows of blocks, with a gap where the tunnel goes in
    cx, cy, R = 3.4, 4.0, 3.1
    b_rows = 6
    for i in range(b_rows):
        e0, e1 = (pi / 2) * i / b_rows, (pi / 2) * (i + 1) / b_rows
        count = max(3, int(round(15 * cos((e0 + e1) / 2))))
        for k in range(count):
            a0 = 2 * pi * (k + 0.5 * (i % 2)) / count
            a1 = a0 + 2 * pi / count
            mid = ((a0 + a1) / 2 + pi) % (2 * pi) - pi
            if i < 3 and abs(mid) < 0.36:
                continue
            b = bmesh.new()
            g = 0.035
            def at(a, e, r):
                return b.verts.new((cx + r * cos(a) * cos(e), cy + r * sin(a) * cos(e), r * sin(e) * 1.05))
            ga = g / max(0.25, cos(e1)) if i < b_rows - 1 else 0.0
            v = [at(a0 + ga, e0 + g / 3, R), at(a1 - ga, e0 + g / 3, R), at(a1 - ga, e1 - g / 3, R), at(a0 + ga, e1 - g / 3, R)]
            u = [at(a0 + ga, e0 + g / 3, R - 0.35), at(a1 - ga, e0 + g / 3, R - 0.35), at(a1 - ga, e1 - g / 3, R - 0.35), at(a0 + ga, e1 - g / 3, R - 0.35)]
            b.faces.new(v); b.faces.new(u[::-1])
            for q in range(4):
                j = (q + 1) % 4
                b.faces.new((v[q], u[q], u[j], v[j]))
            bmesh.ops.remove_doubles(b, verts=b.verts[:], dist=0.01)
            bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
            p._take(b, C)
            for f in list(p.bm.faces)[-6:]:
                f.smooth = False


@piece("lodge", "lodgeiglooIce")
def _(p):
    p.lathe(3.4, 4.0, [(0, 0), (2.92, 0), (2.92, 0.1), (2.75, 1.2), (2.25, 2.1), (1.4, 2.75), (0, 3.02)], C, n=30)


@piece("lodge", "lodgeiglooDoor")
def _(p):
    # the tunnel: a half ring of blocks
    for i in range(3):
        for k in range(7):
            a0, a1 = pi * k / 7 + 0.025, pi * (k + 1) / 7 - 0.025
            x0, x1 = 5.75 + i * 0.6, 5.75 + i * 0.6 + 0.56
            b = bmesh.new()
            vs = [b.verts.new((x, 4 + r * cos(a), 1.2 * r * sin(a))) for x in (x0, x1) for r, a in ((0.95, a0), (1.35, a0), (1.35, a1), (0.95, a1))]
            for f in ((0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)):
                b.faces.new([vs[c] for c in f])
            bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
            p._take(b, C)
            for f in list(p.bm.faces)[-6:]:
                f.smooth = False


@piece("lodge", "lodgeiglooGlow")
def _(p):
    slab(p, [(4 + 0.95 * cos(pi * k / 12), 1.14 * sin(pi * k / 12)) for k in range(13)], 5.9, 6.0)


@piece("lodge", "lodgeiglooFlag")
def _(p):
    p.tube([(3.4, 4, 3.1), (3.4, 4, 5.4)], 0.07, C, n=6)
    slab(p, [(4.05, 4.5), (5.4, 4.9), (4.05, 5.3)], 3.37, 3.43)


# ---- polar bear with a scarf

@piece("lodge", "lodgebearFur")
def _(p):
    p.puff(0.8, 0.75, 0, 3.0, 3.25, 3.6, C, e=0.85, nu=24, nv=16)
    p.puff(0.95, 0.95, 3.1, 3.0, 3.05, 5.0, C, e=0.9, nu=24, nv=16)
    p.puff(2.5, 1.5, 3.35, 3.45, 2.5, 4.15, C, e=0.9)
    for s in (1, -1):
        ball(p, 1.8, 2 + s * 0.8, 4.85, 0.35)
        p.puff(1.9, 2 + s * 1.05 - 0.42, 1.2, 3.1, 2 + s * 1.05 + 0.42, 2.5, C, e=0.9)
        p.puff(2.0, 2 + s * 0.85 - 0.55, 0, 3.6, 2 + s * 0.85 + 0.55, 0.95, C, e=0.9)


@piece("lodge", "lodgebearDark")
def _(p):
    ball(p, 3.46, 2, 3.95, 0.2, nu=12, nv=8)
    for s in (1, -1):
        ball(p, 2.95, 2 + s * 0.45, 4.35, 0.12, nu=10, nv=7)
        for k in range(3):
            ball(p, 3.56, 2 + s * 0.85 + (k - 1) * 0.28, 0.7, 0.1, nu=8, nv=6)
        ball(p, 3.56, 2 + s * 0.85, 0.36, 0.2, nu=10, nv=7)


@piece("lodge", "lodgebearScarf")
def _(p):
    p.lathe(1.95, 2, [(0.8, 2.95), (1.18, 2.95), (1.24, 3.2), (1.12, 3.42), (0.8, 3.42), (0.8, 2.95)], C, n=24)
    p.box(2.95, 2.35, 1.7, 3.2, 2.95, 3.2, C, bevel=0.07, rot=("Y", -8))


@piece("lodge", "lodgebearFish")
def _(p):
    p.box(3.02, 2.33, 2.0, 3.26, 2.97, 2.2, C, bevel=0.03)
    p.box(3.0, 2.33, 2.5, 3.2, 2.97, 2.7, C, bevel=0.03)


# ---- penguin

@piece("lodge", "lodgepengDark")
def _(p):
    p.puff(1.0, 0.95, 0.25, 2.9, 3.05, 3.9, C, e=0.9, nu=24, nv=16)
    for s in (1, -1):
        p.puff(1.6, 2 + s * 1.1 - 0.16, 1.1, 2.3, 2 + s * 1.1 + 0.16, 2.7, C, e=0.8, rot=("X", s * 18))


@piece("lodge", "lodgepengBelly")
def _(p):
    p.puff(1.9, 1.25, 0.5, 3.02, 2.75, 2.6, C, e=0.9)
    for s in (1, -1):
        p.puff(2.2, 2 + s * 0.4 - 0.42, 2.5, 2.95, 2 + s * 0.4 + 0.42, 3.5, C, e=0.9)


@piece("lodge", "lodgepengBeak")
def _(p):
    spun(p, (2.85, 2, 2.95), (1, 0, -0.1), [(0, 0), (0.26, 0), (0.15, 0.25), (0, 0.5)], n=10)
    for s in (1, -1):
        p.puff(2.1, 2 + s * 0.5 - 0.38, 0, 3.4, 2 + s * 0.5 + 0.38, 0.35, C, e=0.8)


@piece("lodge", "lodgepengEye")
def _(p):
    for s in (1, -1):
        ball(p, 2.9, 2 + s * 0.38, 3.1, 0.12, nu=10, nv=7)


@piece("lodge", "lodgepengHat")
def _(p):
    p.lathe(1.95, 2, [(0, 3.5), (0.92, 3.5), (0.85, 4.0), (0.5, 4.35), (0, 4.45)], C, n=22)


@piece("lodge", "lodgepengPom")
def _(p):
    p.lathe(1.95, 2, [(0.7, 3.35), (0.98, 3.35), (1.0, 3.62), (0.7, 3.62), (0.7, 3.35)], C, n=22)
    ball(p, 1.95, 2, 4.6, 0.3)


# ---- log lantern

@piece("lodge", "lodgelampWood")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.15, 0), (1.05, 0.2), (0.95, 2.3), (0, 2.3)], C, n=16)
    for k in range(4):
        a = pi / 4 + pi / 2 * k
        log(p, (2 + 0.75 * cos(a), 2 + 0.75 * sin(a), 2.3), (2 + 0.75 * cos(a), 2 + 0.75 * sin(a), 4.3), 0.1, n=7)
    p.lathe(2, 2, [(0, 4.2), (1.15, 4.2), (0.95, 4.45), (0.3, 5.0), (0, 5.05)], C, n=4, matrix=Matrix.Rotation(pi / 4, 4, "Z"))


@piece("lodge", "lodgelampGlow")
def _(p):
    p.lathe(2, 2, [(0, 2.32), (0.58, 2.32), (0.58, 4.2), (0, 4.2)], C, n=14)


@piece("lodge", "lodgelampSnow")
def _(p):
    p.puff(1.2, 1.2, 4.7, 2.8, 2.8, 5.3, C, e=0.7)
    p.lathe(2, 2, [(0, 0), (1.5, 0), (1.35, 0.25), (0, 0.4)], C, n=20)


@piece("lodge", "lodgelampPine")
def _(p):
    for k in range(9):
        a = 2 * pi * k / 9
        thick_leaf(p, (2 + 0.85 * cos(a), 2 + 0.85 * sin(a), 2.3), (cos(a), sin(a), 0.1), 0.75, 0.28, 0.4)
    ball(p, 2.95, 2.1, 2.4, 0.13, nu=8, nv=6)


# ---- cocoa stand

@piece("lodge", "lodgecocoaWood")
def _(p):
    for z in (0.5, 1.15, 1.8, 2.45):
        log(p, (2.9, 0.5, z), (2.9, 7.5, z), 0.33, n=10)
    p.box(0.5, 0.4, 0, 2.8, 7.6, 2.7, C, bevel=0.05)
    p.box(0.3, 0.2, 2.75, 3.6, 7.8, 3.0, C, bevel=0.07)
    for y in (0.6, 7.4):
        log(p, (2.9, y, 0), (2.9, y, 6.2), 0.2, n=8)
        log(p, (0.7, y, 0), (0.7, y, 6.9), 0.2, n=8)


@piece("lodge", "lodgecocoaRoof")
def _(p):
    for k in range(8):
        if k % 2 == 0:
            p.box(0.2, 0.1 + k * 0.975, 6.45, 3.9, 0.1 + (k + 1) * 0.975, 6.65, C, bevel=0.04, rot=("Y", 12))


@piece("lodge", "lodgecocoaWhite")
def _(p):
    for k in range(8):
        if k % 2:
            p.box(0.2, 0.1 + k * 0.975, 6.45, 3.9, 0.1 + (k + 1) * 0.975, 6.65, C, bevel=0.04, rot=("Y", 12))
    p.puff(0.2, 0.2, 6.75, 2.2, 7.8, 7.2, C, e=0.6)
    for y in (4.9, 5.6, 6.3):
        p.lathe(2.8, y, [(0, 3.0), (0.22, 3.0), (0.24, 3.5), (0, 3.45)], C, n=14)


@piece("lodge", "lodgecocoaPot")
def _(p):
    p.lathe(1.9, 2.2, [(0, 3.0), (0.75, 3.0), (0.85, 3.3), (0.85, 4.2), (0.7, 4.4), (0.2, 4.5), (0.2, 4.7), (0, 4.75)], C, n=24)
    p.tube([(2.6, 2.2, 3.35), (3.1, 2.2, 3.35), (3.15, 2.2, 3.15)], 0.1, C, n=7)


@piece("lodge", "lodgecocoaSign")
def _(p):
    # a board with a steaming mug on it
    p.box(3.25, 2.9, 0.75, 3.4, 5.1, 2.35, C, bevel=0.04)


@piece("lodge", "lodgecocoaMug")
def _(p):
    p.box(3.38, 3.6, 1.0, 3.46, 4.3, 1.6, C, bevel=0.02)
    p.box(3.38, 4.3, 1.1, 3.46, 4.55, 1.2, C, bevel=0)
    p.box(3.38, 4.3, 1.4, 3.46, 4.55, 1.5, C, bevel=0)
    p.box(3.38, 4.47, 1.1, 3.46, 4.57, 1.5, C, bevel=0)
    for y in (3.7, 3.95, 4.2):
        p.tube([(3.42, y, 1.7), (3.42, y + 0.08, 1.85), (3.42, y - 0.04, 2.0), (3.42, y + 0.03, 2.15)], 0.04, C, n=5)


# ---- giant snow globe

@piece("lodge", "lodgeglobeBase")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.75, 0), (1.75, 0.3), (1.5, 0.5), (1.4, 1.2), (1.55, 1.4), (0, 1.4)], C, n=30)


@piece("lodge", "lodgeglobeGold")
def _(p):
    p.lathe(2, 2, [(1.3, 1.35), (1.62, 1.35), (1.62, 1.55), (1.3, 1.55), (1.3, 1.35)], C, n=30)
    p.box(3.35, 1.4, 0.65, 3.55, 2.6, 1.1, C, bevel=0.05)
    slab(p, star(2, 4.95, 0.3, 0.45, 5, pi / 2), 1.95, 2.05)


@piece("lodge", "lodgeglobeGlass")
def _(p):
    ball(p, 2, 2, 3.25, 1.95, nu=32, nv=20)


@piece("lodge", "lodgeglobeSnow")
def _(p):
    p.lathe(2, 2, [(0, 1.5), (1.15, 1.5), (1.3, 1.85), (0.6, 2.05), (0, 2.15)], C, n=24)
    for z, r in ((2.95, 0.62), (3.6, 0.47), (4.2, 0.32)):  # snow on the tree
        p.lathe(2, 2, [(0, z + 0.35), (r * 0.55, z + 0.1), (r * 0.3, z + 0.42), (0, z + 0.5)], C, n=12)


@piece("lodge", "lodgeglobeTree")
def _(p):
    for z, r, h in ((2.25, 0.95, 1.0), (2.9, 0.74, 0.95), (3.55, 0.52, 0.95)):
        p.lathe(2, 2, [(0, z), (r, z), (r * 0.5, z + h * 0.5), (0, z + h + 0.1)], C, n=12)


@piece("lodge", "lodgeglobeFlakeA")
def _(p):
    rnd = random.Random(31)
    for k in range(16):
        a, r = rnd.random() * 2 * pi, rnd.uniform(0.9, 1.6)
        z = rnd.uniform(2.3, 4.6)
        r = min(r, (max(0.1, 1.75 ** 2 - (z - 3.25) ** 2)) ** 0.5)
        ball(p, 2 + r * cos(a), 2 + r * sin(a), z, 0.075, nu=7, nv=5)


@piece("lodge", "lodgeglobeFlakeB")
def _(p):
    rnd = random.Random(57)
    for k in range(16):
        a, r = rnd.random() * 2 * pi, rnd.uniform(0.9, 1.6)
        z = rnd.uniform(2.3, 4.6)
        r = min(r, (max(0.1, 1.75 ** 2 - (z - 3.25) ** 2)) ** 0.5)
        ball(p, 2 + r * cos(a), 2 + r * sin(a), z, 0.075, nu=7, nv=5)


# ---- firewood

LOGS = [(0.85 + 1.02 * k, 0.5) for k in range(7)] + [(1.36 + 1.02 * k, 1.38) for k in range(6)] + [(1.87 + 1.02 * k, 2.26) for k in range(5)] + [(2.38 + 1.02 * k, 3.14) for k in range(4)]


@piece("lodge", "lodgewoodBark")
def _(p):
    for y, z in LOGS:
        log(p, (0.5, y, z), (3.5, y, z), 0.49, n=12)


@piece("lodge", "lodgewoodEnd")
def _(p):
    for y, z in LOGS:
        log_end(p, (3.5, y, z), (1, 0, 0), 0.52)
        log_end(p, (0.5, y, z), (-1, 0, 0), 0.52)


@piece("lodge", "lodgewoodRing")
def _(p):
    for y, z in LOGS:
        p.lathe(0, 0, [(0.2, 0.03), (0.25, 0.03), (0.25, 0.07), (0.2, 0.07), (0.2, 0.03)], C, n=14, matrix=along(3.5, y, z, (1, 0, 0)))


@piece("lodge", "lodgewoodSnow")
def _(p):
    for y, z in LOGS[-4:]:
        p.puff(0.6, y - 0.48, z + 0.25, 3.4, y + 0.48, z + 0.68, C, e=0.7)
    for k in (13, 17, 7, 12):
        y, z = LOGS[k]
        p.puff(0.8, y - 0.35, z + 0.3, 3.2, y + 0.35, z + 0.62, C, e=0.8)


# ---- snowflake rug

@piece("lodge", "lodgerugBase")
def _(p):
    flat_disc(p, 4, 4, 3.75, 0, 0.1, 48)


@piece("lodge", "lodgerugFlake")
def _(p):
    for k in range(6):
        a = pi / 6 + pi * k / 3
        d, s = Vector((cos(a), sin(a), 0)), Vector((-sin(a), cos(a), 0))
        def bar(u, v, w):
            e = (v - u).normalized()
            q = Vector((-e.y, e.x, 0)) * w
            b = bmesh.new()
            vs = [b.verts.new(Vector((4, 4, 0.15)) + c) for c in (u - q, v - q, v + q, u + q)]
            b.faces.new(vs)
            p._take(b, C)
        bar(Vector((0, 0, 0)), d * 3.05, 0.14)
        for t, l in ((1.1, 0.75), (1.85, 0.85), (2.5, 0.5)):
            for q in (1, -1):
                bar(d * t, d * (t + l * 0.7) + s * q * l * 0.75, 0.11)
    p.lathe(4, 4, [(3.4, 0.06), (3.62, 0.06), (3.62, 0.14), (3.4, 0.14), (3.4, 0.06)], C, n=48)
