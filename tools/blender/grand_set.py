# Grand Hotel: green velvet, dark wood, marble and brass, made for the lobby.
# Same rules as friday_sets.py.
#
# How to use: exec it with HERE set to this folder and call run("grand").

import math
import os

import bmesh
import bpy
from mathutils import Matrix, Vector

HERE = globals().get("HERE") or os.path.dirname(os.path.abspath(__file__))
FRI = {"__name__": "friday_sets", "HERE": HERE}
with open(os.path.join(HERE, "friday_sets.py")) as _f:
    exec(compile(_f.read(), "friday_sets.py", "exec"), FRI)

C, piece, ball, cushion, slab, ring, run, along, flat_disc, flat_star, posts, star_up, puffs, gores, hoop = (
    FRI[k] for k in ("C", "piece", "ball", "cushion", "slab", "ring", "run", "along", "flat_disc", "flat_star", "posts", "star_up", "puffs", "gores", "hoop"))
pi, sin, cos = math.pi, math.sin, math.cos



def roll(p, x0, x1, y, z, r, n=18):
    """A rolled arm: a soft log lying front to back."""
    m = along(x0, y, z, (1, 0, 0))
    L = x1 - x0
    p.lathe(0, 0, [(0, 0), (r * 0.8, 0), (r, 0.14), (r, L - 0.14), (r * 0.8, L), (0, L)], C, n=n, matrix=m)


def bun(p, x, y, h=0.55):
    p.lathe(x, y, [(0, 0), (0.12, 0), (0.22, 0.2), (0.16, h - 0.1), (0.26, h), (0, h)], C, n=12)


def flower(p, x, y, z, r, n=6):
    for k in range(n):
        a = 2 * pi * k / n
        ball(p, x + r * 0.62 * cos(a), y + r * 0.62 * sin(a), z, r * 0.5, squash=0.7, nu=8, nv=6)


def leaf(p, x, y, z, tx, ty, tz, w):
    """A pointed leaf from one place to another."""
    b = bmesh.new()
    d = Vector((tx - x, ty - y, tz - z))
    side = d.cross(Vector((0, 0, 1)))
    side = (side if side.length > 0.01 else Vector((1, 0, 0))).normalized() * w
    mid = Vector((x, y, z)) + d * 0.5 + Vector((0, 0, w * 0.5))
    up = Vector((0, 0, 0.05))
    a, t = Vector((x, y, z)), Vector((tx, ty, tz))
    top = [b.verts.new(v) for v in (a + up, mid - side, t + up, mid + side)]
    low = [b.verts.new(v) for v in (a - up, mid - side - up * 2, t - up, mid + side - up * 2)]
    b.faces.new(top)
    b.faces.new(low[::-1])
    for k in range(4):
        b.faces.new((top[k], low[k], low[(k + 1) % 4], top[(k + 1) % 4]))
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C, Matrix.Identity(4))


# ---- velvet sofa

@piece("grand", "ghtsofaVelvet")
def _(p):
    p.puff(0.5, 0.6, 0.55, 3.3, 7.4, 1.6, C, e=0.2)
    for a, b in ((1.05, 4.0), (4.0, 6.95)):
        cushion(p, 0.9, a, 1.3, 3.6, b, 2.6, soft=0.4)
    cushion(p, 0.3, 0.7, 1.2, 1.3, 7.3, 4.9, soft=0.3)
    # the curved top of the back
    cushion(p, 0.3, 2.0, 3.7, 1.25, 6.0, 5.5, soft=0.6)
    for y in (0.75, 7.25):
        p.box(0.6, y - 0.28, 0.6, 3.2, y + 0.28, 2.9, C, bevel=0.1)
        roll(p, 0.5, 3.4, y, 3.1, 0.5)


@piece("grand", "ghtsofaGold")
def _(p):
    for y in (0.75, 7.25):
        p.lathe(0, 0, [(0, 0), (0.3, 0), (0.3, 0.06), (0.12, 0.1), (0, 0.12)], C, n=16, matrix=along(3.4, y, 3.1, (1, 0, 0)))
    for k in range(5):
        ball(p, 1.27, 1.6 + 1.2 * k, 3.9, 0.11, nu=8, nv=6)
    for k in range(4):
        ball(p, 1.27, 2.2 + 1.2 * k, 4.6, 0.11, nu=8, nv=6)


