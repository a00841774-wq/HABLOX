# Pop Star: a concert stage and its dressing room. The dance stage uses the
# tables and stools. Same rules as friday_sets.py.
#
# How to use: exec it with HERE set to this folder and call run("popstar").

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


def face(p, x, y, z, prof, n=28):
    """A round thing looking out at the room: (radius, how far out) points."""
    p.lathe(0, 0, prof, C, n=n, matrix=along(x, y, z, (1, 0, 0)))


# ---- star sofa

@piece("popstar", "popsofaVelvet")
def _(p):
    p.puff(0.5, 0.5, 0.45, 3.4, 7.5, 1.7, C, e=0.25)
    for a, b in ((0.85, 4.0), (4.0, 7.15)):
        cushion(p, 0.8, a, 1.3, 3.65, b, 2.6, soft=0.45)
    for y in (0.65, 7.35):
        cushion(p, 0.5, y - 0.4, 0.5, 3.5, y + 0.4, 3.3, soft=0.5)


@piece("popstar", "popsofaStar")
def _(p):
    for y in (2.2, 5.8):
        star_up(p, 0.75, y, 3.9, 2.0, 0.55, inner=0.58)


@piece("popstar", "popsofaGold")
def _(p):
    p.box(0.45, 0.45, 0.3, 3.5, 7.55, 0.6, C, bevel=0.1)
    for x in (0.8, 3.1):
        for y in (0.8, 7.2):
            p.lathe(x, y, [(0, 0), (0.16, 0), (0.24, 0.35), (0, 0.35)], C, n=12)
    for y in (2.2, 5.8):
        star_up(p, 1.1, y, 3.9, 0.62, 0.1)


# ---- drum stool

@piece("popstar", "popdrumShell")
def _(p):
    p.lathe(2, 2, [(0, 0.1), (1.5, 0.1), (1.5, 2.1), (0, 2.1)], C, n=34)


@piece("popstar", "popdrumSilver")
def _(p):
    for z in (0.2, 2.02):
        ring(p, 2, 2, z, 1.53, 0.15, n=34)
    for k in range(8):
        a = 2 * pi * (k + 0.5) / 8
        x, y = 2 + 1.62 * cos(a), 2 + 1.62 * sin(a)
        p.tube([(x, y, 0.2), (x, y, 2.0)], 0.05, C, n=6)
        p.puff(x - 0.14, y - 0.14, 0.85, x + 0.14, y + 0.14, 1.4, C, e=0.6, nu=8, nv=6)


@piece("popstar", "popdrumSeat")
def _(p):
    p.lathe(2, 2, [(0, 2.0), (1.42, 2.0), (1.46, 2.2), (1.38, 2.42), (1.15, 2.55), (0, 2.6)], C, n=32)


# ---- record table: a big record on a stand, with a light under its edge

@piece("popstar", "poprecDisc")
def _(p):
    p.lathe(2, 2, [(0, 2.75), (1.8, 2.75), (1.85, 2.82), (1.8, 2.9), (0, 2.9)], C, n=44)
    p.lathe(2, 2, [(0, 0), (1.0, 0), (0.95, 0.2), (0.3, 0.35), (0, 0.35)], C, n=28)


@piece("popstar", "poprecGroove")
def _(p):
    for r in (0.95, 1.25, 1.55):
        p.lathe(2, 2, [(r, 2.88), (r + 0.06, 2.88), (r + 0.06, 2.92), (r, 2.92), (r, 2.88)], C, n=44)


@piece("popstar", "poprecLabel")
def _(p):
    flat_disc(p, 2, 2, 0.68, 2.88, 2.94, n=28)


@piece("popstar", "poprecGlow")
def _(p):
    ring(p, 2, 2, 2.7, 1.72, 0.07, n=44)
    ring(p, 2, 2, 0.22, 0.9, 0.06, n=28)


@piece("popstar", "poprecSilver")
def _(p):
    p.lathe(2, 2, [(0, 0.3), (0.2, 0.3), (0.2, 2.5), (0.7, 2.76), (0, 2.76)], C, n=20)
    flat_disc(p, 2, 2, 0.1, 2.93, 3.0, n=12)


# ---- flight case table

@piece("popstar", "popcaseBody")
def _(p):
    p.box(0.5, 0.5, 0.55, 3.5, 7.5, 2.35, C, bevel=0.06)
    p.box(0.45, 0.45, 2.4, 3.55, 7.55, 2.8, C, bevel=0.06)