@piece("grand", "ghtsofaWood")
def _(p):
    for x in (0.8, 3.0):
        for y in (0.9, 7.1):
            bun(p, x, y, 0.65)


@piece("grand", "ghtsofaPillow")
def _(p):
    p.puff(1.1, 1.3, 2.55, 1.75, 2.9, 4.0, C, e=0.5, rot=("Y", -14))
    p.puff(1.1, 5.1, 2.55, 1.75, 6.7, 4.0, C, e=0.5, rot=("Y", -14))


# ---- wing chair

@piece("grand", "ghtwingVelvet")
def _(p):
    p.puff(0.5, 0.5, 0.6, 3.3, 3.5, 1.6, C, e=0.2)
    cushion(p, 0.9, 0.85, 1.3, 3.55, 3.15, 2.6, soft=0.4)
    cushion(p, 0.3, 0.5, 1.2, 1.2, 3.5, 6.3, soft=0.35)
    for y in (0.5, 3.5):
        cushion(p, 0.45, y - 0.22, 3.2, 1.95, y + 0.22, 6.0, soft=0.6)
        p.box(0.6, y - 0.2, 0.65, 3.2, y + 0.2, 3.0, C, bevel=0.1)
        roll(p, 0.8, 3.4, y, 3.15, 0.36)


@piece("grand", "ghtwingGold")
def _(p):
    for y, z in ((1.3, 4.9), (2.7, 4.9), (2, 4.3), (2, 5.5)):
        ball(p, 1.19, y, z, 0.11, nu=8, nv=6)
    for y in (0.5, 3.5):
        p.lathe(0, 0, [(0, 0), (0.22, 0), (0.22, 0.06), (0, 0.1)], C, n=14, matrix=along(3.4, y, 3.15, (1, 0, 0)))


@piece("grand", "ghtwingWood")
def _(p):
    for x in (0.8, 3.0):
        for y in (0.8, 3.2):
            bun(p, x, y, 0.7)


# ---- cafe chair with a round back

@piece("grand", "ghtchairWood")
def _(p):
    p.lathe(2.05, 2, [(0, 2.05), (1.35, 2.05), (1.4, 2.15), (1.4, 2.3), (0, 2.3)], C, n=28)
    for x, y, u, v in ((1.2, 1.1, 0.75, 0.75), (1.2, 2.9, 0.75, 3.25), (2.95, 1.15, 3.3, 0.8), (2.95, 2.85, 3.3, 3.2)):
        p.tube([(x, y, 2.1), (u, v, 0)], 0.15, C, n=10)
    ring(p, 2.02, 2, 1.0, 1.2, 0.08, n=24)
    pts = [(0.85, 2 - 1.2 * cos(a), 2.2 + 3.5 * sin(a) ** 0.62) for a in [pi * k / 16 for k in range(17)]]
    p.tube(pts, 0.16, C, n=10)
    pts = [(0.85, 2 - 0.62 * cos(a), 2.2 + 2.5 * sin(a) ** 0.62) for a in [pi * k / 14 for k in range(15)]]
    p.tube(pts, 0.1, C, n=8)


@piece("grand", "ghtchairSeat")
def _(p):
    p.puff(0.85, 0.8, 2.2, 3.3, 3.2, 2.62, C, e=0.75)


# ---- marble cafe table

@piece("grand", "ghttableMarble")
def _(p):
    p.lathe(2, 2, [(0, 2.85), (1.68, 2.85), (1.78, 2.95), (1.78, 3.05), (1.7, 3.12), (0, 3.12)], C, n=36)


@piece("grand", "ghttableIron")
def _(p):
    p.lathe(2, 2, [(0, 0), (0.95, 0), (0.95, 0.14), (0.35, 0.4), (0.2, 0.8), (0.16, 1.5), (0.26, 1.65), (0.16, 1.8), (0.18, 2.5), (0.6, 2.86), (0, 2.86)], C, n=24)


@piece("grand", "ghttableGold")
def _(p):
    ring(p, 2, 2, 2.98, 1.78, 0.06, n=36)
    ring(p, 2, 2, 0.1, 0.95, 0.07, n=28)


# ---- long marble tea table

@piece("grand", "ghtteaMarble")
def _(p):
    p.box(0.5, 0.7, 2.1, 3.5, 7.3, 2.4, C, bevel=0.1)


@piece("grand", "ghtteaGold")
def _(p):
    for x in (0.85, 3.15):
        for y in (1.1, 6.9):
            p.tube([(x, y, 2.15), (x, y, 0.1)], 0.13, C, n=12)
            ball(p, x, y, 0.16, 0.2, nu=10, nv=8)
    for y in (1.1, 6.9):
        p.tube([(0.85, y, 0.7), (3.15, y, 0.7)], 0.08, C, n=8)
    p.tube([(2, 1.1, 0.7), (2, 6.9, 0.7)], 0.08, C, n=8)
    # the tray's rim
    ring(p, 2, 5.5, 2.47, 0.95, 0.07, n=26)


@piece("grand", "ghtteaWhite")
def _(p):
    p.lathe(1.8, 5.5, [(0, 2.42), (0.3, 2.42), (0.46, 2.65), (0.42, 2.95), (0.2, 3.12), (0, 3.2)], C, n=18)
    ball(p, 1.8, 5.5, 3.22, 0.1, nu=8, nv=6)
    p.tube([(1.8, 5.9, 2.65), (1.8, 6.15, 2.8), (1.8, 6.25, 3.05)], 0.07, C, n=8)
    p.tube([(1.8, 5.1, 2.95), (1.8, 4.82, 2.9), (1.8, 4.82, 2.65), (1.8, 5.08, 2.6)], 0.05, C, n=8)
    for y in (5.1, 5.9):
        p.lathe(2.55, y, [(0, 2.42), (0.26, 2.42), (0.28, 2.46), (0.1, 2.48), (0.2, 2.72), (0.18, 2.72), (0.1, 2.56), (0, 2.56)], C, n=16)
    p.lathe(2, 2.3, [(0, 2.4), (0.26, 2.4), (0.38, 2.7), (0.2, 3.0), (0.26, 3.15), (0, 3.1)], C, n=18)


@piece("grand", "ghtteaRose")
def _(p):
    for x, y, z in ((2, 2.3, 3.75), (1.72, 2.05, 3.5), (2.3, 2.1, 3.52), (1.95, 2.7, 3.52), (2.35, 2.5, 3.6)):
        ball(p, x, y, z, 0.27, squash=0.85, nu=10, nv=8)


@piece("grand", "ghtteaLeaf")
def _(p):
    for k in range(7):
        a = 2 * pi * k / 7
        leaf(p, 2, 2.3, 3.1, 2 + 0.62 * cos(a), 2.3 + 0.62 * sin(a), 3.35, 0.16)
    # the book, closed
    p.box(1.4, 3.35, 2.4, 2.4, 4.15, 2.6, C, bevel=0.03)


# ---- brass floor lamp

@piece("grand", "ghtlampBrass")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.0, 0), (1.0, 0.15), (0.6, 0.35), (0.2, 0.5), (0.12, 0.9), (0.12, 2.6), (0.26, 2.8), (0.12, 3.0), (0.12, 7.6), (0, 7.6)], C, n=22)
    ball(p, 2, 2, 8.1, 0.16, nu=10, nv=8)
    p.tube([(2, 2, 7.6), (2, 2, 8.0)], 0.05, C, n=8)
    p.tube([(2, 2.5, 5.9), (2, 2.5, 4.9)], 0.035, C, n=6)
    ball(p, 2, 2.5, 4.85, 0.09, nu=8, nv=6)
    ring(p, 2, 2, 6.0, 1.36, 0.06, n=28)
    ring(p, 2, 2, 7.7, 0.72, 0.05, n=24)