@piece("popstar", "popcaseSilver")
def _(p):
    for z in (0.55, 2.3, 2.45):
        for y in (0.42, 7.5):
            p.box(0.42, y, z, 3.58, y + 0.1, z + 0.12, C, bevel=0.02)
        for x in (0.42, 3.48):
            p.box(x, 0.42, z, x + 0.1, 7.58, z + 0.12, C, bevel=0.02)
    for x in (0.55, 3.45):
        for y in (0.55, 7.45):
            for z in (0.65, 2.75):
                ball(p, x, y, z, 0.22, nu=10, nv=8)
            p.box(x - 0.1, y - 0.1, 0.6, x + 0.1, y + 0.1, 2.35, C, bevel=0.02)
    for y in (2.0, 6.0):
        p.box(3.5, y - 0.25, 2.1, 3.64, y + 0.25, 2.65, C, bevel=0.04)
    p.tube([(3.5, 3.4, 1.0), (3.75, 3.5, 1.0), (3.75, 4.5, 1.0), (3.5, 4.6, 1.0)], 0.07, C, n=8)


@piece("popstar", "popcaseDark")
def _(p):
    for x in (0.95, 3.05):
        for y in (1.0, 7.0):
            p.lathe(0, 0, [(0, -0.14), (0.28, -0.14), (0.28, 0.14), (0, 0.14)], C, n=16, matrix=along(x, y, 0.28, (0, 1, 0)))
            p.box(x - 0.15, y - 0.2, 0.3, x + 0.15, y + 0.2, 0.58, C, bevel=0.03)


@piece("popstar", "popcaseStar")
def _(p):
    star_up(p, 3.52, 4, 1.65, 0.5, 0.06)
    flat_star(p, 2, 2.2, 2.78, 2.84, 1.0, 0.5, 5, 0.0)
    flat_star(p, 2, 5.6, 2.78, 2.84, 0.7, 0.5, 5, 0.6)


# ---- microphone

@piece("popstar", "popmicSilver")
def _(p):
    p.tube([(2, 2, 0.3), (2, 2, 5.4)], 0.1, C, n=12)
    p.lathe(2, 2, [(0, 3.1), (0.17, 3.1), (0.2, 3.3), (0.17, 3.5), (0, 3.5)], C, n=14)
    ball(p, 2.5, 2, 6.25, 0.44, nu=18, nv=12)


@piece("popstar", "popmicDark")
def _(p):
    p.lathe(0, 0, [(0, 0), (0.15, 0), (0.28, 1.05), (0.3, 1.15), (0, 1.15)], C, n=18, matrix=along(1.75, 2, 5.35, (0.6, 0, 0.72)))


@piece("popstar", "popmicStar")
def _(p):
    flat_star(p, 2, 2, 0, 0.35, 1.5, 0.55, 5, 0.0)
    ring(p, 2, 2, 0.4, 0.3, 0.1, n=18)


@piece("popstar", "popmicScarf")
def _(p):
    p.puff(1.75, 1.72, 4.55, 2.25, 2.28, 4.9, C, e=0.8, nu=12, nv=8)
    for y, z in ((1.75, 2.6), (2.25, 2.1)):
        p.box(1.98, y - 0.2, z, 2.22, y + 0.2, 4.75, C, bevel=0.07, rot=("X", 5 if y < 2 else -5))


# ---- mirror ball on a stand

def tiles(p, x, y, z, r, rows, pick):
    """The little mirrors of a mirror ball; pick says which of three colours."""
    k = 0
    for i in range(rows):
        t = pi * (i + 0.5) / rows - pi / 2
        n = max(5, int(2 * rows * cos(t)))
        for j in range(n):
            k += 1
            if (i * 2 + j) % 3 != pick:
                continue
            a = 2 * pi * j / n
            w, h = pi * r * cos(t) / n * 0.9, pi * r / rows / 2 * 0.9
            b = bmesh.new()
            o, u, v = Vector((cos(t) * cos(a), cos(t) * sin(a), sin(t))), Vector((-sin(a), cos(a), 0)), Vector((-sin(t) * cos(a), -sin(t) * sin(a), cos(t)))
            c = Vector((x, y, z)) + o * r
            b.faces.new([b.verts.new(c + u * su * w + v * sv * h) for su, sv in ((-1, -1), (1, -1), (1, 1), (-1, 1))])
            p._take(b, C, Matrix.Identity(4))


@piece("popstar", "popballCore")
def _(p):
    ball(p, 2, 2, 4.3, 1.5, nu=28, nv=18)