@piece("grand", "ghtlampShade")
def _(p):
    p.lathe(2, 2, [(1.36, 6.0), (1.16, 6.5), (0.9, 7.1), (0.72, 7.7), (0.68, 7.7), (0.86, 7.1), (1.12, 6.5), (1.3, 6.0), (1.36, 6.0)], C, n=28)


@piece("grand", "ghtlampGlow")
def _(p):
    p.lathe(2, 2, [(0, 6.06), (1.28, 6.06), (1.1, 6.5), (0, 6.6)], C, n=26)


# ---- grandfather clock

@piece("grand", "ghtclockWood")
def _(p):
    p.box(0.3, 0.5, 0, 2.3, 3.5, 0.4, C, bevel=0.08)
    p.box(0.4, 0.65, 0.35, 2.15, 3.35, 2.1, C, bevel=0.08)
    p.box(0.35, 0.55, 2.0, 2.25, 3.45, 2.25, C, bevel=0.06)
    # the case, open in front so the pendulum shows
    p.box(0.45, 0.85, 2.2, 0.75, 3.15, 6.2, C, bevel=0.03)
    for y in (0.85, 2.75):
        p.box(0.45, y, 2.2, 1.95, y + 0.4, 6.2, C, bevel=0.05)
    p.box(0.45, 0.85, 5.9, 1.95, 3.15, 6.25, C, bevel=0.05)
    p.box(0.3, 0.5, 6.2, 2.3, 3.5, 6.5, C, bevel=0.06)
    p.box(0.4, 0.65, 6.45, 2.1, 3.35, 9.0, C, bevel=0.08)
    slab(p, [(0.5, 8.95), (3.5, 8.95), (3.5, 9.25), (2.9, 9.5), (2.45, 10.0), (2.0, 10.15), (1.55, 10.0), (1.1, 9.5), (0.5, 9.25)], 0.35, 2.2)


@piece("grand", "ghtclockFace")
def _(p):
    p.lathe(0, 0, [(0, 0), (1.05, 0), (1.05, 0.1), (0, 0.1)], C, n=32, matrix=along(2.1, 2, 7.7, (1, 0, 0)))


@piece("grand", "ghtclockGold")
def _(p):
    p.lathe(0, 0, [(1.0, 0), (1.18, 0), (1.18, 0.16), (1.0, 0.16), (1.0, 0)], C, n=32, matrix=along(2.1, 2, 7.7, (1, 0, 0)))
    for y in (0.75, 2.0, 3.25):
        z = 10.15 if y == 2.0 else 9.25
        p.lathe(1.25, y, [(0, z - 0.05), (0.16, z - 0.05), (0.1, z + 0.12), (0.2, z + 0.3), (0, z + 0.62)], C, n=12)
    p.lathe(0, 0, [(0, 0), (0.28, 0), (0.28, 0.08), (0, 0.12)], C, n=20, matrix=along(2.12, 2, 1.2, (1, 0, 0)))
    for y in (1.0, 3.0):
        p.tube([(2.0, y, 2.4), (2.0, y, 6.1)], 0.07, C, n=8)


@piece("grand", "ghtclockHands")
def _(p):
    p.box(2.22, 1.94, 7.65, 2.28, 2.06, 8.5, C, bevel=0.02)
    p.box(2.22, 2.0, 7.64, 2.28, 2.6, 7.76, C, bevel=0.02)
    for k in range(12):
        a = 2 * pi * k / 12
        ball(p, 2.2, 2 + 0.84 * sin(a), 7.7 + 0.84 * cos(a), 0.07, nu=6, nv=5)


@piece("grand", "ghtclockPendulum")
def _(p):
    p.box(1.2, 1.94, 3.3, 1.3, 2.06, 5.95, C, bevel=0.02)
    p.lathe(0, 0, [(0, 0), (0.4, 0), (0.46, 0.08), (0.4, 0.18), (0, 0.22)], C, n=24, matrix=along(1.16, 2, 3.2, (1, 0, 0)))


# ---- a great vase of flowers on a column

SPRAY = [(2 + r * cos(a), 2 + r * sin(a), z) for r, z, n, o in ((0.5, 7.55, 4, 0.3), (1.1, 6.9, 7, 0.0), (1.45, 6.05, 9, 0.2)) for a in [o + 2 * pi * k / n for k in range(n)]]


@piece("grand", "ghtvaseMarble")
def _(p):
    p.box(0.8, 0.8, 0, 3.2, 3.2, 0.35, C, bevel=0.08)
    p.lathe(2, 2, [(0, 0.3), (1.05, 0.3), (1.05, 0.5), (0.85, 0.65), (0.75, 2.1), (0.95, 2.3), (0.95, 2.45), (0, 2.45)], C, n=28)
    p.box(0.9, 0.9, 2.4, 3.1, 3.1, 2.75, C, bevel=0.08)


@piece("grand", "ghtvaseGold")
def _(p):
    p.lathe(2, 2, [(0, 2.72), (0.5, 2.72), (0.5, 2.85), (0.22, 3.0), (0.3, 3.2), (0.85, 3.8), (0.9, 4.3), (0.5, 4.95), (0.62, 5.2), (0, 5.15)], C, n=28)


@piece("grand", "ghtvaseLeaf")
def _(p):
    for k in range(11):
        a = 2 * pi * k / 11
        leaf(p, 2, 2, 5.1, 2 + 1.75 * cos(a), 2 + 1.75 * sin(a), 5.0 + 0.5 * (k % 2), 0.34)
    ball(p, 2, 2, 6.0, 1.15, squash=1.1, nu=14, nv=10)
    ball(p, 2, 2, 7.0, 0.65, squash=0.9, nu=12, nv=8)


@piece("grand", "ghtvaseRose")
def _(p):
    for k, (x, y, z) in enumerate(SPRAY):
        if k % 3 != 1:
            flower(p, x, y, z, 0.42)


@piece("grand", "ghtvaseCream")
def _(p):
    for k, (x, y, z) in enumerate(SPRAY):
        if k % 3 == 1:
            flower(p, x, y, z, 0.46)
        else:
            ball(p, x, y, z + 0.12, 0.16, nu=8, nv=6)
    flower(p, 2, 2, 7.75, 0.5)


# ---- pastry counter with a coffee machine

@piece("grand", "ghtcafeWood")
def _(p):
    p.box(0.5, 0.3, 0, 3.2, 7.7, 0.35, C, bevel=0.06)
    p.box(0.4, 0.2, 0.3, 3.3, 7.8, 3.4, C, bevel=0.1)


@piece("grand", "ghtcafeMarble")
def _(p):
    p.box(0.25, 0.05, 3.35, 3.6, 7.95, 3.7, C, bevel=0.1)


@piece("grand", "ghtcafeGold")
def _(p):
    for a, b in ((0.6, 2.75), (2.95, 5.05), (5.25, 7.4)):
        for z in (0.8, 2.9):
            p.box(3.28, a, z, 3.38, b, z + 0.1, C, bevel=0.02)
        for y in (a, b - 0.1):
            p.box(3.28, y, 0.8, 3.38, y + 0.1, 3.0, C, bevel=0.02)
    # the machine: a fat brass boiler with a dome and an eagle's-nest rail
    p.lathe(1.7, 1.9, [(0, 4.0), (1.0, 4.0), (1.05, 4.15), (1.0, 4.3), (1.0, 5.9), (1.06, 6.0), (1.0, 6.15), (0.6, 6.7), (0.15, 6.9), (0.22, 7.15), (0, 7.3)], C, n=30)
    for y in (1.4, 2.4):
        p.tube([(2.6, y, 4.9), (3.05, y, 4.9), (3.05, y, 4.65)], 0.12, C, n=10)
    for a, b in ((1.0, 0.6), (2.8, 3.2)):
        p.tube([(1.7, a, 5.2), (1.9, b, 5.2), (1.9, b, 5.7)], 0.08, C, n=8)
    # the cake stand's foot, and the dome's knob
    p.lathe(1.9, 5.7, [(0, 3.68), (0.6, 3.68), (0.5, 3.8), (0.15, 3.95), (0.15, 4.2), (1.3, 4.3), (1.35, 4.42), (0, 4.42)], C, n=30)
    ball(p, 1.9, 5.7, 6.35, 0.16, nu=10, nv=8)