for _k, _n in enumerate(("popballPink", "popballBlue", "popballWhite")):
    def _make(k):
        def draw(p):
            tiles(p, 2, 2, 4.3, 1.55, 12, k)
        return draw
    piece("popstar", _n)(_make(_k))


@piece("popstar", "popballStand")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.3, 0), (1.3, 0.15), (0.9, 0.35), (0.25, 0.5), (0.18, 1.2), (0.18, 2.7), (0.5, 2.9), (0, 2.9)], C, n=28)
    p.lathe(2, 2, [(0, 5.75), (0.3, 5.75), (0.3, 5.95), (0.1, 6.05), (0, 6.1)], C, n=16)


# ---- tower of speakers

@piece("popstar", "popampBody")
def _(p):
    p.box(0.4, 0.3, 0.15, 3.1, 3.7, 3.9, C, bevel=0.15)
    p.box(0.55, 0.5, 3.95, 2.95, 3.5, 6.5, C, bevel=0.15)


@piece("popstar", "popampGlow")
def _(p):
    for z, r in ((2.0, 1.4), (5.3, 1.0)):
        face(p, 3.05 if z < 3 else 2.9, 2, z, [(r, 0), (r + 0.12, 0), (r + 0.12, 0.16), (r, 0.16), (r, 0)], n=36)


@piece("popstar", "popampCone")
def _(p):
    for z, r in ((2.0, 1.4), (5.3, 1.0)):
        face(p, 3.0 if z < 3 else 2.85, 2, z, [(0, 0), (r, 0), (r, 0.12), (r * 0.8, 0.14), (r * 0.35, 0.1), (0, 0.1)], n=32)


@piece("popstar", "popampSilver")
def _(p):
    for z, r in ((2.0, 0.5), (5.3, 0.36)):
        face(p, 3.08 if z < 3 else 2.93, 2, z, [(r, 0), (r * 0.8, 0.16), (r * 0.4, 0.24), (0, 0.27)], n=22)
    for y in (0.65, 3.35):
        for z in (0.5, 3.5):
            ball(p, 3.1, y, z, 0.1, nu=8, nv=6)
    p.tube([(1.75, 1.2, 6.45), (1.75, 1.3, 6.8), (1.75, 2.7, 6.8), (1.75, 2.8, 6.45)], 0.1, C, n=8)


# ---- dressing table with bulbs round the mirror

@piece("popstar", "popdressWood")
def _(p):
    p.box(0.3, 0.4, 2.7, 3.4, 7.6, 3.05, C, bevel=0.1)
    for a, b in ((0.5, 2.5), (5.5, 7.5)):
        p.box(0.4, a, 0.3, 3.2, b, 2.75, C, bevel=0.08)
        for x in (0.7, 2.9):
            for y in (a + 0.3, b - 0.3):
                p.lathe(x, y, [(0, 0), (0.12, 0), (0.2, 0.35), (0, 0.35)], C, n=10)
    p.box(0.3, 1.1, 3.0, 0.75, 6.9, 7.1, C, bevel=0.2)


@piece("popstar", "popdressMirror")
def _(p):
    p.box(0.7, 1.75, 3.6, 0.82, 6.25, 6.5, C, bevel=0.04)


@piece("popstar", "popdressBulb")
def _(p):
    spots = [(y, z) for y in (1.42, 6.58) for z in (3.75, 4.6, 5.45, 6.3)] + [(y, 6.8) for y in (2.1, 3.05, 4.0, 4.95, 5.9)]
    for y, z in spots:
        ball(p, 0.85, y, z, 0.2, nu=10, nv=8)


@piece("popstar", "popdressGold")
def _(p):
    for y in (1.5, 6.5):
        for z in (0.95, 2.05):
            ball(p, 3.28, y, z, 0.15, nu=10, nv=8)
    star_up(p, 0.6, 4, 7.35, 0.65, 0.2)
    p.lathe(2.2, 1.5, [(0, 3.03), (0.3, 3.03), (0.3, 3.75), (0.1, 3.85), (0.1, 4.1), (0, 4.1)], C, n=16)


@piece("popstar", "popdressPink")
def _(p):
    p.lathe(2.3, 2.6, [(0, 3.03), (0.35, 3.03), (0.4, 3.1), (0.4, 3.35), (0, 3.4)], C, n=18)
    ball(p, 2.3, 2.6, 3.5, 0.3, squash=0.6, nu=12, nv=8)
    for a, b in ((0.5, 2.5), (5.5, 7.5)):
        for z in (0.5, 1.6):
            p.box(3.16, a + 0.15, z, 3.24, b - 0.15, z + 0.92, C, bevel=0.03)