@piece("grand", "ghtcafeDark")
def _(p):
    p.box(0.7, 0.8, 3.68, 3.2, 3.0, 4.05, C, bevel=0.08)
    for y in (1.4, 2.4):
        p.tube([(3.05, y, 4.72), (3.45, y, 4.72)], 0.09, C, n=8)
    p.box(2.84, 1.87, 5.45, 2.88, 1.93, 5.72, C, bevel=0.01, rot=("X", 35))
    # drip tray and a lever on each side
    p.box(2.7, 1.1, 4.0, 3.6, 2.7, 4.12, C, bevel=0.04)
    for y in (0.95, 2.85):
        ball(p, 1.9, y - 0.35 if y < 2 else y + 0.35, 5.75, 0.16, nu=10, nv=8)


@piece("grand", "ghtcafeCake")
def _(p):
    p.lathe(1.9, 5.7, [(0, 4.42), (0.95, 4.42), (0.98, 4.5), (0.98, 5.05), (0.9, 5.15), (0, 5.15)], C, n=30)
    p.lathe(0, 0, [(0, 0), (0.36, 0), (0.36, 0.14), (0, 0.14)], C, n=20, matrix=along(2.68, 1.9, 5.5, (1, 0, 0)))
    for y in (1.4, 2.4):
        p.lathe(3.15, y, [(0, 4.1), (0.16, 4.1), (0.2, 4.42), (0.16, 4.42), (0.12, 4.2), (0, 4.2)], C, n=14)
    for y in (3.5, 4.05):
        p.lathe(2.7, y, [(0, 3.7), (0.16, 3.7), (0.22, 4.05), (0.18, 4.05), (0.14, 3.8), (0, 3.8)], C, n=14)


@piece("grand", "ghtcafeBerry")
def _(p):
    ring(p, 1.9, 5.7, 4.75, 0.97, 0.09, n=30)
    for k in range(8):
        a = 2 * pi * k / 8
        ball(p, 1.9 + 0.65 * cos(a), 5.7 + 0.65 * sin(a), 5.25, 0.17, nu=8, nv=6)
    ball(p, 1.9, 5.7, 5.3, 0.24, nu=10, nv=8)


@piece("grand", "ghtcafeGlass")
def _(p):
    prof = [(1.22 * cos(t), 5.1 + 1.15 * sin(t)) for t in [pi / 2 * k / 8 for k in range(9)]]
    p.lathe(1.9, 5.7, [(1.22, 4.43)] + prof[:-1] + [(0, 6.25)], C, n=30)


# ---- umbrella stand

@piece("grand", "ghtumbBrass")
def _(p):
    p.lathe(2, 2, [(0, 0), (0.9, 0), (0.95, 0.15), (0.8, 0.3), (0.8, 2.4), (0.95, 2.55), (0.95, 2.7), (0.75, 2.7), (0.75, 1.0), (0, 1.0)], C, n=26)


def brolly(p, x, y, lx, ly, part):
    n = Vector((lx, ly, 1)).normalized()
    at = lambda t: tuple(Vector((x, y, 1.0)) + n * t)
    if part == "cloth":
        p.lathe(0, 0, [(0, 0), (0.1, 0), (0.3, 1.9), (0.34, 2.9), (0.12, 3.3), (0, 3.3)], C, n=8, matrix=along(x, y, 1.0, n))
    else:
        q = Vector((0, 1, 0)) if abs(n.y) < 0.9 else Vector((1, 0, 0))
        top = Vector(at(4.3))
        p.tube([at(3.2), tuple(top)] + [tuple(top + q * (0.3 - 0.3 * cos(a)) + n * 0.3 * sin(a)) for a in (0.6, 1.2, 1.9, 2.6, 3.3)], 0.09, C, n=8)


@piece("grand", "ghtumbRed")
def _(p):
    brolly(p, 2.25, 2.25, 0.08, 0.16, "cloth")


@piece("grand", "ghtumbGreen")
def _(p):
    brolly(p, 1.75, 1.7, -0.06, -0.2, "cloth")


@piece("grand", "ghtumbCream")
def _(p):
    brolly(p, 2.3, 1.75, 0.2, -0.04, "cloth")


@piece("grand", "ghtumbWood")
def _(p):
    brolly(p, 2.25, 2.25, 0.08, 0.16, "handle")
    brolly(p, 1.75, 1.7, -0.06, -0.2, "handle")
    brolly(p, 2.3, 1.75, 0.2, -0.04, "handle")


# ---- hedge in a long planter

@piece("grand", "ghthedgeWood")
def _(p):
    p.box(0.8, 0.25, 0.25, 3.2, 7.75, 1.7, C, bevel=0.1)
    for x in (1.1, 2.9):
        for y in (0.7, 7.3):
            p.box(x - 0.25, y - 0.25, 0, x + 0.25, y + 0.25, 0.3, C, bevel=0.05)


@piece("grand", "ghthedgeGold")
def _(p):
    p.box(0.72, 0.17, 1.6, 3.28, 7.83, 1.82, C, bevel=0.07)
    for y in (2.0, 4.0, 6.0):
        p.lathe(0, 0, [(0, 0), (0.26, 0), (0.26, 0.06), (0, 0.12)], C, n=18, matrix=along(3.18, y, 0.95, (1, 0, 0)))


@piece("grand", "ghthedgeLeaf")
def _(p):
    p.puff(0.95, 0.4, 1.6, 3.05, 7.6, 3.1, C, e=0.35)
    for k in range(10):
        ball(p, 1.45 + 1.1 * (k % 2), 0.95 + 0.68 * k, 2.95, 0.55, squash=0.75, nu=10, nv=8)
    for y in (1.2, 4.0, 6.8):
        ball(p, 2, y, 3.75, 0.8, nu=14, nv=10)


@piece("grand", "ghthedgeFlower")
def _(p):
    for k in range(9):
        ball(p, 2.95 - 0.1 * (k % 2), 0.9 + 0.77 * k, 2.3 + 0.5 * (k % 3) * 0.6, 0.15, nu=8, nv=6)
    for y in (1.2, 4.0, 6.8):
        for a in (0.3, 1.4, -0.8):
            ball(p, 2 + 0.75 * cos(a), y + 0.75 * sin(a), 3.95, 0.14, nu=8, nv=6)


# ---- a stool shaped like the bell on the desk

@piece("grand", "ghtbellGold")
def _(p):
    prof = [(1.55 * cos(t), 0.75 + 1.5 * sin(t)) for t in [0.35 * pi * k / 8 for k in range(9)]]
    p.lathe(2, 2, [(0, 0.6), (1.6, 0.6), (1.68, 0.7)] + prof + [(0, prof[-1][1])], C, n=34)


@piece("grand", "ghtbellWood")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.5, 0), (1.6, 0.12), (1.6, 0.35), (1.3, 0.5), (1.3, 0.62), (0, 0.62)], C, n=32)


@piece("grand", "ghtbellSeat")
def _(p):
    p.puff(0.95, 0.95, 1.95, 3.05, 3.05, 2.6, C, e=0.8)


# ---- round rug

@piece("grand", "ghtrugRed")
def _(p):
    flat_disc(p, 4, 4, 3.8, 0, 0.12, n=48)


@piece("grand", "ghtrugGold")
def _(p):
    for a, b in ((3.35, 3.6), (1.95, 2.08)):
        p.lathe(4, 4, [(a, 0.1), (b, 0.1), (b, 0.17), (a, 0.17), (a, 0.1)], C, n=48)
    flat_star(p, 4, 4, 0.1, 0.18, 1.5, 0.5, 8, 0.0)


@piece("grand", "ghtrugGreen")
def _(p):
    for k in range(12):
        a = 2 * pi * k / 12
        flat_disc(p, 4 + 2.7 * cos(a), 4 + 2.7 * sin(a), 0.34, 0.1, 0.17, n=16)
    flat_disc(p, 4, 4, 0.5, 0.17, 0.2, n=20)