@piece("popstar", "popdressDark")
def _(p):
    # a hairbrush and sunglasses
    p.puff(1.8, 5.5, 3.02, 2.4, 6.4, 3.25, C, e=0.7, nu=14, nv=8)
    p.tube([(2.1, 5.55, 3.14), (2.1, 4.8, 3.14)], 0.1, C, n=8)
    for y in (3.65, 4.25):
        p.lathe(0, 0, [(0, 0), (0.27, 0), (0.27, 0.08), (0, 0.08)], C, n=16, matrix=along(2.7, y, 3.3, (1, 0, 0.3)))
    p.box(2.68, 3.85, 3.36, 2.78, 4.05, 3.44, C, bevel=0.02)


# ---- costume rail

@piece("popstar", "poprailSilver")
def _(p):
    p.tube([(1.9, 0.6, 0.45), (1.9, 0.6, 6.4), (1.9, 0.9, 6.7), (1.9, 7.1, 6.7), (1.9, 7.4, 6.4), (1.9, 7.4, 0.45)], 0.13, C, n=12)
    p.tube([(1.9, 0.6, 0.75), (1.9, 7.4, 0.75)], 0.1, C, n=8)
    for y in (0.6, 7.4):
        p.tube([(0.8, y, 0.5), (3.0, y, 0.5)], 0.13, C, n=10)
        for x in (0.8, 3.0):
            ball(p, x, y, 0.24, 0.24, nu=12, nv=8)
    for y in (1.6, 3.2, 4.8, 6.4):
        p.tube([(1.9, y, 6.85), (1.9, y, 6.1), (1.9, y - 0.55, 5.8)], 0.05, C, n=6)
        p.tube([(1.9, y, 6.1), (1.9, y + 0.55, 5.8)], 0.05, C, n=6)


def outfit(p, y, kind):
    if kind == "jacket":
        p.puff(1.45, y - 0.65, 3.6, 2.35, y + 0.65, 5.95, C, e=0.4, nu=16, nv=10)
        for s in (-1, 1):
            p.tube([(1.9, y + s * 0.6, 5.65), (1.95, y + s * 0.8, 4.8), (2.0, y + s * 0.75, 3.7)], 0.22, C, n=10)
    else:
        p.lathe(1.9, y, [(0, 2.2), (0.85, 2.2), (0.78, 2.4), (0.42, 4.5), (0.4, 4.7), (0.52, 5.3), (0.42, 5.8), (0, 5.85)], C, n=18)


@piece("popstar", "poprailPink")
def _(p):
    outfit(p, 1.6, "dress")


@piece("popstar", "poprailGold")
def _(p):
    outfit(p, 3.2, "jacket")
    ring(p, 1.9, 1.6, 4.6, 0.43, 0.08, n=20)
    star_up(p, 2.4, 4.8, 5.0, 0.36, 0.08)


@piece("popstar", "poprailPurple")
def _(p):
    outfit(p, 4.8, "jacket")


@piece("popstar", "poprailBlue")
def _(p):
    outfit(p, 6.4, "dress")


# ---- star guitar on a stand

@piece("popstar", "popguitBody")
def _(p):
    star_up(p, 1.9, 2, 2.6, 1.75, 0.5, inner=0.6)


@piece("popstar", "popguitNeck")
def _(p):
    p.box(1.95, 1.8, 2.9, 2.3, 2.2, 6.8, C, bevel=0.05)
    slab(p, [(1.72, 6.7), (2.28, 6.7), (2.5, 7.8), (2.1, 7.6), (1.5, 7.9)], 1.95, 2.25)


@piece("popstar", "popguitSilver")
def _(p):
    for z in (1.9, 2.5):
        p.box(2.2, 1.6, z, 2.42, 2.4, z + 0.28, C, bevel=0.04)
    for k in range(3):
        y = 1.9 + 0.1 * k
        p.tube([(2.4, y, 1.8), (2.36, y, 6.9)], 0.02, C, n=4)
    for k in range(6):
        z = 3.9 + 0.48 * k
        p.box(2.28, 1.8, z, 2.33, 2.2, z + 0.05, C, bevel=0.01)
    for z in (7.0, 7.4):
        for y in (1.5, 2.55):
            ball(p, 2.1, y, z, 0.11, nu=8, nv=6)
    ball(p, 2.3, 2.75, 2.0, 0.14, nu=8, nv=6)


@piece("popstar", "popguitStand")
def _(p):
    for y in (1.1, 2.9):
        p.tube([(1.5, 2, 4.2), (1.4, y, 1.0), (2.6, y, 0.95), (2.8, y, 1.3)], 0.1, C, n=8)
        p.tube([(1.4, y, 1.0), (1.8, y + (0.3 if y > 2 else -0.3), 0.1)], 0.1, C, n=8)
    p.tube([(1.5, 2, 4.2), (0.5, 2, 0.1)], 0.1, C, n=8)
    p.tube([(1.4, 1.1, 1.0), (1.4, 2.9, 1.0)], 0.08, C, n=8)


# ---- row of stage lights

@piece("popstar", "popbarTruss")
def _(p):
    for y in (0.6, 7.4):
        p.lathe(2, y, [(0, 0), (0.6, 0), (0.6, 0.15), (0.2, 0.35), (0, 0.35)], C, n=20)
        p.tube([(2, y, 0.2), (2, y, 7.0)], 0.14, C, n=10)
    for x, z in ((1.75, 7.1), (2.25, 7.1), (2.0, 7.55)):
        p.tube([(x, 0.4, z), (x, 7.6, z)], 0.08, C, n=8)
    for k in range(10):
        a, b = 0.6 + 0.68 * k, 0.6 + 0.68 * (k + 1)
        p.tube([(1.75, a, 7.1), (2.0, (a + b) / 2, 7.55), (2.25, b, 7.1)], 0.045, C, n=6)


@piece("popstar", "popbarDark")
def _(p):
    for k in range(4):
        y = 1.3 + 1.8 * k
        p.lathe(0, 0, [(0, 0), (0.35, 0), (0.45, 0.3), (0.5, 1.1), (0.6, 1.25), (0.5, 1.25), (0.4, 1.0), (0, 1.0)], C, n=20, matrix=along(1.7, y, 6.55, (0.75, 0, -0.5)))
        p.tube([(2, y, 7.1), (2, y, 6.5)], 0.1, C, n=8)


def lens(p, k):
    y = 1.3 + 1.8 * k
    p.lathe(0, 0, [(0, 1.0), (0.46, 1.0), (0.4, 1.2), (0.22, 1.3), (0, 1.33)], C, n=20, matrix=along(1.7, y, 6.55, (0.75, 0, -0.5)))


@piece("popstar", "popbarPink")
def _(p):
    lens(p, 0)
    lens(p, 2)


@piece("popstar", "popbarBlue")
def _(p):
    lens(p, 1)
    lens(p, 3)


# ---- gold record on an easel

@piece("popstar", "popgoldEasel")
def _(p):
    for y in (0.7, 3.3):
        p.tube([(2.6, y, 0.1), (1.5, 2 + (y - 2) * 0.2, 6.6)], 0.13, C, n=8)
    p.tube([(1.5, 2, 6.5), (0.4, 2, 0.1)], 0.12, C, n=8)
    p.box(2.15, 0.6, 2.0, 2.75, 3.4, 2.2, C, bevel=0.05)


@piece("popstar", "popgoldFrame")
def _(p):
    p.box(2.15, 0.45, 2.2, 2.35, 3.55, 5.9, C, bevel=0.06)


@piece("popstar", "popgoldMat")
def _(p):
    p.box(2.32, 0.75, 2.5, 2.42, 3.25, 5.6, C, bevel=0.03)


@piece("popstar", "popgoldDisc")
def _(p):
    face(p, 2.4, 2, 4.35, [(0, 0), (1.08, 0), (1.08, 0.08), (0, 0.08)], n=40)
    p.box(2.4, 1.3, 2.7, 2.48, 2.7, 3.05, C, bevel=0.03)


@piece("popstar", "popgoldLabel")
def _(p):
    face(p, 2.47, 2, 4.35, [(0, 0), (0.38, 0), (0.38, 0.05), (0, 0.05)], n=24)
    for r in (0.6, 0.82):
        face(p, 2.46, 2, 4.35, [(r, 0), (r + 0.04, 0), (r + 0.04, 0.04), (r, 0.04), (r, 0)], n=40)


# ---- star rug

@piece("popstar", "poprugPurple")
def _(p):
    flat_star(p, 4, 4, 0, 0.12, 3.95, 0.62, 5, 0.0)


@piece("popstar", "poprugPink")
def _(p):
    flat_star(p, 4, 4, 0.1, 0.16, 3.1, 0.62, 5, 0.0)


@piece("popstar", "poprugGold")
def _(p):
    flat_star(p, 4, 4, 0.14, 0.2, 1.5, 0.55, 5, 0.0)
