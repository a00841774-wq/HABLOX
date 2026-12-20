# The styles that arrive one Friday at a time (src/shared/Sets.luau says when).
# Same rules as more_sets.py: plain-colour parts, 1 unit = 1 stud, a piece
# faces +X with its back at x = 0, one tile is 4 by 4.
#
# How to use: exec it with HERE set to this folder and call run("toys").

import math
import os

import bmesh

HERE = globals().get("HERE") or os.path.dirname(os.path.abspath(__file__))
MORE = {"__name__": "more_sets", "HERE": HERE}
with open(os.path.join(HERE, "more_sets.py")) as _f:
    exec(compile(_f.read(), "more_sets.py", "exec"), MORE)

C, piece, ball, cushion, slab, ring, run, along, spun, flat_disc, flat_star, posts = (
    MORE[k] for k in ("C", "piece", "ball", "cushion", "slab", "ring", "run", "along", "spun", "flat_disc", "flat_star", "posts"))
pi, sin, cos = math.pi, math.sin, math.cos


# =============================================================== TOY SHOP
# Toys as big as furniture: felt, painted wood and bright plain colours.

# ---- a teddy bear that is a sofa

@piece("toys", "toysofaFur")
def _(p):
    p.puff(0.7, 1.1, 0.25, 3.75, 6.9, 2.15, C, e=0.5)
    p.puff(0.25, 0.9, 1.0, 1.75, 7.1, 4.7, C, e=0.65)
    p.puff(0.2, 2.35, 4.1, 2.1, 5.65, 6.9, C, e=0.9)
    for s in (-1, 1):
        ball(p, 1.05, 4 + s * 1.35, 6.7, 0.62)
        p.puff(0.6, 4 + s * 3.15 - 0.75, 0.2, 3.7, 4 + s * 3.15 + 0.75, 3.15, C, e=0.7)


@piece("toys", "toysofaLight")
def _(p):
    p.puff(1.55, 3.3, 4.45, 2.45, 4.7, 5.5, C, e=0.9)
    p.puff(1.35, 2.5, 2.0, 1.9, 5.5, 4.3, C, e=0.85)
    for s in (-1, 1):
        p.puff(1.45, 4 + s * 1.35 - 0.36, 6.35, 1.75, 4 + s * 1.35 + 0.36, 7.05, C, e=0.95)
        p.puff(3.5, 4 + s * 3.15 - 0.5, 1.1, 3.85, 4 + s * 3.15 + 0.5, 2.4, C, e=0.95)


@piece("toys", "toysofaDark")
def _(p):
    p.puff(2.3, 3.72, 5.1, 2.6, 4.28, 5.5, C, e=0.9)
    for s in (-1, 1):
        ball(p, 1.98, 4 + s * 0.62, 5.95, 0.2)


@piece("toys", "toysofaBow")
def _(p):
    for s in (-1, 1):
        p.puff(1.6, 4 + s * 0.65 - 0.5, 3.85, 2.2, 4 + s * 0.65 + 0.5, 4.65, C, e=0.6)
    ball(p, 1.98, 4, 4.25, 0.3)


# ---- alphabet block

@piece("toys", "toyblockFace")
def _(p):
    p.box(0.62, 0.62, 0.12, 3.38, 3.38, 2.4, C, bevel=0.05)


@piece("toys", "toyblockEdge")
def _(p):
    a, b, w = 0.5, 3.5, 0.34
    for z0 in (0.0, 2.2):
        for y in (a, b - w):
            p.box(a, y, z0, b, y + w, z0 + w, C, bevel=0.07)
            p.box(y, a, z0, y + w, b, z0 + w, C, bevel=0.07)
    for x in (a, b - w):
        for y in (a, b - w):
            p.box(x, y, 0, x + w, y + w, 2.54, C, bevel=0.07)


@piece("toys", "toyblockLetter")
def _(p):
    # an A on the front, a star on the top
    for pts in ([(1.25, 0.6), (1.6, 0.6), (2.16, 2.0), (1.84, 2.0)], [(2.75, 0.6), (2.4, 0.6), (1.84, 2.0), (2.16, 2.0)], [(1.55, 0.98), (2.45, 0.98), (2.35, 1.25), (1.65, 1.25)]):
        slab(p, pts, 3.3, 3.5)
    flat_star(p, 2, 2, 2.38, 2.5, 0.95, 0.5, 5, 0.0)


# ---- the train table: the train runs round and round

@piece("toys", "toytrainWood")
def _(p):
    posts(p, ((0.8, 0.8), (0.8, 7.2), (7.2, 0.8), (7.2, 7.2)), 0, 2.2, w=0.6, bevel=0.12)
    p.box(0.3, 0.3, 2.0, 7.7, 7.7, 2.45, C, bevel=0.12)
    for a, b in ((0.3, 0.62), (7.38, 7.7)):
        p.box(a, 0.3, 2.3, b, 7.7, 2.85, C, bevel=0.1)
        p.box(0.3, a, 2.3, 7.7, b, 2.85, C, bevel=0.1)


@piece("toys", "toytrainGrass")
def _(p):
    p.box(0.6, 0.6, 2.4, 7.4, 7.4, 2.55, C, bevel=0.02)
    p.puff(3.0, 2.9, 2.2, 5.1, 5.0, 3.5, C, e=0.95)


@piece("toys", "toytrainTree")
def _(p):
    for x, y, h in ((4.9, 4.9, 1.2), (3.1, 5.1, 0.95), (5.2, 3.2, 0.85)):
        p.lathe(x, y, [(0, 2.55), (0.5, 2.6), (0.22, 2.8 + h * 0.6), (0.38, 2.8 + h * 0.6), (0, 2.8 + h * 1.5)], C, n=10)


@piece("toys", "toytrainTrack")
def _(p):
    for r in (2.45, 2.95):
        p.lathe(4, 4, [(r - 0.07, 2.6), (r + 0.07, 2.6), (r + 0.07, 2.74), (r - 0.07, 2.74), (r - 0.07, 2.6)], C, n=40)
    for k in range(26):
        a = 2 * pi * k / 26
        p.tube([(4 + 2.25 * cos(a), 4 + 2.25 * sin(a), 2.6), (4 + 3.15 * cos(a), 4 + 3.15 * sin(a), 2.6)], 0.09, C, n=5)


def train(part):
    """Two little trains, one across from the other, so they turn evenly."""
    out = []
    for half in (0, pi):
        for k in range(3):
            out.append((half + part[0] - k * part[1], k))
    return out


def wagon(p, a, u0, u1, v0, v1, z0, z1, bevel=0.08):
    """A block on the track at angle a: u along the rail, v outwards."""
    before = len(p.bm.verts)
    p.box(u0, v0, z0, u1, v1, z1, C, bevel=bevel)
    turn(p, before, a)


def turn(p, before, a):
    from mathutils import Matrix
    m = Matrix.Translation((4 + 2.7 * cos(a), 4 + 2.7 * sin(a), 0)) @ Matrix.Rotation(a + pi / 2, 4, "Z")
    p.bm.verts.ensure_lookup_table()
    for v in list(p.bm.verts)[before:]:
        v.co.y = -v.co.y  # (the builder keeps y upside down)
        v.co = m @ v.co
        v.co.y = -v.co.y


SPOTS = (0.9, 0.42)


@piece("toys", "toytrainRed")
def _(p):
    for a, k in train(SPOTS):
        if k == 0:
            before = len(p.bm.verts)
            spun(p, (-0.1, 0, 3.22), (1, 0, 0), [(0, 0), (0.3, 0), (0.3, 0.7), (0, 0.74)], n=14)
            turn(p, before, a)
            wagon(p, a, -0.5, 0.0, -0.34, 0.34, 2.9, 3.85)


@piece("toys", "toytrainBlue")
def _(p):
    for a, k in train(SPOTS):
        if k == 1:
            wagon(p, a, -0.48, 0.48, -0.34, 0.34, 2.92, 3.45)
        elif k == 0:
            wagon(p, a, -0.6, 0.08, -0.42, 0.42, 3.82, 3.97)


@piece("toys", "toytrainYellow")
def _(p):
    for a, k in train(SPOTS):
        if k == 2:
            wagon(p, a, -0.48, 0.48, -0.34, 0.34, 2.92, 3.45)
        elif k == 0:
            before = len(p.bm.verts)
            p.lathe(0.42, 0, [(0, 3.45), (0.1, 3.45), (0.2, 3.95), (0, 3.95)], C, n=12)
            turn(p, before, a)
        else:
            before = len(p.bm.verts)
            for u in (-0.22, 0.22):
                ball(p, u, 0, 3.5, 0.24, nu=10, nv=7)
            turn(p, before, a)


@piece("toys", "toytrainWheel")
def _(p):
    for a, k in train(SPOTS):
        before = len(p.bm.verts)
        for u in (-0.3, 0.32):
            for v in (-0.4, 0.28):
                spun(p, (u, v, 2.9), (0, 1, 0), [(0, 0), (0.17, 0), (0.17, 0.12), (0, 0.12)], n=10)
        turn(p, before, a)


# ---- rocking horse

@piece("toys", "toyhorseRocker")
def _(p):
    for y in (1.15, 2.85):
        arc = [(2 + 3.4 * sin(t), y, 3.52 - 3.4 * cos(t)) for t in [(-0.58 + 1.16 * k / 12) for k in range(13)]]
        p.tube(arc, 0.17, C, n=8)
    for x, z in ((0.9, 0.3), (3.1, 0.3)):
        p.tube([(x, 1.1, z + 0.1), (x, 2.9, z + 0.1)], 0.13, C, n=8)


@piece("toys", "toyhorseBody")
def _(p):
    p.puff(0.65, 1.25, 1.75, 3.2, 2.75, 3.1, C, e=0.75)
    for x, fx in ((1.0, 0.75), (2.85, 3.15)):
        for y in (1.15, 2.85):
            p.tube([(x, 2 + (y - 2) * 0.6, 2.2), (fx, y, 0.45)], 0.24, C, n=9)
    p.tube([(2.7, 2, 2.6), (3.05, 2, 3.6), (3.1, 2, 4.35)], 0.46, C, n=12)
    p.puff(2.45, 1.4, 3.75, 3.7, 2.6, 5.0, C, e=0.9)
    p.puff(3.0, 1.5, 3.55, 4.0, 2.5, 4.35, C, e=0.85)
    for y in (1.75, 2.25):
        p.lathe(2.95, y, [(0, 4.7), (0.2, 4.7), (0, 5.45)], C, n=8)


@piece("toys", "toyhorseMane")
def _(p):
    for k in range(6):
        t = k / 5
        ball(p, 2.75 - 0.42 * sin(t * pi * 0.75), 2, 5.1 - 2.0 * t, 0.36, nu=11, nv=8)
    p.tube([(0.75, 2, 2.75), (0.35, 2, 2.6), (0.2, 2, 1.7)], 0.22, C, n=9)
    ball(p, 0.2, 2, 1.6, 0.26, nu=10, nv=7)


@piece("toys", "toyhorseSaddle")
def _(p):
    p.puff(1.1, 1.12, 2.55, 2.45, 2.88, 3.3, C, e=0.5)
    p.tube([(3.0, 1.2, 4.15), (3.0, 2.8, 4.15)], 0.11, C, n=8)
    for y in (1.2, 2.8):
        ball(p, 3.0, y, 4.15, 0.17, nu=9, nv=6)


@piece("toys", "toyhorseEye")
def _(p):
    for y in (1.6, 2.4):
        ball(p, 3.55, y, 4.6, 0.15, nu=10, nv=7)
    for y in (1.78, 2.22):
        ball(p, 3.97, y, 4.05, 0.07, nu=8, nv=6)


# ---- jack-in-the-box

@piece("toys", "toyjackBox")
def _(p):
    p.box(0.6, 0.6, 0.0, 3.4, 3.4, 2.6, C, bevel=0.1)


@piece("toys", "toyjackTrim")
def _(p):
    for z in (0.0, 2.35):
        p.box(0.48, 0.48, z, 3.52, 3.52, z + 0.32, C, bevel=0.08)
    flat = along(3.38, 2, 1.45, (1, 0, 0))
    p.lathe(0, 0, [(0, 0), (0.75, 0), (0.75, 0.1), (0, 0.1)], C, n=20, matrix=flat)
    # the lid, thrown open, and the handle
    p.box(0.28, 0.5, 2.6, 0.5, 3.5, 5.3, C, bevel=0.08, rot=("Y", -12))
    p.tube([(2, 3.4, 1.5), (2, 3.75, 1.5), (2, 3.75, 2.1), (2, 3.98, 2.1)], 0.09, C, n=7)


@piece("toys", "toyjackSpring")
def _(p):
    pts = [(2 + 0.5 * cos(k * pi / 6), 2 + 0.5 * sin(k * pi / 6), 2.5 + k * 0.034) for k in range(49)]
    p.tube(pts, 0.09, C, n=6)


@piece("toys", "toyjackFace")
def _(p):
    ball(p, 2, 2, 4.9, 0.95, nu=20, nv=14)


@piece("toys", "toyjackHat")
def _(p):
    ring(p, 2, 2, 5.5, 0.72, 0.2, n=20)
    for s in (-1, 1):
        p.tube([(2, 2 + s * 0.2, 5.55), (2, 2 + s * 0.7, 6.4), (2, 2 + s * 1.35, 6.35), (2, 2 + s * 1.5, 5.9)], 0.3, C, n=10)
    p.puff(1.35, 1.35, 5.3, 2.65, 2.65, 6.3, C, e=0.9)
    flat_star(p, 2, 2, 3.9, 4.15, 1.35, 0.66, 8, 0.2)


@piece("toys", "toyjackBell")
def _(p):
    for s in (-1, 1):
        ball(p, 2, 2 + s * 1.5, 5.65, 0.26, nu=12, nv=8)
    star = [(2 + 0.62 * (1 if k % 2 == 0 else 0.48) * sin(pi * k / 5), 1.45 + 0.62 * (1 if k % 2 == 0 else 0.48) * cos(pi * k / 5)) for k in range(10)]
    slab(p, star, 3.42, 3.56)


@piece("toys", "toyjackSmile")
def _(p):
    for s in (-1, 1):
        ball(p, 2.86, 2 + s * 0.33, 5.05, 0.13, nu=9, nv=6)
    p.tube([(2 + 0.94 * cos(t * 0.42) * cos(0.3), 2 + 0.94 * sin(t * 0.42), 4.62 + 0.13 * t * t) for t in (-1, -0.5, 0, 0.5, 1)], 0.06, C, n=6)


# ---- wind-up robot

@piece("toys", "toyrobotBody")
def _(p):
    p.box(1.1, 0.85, 1.2, 2.9, 3.15, 3.5, C, bevel=0.2)
    p.box(1.2, 1.0, 3.75, 2.8, 3.0, 5.2, C, bevel=0.22)


@piece("toys", "toyrobotRed")
def _(p):
    for y in (0.9, 2.2):
        p.box(1.0, y, 0.0, 3.2, y + 0.9, 0.55, C, bevel=0.16)
    for s in (-1, 1):
        ball(p, 2, 2 + s * 1.25, 3.05, 0.36)
        p.puff(2.55, 2 + s * 1.42 - 0.34, 1.85, 3.3, 2 + s * 1.42 + 0.34, 2.55, C, e=0.8)
        spun(p, (2, 2 + s * 1.0, 4.5), (0, s, 0), [(0, 0), (0.36, 0), (0.28, 0.25), (0, 0.25)], n=14)
    ball(p, 2, 2, 5.95, 0.24)


@piece("toys", "toyrobotGrey")
def _(p):
    for y in (1.35, 2.65):
        p.lathe(2, y, [(0, 0.5), (0.26, 0.5), (0.26, 1.25), (0, 1.25)], C, n=12)
    p.lathe(2, 2, [(0, 3.45), (0.5, 3.45), (0.5, 3.8), (0, 3.8)], C, n=16)
    p.tube([(2, 2, 5.15), (2, 2, 5.85)], 0.09, C, n=7)
    for s in (-1, 1):
        p.tube([(2, 2 + s * 1.3, 3.05), (2.2, 2 + s * 1.5, 2.45), (2.8, 2 + s * 1.42, 2.2)], 0.17, C, n=8)
    p.box(2.85, 1.2, 1.6, 2.98, 2.8, 2.5, C, bevel=0.04)
    p.box(2.75, 1.45, 4.0, 2.86, 2.55, 4.2, C, bevel=0.03)


@piece("toys", "toyrobotGlow")
def _(p):
    for s in (-1, 1):
        spun(p, (2.76, 2 + s * 0.45, 4.65), (1, 0, 0), [(0, 0), (0.29, 0), (0.24, 0.14), (0, 0.14)], n=16)
    for k in range(3):
        spun(p, (2.86, 1.55 + k * 0.45, 2.95), (1, 0, 0), [(0, 0), (0.14, 0), (0.1, 0.1), (0, 0.1)], n=12)


@piece("toys", "toyrobotKey")
def _(p):
    p.tube([(1.15, 2, 2.4), (0.55, 2, 2.4)], 0.1, C, n=8)
    for s in (-1, 1):
        pts = [(0.5, 2 + s * 0.42 + 0.34 * cos(2 * pi * k / 12), 2.4 + 0.34 * sin(2 * pi * k / 12)) for k in range(13)]
        p.tube(pts, 0.1, C, n=7)


# ---- dollhouse

@piece("toys", "toyhouseWall")
def _(p):
    p.box(0.3, 0.4, 0.3, 0.55, 7.6, 5.0, C, bevel=0.04)
    slab(p, [(0.4, 5.0), (7.6, 5.0), (4.0, 8.0)], 0.3, 0.55)
    for y in (0.4, 7.35):
        p.box(0.3, y, 0.3, 3.2, y + 0.25, 5.0, C, bevel=0.04)


@piece("toys", "toyhouseWhite")
def _(p):
    p.box(0.1, 0.1, 0.0, 3.6, 7.9, 0.35, C, bevel=0.08)
    p.box(0.3, 0.4, 2.55, 3.2, 7.6, 2.75, C, bevel=0.04)
    p.box(0.3, 0.3, 4.9, 3.3, 7.7, 5.1, C, bevel=0.04)
    p.box(0.5, 3.9, 0.3, 3.1, 4.1, 4.95, C, bevel=0.04)
    for y, z in ((1.6, 1.2), (5.6, 1.2), (1.6, 3.5), (5.6, 3.5)):  # window frames
        p.box(0.54, y, z, 0.64, y + 1.0, z + 1.0, C, bevel=0.02)


@piece("toys", "toyhouseRoof")
def _(p):
    for s in (-1, 1):
        n = 5
        for k in range(n):
            t0, t1 = k / n, (k + 1) / n + 0.05
            y0, y1 = 4 + s * (4.0 - 4.0 * t0), 4 + s * (4.0 - 4.0 * min(t1, 1.0))
            z0, z1 = 5.0 + 3.35 * t0, 5.0 + 3.35 * min(t1, 1.0)
            slab(p, ([(y0, z0), (y1, z1), (y1, z1 + 0.22), (y0, z0 + 0.34)])[::s], 0.1, 3.5)
    p.box(1.2, 5.7, 6.6, 2.0, 6.5, 8.4, C, bevel=0.06)


@piece("toys", "toyhouseGlow")
def _(p):
    for y, z in ((1.6, 1.2), (5.6, 1.2), (1.6, 3.5), (5.6, 3.5)):
        for a in (0.1, 0.54):
            for b in (0.1, 0.54):
                p.box(0.6, y + a, z + b, 0.69, y + a + 0.36, z + b + 0.36, C, bevel=0)
    spun(p, (0.56, 4, 6.4), (1, 0, 0), [(0, 0), (0.5, 0), (0.5, 0.08), (0, 0.08)], n=18)


@piece("toys", "toyhouseRed")
def _(p):
    # a sofa, a little stool and a bedroom chair
    p.box(1.0, 0.9, 0.35, 2.1, 3.2, 0.85, C, bevel=0.12)
    p.box(0.9, 0.9, 0.35, 1.25, 3.2, 1.4, C, bevel=0.12)
    p.puff(1.5, 6.4, 2.75, 2.4, 7.2, 3.35, C, e=0.5)
    p.box(1.0, 0.95, 2.75, 1.9, 2.0, 3.2, C, bevel=0.1)


@piece("toys", "toyhouseBlue")
def _(p):
    p.lathe(1.9, 5.8, [(0, 1.1), (0.75, 1.1), (0.75, 1.25), (0, 1.25)], C, n=18)
    p.lathe(1.9, 5.8, [(0, 0.35), (0.35, 0.35), (0.12, 0.5), (0.12, 1.1), (0, 1.1)], C, n=12)
    p.box(0.7, 2.5, 2.75, 1.4, 3.6, 4.5, C, bevel=0.06)
    p.box(0.7, 4.5, 2.75, 1.5, 5.4, 3.5, C, bevel=0.08)


# ---- toy chest, so full that it doesn't shut

@piece("toys", "toychestWood")
def _(p):
    p.box(0.6, 0.5, 0.2, 3.5, 7.5, 2.05, C, bevel=0.06)
    p.box(0.25, 0.4, 2.5, 0.55, 7.6, 4.9, C, bevel=0.1, rot=("Y", -10))


@piece("toys", "toychestTrim")
def _(p):
    for y in (0.4, 7.2):
        p.box(0.5, y, 0.0, 3.6, y + 0.4, 2.6, C, bevel=0.08)
    for x in (0.5, 3.28):
        p.box(x, 0.4, 2.0, x + 0.32, 7.6, 2.6, C, bevel=0.08)
    p.box(0.5, 0.4, 0.0, 3.6, 7.6, 0.3, C, bevel=0.08)


@piece("toys", "toychestStar")
def _(p):
    for cy in (2.2, 4.0, 5.8):
        star = [(cy + 0.55 * (1 if k % 2 == 0 else 0.48) * sin(pi * k / 5), 1.4 + 0.55 * (1 if k % 2 == 0 else 0.48) * cos(pi * k / 5)) for k in range(10)]
        slab(p, star, 3.48, 3.62)
    p.box(1.4, 4.6, 2.05, 2.6, 5.8, 3.3, C, bevel=0.1, rot=("Z", 20))


@piece("toys", "toychestRed")
def _(p):
    ball(p, 2.1, 1.75, 2.95, 1.05, nu=20, nv=14)
    p.lathe(2.3, 6.5, [(0, 2.0), (0.55, 2.0), (0.55, 3.3), (0.35, 3.7), (0, 4.4)], C, n=14)


@piece("toys", "toychestBlue")
def _(p):
    # a paper-thin plane and a bunny's ears
    p.tube([(1.2, 3.3, 3.0), (2.9, 3.6, 4.1)], 0.28, C, n=10)
    p.box(1.95, 2.3, 3.45, 2.5, 4.7, 3.6, C, bevel=0.05, rot=("Y", -30))
    p.box(1.1, 2.85, 2.95, 1.45, 3.8, 3.07, C, bevel=0.03)
    p.box(1.15, 3.27, 3.0, 1.45, 3.4, 3.65, C, bevel=0.03)


# ---- nutcracker

@piece("toys", "toynutRed")
def _(p):
    p.lathe(2, 2, [(0, 2.35), (0.85, 2.35), (0.95, 3.2), (0.85, 4.3), (0, 4.3)], C, n=20)
    for s in (-1, 1):
        p.tube([(2, 2 + s * 1.05, 4.0), (2, 2 + s * 1.15, 2.5)], 0.28, C, n=10)


@piece("toys", "toynutBlue")
def _(p):
    for y in (1.55, 2.45):
        p.lathe(2, y, [(0, 0.6), (0.36, 0.6), (0.36, 2.4), (0, 2.4)], C, n=14)
    p.lathe(2, 2, [(0, 5.85), (0.78, 5.85), (0.85, 7.1), (0, 7.1)], C, n=20)


@piece("toys", "toynutBlack")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.25, 0), (1.25, 0.28), (0, 0.28)], C, n=24)
    for y in (1.55, 2.45):
        p.puff(1.6, y - 0.4, 0.25, 2.75, y + 0.4, 0.95, C, e=0.6)
    p.lathe(2, 2, [(0.8, 2.4), (0.95, 2.4), (0.98, 2.7), (0.8, 2.7), (0.8, 2.4)], C, n=20)
    p.puff(2.2, 1.2, 5.75, 3.15, 2.8, 5.97, C, e=0.7)
    for s in (-1, 1):
        ball(p, 2.68, 2 + s * 0.26, 5.42, 0.1, nu=9, nv=6)


@piece("toys", "toynutFace")
def _(p):
    p.lathe(2, 2, [(0, 4.3), (0.66, 4.3), (0.72, 5.1), (0.7, 5.86), (0, 5.86)], C, n=20)
    ball(p, 2.75, 2, 5.15, 0.15, nu=10, nv=7)
    for s in (-1, 1):
        ball(p, 2, 2 + s * 1.17, 2.35, 0.26, nu=11, nv=8)


@piece("toys", "toynutWhite")
def _(p):
    p.puff(2.45, 1.5, 4.15, 2.95, 2.5, 4.85, C, e=0.8)
    for s in (-1, 1):
        p.puff(2.55, 2 + s * 0.3 - 0.3, 4.85, 2.9, 2 + s * 0.3 + 0.3, 5.08, C, e=0.9)
        p.puff(1.6, 2 + s * 0.68 - 0.18, 4.4, 2.4, 2 + s * 0.68 + 0.18, 5.8, C, e=0.8)
    for z in (3.0, 3.5, 4.0):
        p.tube([(2.86, 1.55, z), (2.95, 2, z), (2.86, 2.45, z)], 0.07, C, n=6)


@piece("toys", "toynutGold")
def _(p):
    for s in (-1, 1):
        p.puff(1.5, 2 + s * 1.02 - 0.38, 3.95, 2.5, 2 + s * 1.02 + 0.38, 4.35, C, e=0.8)
    for z in (5.85, 6.95):
        p.lathe(2, 2, [(0.7, z), (0.9, z), (0.9, z + 0.2), (0.7, z + 0.2), (0.7, z)], C, n=22)
    ball(p, 2, 2, 7.3, 0.28, nu=12, nv=8)
    p.box(2.92, 1.75, 2.35, 3.05, 2.25, 2.75, C, bevel=0.04)
    spun(p, (2.82, 2, 6.5), (1, 0, 0), [(0, 0), (0.28, 0), (0.28, 0.1), (0, 0.1)], n=14)


# ---- ring tower, lit from inside

def tower(p, k):
    R = (1.2, 1.03, 0.86, 0.69, 0.52)[k]
    ring(p, 2, 2, 0.95 + k * 0.82, R, 0.42, n=26, m=12)


for _k, _n in enumerate("ABCDE"):
    piece("toys", "toyring" + _n)(lambda p, _k=_k: tower(p, _k))


@piece("toys", "toyringBase")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.5, 0), (1.35, 0.5), (0, 0.5)], C, n=26)
    p.lathe(2, 2, [(0, 0.4), (0.3, 0.4), (0.2, 4.9), (0, 4.9)], C, n=12)
    ball(p, 2, 2, 5.15, 0.45, nu=16, nv=11)


# ---- the giant rubber duck

@piece("toys", "toyduckBody")
def _(p):
    p.puff(0.35, 0.5, 0.0, 3.6, 3.5, 2.7, C, e=0.85, nu=28, nv=16)
    p.lathe(0.75, 2, [(0, 1.5), (0.8, 1.5), (0.5, 2.6), (0, 3.2)], C, n=14)
    ball(p, 2.45, 2, 3.55, 1.15, nu=24, nv=16)
    for s in (-1, 1):
        p.puff(0.8, 2 + s * 1.4 - 0.3, 0.9, 2.5, 2 + s * 1.4 + 0.3, 2.1, C, e=0.85)


@piece("toys", "toyduckBeak")
def _(p):
    p.puff(3.2, 1.45, 3.2, 4.0, 2.55, 3.52, C, e=0.85)
    p.puff(3.2, 1.55, 3.0, 3.8, 2.45, 3.26, C, e=0.85)


@piece("toys", "toyduckEye")
def _(p):
    for s in (-1, 1):
        ball(p, 3.32, 2 + s * 0.52, 3.95, 0.2, nu=12, nv=9)


@piece("toys", "toyduckShine")
def _(p):
    for s in (-1, 1):
        ball(p, 3.49, 2 + s * 0.5, 4.03, 0.07, nu=8, nv=6)


# ---- race track rug

def track(t):
    """A bean-shaped loop round the rug (t from 0 to 1)."""
    a = 2 * pi * t
    r = 2.75 - 0.75 * cos(a - pi / 4) ** 2 * (1 if cos(a - pi / 4) > 0 else 0)
    return 4 + r * cos(a), 4 + r * sin(a)


def ribbon(p, off, half, z0, z1, parts=56, dash=0):
    import bmesh
    b = bmesh.new()
    for k in range(parts):
        if dash and k % dash:
            continue
        rows = []
        for q in (k, k + 1):
            x, y = track(q / parts)
            x2, y2 = track((q + 0.1) / parts)
            n = math.hypot(x2 - x, y2 - y)
            nx, ny = (y2 - y) / n, -(x2 - x) / n
            rows.append([b.verts.new((x + nx * (off + s * half), y + ny * (off + s * half), z)) for s in (-1, 1) for z in (z1, z0)])
        (a0, a1, b0, b1), (c0, c1, d0, d1) = rows
        for f in ((a0, b0, d0, c0), (a1, c1, d1, b1), (a0, c0, c1, a1), (b0, b1, d1, d0), (a0, a1, b1, b0), (c0, d0, d1, c1)):
            b.faces.new(f)
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C)


@piece("toys", "toyrugBase")
def _(p):
    p.box(0.2, 0.2, 0.0, 7.8, 7.8, 0.09, C, bevel=0.03)


@piece("toys", "toyrugRoad")
def _(p):
    ribbon(p, 0, 0.62, 0.05, 0.13)


@piece("toys", "toyrugLine")
def _(p):
    ribbon(p, 0, 0.07, 0.1, 0.16, dash=2)
    for s in (-1, 1):
        ribbon(p, s * 0.68, 0.06, 0.06, 0.15)
    for i in range(3):
        for j in range(5):
            if (i + j) % 2 == 0:
                p.box(1.0 - 0.37 + j * 0.25 + 0.0, 3.7 + i * 0.2, 0.1, 1.0 - 0.12 + j * 0.25, 3.9 + i * 0.2, 0.17, C, bevel=0)


@piece("toys", "toyrugPond")
def _(p):
    p.puff(3.0, 3.1, 0.02, 4.6, 4.6, 0.15, C, e=0.9)
    for x, y in ((7.2, 7.1), (0.85, 7.1), (7.2, 0.85)):
        flat_disc(p, x, y, 0.4, 0.05, 0.13, n=12)


# ================================================================ BAKERY
# Things from the oven, big enough to sit on, and the shop they come from.

# ---- croissant sofa

def croissant(p, k, n, R=3.35, grow=0.0):
    """One swollen fold of the crescent; it opens towards +X."""
    t = (k + 0.5) / n * 2 - 1                     # -1 .. 1 from tip to tip
    a = t * 1.22
    fat = (0.55 + 0.95 * (1 - t * t)) + grow
    x, y = 4.55 - R * cos(a) * 1.0, 4 + R * sin(a) * 1.08
    d = (sin(a), cos(a) * 1.08, 0)
    spun(p, (x, y, fat * 0.92), d, [(0, -0.55), (fat * 0.72, -0.5), (fat, -0.12), (fat * 0.97, 0.18), (fat * 0.7, 0.5), (0, 0.55)], n=20)


@piece("bakery", "baksofaCrust")
def _(p):
    for k in range(11):
        croissant(p, k, 11)
    for s in (-1, 1):
        p.puff(3.0, 4 + s * 3.35 - 0.5, 0.0, 3.95, 4 + s * 3.35 + 0.5, 1.0, C, e=0.9)


@piece("bakery", "baksofaSeat")
def _(p):
    p.puff(1.3, 1.5, 0.15, 3.85, 6.5, 2.2, C, e=0.55)


@piece("bakery", "baksofaJam")
def _(p):
    for y, r in ((2.55, 10), (5.45, -10)):
        p.puff(1.55, y - 0.65, 2.05, 2.2, y + 0.65, 3.3, C, e=0.5, rot=("Y", -14))


# ---- cupcake stool

@piece("bakery", "bakcupCase")
def _(p):
    import bmesh
    n = 36
    b = bmesh.new()
    rows = []
    for z, r in ((0.0, 1.05), (1.6, 1.45)):
        rows.append([b.verts.new((2 + (r + (0.09 if k % 2 else -0.05)) * cos(2 * pi * k / n), 2 + (r + (0.09 if k % 2 else -0.05)) * sin(2 * pi * k / n), z)) for k in range(n)])
    for k in range(n):
        b.faces.new((rows[0][k], rows[0][(k + 1) % n], rows[1][(k + 1) % n], rows[1][k]))
    b.faces.new(rows[0][::-1])
    b.faces.new(rows[1])
    p._take(b, C)
    for f in list(p.bm.faces)[-(n + 2):]:
        f.smooth = False


@piece("bakery", "bakcupCream")
def _(p):
    p.lathe(2, 2, [(0, 1.5), (1.45, 1.5), (1.66, 1.75), (1.5, 2.02), (1.42, 2.06), (1.46, 2.22), (1.25, 2.46), (0.95, 2.56), (0, 2.6)], C, n=32)


@piece("bakery", "bakcupSprinkle")
def _(p):
    for k in range(16):
        a = k * 2.4
        r = 1.05 + 0.4 * ((k * 7) % 5) / 5
        x, y = 2 + r * cos(a), 2 + r * sin(a)
        r = 0.35 + 0.75 * ((k * 7) % 11) / 11
        x, y, z = 2 + r * cos(a), 2 + r * sin(a), 2.6 - 0.09 * max(0, r - 0.6)
        p.tube([(x - 0.11 * cos(a * 3), y - 0.11 * sin(a * 3), z), (x + 0.11 * cos(a * 3), y + 0.11 * sin(a * 3), z)], 0.055, C, n=5)


# ---- toast chair

def toast(inset=0.0):
    """The outline of a slice, seen from the front (y, z)."""
    i = inset
    pts = [(0.75 + i, 1.2 + i), (3.25 - i, 1.2 + i), (3.25 - i, 4.0)]
    pts += [(2.85 + (0.62 - i) * cos(t), 4.55 + (0.62 - i) * sin(t)) for t in [(-0.4 + k * 0.36) for k in range(6)]]
    pts += [(1.15 - (0.62 - i) * cos(t), 4.55 + (0.62 - i) * sin(t)) for t in [(1.4 - k * 0.36) for k in range(6)]]
    pts += [(0.75 + i, 4.0)]
    return pts


@piece("bakery", "baktoastCrust")
def _(p):
    slab(p, toast(), 0.45, 1.05)
    p.box(0.5, 0.6, 1.2, 3.6, 3.4, 1.95, C, bevel=0.24, seg=3)


@piece("bakery", "baktoastCrumb")
def _(p):
    slab(p, toast(0.2), 1.0, 1.13)
    p.box(0.95, 0.85, 1.85, 3.4, 3.15, 2.03, C, bevel=0.08)


@piece("bakery", "baktoastButter")
def _(p):
    p.box(1.65, 1.35, 1.95, 2.95, 2.65, 2.3, C, bevel=0.12, rot=("Z", 12))


@piece("bakery", "baktoastLeg")
def _(p):
    for x in (0.85, 3.25):
        for y in (0.95, 3.05):
            p.tube([(x, y, 1.3), (x, y, 0.0)], 0.17, C, n=10)


# ---- pastry case

@piece("bakery", "bakcaseWood")
def _(p):
    p.box(0.4, 0.3, 0.0, 3.6, 7.7, 2.3, C, bevel=0.08)
    p.box(0.4, 0.3, 4.95, 2.9, 7.7, 5.15, C, bevel=0.06)
    p.box(0.4, 0.3, 2.2, 0.6, 7.7, 5.1, C, bevel=0.04)


@piece("bakery", "bakcaseTrim")
def _(p):
    p.box(0.3, 0.2, 2.2, 3.7, 7.8, 2.45, C, bevel=0.06)
    p.box(0.3, 0.2, 0.0, 3.7, 7.8, 0.25, C, bevel=0.05)
    for y in (0.3, 7.58):
        p.tube([(3.55, y + 0.06, 2.4), (3.45, y + 0.06, 3.7), (2.85, y + 0.06, 5.05)], 0.07, C, n=6)
    for k in range(4):  # panels
        p.box(3.56, 0.65 + k * 1.75, 0.5, 3.68, 2.1 + k * 1.75, 1.95, C, bevel=0.04)
    p.box(0.6, 0.45, 3.62, 2.6, 7.55, 3.7, C, bevel=0.0)


@piece("bakery", "bakcaseGlass")
def _(p):
    for a, b in (((3.5, 2.45), (3.4, 3.7)), ((3.4, 3.7), (2.8, 5.0))):
        import bmesh
        m = bmesh.new()
        q = [m.verts.new(v) for v in ((a[0], 0.4, a[1]), (a[0], 7.6, a[1]), (b[0], 7.6, b[1]), (b[0], 0.4, b[1]))]
        w = [m.verts.new((v.co.x - 0.06, v.co.y, v.co.z)) for v in q]
        m.faces.new(q)
        m.faces.new(w[::-1])
        for i in range(4):
            j = (i + 1) % 4
            m.faces.new((q[i], w[i], w[j], q[j]))
        p._take(m, C)


@piece("bakery", "bakcaseGlow")
def _(p):
    p.box(0.7, 0.6, 4.86, 1.0, 7.4, 4.96, C, bevel=0.02)


@piece("bakery", "bakcaseCake")
def _(p):
    p.lathe(2.1, 1.6, [(0, 2.45), (0.75, 2.45), (0.75, 3.1), (0, 3.1)], C, n=22)
    for k in range(4):
        ball(p, 1.6 + (k % 2) * 0.9, 5.6 + (k // 2) * 0.95, 2.72, 0.38, squash=0.75, nu=12, nv=8)
    for k in range(5):
        p.puff(1.2, 0.9 + k * 1.35, 3.7, 2.2, 1.75 + k * 1.35, 4.15, C, e=0.8)


@piece("bakery", "bakcasePink")
def _(p):
    p.lathe(2.1, 1.6, [(0, 3.08), (0.78, 3.08), (0.78, 3.2), (0.6, 3.3), (0, 3.3)], C, n=22)
    for k in range(3):
        ring(p, 1.5 + (k % 2) * 0.95, 3.05 + k * 0.8, 2.68, 0.3, 0.19, n=16, m=8)
    for k in range(5):
        p.puff(1.35, 1.02 + k * 1.35, 4.0, 2.05, 1.63 + k * 1.35, 4.27, C, e=0.85)


# ---- brick oven

@piece("bakery", "bakovenBrick")
def _(p):
    p.box(0.3, 0.4, 0.0, 3.5, 7.6, 2.3, C, bevel=0.06)
    p.puff(0.2, 0.7, 0.4, 3.35, 7.3, 6.3, C, e=0.75, nu=28, nv=18)
    p.box(0.8, 3.2, 5.6, 2.2, 4.8, 8.2, C, bevel=0.08)


@piece("bakery", "bakovenStone")
def _(p):
    p.box(0.2, 0.3, 2.2, 3.75, 7.7, 2.55, C, bevel=0.08)
    p.box(0.65, 3.05, 8.1, 2.35, 4.95, 8.4, C, bevel=0.07)
    n = 9
    for k in range(n):  # the arch round the mouth
        a0, a1 = pi * k / n + 0.03, pi * (k + 1) / n - 0.03
        slab(p, [(4 + 1.55 * cos(a0), 2.6 + 1.55 * sin(a0)), (4 + 2.1 * cos(a0), 2.6 + 2.1 * sin(a0)), (4 + 2.1 * cos(a1), 2.6 + 2.1 * sin(a1)), (4 + 1.55 * cos(a1), 2.6 + 1.55 * sin(a1))], 2.6, 3.6)


@piece("bakery", "bakovenDark")
def _(p):
    pts = [(4 + 1.56 * cos(pi * k / 14), 2.5 + 1.62 * sin(pi * k / 14)) for k in range(15)]
    slab(p, pts, 2.9, 3.42)
    p.box(3.4, 2.5, 0.35, 3.56, 5.5, 1.85, C, bevel=0.02)


@piece("bakery", "bakovenFire")
def _(p):
    for y, r, h in ((4.0, 0.42, 1.15), (3.4, 0.3, 0.8), (4.55, 0.32, 0.9)):
        MORE["flame"](p, 3.45, y, 2.55, r, h)


@piece("bakery", "bakovenBread")
def _(p):
    for y in (1.3, 6.8):
        p.puff(2.2, y - 0.6, 2.5, 3.6, y + 0.6, 3.25, C, e=0.8)
    for k in range(4):
        p.tube([(3.5, 2.8 + k * 0.75, 0.75), (3.7, 2.8 + k * 0.75, 0.75)], 0.3, C, n=10)


# ---- stand mixer on its cupboard

@piece("bakery", "bakmixCupboard")
def _(p):
    p.box(0.5, 0.5, 0.0, 3.5, 3.5, 2.5, C, bevel=0.1)
    p.box(3.45, 0.8, 0.35, 3.6, 1.93, 2.2, C, bevel=0.06)
    p.box(3.45, 2.07, 0.35, 3.6, 3.2, 2.2, C, bevel=0.06)


@piece("bakery", "bakmixTop")
def _(p):
    p.box(0.35, 0.35, 2.45, 3.65, 3.65, 2.72, C, bevel=0.08)
    for y in (1.75, 2.25):
        ball(p, 3.66, y, 1.5, 0.11, nu=10, nv=7)


@piece("bakery", "bakmixBody")
def _(p):
    p.puff(0.75, 1.3, 2.65, 3.3, 2.7, 3.1, C, e=0.4)
    p.puff(0.8, 1.45, 2.8, 1.65, 2.55, 5.0, C, e=0.5)
    p.puff(0.7, 1.35, 4.55, 3.4, 2.65, 5.75, C, e=0.7)


@piece("bakery", "bakmixSteel")
def _(p):
    p.lathe(2.55, 2, [(0, 3.05), (0.4, 3.05), (0.75, 3.5), (0.82, 4.15), (0.72, 4.15), (0.6, 3.5), (0, 3.3)], C, n=22)
    p.tube([(2.55, 2, 4.6), (2.55, 2, 3.7)], 0.08, C, n=7)
    spun(p, (3.36, 2, 5.15), (1, 0, 0), [(0, 0), (0.28, 0), (0.28, 0.1), (0, 0.1)], n=14)


@piece("bakery", "bakmixDough")
def _(p):
    p.puff(1.9, 1.35, 3.75, 3.2, 2.65, 4.2, C, e=0.9)


# ---- three-tier cake

@piece("bakery", "bakcakeCream")
def _(p):
    for r, z0, z1 in ((1.55, 0.45, 2.1), (1.15, 2.1, 3.7), (0.75, 3.7, 5.1)):
        p.lathe(2, 2, [(0, z0), (r, z0), (r, z1 - 0.12), (r - 0.12, z1), (0, z1)], C, n=30)


@piece("bakery", "bakcakePink")
def _(p):
    for r, z in ((1.55, 0.55), (1.15, 2.2), (0.75, 3.8)):
        n = int(r * 12)
        for k in range(n):
            a = 2 * pi * k / n
            ball(p, 2 + r * cos(a), 2 + r * sin(a), z, 0.2, nu=9, nv=6)
    for r, z in ((1.5, 2.08), (1.1, 3.68), (0.7, 5.08)):  # icing that runs down
        n = 11 if r > 1 else 8
        for k in range(n):
            a = 2 * pi * k / n
            h = 0.35 + 0.3 * ((k * 5) % 3) / 2
            p.puff(2 + r * cos(a) - 0.17, 2 + r * sin(a) - 0.17, z - h, 2 + r * cos(a) + 0.17, 2 + r * sin(a) + 0.17, z + 0.1, C, e=0.85, nu=10, nv=8)
        p.lathe(2, 2, [(0, z), (r + 0.08, z), (r, z + 0.12), (0, z + 0.12)], C, n=30)


@piece("bakery", "bakcakePlate")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.0, 0), (0.5, 0.25), (1.9, 0.32), (1.9, 0.46), (0, 0.46)], C, n=34)


@piece("bakery", "bakcakeBerry")
def _(p):
    for k in range(7):
        a = 2 * pi * k / 7
        ball(p, 2 + 1.33 * cos(a), 2 + 1.33 * sin(a), 2.36, 0.2, squash=1.15, nu=10, nv=8)
    p.lathe(2, 2, [(0, 5.1), (0.3, 5.45), (0.34, 5.7), (0.2, 5.9), (0, 5.95)], C, n=14)


@piece("bakery", "bakcakeLeaf")
def _(p):
    for k in range(5):
        a = 2 * pi * k / 5
        p.tube([(2, 2, 5.93), (2 + 0.3 * cos(a), 2 + 0.3 * sin(a), 5.98)], 0.07, C, n=6)
    p.tube([(2, 2, 5.9), (2.04, 2, 6.2)], 0.05, C, n=6)


# ---- bread rack

@piece("bakery", "bakrackWood")
def _(p):
    for y in (0.35, 7.35):
        p.box(0.4, y, 0.0, 0.75, y + 0.3, 7.6, C, bevel=0.06)
        p.box(2.9, y, 0.0, 3.2, y + 0.3, 3.4, C, bevel=0.06)
        p.tube([(3.05, y + 0.15, 3.35), (0.6, y + 0.15, 6.9)], 0.14, C, n=8)
    for x, z in ((3.3, 0.7), (3.3, 2.9), (2.1, 5.1)):
        p.box(0.4, 0.4, z, x, 7.6, z + 0.18, C, bevel=0.05)
        p.box(x - 0.15, 0.4, z, x + 0.05, 7.6, z + 0.55, C, bevel=0.05)
    p.box(0.4, 0.5, 6.9, 0.65, 7.5, 7.9, C, bevel=0.08)


@piece("bakery", "bakrackLoaf")
def _(p):
    for k in range(5):   # round loaves
        p.puff(0.8, 0.75 + k * 1.35, 0.85, 2.9, 1.95 + k * 1.35, 1.95, C, e=0.85)
    for k in range(4):   # tin loaves
        p.puff(0.75, 0.8 + k * 1.7, 3.05, 2.9, 2.1 + k * 1.7, 4.35, C, e=0.5)


@piece("bakery", "bakrackBaguette")
def _(p):
    for k in range(8):
        y = 0.95 + k * 0.82
        p.puff(0.85, y - 0.3, 5.2, 1.45, y + 0.3, 7.75, C, e=0.8, rot=("Y", -14), nu=12, nv=12)


@piece("bakery", "bakrackFlour")
def _(p):
    for k in range(5):
        for j in range(3):
            p.tube([(1.35 + j * 0.45, 1.05 + k * 1.35, 1.94 - 0.1 * abs(j - 1)), (1.5 + j * 0.45, 1.65 + k * 1.35, 1.94 - 0.1 * abs(j - 1))], 0.06, C, n=5)
    # a wheat ear on the sign
    for j in range(4):
        for s in (-1, 1):
            p.puff(0.62, 4 + s * 0.16 + (j - 1.5) * 0.0 - 0.1, 7.1 + j * 0.17, 0.74, 4 + s * 0.16 + 0.1, 7.36 + j * 0.17, C, e=0.9, nu=8, nv=6)


# ---- doughnut lamp

def upright(p, R, r, n=34, m=14, x=2.0, z=3.2):
    prof = [(R + r * cos(2 * pi * k / m), r * 0.85 * sin(2 * pi * k / m)) for k in range(m)]
    p.lathe(0, 0, prof + prof[:1], C, n=n, matrix=along(x, 2, z, (1, 0, 0)))


@piece("bakery", "bakdonutDough")
def _(p):
    upright(p, 1.15, 0.62, x=1.95)


@piece("bakery", "bakdonutIcing")
def _(p):
    upright(p, 1.15, 0.6, x=2.16)


@piece("bakery", "bakdonutSprinkle")
def _(p):
    for k in range(22):
        a = k * 2.399
        R = 1.15 + 0.36 * (((k * 5) % 7) / 3.5 - 1)
        y, z = 2 + R * cos(a), 3.2 + R * sin(a)
        x = 2.66 - 0.45 * (R - 1.15) ** 2 * 1.6
        u = a * 3.1
        p.tube([(x, y - 0.12 * cos(u), z - 0.12 * sin(u)), (x, y + 0.12 * cos(u), z + 0.12 * sin(u))], 0.06, C, n=5)


@piece("bakery", "bakdonutBase")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.2, 0), (1.1, 0.3), (0.3, 0.45), (0.22, 1.5), (0, 1.5)], C, n=24)


# ---- cookie table

@piece("bakery", "bakcookieDough")
def _(p):
    p.lathe(2, 2, [(0, 2.1), (1.55, 2.1), (1.85, 2.25), (1.88, 2.4), (1.7, 2.56), (1.2, 2.62), (0, 2.6)], C, n=34)


@piece("bakery", "bakcookieChip")
def _(p):
    for k in range(12):
        a, r = k * 2.4, 0.45 + 1.15 * ((k * 0.37) % 1)
        p.puff(2 + r * cos(a) - 0.2, 2 + r * sin(a) - 0.2, 2.42, 2 + r * cos(a) + 0.2, 2 + r * sin(a) + 0.2, 2.72, C, e=0.8, nu=10, nv=7)


@piece("bakery", "bakcookieMilk")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.05, 0), (0.95, 0.25), (0.55, 0.45), (0.5, 2.2), (0, 2.2)], C, n=24)


# ---- gingerbread friend

@piece("bakery", "bakgingerBody")
def _(p):
    p.puff(1.35, 1.2, 1.3, 2.35, 2.8, 3.6, C, e=0.7)
    p.puff(1.3, 1.0, 3.35, 2.4, 3.0, 5.2, C, e=0.8)
    for s in (-1, 1):
        p.tube([(1.85, 2 + s * 0.5, 3.0), (1.85, 2 + s * 1.5, 3.35)], 0.42, C, n=12)
        ball(p, 1.85, 2 + s * 1.5, 3.35, 0.44, nu=12, nv=9)
        p.tube([(1.85, 2 + s * 0.42, 1.8), (1.85, 2 + s * 0.6, 0.45)], 0.46, C, n=12)
        ball(p, 1.9, 2 + s * 0.6, 0.48, 0.48, nu=12, nv=9)


@piece("bakery", "bakgingerIcing")
def _(p):
    for s in (-1, 1):
        ball(p, 2.33, 2 + s * 0.35, 4.5, 0.15, nu=10, nv=7)
        p.tube([(2.25, 2 + s * 1.28, 3.0 + 0.08), (2.33, 2 + s * 1.35, 3.35), (2.22, 2 + s * 1.28, 3.72)], 0.07, C, n=6)
        p.tube([(2.28, 2 + s * 0.2, 0.75), (2.39, 2 + s * 0.6, 0.85), (2.26, 2 + s * 1.0, 0.75)], 0.07, C, n=6)
    p.tube([(2.33, 2 + 0.42 * sin(t), 4.2 - 0.28 * cos(t)) for t in (-1.1, -0.55, 0, 0.55, 1.1)], 0.07, C, n=6)


@piece("bakery", "bakgingerCandy")
def _(p):
    for z in (3.0, 2.45, 1.95):
        ball(p, 2.36, 2, z, 0.17, nu=10, nv=8)
    for s in (-1, 1):
        p.puff(2.15, 2 + s * 0.38 - 0.33, 3.3, 2.55, 2 + s * 0.38 + 0.33, 3.8, C, e=0.7)
    ball(p, 2.42, 2, 3.55, 0.18, nu=10, nv=8)


# ---- waffle rug

@piece("bakery", "bakrugBase")
def _(p):
    p.box(0.25, 0.25, 0.0, 7.75, 7.75, 0.08, C, bevel=0.03)


@piece("bakery", "bakrugGrid")
def _(p):
    for k in range(7):
        u = 0.25 + k * 1.2
        p.box(u, 0.25, 0.04, u + 0.3, 7.75, 0.16, C, bevel=0.03)
        p.box(0.25, u, 0.04, 7.75, u + 0.3, 0.16, C, bevel=0.03)


@piece("bakery", "bakrugSyrup")
def _(p):
    for x0, y0, x1, y1 in ((2.2, 2.0, 5.8, 5.9), (4.6, 4.2, 7.2, 6.7), (1.0, 3.4, 3.2, 4.8), (3.5, 0.9, 5.0, 3.0)):
        p.puff(x0, y0, 0.02, x1, y1, 0.19, C, e=0.9)


@piece("bakery", "bakrugButter")
def _(p):
    p.box(3.2, 3.2, 0.1, 4.8, 4.8, 0.24, C, bevel=0.05, rot=("Z", 14))


# =============================================================== CLOUD NINE
# A room in the sky: soft clouds, a rainbow, the moon and paper stars.

def puffs(p, balls):
    """A cloud out of balls (x, y, z, r); the lower ones are flattened."""
    for x, y, z, r in balls:
        lo = max(z - r, 0.0)
        p.puff(x - r, y - r, lo, x + r, y + r, z + r * 0.95, C, e=0.97, nu=18, nv=10)


def star_up(p, x, y, z, r, t=0.16, inner=0.5):
    """A plump five-pointed star standing up, facing the front."""
    pts = [(y + (r if k % 2 == 0 else r * inner) * sin(k * pi / 5), z + (r if k % 2 == 0 else r * inner) * cos(k * pi / 5)) for k in range(10)]
    b = bmesh.new()
    rim = [b.verts.new((x, u, v)) for u, v in pts]
    front, back = b.verts.new((x + t, y, z)), b.verts.new((x - t, y, z))
    for k in range(10):
        b.faces.new((rim[k], rim[(k + 1) % 10], front))
        b.faces.new((rim[(k + 1) % 10], rim[k], back))
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C)
    for f in list(p.bm.faces)[-20:]:
        f.smooth = False


def moon(p, x, y, z, r, t, turn=0.0, n=22):
    """A crescent standing up, t thick, open towards +y."""
    out = [(r * cos(a), r * sin(a)) for a in (pi * 0.28 + k * (2 * pi - pi * 0.56) / n for k in range(n + 1))]
    cut = 0.46 * r
    ir = math.hypot(out[0][0] - cut, out[0][1])
    a0 = math.atan2(out[0][1], out[0][0] - cut)
    inn = [(cut + ir * cos(a), ir * sin(a)) for a in (a0 + k * (2 * pi - 2 * a0) / n for k in range(n + 1))]
    ct, st = cos(turn), sin(turn)
    b = bmesh.new()

    def ringed(xx, f):
        rows = []
        for (u0, v0), (u1, v1) in zip(out, inn):
            mu, mv = (u0 + u1) / 2, (v0 + v1) / 2
            row = []
            for u, v in ((mu + (u0 - mu) * f, mv + (v0 - mv) * f), (mu + (u1 - mu) * f, mv + (v1 - mv) * f)):
                row.append(b.verts.new((xx, y + u * ct - v * st, z + u * st + v * ct)))
            rows.append(row)
        return rows
    layers = [ringed(x - t / 2, 0.72), ringed(x - t / 4, 1.0), ringed(x + t / 4, 1.0), ringed(x + t / 2, 0.72)]
    for i in range(n):
        for a_, b_ in zip(layers, layers[1:]):
            b.faces.new((a_[i][0], a_[i + 1][0], b_[i + 1][0], b_[i][0]))
            b.faces.new((a_[i][1], b_[i][1], b_[i + 1][1], a_[i + 1][1]))
        b.faces.new((layers[0][i][0], layers[0][i][1], layers[0][i + 1][1], layers[0][i + 1][0]))
        b.faces.new((layers[3][i][0], layers[3][i + 1][0], layers[3][i + 1][1], layers[3][i][1]))
    bmesh.ops.remove_doubles(b, verts=b.verts, dist=0.005)
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C)


def band_arch(p, x0, x1, cy, cz, r0, r1, n=30):
    """Half a ring standing up, from r0 to r1."""
    b = bmesh.new()
    rows = []
    for k in range(n + 1):
        a = pi * k / n
        rows.append([b.verts.new((x, cy - r * cos(a), cz + r * sin(a))) for x, r in ((x0, r0), (x1, r0), (x1, r1), (x0, r1))])
    for u, v in zip(rows, rows[1:]):
        for i in range(4):
            b.faces.new((u[i], u[(i + 1) % 4], v[(i + 1) % 4], v[i]))
    b.faces.new(rows[0])
    b.faces.new(rows[-1][::-1])
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C)


# ---- cloud sofa

@piece("cloud", "cldsofaCloud")
def _(p):
    p.puff(0.55, 0.5, 0.1, 3.85, 7.5, 2.1, C, e=0.6)
    puffs(p, [(1.1, 1.4, 3.1, 1.15), (0.95, 2.9, 3.9, 1.35), (0.95, 4.7, 4.2, 1.45), (1.1, 6.4, 3.3, 1.25),
              (2.2, 0.95, 2.2, 0.95), (2.2, 7.05, 2.2, 0.95), (3.1, 0.95, 1.6, 0.8), (3.1, 7.05, 1.6, 0.8)])


@piece("cloud", "cldsofaSeat")
def _(p):
    cushion(p, 1.3, 1.55, 1.6, 3.8, 4.0, 2.5)
    cushion(p, 1.3, 4.0, 1.6, 3.8, 6.45, 2.5)


@piece("cloud", "cldsofaStar")
def _(p):
    star_up(p, 2.15, 2.2, 3.15, 0.8, 0.3)


# ---- a chair in the crook of the moon

@piece("cloud", "cldmoonMoon")
def _(p):
    moon(p, 1.9, 2.0, 2.95, 2.65, 1.3, turn=pi * 0.36)


@piece("cloud", "cldmoonSeat")
def _(p):
    cushion(p, 0.95, 0.75, 1.75, 3.15, 3.0, 2.55)


@piece("cloud", "cldmoonCloud")
def _(p):
    puffs(p, [(2.0, 0.9, 0.45, 0.6), (2.2, 2.0, 0.5, 0.75), (2.0, 3.1, 0.45, 0.6), (1.2, 1.5, 0.4, 0.55), (1.3, 2.6, 0.4, 0.55)])


# ---- star stool

@piece("cloud", "cldstarTop")
def _(p):
    flat_star(p, 2, 2, 1.75, 2.45, 1.75, 0.62, 5, 0.0)


@piece("cloud", "cldstarLeg")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.0, 0), (0.95, 0.2), (0.35, 0.45), (0.28, 1.2), (0.6, 1.9), (0, 1.9)], C, n=22)


# ---- a table floating on a cloud

@piece("cloud", "cldtableCloud")
def _(p):
    puffs(p, [(1.2, 1.4, 0.75, 0.85), (2.6, 1.2, 0.65, 0.75), (2.9, 2.6, 0.75, 0.85), (1.5, 2.8, 0.8, 0.9), (2.0, 2.0, 1.05, 1.0)])


@piece("cloud", "cldtableTop")
def _(p):
    p.lathe(2, 2, [(0, 2.1), (1.6, 2.1), (1.75, 2.2), (1.75, 2.35), (1.6, 2.45), (0, 2.45)], C, n=34)


@piece("cloud", "cldtableStar")
def _(p):
    flat_star(p, 2, 2, 2.42, 2.52, 0.95, 0.5, 5, 0.3)


# ---- moon lamp

@piece("cloud", "cldlampMoon")
def _(p):
    moon(p, 2.0, 2.0, 5.5, 1.6, 0.8, turn=pi * 0.12)


@piece("cloud", "cldlampPole")
def _(p):
    p.tube([(2, 2, 0.5), (2, 2, 3.95)], 0.14, C, n=10)
    star_up(p, 2.0, 2.75, 5.55, 0.48, 0.16)
    p.tube([(2, 2.75, 6.95), (2, 2.75, 5.95)], 0.035, C, n=6)


@piece("cloud", "cldlampCloud")
def _(p):
    puffs(p, [(2.0, 1.2, 0.5, 0.65), (2.1, 2.1, 0.6, 0.8), (2.0, 2.95, 0.45, 0.6), (1.35, 1.8, 0.4, 0.55), (2.75, 1.8, 0.4, 0.5)])


# ---- rainbow arch: four bands between two clouds

BANDS = ("Red", "Yellow", "Green", "Blue")
for _k, _name in enumerate(BANDS):
    def _band(p, k=_k):
        r1 = 3.35 - k * 0.42
        band_arch(p, 1.6, 2.4, 4, 2.6, r1 - 0.42, r1)
        for s in (-1, 1):
            y = 4 + s * (r1 - 0.21)
            p.box(1.6, y - 0.21, 0.4, 2.4, y + 0.21, 2.6, C)
    piece("cloud", "cldbow" + _name)(_band)


@piece("cloud", "cldbowCloud")
def _(p):
    for s in (-1, 1):
        puffs(p, [(2.0, 4 + s * 2.5, 0.75, 0.95), (2.6, 4 + s * 3.1, 0.5, 0.7), (2.6, 4 + s * 1.95, 0.45, 0.6), (1.3, 4 + s * 2.7, 0.5, 0.7), (2.0, 4 + s * 3.35, 0.55, 0.6)])


# ---- a sheep that jumped one cloud too many

@piece("cloud", "cldsheepWool")
def _(p):
    import random
    r = random.Random(4)
    p.puff(0.7, 1.0, 1.0, 3.0, 3.0, 2.9, C, e=0.9)
    for k in range(34):
        a, h = k * 2.4, 1 - 2 * (k + 0.5) / 34
        q = math.sqrt(1 - h * h)
        ball(p, 1.85 + 1.0 * h, 2 + 0.95 * q * cos(a), 1.95 + 0.9 * q * sin(a), 0.36 + 0.06 * r.random(), nu=10, nv=7)
    for dy in (-0.3, 0, 0.3):
        ball(p, 2.95, 2 + dy, 3.18 - abs(dy) * 0.3, 0.27, nu=10, nv=7)


@piece("cloud", "cldsheepFace")
def _(p):
    p.puff(2.65, 1.5, 1.95, 3.6, 2.5, 3.15, C, e=0.85)
    for s in (-1, 1):
        p.puff(2.75, 2 + s * 0.72 - 0.35, 2.6, 3.0, 2 + s * 0.72 + 0.35, 2.95, C, e=0.9)
        for x in (1.2, 2.5):
            p.tube([(x, 2 + s * 0.5, 1.3), (x, 2 + s * 0.5, 0.0)], 0.2, C, n=10)


@piece("cloud", "cldsheepEye")
def _(p):
    for s in (-1, 1):
        ball(p, 3.5, 2 + s * 0.26, 2.72, 0.13, nu=10, nv=8)


@piece("cloud", "cldsheepPink")
def _(p):
    p.puff(3.5, 1.86, 2.3, 3.7, 2.14, 2.48, C, e=0.9)
    for s in (-1, 1):
        ball(p, 3.44, 2 + s * 0.4, 2.42, 0.12, nu=10, nv=8)
    ring(p, 2.75, 2, 1.75, 0.5, 0.09, n=18)


# ---- a jar that keeps falling stars

@piece("cloud", "cldjarGlass")
def _(p):
    p.lathe(2, 2, [(0, 0.1), (1.15, 0.1), (1.35, 0.4), (1.35, 2.7), (0.95, 3.3), (0.95, 3.6), (0.85, 3.6), (0.85, 3.3), (1.25, 2.65), (1.25, 0.45), (1.1, 0.2), (0, 0.2)], C, n=28)


@piece("cloud", "cldjarStar")
def _(p):
    for x, y, z, r in ((2.1, 1.5, 0.65, 0.42), (2.3, 2.45, 0.7, 0.45), (1.6, 2.1, 1.1, 0.42), (2.35, 1.75, 1.45, 0.4), (1.9, 2.5, 1.75, 0.38), (2.1, 1.7, 2.25, 0.34), (2.1, 2.3, 2.7, 0.28)):
        star_up(p, x, y, z, r, 0.15)


@piece("cloud", "cldjarLid")
def _(p):
    p.lathe(2, 2, [(0, 3.55), (1.0, 3.55), (1.05, 3.65), (1.05, 3.95), (0.95, 4.05), (0, 4.05)], C, n=28)
    ring(p, 2, 2, 3.35, 0.98, 0.09, n=24)
    star_up(p, 3.02, 2, 3.3, 0.35, 0.1)


# ---- castle on a cloud

@piece("cloud", "cldcastleCloud")
def _(p):
    puffs(p, [(2.0, 1.2, 0.7, 0.95), (2.4, 2.6, 0.8, 1.1), (2.4, 4.1, 0.85, 1.15), (2.4, 5.6, 0.8, 1.1), (2.0, 6.9, 0.65, 0.9),
              (3.1, 1.9, 0.5, 0.75), (3.15, 3.4, 0.5, 0.75), (3.15, 4.9, 0.5, 0.75), (3.0, 6.3, 0.5, 0.75), (1.1, 2.0, 0.6, 0.8), (1.1, 4.0, 0.6, 0.85), (1.1, 6.0, 0.6, 0.8)])


TOWERS = ((1.9, 1.9, 0.62, 3.6), (1.7, 4.0, 0.85, 5.1), (1.9, 6.1, 0.62, 3.9))


@piece("cloud", "cldcastleWall")
def _(p):
    p.box(1.45, 1.9, 0.9, 2.15, 6.1, 2.9, C, bevel=0.06)
    for k in range(7):
        p.box(1.45, 2.15 + k * 0.55, 2.85, 2.15, 2.45 + k * 0.55, 3.15, C, bevel=0.04)
    for x, y, r, h in TOWERS:
        p.lathe(x, y, [(0, 0.8), (r, 0.8), (r * 0.92, h), (r * 1.15, h + 0.12), (r * 1.15, h + 0.4), (0, h + 0.4)], C, n=24)


@piece("cloud", "cldcastleRoof")
def _(p):
    for x, y, r, h in TOWERS:
        p.lathe(x, y, [(0, h + 0.38), (r * 1.35, h + 0.38), (r * 1.2, h + 0.55), (r * 0.5, h + 1.45), (0, h + 2.2)], C, n=24)


@piece("cloud", "cldcastleGold")
def _(p):
    for x, y, r, h in TOWERS:
        ball(p, x, y, h + 2.25, 0.15, nu=10, nv=8)
    slab(p, [(3.55, 1.2), (4.45, 1.2), (4.45, 2.1), (4.25, 2.45), (4.0, 2.6), (3.75, 2.45), (3.55, 2.1)], 2.45, 2.62)


@piece("cloud", "cldcastleGlow")
def _(p):
    for x, y, r, h in TOWERS:
        fx = x + r * 0.93
        slab(p, [(y - 0.16, h - 0.95), (y + 0.16, h - 0.95), (y + 0.16, h - 0.5), (y, h - 0.28), (y - 0.16, h - 0.5)], fx - 0.1, fx + 0.06)


# ---- a swing hung from a cloud

@piece("cloud", "cldswingCloud")
def _(p):
    # (high enough for a guest with a hat)
    puffs(p, [(2.0, 1.6, 7.9, 1.0), (2.0, 3.0, 8.3, 1.25), (2.0, 4.6, 8.4, 1.3), (2.0, 6.2, 7.95, 1.05), (2.4, 2.3, 7.7, 0.85), (2.4, 3.9, 7.75, 0.95), (2.4, 5.5, 7.7, 0.85)])


@piece("cloud", "cldswingRope")
def _(p):
    for y in (1.5, 6.5):
        for x in (1.35, 2.9):
            p.tube([(x, y, 2.0), (2.0, y, 7.6)], 0.07, C, n=8)


@piece("cloud", "cldswingWood")
def _(p):
    p.box(0.9, 1.15, 1.75, 3.35, 6.85, 2.05, C, bevel=0.1)
    p.box(0.85, 1.4, 3.2, 1.1, 6.6, 3.9, C, bevel=0.08)
    for y in (2.0, 4.0, 6.0):
        p.box(0.9, y - 0.13, 2.0, 1.08, y + 0.13, 3.3, C, bevel=0.04)


@piece("cloud", "cldswingSeat")
def _(p):
    cushion(p, 1.15, 1.6, 2.0, 3.25, 4.0, 2.55)
    cushion(p, 1.15, 4.0, 2.0, 3.25, 6.4, 2.55)


# ---- cloud rug with a rainbow edge

@piece("cloud", "cldrugCloud")
def _(p):
    for x, y, r in ((2.1, 2.2, 1.7), (4.2, 1.9, 1.7), (6.0, 2.7, 1.65), (6.2, 4.8, 1.6), (4.6, 6.1, 1.7), (2.5, 5.8, 1.65), (1.8, 4.1, 1.55), (4, 4, 2.4)):
        flat_disc(p, x, y, r, 0.06, 0.16)


@piece("cloud", "cldrugEdge")
def _(p):
    for x, y, r in ((2.1, 2.2, 1.9), (4.2, 1.9, 1.85), (6.0, 2.7, 1.85), (6.2, 4.8, 1.75), (4.6, 6.1, 1.85), (2.5, 5.8, 1.85), (1.8, 4.1, 1.7)):
        flat_disc(p, x, y, r, 0.0, 0.1)


@piece("cloud", "cldrugStar")
def _(p):
    for x, y, r, t in ((3.0, 3.0, 0.75, 0.2), (5.2, 4.4, 0.95, 0.9), (3.1, 5.3, 0.55, 0.5)):
        flat_star(p, x, y, 0.12, 0.24, r, 0.5, 5, t)


# =============================================================== CARNIVAL
# A day at the fair: red and cream stripes, gold knobs and warm bulbs.

def hoop(p, x, y, z, big, small, n=32, m=8):
    """A round ring standing up, facing the front."""
    b = bmesh.new()
    rows = []
    for k in range(n):
        a = 2 * pi * k / n
        rows.append([b.verts.new((x + small * sin(2 * pi * i / m), y + (big + small * cos(2 * pi * i / m)) * sin(a), z + (big + small * cos(2 * pi * i / m)) * cos(a))) for i in range(m)])
    for k in range(n):
        u, v = rows[k], rows[(k + 1) % n]
        for i in range(m):
            b.faces.new((u[i], u[(i + 1) % m], v[(i + 1) % m], v[i]))
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C)


def gore(p, x, y, prof, a0, a1, thick=0.1, steps=3):
    """A slice of a round thing from angle a0 to a1; prof = (radius, z)."""
    b = bmesh.new()
    out, inn = [], []
    for i in range(steps + 1):
        a = a0 + (a1 - a0) * i / steps
        out.append([b.verts.new((x + r * cos(a), y + r * sin(a), z)) for r, z in prof])
        inn.append([b.verts.new((x + max(r - thick, 0.01) * cos(a), y + max(r - thick, 0.01) * sin(a), z - thick * 0.4)) for r, z in prof])
    m = len(prof)
    for i in range(steps):
        for j in range(m - 1):
            b.faces.new((out[i][j], out[i + 1][j], out[i + 1][j + 1], out[i][j + 1]))
            b.faces.new((inn[i][j], inn[i][j + 1], inn[i + 1][j + 1], inn[i + 1][j]))
        for j in (0, m - 1):
            b.faces.new((out[i][j], inn[i][j], inn[i + 1][j], out[i + 1][j]))
    for i in (0, steps):
        for j in range(m - 1):
            b.faces.new((out[i][j], out[i][j + 1], inn[i][j + 1], inn[i][j]))
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C)


def gores(p, x, y, prof, n, odd, skip=(), **kw):
    for k in range(odd, n, 2):
        if k not in skip:
            gore(p, x, y, prof, 2 * pi * (k - 0.5) / n, 2 * pi * (k + 0.5) / n, **kw)


# ---- striped bench

def bench_back(p, odd):
    for k in range(odd, 8, 2):
        y0 = 0.5 + k * 0.875
        z = 5.3 + 0.95 * sin(pi * (k + 0.5) / 8)
        mid = y0 + 0.4375
        slab(p, [(y0, 1.3), (y0 + 0.875, 1.3), (y0 + 0.875, z)] + [(mid + 0.4375 * cos(a * pi / 8), z + 0.4375 * sin(a * pi / 8)) for a in range(1, 8)] + [(y0, z)], 0.45, 0.95)


@piece("carnival", "carnsofaRed")
def _(p):
    bench_back(p, 0)
    cushion(p, 0.85, 0.75, 1.7, 3.7, 7.25, 2.55, soft=0.35)


@piece("carnival", "carnsofaCream")
def _(p):
    bench_back(p, 1)
    p.box(0.6, 0.6, 0.6, 3.6, 7.4, 1.85, C, bevel=0.12)


@piece("carnival", "carnsofaGold")
def _(p):
    for k in range(8):
        y0 = 0.5 + k * 0.875 + 0.4375
        ball(p, 0.7, y0, 5.3 + 0.95 * sin(pi * (k + 0.5) / 8) + 0.58, 0.17, nu=10, nv=8)
    for y in (0.6, 7.4):
        p.tube([(3.35, y, 1.5), (3.35, y, 3.35)], 0.13, C, n=10)
        p.tube([(0.7, y, 3.35), (3.35, y, 3.35)], 0.15, C, n=10)
        ball(p, 3.4, y, 3.38, 0.26, nu=12, nv=8)
        for x in (1.0, 3.2):
            ball(p, x, y + (0.3 if y < 4 else -0.3), 0.32, 0.34, nu=12, nv=8)


# ---- teacup ride

CUP = [(0.75, 0.62), (1.3, 0.8), (1.62, 1.4), (1.74, 2.3), (1.8, 3.45)]


@piece("carnival", "carnteaCup")
def _(p):
    gores(p, 2, 2, CUP, 14, 1, skip=(1, 13), thick=0.16)  # (open in front, for the knees)
    p.lathe(2, 2, [(0, 0.5), (0.8, 0.5), (1.1, 0.75), (1.2, 1.0), (0, 1.0)], C, n=28)


@piece("carnival", "carnteaStripe")
def _(p):
    gores(p, 2, 2, CUP, 14, 2, thick=0.16)
    p.lathe(2, 2, [(0, 0), (1.85, 0.14), (1.9, 0.24), (1.2, 0.3), (0.8, 0.5), (0, 0.5)], C, n=32)


@piece("carnival", "carnteaSeat")
def _(p):
    p.lathe(2, 2, [(0, 0.95), (1.2, 0.95), (1.42, 1.2), (1.5, 2.0), (1.35, 2.3), (0.9, 2.45), (0, 2.45)], C, n=28)


@piece("carnival", "carnteaGold")
def _(p):
    a0 = 2 * pi * 1.5 / 14
    p.tube([(2 + 1.74 * cos(a0 + (2 * pi - 2 * a0) * k / 30), 2 + 1.74 * sin(a0 + (2 * pi - 2 * a0) * k / 30), 3.48) for k in range(31)], 0.1, C, n=8)
    p.tube([(2, 3.65, 3.0), (2, 4.15, 2.95), (2, 4.2, 2.2), (2, 3.62, 1.6)], 0.13, C, n=8)


# ---- carousel horse

@piece("carnival", "carnhorseBody")
def _(p):
    p.puff(0.85, 1.35, 2.35, 3.0, 2.65, 3.75, C, e=0.85)
    p.tube([(2.65, 2, 3.2), (3.05, 2, 4.3), (3.1, 2, 4.95)], 0.48, C, n=14)
    p.puff(2.8, 1.62, 4.65, 4.0, 2.38, 5.45, C, e=0.75)
    for s in (-1, 1):
        p.puff(2.8, 2 + s * 0.22 - 0.1, 5.3, 3.0, 2 + s * 0.22 + 0.1, 5.8, C, e=0.9)
        y = 2 + s * 0.4
        p.tube([(2.65, y, 2.75), (3.4, y, 2.2), (3.15, y, 1.4)] if s > 0 else [(2.65, y, 2.75), (3.1, y, 1.9), (3.65, y, 1.5)], 0.22, C, n=10)
        p.tube([(1.2, y, 2.75), (0.75, y, 2.1), (0.95, y, 1.2)] if s > 0 else [(1.2, y, 2.75), (0.55, y, 2.0), (0.4, y, 1.2)], 0.24, C, n=10)


@piece("carnival", "carnhorseMane")
def _(p):
    for x, z, r in ((2.78, 5.65, 0.3), (2.58, 5.2, 0.34), (2.45, 4.7, 0.36), (2.3, 4.2, 0.34)):
        p.puff(x - r, 2 - 0.26, z - r, x + r, 2 + 0.26, z + r, C, e=0.9)
    p.tube([(0.95, 2.1, 3.3), (0.6, 2.45, 3.4), (0.3, 2.6, 2.7), (0.4, 2.6, 2.0)], 0.2, C, n=10)


@piece("carnival", "carnhorseSaddle")
def _(p):
    p.puff(1.1, 1.22, 2.9, 2.35, 2.78, 3.95, C, e=0.6)
    p.lathe(2, 2, [(0, 0.35), (1.6, 0.35), (1.6, 0.55), (0, 0.55)], C, n=32)


@piece("carnival", "carnhorseGold")
def _(p):
    # (the pole stands behind the rider, not in front of their face)
    p.tube([(0.4, 2, 0.35), (0.4, 2, 7.6)], 0.12, C, n=10)
    p.tube([(0.4, 2, 2.75), (1.2, 2, 2.75)], 0.12, C, n=10)
    ball(p, 0.4, 2, 7.7, 0.27, nu=12, nv=8)
    p.lathe(2, 2, [(0, 0), (1.85, 0), (1.85, 0.25), (1.7, 0.38), (0, 0.38)], C, n=32)
    hoop(p, 3.45, 2, 5.02, 0.4, 0.07, n=18)
    for s in (-1, 1):
        ball(p, 1.75, 2 + s * 0.8, 3.1, 0.17, nu=10, nv=8)


@piece("carnival", "carnhorseEye")
def _(p):
    for s in (-1, 1):
        ball(p, 3.3, 2 + s * 0.36, 5.22, 0.1, nu=8, nv=6)
    for x, y, z in ((3.12, 2.4, 1.2), (3.72, 1.6, 1.32), (0.95, 2.4, 1.02), (0.36, 1.6, 1.02)):
        p.puff(x - 0.26, y - 0.24, z - 0.2, x + 0.26, y + 0.24, z + 0.14, C, e=0.6)


# ---- circus drum stool

@piece("carnival", "carnstoolRed")
def _(p):
    p.lathe(2, 2, [(0, 0.2), (1.45, 0.2), (1.3, 2.05), (0, 2.05)], C, n=28)


@piece("carnival", "carnstoolGold")
def _(p):
    ring(p, 2, 2, 0.18, 1.46, 0.17, n=32)
    ring(p, 2, 2, 2.08, 1.32, 0.17, n=32)


@piece("carnival", "carnstoolCream")
def _(p):
    p.lathe(2, 2, [(0, 2.0), (1.25, 2.0), (1.2, 2.3), (0.9, 2.42), (0, 2.46)], C, n=28)
    for k in range(8):
        a = 2 * pi * (k + 0.5) / 8
        along_star = [(1.42 * cos(a), 1.42 * sin(a))]
        x, y = 2 + along_star[0][0], 2 + along_star[0][1]
        ball(p, x, y, 1.1, 0.24, nu=8, nv=6)


# ---- top hat table

@piece("carnival", "carntableHat")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.15, 0), (1.22, 0.12), (1.0, 1.2), (1.05, 1.95), (1.35, 2.08), (1.72, 2.1), (1.8, 2.2), (1.72, 2.32), (0, 2.32)], C, n=32)


@piece("carnival", "carntableBand")
def _(p):
    p.lathe(2, 2, [(0.95, 1.3), (1.1, 1.3), (1.13, 1.8), (0.95, 1.85)], C, n=32)
    p.lathe(2, 2, [(0, 2.3), (1.45, 2.3), (1.45, 2.38), (0, 2.38)], C, n=32)


@piece("carnival", "carntableStar")
def _(p):
    flat_star(p, 2, 2, 2.36, 2.43, 0.95, 0.48, 5, 0.0)
    star_up(p, 3.1, 2, 1.55, 0.4, 0.12)


# ---- bulb post

@piece("carnival", "carnlampRed")
def _(p):
    p.lathe(2, 2, [(0, 0), (0.95, 0), (0.95, 0.3), (0.6, 0.5), (0.3, 0.7), (0, 0.7)], C, n=24)
    for k in range(0, 6, 2):
        p.lathe(2, 2, [(0, 0.6 + k * 0.75), (0.2, 0.6 + k * 0.75), (0.2, 1.35 + k * 0.75), (0, 1.35 + k * 0.75)], C, n=14)


@piece("carnival", "carnlampCream")
def _(p):
    for k in range(1, 6, 2):
        p.lathe(2, 2, [(0, 0.6 + k * 0.75), (0.2, 0.6 + k * 0.75), (0.2, 1.35 + k * 0.75), (0, 1.35 + k * 0.75)], C, n=14)
    p.lathe(2, 2, [(0, 5.0), (0.2, 5.0), (0.2, 5.4), (0.14, 5.6), (0, 5.6)], C, n=14)
    star_up(p, 2, 2, 6.1, 1.35, 0.3)


@piece("carnival", "carnlampBulb")
def _(p):
    for k in range(5):
        a = 2 * pi * k / 5
        for r in (0.45, 0.82, 1.2):
            ball(p, 2.2, 2 + r * sin(a), 6.1 + r * cos(a), 0.13, nu=8, nv=6)
    ball(p, 2.28, 2, 6.1, 0.2, nu=10, nv=8)


# ---- ferris wheel

WX, WY, WZ, WR = 2.0, 4.0, 4.9, 3.1


@piece("carnival", "carnwheelFrame")
def _(p):
    p.box(0.7, 1.0, 0, 3.3, 7.0, 0.35, C, bevel=0.1)
    for x in (1.05, 2.95):
        p.tube([(x, 1.7, 0.3), (x, WY, WZ)], 0.17, C, n=10)
        p.tube([(x, 6.3, 0.3), (x, WY, WZ)], 0.17, C, n=10)
    p.tube([(0.85, WY, WZ), (3.15, WY, WZ)], 0.24, C, n=12)


@piece("carnival", "carnwheelRim")
def _(p):
    for x in (1.45, 2.55):
        hoop(p, x, WY, WZ, WR, 0.12, n=40)
        for k in range(8):
            a = 2 * pi * k / 8
            p.tube([(x, WY, WZ), (x, WY + WR * sin(a), WZ + WR * cos(a))], 0.06, C, n=6)
    for k in range(8):
        a = 2 * pi * k / 8
        p.tube([(1.4, WY + WR * sin(a), WZ + WR * cos(a)), (2.6, WY + WR * sin(a), WZ + WR * cos(a))], 0.08, C, n=6)


# Eight cabins, each its own part: they stay upright while the wheel turns.
def cabin(p, k):
    a = 2 * pi * k / 8
    y, z = WY + WR * sin(a), WZ + WR * cos(a)
    p.lathe(2, y, [(0, z - 0.95), (0.32, z - 0.95), (0.5, z - 0.7), (0.52, z - 0.42), (0.4, z - 0.42), (0.36, z - 0.62), (0, z - 0.62)], C, n=16)
    p.lathe(2, y, [(0, z - 0.05), (0.56, z - 0.05), (0.4, z + 0.14), (0, z + 0.34)], C, n=16)
    for s in (-1, 1):
        p.tube([(2, y + s * 0.42, z - 0.5), (2, y + s * 0.42, z)], 0.04, C, n=6)


for _k in range(8):
    piece("carnival", "carnwheelCab%d" % (_k + 1))(lambda p, k=_k: cabin(p, k))


@piece("carnival", "carnwheelBulb")
def _(p):
    for k in range(16):
        a = 2 * pi * (k + 0.5) / 16
        ball(p, 2.7, WY + WR * sin(a), WZ + WR * cos(a), 0.14, nu=8, nv=6)
    star_up(p, 3.2, WY, WZ, 0.6, 0.12)


# ---- balloon cart

@piece("carnival", "carncartWood")
def _(p):
    p.box(0.9, 0.75, 0.95, 3.1, 3.25, 2.3, C, bevel=0.12)
    p.tube([(0.95, 1.1, 2.1), (0.35, 1.1, 2.9), (0.35, 2.9, 2.9), (0.95, 2.9, 2.1)], 0.09, C, n=8)


@piece("carnival", "carncartGold")
def _(p):
    for y in (0.6, 3.4):
        for t in range(6):
            a = pi * t / 6
            p.tube([(2 - 0.72 * cos(a), y, 0.85 - 0.72 * sin(a)), (2 + 0.72 * cos(a), y, 0.85 + 0.72 * sin(a))], 0.05, C, n=6)
        p.tube([(2 + 0.75 * cos(2 * pi * t / 20), y, 0.85 + 0.75 * sin(2 * pi * t / 20)) for t in range(21)], 0.1, C, n=8)
    p.box(0.8, 0.65, 2.25, 3.2, 3.35, 2.42, C, bevel=0.06)
    star_up(p, 3.14, 2, 1.65, 0.45, 0.1)


BUNCH = ((2.1, 1.2, 4.6), (1.5, 2.0, 5.4), (2.3, 2.7, 4.9), (2.6, 1.85, 5.75), (1.5, 2.9, 5.9), (1.6, 1.15, 6.0), (2.2, 2.2, 6.7))


@piece("carnival", "carncartString")
def _(p):
    for x, y, z in BUNCH:
        p.tube([(2, 2, 2.4), (x, y, z - 0.75)], 0.03, C, n=5)


def bunch(p, which):
    for k in which:
        x, y, z = BUNCH[k]
        ball(p, x, y, z, 0.62, squash=1.2, nu=16, nv=12)


@piece("carnival", "carncartRed")
def _(p):
    bunch(p, (0, 4))
    for y in (1.1, 2.9):
        p.box(3.05, y - 0.16, 1.0, 3.14, y + 0.16, 2.25, C, bevel=0.02)


@piece("carnival", "carncartBlue")
def _(p):
    bunch(p, (1, 2))


@piece("carnival", "carncartYellow")
def _(p):
    bunch(p, (3, 5))


@piece("carnival", "carncartPink")
def _(p):
    bunch(p, (6,))


# ---- the big top

WALL = [(3.3, 0.0), (3.3, 3.6)]
ROOF = [(3.75, 3.35), (3.6, 3.75), (2.1, 5.2), (1.0, 6.4), (0.14, 7.6)]


@piece("carnival", "carntentRed")
def _(p):
    gores(p, 4, 4, WALL, 16, 1, thick=0.12)
    gores(p, 4, 4, ROOF, 16, 1, thick=0.12)


@piece("carnival", "carntentCream")
def _(p):
    gores(p, 4, 4, WALL, 16, 0, skip=(0,), thick=0.12)
    gores(p, 4, 4, ROOF, 16, 0, thick=0.12)


@piece("carnival", "carntentGold")
def _(p):
    for k in range(16):
        a = 2 * pi * k / 16
        ball(p, 4 + 3.72 * cos(a), 4 + 3.72 * sin(a), 3.3, 0.22, nu=10, nv=8)
    p.tube([(4, 4, 7.4), (4, 4, 9.0)], 0.08, C, n=8)
    ball(p, 4, 4, 7.65, 0.24, nu=12, nv=8)
    a = pi / 16
    for s in (-1, 1):
        p.tube([(4 + 3.34 * cos(a), 4 + s * 3.34 * sin(a), 0), (4 + 3.34 * cos(a), 4 + s * 3.34 * sin(a), 3.5)], 0.13, C, n=8)


@piece("carnival", "carntentFlag")
def _(p):
    b = [(4.0, 8.9), (5.1, 8.55), (4.0, 8.2)]
    slab(p, b, 3.95, 4.05)
    ring(p, 4, 4, 0.06, 3.35, 0.07, n=40)


@piece("carnival", "carntentGlow")
def _(p):
    p.box(7.02, 3.35, 0.05, 7.12, 4.65, 3.5, C, bevel=0.02)


# ---- test your strength

@piece("carnival", "carnbellBoard")
def _(p):
    p.box(1.0, 1.35, 0.2, 1.4, 2.65, 7.4, C, bevel=0.12)
    p.box(0.6, 0.8, 0, 3.5, 3.2, 0.32, C, bevel=0.1)


@piece("carnival", "carnbellRed")
def _(p):
    for k in (0, 2, 4):
        p.box(1.36, 1.55, 1.1 + k * 0.95, 1.5, 2.45, 1.95 + k * 0.95, C, bevel=0.03)
    p.lathe(2.7, 2, [(0, 0.3), (0.62, 0.3), (0.62, 0.62), (0.5, 0.75), (0, 0.78)], C, n=24)


@piece("carnival", "carnbellYellow")
def _(p):
    for k in (1, 3, 5):
        p.box(1.36, 1.55, 1.1 + k * 0.95, 1.5, 2.45, 1.95 + k * 0.95, C, bevel=0.03)
    p.lathe(1.45, 2, [(0.0, 8.45), (0.2, 8.4), (0.6, 8.0), (0.72, 7.55), (0.85, 7.4), (0, 7.4)], C, n=24)
    ball(p, 1.45, 2, 8.5, 0.16, nu=10, nv=8)


@piece("carnival", "carnbellWood")
def _(p):
    p.tube([(3.25, 3.0, 0.4), (1.6, 3.15, 3.3)], 0.1, C, n=8)
    p.tube([(2.95, 2.55, 0.62), (3.3, 3.5, 0.62)], 0.34, C, n=14)
    ball(p, 1.55, 2, 4.0, 0.22, nu=10, nv=8)


# ---- cotton candy cart

@piece("carnival", "carncandyRed")
def _(p):
    p.box(0.7, 0.6, 0.5, 3.3, 3.4, 2.35, C, bevel=0.14)
    gores(p, 2, 2, [(1.9, 5.5), (1.85, 5.75), (1.0, 6.35), (0.1, 6.65)], 12, 1, thick=0.1)


@piece("carnival", "carncandyCream")
def _(p):
    gores(p, 2, 2, [(1.9, 5.5), (1.85, 5.75), (1.0, 6.35), (0.1, 6.65)], 12, 0, thick=0.1)
    p.box(0.6, 0.5, 2.3, 3.4, 3.5, 2.5, C, bevel=0.06)
    for y in (1.2, 2.0, 2.8):
        p.box(3.25, y - 0.17, 0.7, 3.36, y + 0.17, 2.2, C, bevel=0.02)


@piece("carnival", "carncandyGold")
def _(p):
    for x in (0.8, 3.2):
        for y in (0.75, 3.25):
            p.tube([(x, y, 2.4), (x, y, 5.6)], 0.08, C, n=8)
    ball(p, 2, 2, 6.75, 0.2, nu=10, nv=8)
    for y in (0.95, 3.05):
        for x in (1.1, 2.9):
            ball(p, x, y, 0.32, 0.32, nu=12, nv=8)
    p.lathe(2, 2, [(0, 2.45), (1.1, 2.45), (1.2, 2.8), (1.05, 2.8), (0.95, 2.6), (0, 2.6)], C, n=28)


@piece("carnival", "carncandyPink")
def _(p):
    puffs(p, [(1.9, 2.0, 3.1, 0.62), (1.5, 1.75, 2.95, 0.45), (2.35, 2.25, 2.95, 0.45)])
    for x, y in ((2.9, 1.15), (2.9, 2.85)):
        puffs(p, [(x, y, 4.15, 0.42), (x, y, 4.55, 0.36), (x, y, 4.85, 0.25)])


@piece("carnival", "carncandyStick")
def _(p):
    for y in (1.15, 2.85):
        p.lathe(2.9, y, [(0, 2.5), (0.06, 2.5), (0.2, 3.85), (0, 3.85)], C, n=10)


# ---- ring rug with a star

@piece("carnival", "carnrugRed")
def _(p):
    gores_flat(p, 0)
    flat_disc(p, 4, 4, 2.35, 0.04, 0.12)


@piece("carnival", "carnrugCream")
def _(p):
    gores_flat(p, 1)


def gores_flat(p, odd):
    n = 24
    for k in range(odd, n, 2):
        b = bmesh.new()
        pts = []
        for r in (2.3, 3.85):
            for t in (-0.5, 0.0, 0.5):
                a = 2 * pi * (k + t) / n
                pts.append((4 + r * cos(a), 4 + r * sin(a)))
        idx = [0, 1, 2, 5, 4, 3]
        hi = [b.verts.new((*pts[i], 0.1)) for i in idx]
        lo = [b.verts.new((*pts[i], 0.0)) for i in idx]
        b.faces.new(hi)
        b.faces.new(lo[::-1])
        for i in range(6):
            b.faces.new((hi[i], lo[i], lo[(i + 1) % 6], hi[(i + 1) % 6]))
        bmesh.ops.recalc_face_normals(b, faces=b.faces)
        p._take(b, C)


@piece("carnival", "carnrugGold")
def _(p):
    flat_star(p, 4, 4, 0.1, 0.18, 1.9, 0.48, 5, 0.3)
    ring(p, 4, 4, 0.1, 2.32, 0.07, n=40)


# =============================================================== WIZARD TOWER
# Where a wizard studies: purple velvet, old wood, gold moons and green brew.

def spire(p, y, z, r):
    """A little gold ball with a point, on top of a post at x = 0.75."""
    p.lathe(0.75, y, [(0, z - r), (r * 0.8, z - r * 0.6), (r, z), (r * 0.75, z + r * 0.6), (r * 0.25, z + r * 1.3), (0, z + r * 2.2)], C, n=14)


# ---- sofa under a starry arch

@piece("wizard", "wizsofaWood")
def _(p):
    p.box(0.5, 0.35, 0.45, 3.5, 7.65, 1.75, C, bevel=0.14)
    for y in (0.55, 7.45):
        p.box(0.5, y - 0.25, 0.3, 1.0, y + 0.25, 5.2, C, bevel=0.1)
        p.box(0.6, y - 0.25, 2.8, 3.55, y + 0.25, 3.2, C, bevel=0.12)
        p.box(3.1, y - 0.25, 0.3, 3.55, y + 0.25, 3.0, C, bevel=0.1)
        for x in (0.8, 3.2):
            p.puff(x - 0.32, y - 0.32, 0, x + 0.32, y + 0.32, 0.5, C, e=0.8)
    band_arch(p, 0.5, 1.0, 4, 4.0, 3.2, 3.7)


@piece("wizard", "wizsofaBack")
def _(p):
    pts = [(0.75, 1.5), (7.25, 1.5), (7.25, 4.0)] + [(4 + 3.25 * cos(pi * k / 24), 4.0 + 3.25 * sin(pi * k / 24)) for k in range(1, 24)] + [(0.75, 4.0)]
    slab(p, pts, 0.62, 0.86)


@piece("wizard", "wizsofaSeat")
def _(p):
    cushion(p, 0.85, 0.85, 1.6, 3.6, 4.0, 2.6, soft=0.35)
    cushion(p, 0.85, 4.0, 1.6, 3.6, 7.15, 2.6, soft=0.35)


@piece("wizard", "wizsofaGold")
def _(p):
    moon(p, 0.92, 4, 5.5, 0.85, 0.16, turn=0.6)
    for y, z, r in ((2.3, 5.0, 0.36), (5.75, 4.9, 0.36), (3.1, 6.4, 0.24), (5.1, 6.35, 0.24), (1.6, 4.0, 0.22), (6.45, 3.95, 0.22)):
        star_up(p, 0.9, y, z, r, 0.1)
    for y in (0.55, 7.45):
        spire(p, y, 5.45, 0.3)


# ---- the wizard's own chair: a tall pointed back

@piece("wizard", "wizchairWood")
def _(p):
    slab(p, [(0.45, 0.3), (3.55, 0.3), (3.55, 5.3), (2.0, 7.4), (0.45, 5.3)], 0.45, 0.85)
    p.box(0.6, 0.45, 0.4, 3.5, 3.55, 1.7, C, bevel=0.12)
    for y in (0.5, 3.5):
        p.box(0.6, y - 0.24, 2.9, 3.4, y + 0.24, 3.28, C, bevel=0.12)
        p.box(3.0, y - 0.22, 0, 3.4, y + 0.22, 3.0, C, bevel=0.1)
        p.box(0.5, y - 0.22, 0, 0.9, y + 0.22, 1.0, C, bevel=0.1)


@piece("wizard", "wizchairVelvet")
def _(p):
    slab(p, [(0.85, 2.0), (3.15, 2.0), (3.15, 5.15), (2.0, 6.7), (0.85, 5.15)], 0.8, 1.02)
    cushion(p, 0.85, 0.7, 1.55, 3.55, 3.3, 2.6, soft=0.35)


@piece("wizard", "wizchairGold")
def _(p):
    star_up(p, 1.04, 2, 5.15, 0.6, 0.14)
    for y, z in ((0.45, 5.45), (3.55, 5.45), (2.0, 7.55)):
        ball(p, 0.65, y, z, 0.25, nu=12, nv=8)
    for y in (0.5, 3.5):
        ball(p, 3.42, y, 3.12, 0.27, nu=12, nv=8)


# ---- a stool made of spell books

BOOKS = ((0.0, 0.85, 1.6, 0.06), (0.85, 1.65, 1.45, -0.18), (1.65, 2.4, 1.5, 0.12))


def book(p, k, cover):
    z0, z1, h, turn = BOOKS[k]
    rot = ("Z", math.degrees(turn))
    if cover:
        for a, b in ((z0, z0 + 0.13), (z1 - 0.13, z1)):
            p.box(2 - h, 2 - h, a, 2 + h, 2 + h, b, C, bevel=0.05, rot=rot)
        x, y = 2 - (h - 0.08) * cos(turn), 2 - (h - 0.08) * sin(turn)
        p.box(x - 0.08, y - h, z0, x + 0.08, y + h, z1, C, bevel=0.05, rot=rot)
    else:
        p.box(2 - h + 0.1, 2 - h + 0.12, z0 + 0.1, 2 + h - 0.14, 2 + h - 0.12, z1 - 0.1, C, bevel=0.03, rot=rot)


for _n, _k in (("Red", 0), ("Green", 1), ("Purple", 2)):
    piece("wizard", "wizstool" + _n)(lambda p, k=_k: book(p, k, True))


@piece("wizard", "wizstoolPage")
def _(p):
    for k in range(3):
        book(p, k, False)


@piece("wizard", "wizstoolGold")
def _(p):
    flat_star(p, 2, 2, 2.38, 2.46, 0.85, 0.5, 5, 0.2)


# ---- writing desk: a long scroll, a quill and a candle

@piece("wizard", "wizdeskWood")
def _(p):
    p.box(0.35, 0.3, 2.75, 3.65, 7.7, 3.1, C, bevel=0.1)
    p.box(0.6, 0.6, 1.7, 3.4, 2.7, 2.85, C, bevel=0.08)
    p.box(0.6, 5.3, 1.7, 3.4, 7.4, 2.85, C, bevel=0.08)
    for y in (0.8, 2.5, 5.5, 7.2):
        for x in (0.8, 3.2):
            p.lathe(x, y, [(0, 0), (0.16, 0), (0.22, 0.2), (0.12, 0.5), (0.22, 1.1), (0.16, 1.75), (0, 1.75)], C, n=12)


@piece("wizard", "wizdeskPaper")
def _(p):
    p.box(1.1, 2.7, 3.08, 2.9, 5.3, 3.16, C, bevel=0.02)
    for y in (2.6, 5.4):
        p.tube([(1.0, y, 3.28), (3.0, y, 3.28)], 0.19, C, n=12)
    p.lathe(1.1, 6.9, [(0, 3.1), (0.24, 3.1), (0.24, 3.95), (0, 4.0)], C, n=14)


@piece("wizard", "wizdeskGold")
def _(p):
    for y in (1.65, 6.35):
        ball(p, 3.45, y, 2.3, 0.16, nu=10, nv=8)
    p.lathe(1.1, 6.9, [(0, 3.08), (0.48, 3.1), (0.5, 3.25), (0.3, 3.2), (0, 3.2)], C, n=18)
    for k in range(5):
        p.box(1.35 + k * 0.3, 3.1, 3.15, 1.43 + k * 0.3, 4.9 - (k % 3) * 0.4, 3.18, C, bevel=0.0)


@piece("wizard", "wizdeskInk")
def _(p):
    p.lathe(1.2, 1.5, [(0, 3.08), (0.38, 3.08), (0.42, 3.35), (0.2, 3.6), (0.24, 3.75), (0, 3.75)], C, n=16)


@piece("wizard", "wizdeskQuill")
def _(p):
    slab(p, [(1.48, 3.7), (1.54, 3.7), (1.85, 4.5), (1.95, 5.2), (1.85, 5.75), (1.5, 5.2), (1.4, 4.6)], 1.17, 1.24)


@piece("wizard", "wizdeskFlame")
def _(p):
    p.lathe(1.1, 6.9, [(0, 4.0), (0.13, 4.15), (0.11, 4.35), (0, 4.65)], C, n=10)


# ---- bubbling pot

@piece("wizard", "wizpotIron")
def _(p):
    p.lathe(2, 2, [(0, 0.45), (0.8, 0.5), (1.5, 1.0), (1.7, 1.75), (1.5, 2.5), (1.3, 2.75), (1.55, 2.9), (1.55, 3.12), (1.25, 3.12), (1.2, 2.7), (0, 2.7)], C, n=32)
    for k in range(3):
        a = 2 * pi * k / 3 + 0.5
        p.tube([(2 + 0.9 * cos(a), 2 + 0.9 * sin(a), 0.8), (2 + 1.25 * cos(a), 2 + 1.25 * sin(a), 0.08)], 0.17, C, n=10)
    for s in (-1, 1):
        hoop(p, 2, 2 + s * 1.68, 2.1, 0.3, 0.08, n=18)


@piece("wizard", "wizpotBrew")
def _(p):
    p.lathe(2, 2, [(0, 2.6), (1.24, 2.6), (1.24, 2.9), (0, 2.94)], C, n=28)
    for x, y, r in ((2.5, 1.5, 0.26), (1.6, 2.5, 0.32), (2.5, 2.6, 0.2), (1.5, 1.5, 0.18)):
        ball(p, x, y, 2.95, r, nu=12, nv=8)


@piece("wizard", "wizpotBubble")
def _(p):
    for x, y, z, r in ((2.2, 1.8, 3.7, 0.24), (1.7, 2.4, 4.2, 0.18), (2.4, 2.4, 4.6, 0.14), (1.9, 1.9, 5.0, 0.1)):
        ball(p, x, y, z, r, nu=12, nv=8)


@piece("wizard", "wizpotSpoon")
def _(p):
    p.tube([(1.9, 2.7, 2.8), (1.2, 3.3, 4.7)], 0.1, C, n=8)
    ball(p, 1.17, 3.33, 4.78, 0.18, nu=10, nv=8)


# ---- crystal ball

@piece("wizard", "wizballBall")
def _(p):
    ball(p, 2, 2, 3.75, 1.05, nu=28, nv=18)


@piece("wizard", "wizballGold")
def _(p):
    p.lathe(2, 2, [(0, 2.45), (0.75, 2.45), (0.95, 2.75), (0.8, 2.9), (0, 2.85)], C, n=24)
    for k in range(4):
        a = pi / 4 + k * pi / 2
        p.tube([(2 + r * cos(a), 2 + r * sin(a), z) for r, z in ((0.75, 2.75), (1.12, 3.1), (1.2, 3.6), (1.05, 4.0))], 0.1, C, n=8)
    for k in range(8):
        a = 2 * pi * k / 8
        ball(p, 2 + 1.42 * cos(a), 2 + 1.42 * sin(a), 1.45, 0.14, nu=8, nv=6)


@piece("wizard", "wizballCloth")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.5, 0), (1.35, 0.8), (1.4, 1.5), (1.42, 2.3), (1.25, 2.5), (0, 2.52)], C, n=28)


@piece("wizard", "wizballStar")
def _(p):
    star_up(p, 2, 2, 3.75, 0.5, 0.18)


# ---- shelf of potions

@piece("wizard", "wizshelfWood")
def _(p):
    p.box(0.3, 0.3, 0, 0.5, 7.7, 5.9, C, bevel=0.04)
    for y in (0.3, 7.4):
        p.box(0.3, y, 0, 2.2, y + 0.3, 6.1, C, bevel=0.08)
    for z in (0.2, 2.05, 3.95, 5.8):
        p.box(0.3, 0.4, z, 2.15, 7.6, z + 0.25, C, bevel=0.05)
    slab(p, [(0.3, 6.0), (7.7, 6.0), (6.4, 6.7), (4.0, 7.3), (1.6, 6.7)], 0.3, 0.6)


def flask(p, y, z, kind):
    if kind == 0:
        prof = [(0, 0), (0.45, 0), (0.52, 0.3), (0.4, 0.65), (0.15, 0.85), (0.15, 1.15), (0, 1.15)]
    elif kind == 1:
        prof = [(0, 0), (0.3, 0), (0.3, 0.85), (0.13, 1.0), (0.13, 1.25), (0, 1.25)]
    else:
        prof = [(0, 0), (0.5, 0.02), (0.14, 0.9), (0.14, 1.2), (0, 1.2)]
    p.lathe(1.35, y, [(r, z + h) for r, h in prof], C, n=16)


BOTTLES = {
    "Green": ((1.2, 2.3, 0), (4.6, 4.2, 2), (6.6, 0.45, 1), (3.3, 0.45, 0)),
    "Pink": ((2.4, 2.3, 1), (5.7, 4.2, 0), (4.4, 0.45, 2), (6.8, 2.3, 0)),
    "Blue": ((3.4, 2.3, 2), (1.2, 4.2, 1), (5.5, 0.45, 0), (2.3, 4.2, 0)),
}
for _n, _l in BOTTLES.items():
    piece("wizard", "wizshelf" + _n)(lambda p, l=_l: [flask(p, y, z, k) for y, z, k in l])


@piece("wizard", "wizshelfCork")
def _(p):
    for l in BOTTLES.values():
        for y, z, k in l:
            p.lathe(1.35, y, [(0, z + 1.1), (0.17, z + 1.12), (0.19, z + 1.4), (0, z + 1.42)], C, n=10)
    # three books lean at the end of the middle shelf
    for y, h in ((4.6, 1.35), (5.0, 1.5), (5.4, 1.3)):
        p.box(0.6, y - 0.17, 2.3, 1.9, y + 0.17, 2.3 + h, C, bevel=0.04)


@piece("wizard", "wizshelfGold")
def _(p):
    moon(p, 0.62, 4, 6.55, 0.42, 0.14, turn=0.6)
    for y in (0.45, 7.55):
        ball(p, 1.3, y, 6.25, 0.2, nu=10, nv=8)
    for y in (4.6, 5.0, 5.4):
        p.box(1.88, y - 0.18, 2.6, 1.94, y + 0.18, 2.75, C, bevel=0.0)


# ---- an owl on a perch

@piece("wizard", "wizowlFeather")
def _(p):
    p.puff(1.2, 1.05, 2.7, 2.8, 2.95, 5.0, C, e=0.9)
    p.puff(1.25, 1.1, 4.1, 2.75, 2.9, 5.75, C, e=0.85)
    for s in (-1, 1):
        p.lathe(2.05, 2 + s * 0.62, [(0.3, 5.45), (0.16, 5.8), (0, 6.15)], C, n=10)
        p.puff(1.35, 2 + s * 1.0 - 0.2, 2.75, 2.5, 2 + s * 1.0 + 0.2, 4.5, C, e=0.9)
    p.puff(0.75, 1.5, 2.1, 1.5, 2.5, 3.3, C, e=0.8)


@piece("wizard", "wizowlCream")
def _(p):
    p.puff(2.2, 1.35, 2.95, 2.95, 2.65, 4.35, C, e=0.9)
    for s in (-1, 1):
        ball(p, 2.55, 2 + s * 0.4, 5.0, 0.42, nu=16, nv=10)


@piece("wizard", "wizowlEye")
def _(p):
    for s in (-1, 1):
        ball(p, 2.9, 2 + s * 0.38, 5.0, 0.2, nu=12, nv=8)


@piece("wizard", "wizowlGold")
def _(p):
    p.puff(2.8, 1.85, 4.55, 3.2, 2.15, 4.95, C, e=0.8)
    for s in (-1, 1):
        for d in (-0.14, 0.14):
            p.puff(1.95, 2 + s * 0.4 + d - 0.1, 2.5, 2.55, 2 + s * 0.4 + d + 0.1, 2.85, C, e=0.8)
    p.lathe(2, 2, [(0, 0), (1.3, 0), (1.3, 0.2), (1.0, 0.35), (0, 0.4)], C, n=28)


@piece("wizard", "wizowlWood")
def _(p):
    p.tube([(2, 2, 0.3), (2, 2, 2.55)], 0.17, C, n=10)
    p.tube([(2, 0.5, 2.52), (2, 3.5, 2.52)], 0.17, C, n=10)


# ---- a spell book that floats above its stand

@piece("wizard", "wizbookWood")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.2, 0), (1.25, 0.2), (0.6, 0.5), (0.25, 0.9), (0.2, 1.8), (0.45, 2.1), (0.9, 2.35), (0.95, 2.5), (0, 2.5)], C, n=26)


def spread(p, half, z0, z1, x0, x1):
    """An open book seen from the front: two sides that rise like wings."""
    for s in (-1, 1):
        pts = [(2 + s * half * t, z0 + 0.55 * sin(t * pi * 0.62)) for t in [k / 8 for k in range(9)]]
        top = [(y, z + (z1 - z0)) for y, z in pts][::-1]
        slab(p, (pts + top) if s > 0 else (pts + top)[::-1], x0, x1)


@piece("wizard", "wizbookCover")
def _(p):
    spread(p, 1.65, 3.4, 3.55, 0.75, 3.25)


@piece("wizard", "wizbookPage")
def _(p):
    spread(p, 1.5, 3.54, 3.8, 0.88, 3.12)


@piece("wizard", "wizbookGlow")
def _(p):
    star_up(p, 2, 2, 5.15, 0.48, 0.16)
    for y, z, r in ((1.2, 5.0, 0.2), (2.85, 4.95, 0.22), (1.55, 5.75, 0.16), (2.5, 5.85, 0.18)):
        star_up(p, 2, y, z, r, 0.08)


# ---- the hat that became a lamp

@piece("wizard", "wizhatHat")
def _(p):
    p.lathe(2, 2, [(0, 2.9), (1.2, 2.85), (1.8, 2.65), (1.85, 2.8), (1.3, 3.08), (1.1, 3.2), (0, 3.2)], C, n=32)
    b = bmesh.new()
    n, rows = 28, []
    for r, z, dx, dy in ((1.1, 3.1, 0, 0), (0.92, 3.7, 0, 0), (0.72, 4.3, 0, 0.05), (0.52, 4.9, 0, 0.15), (0.34, 5.4, 0, 0.38), (0.2, 5.75, 0, 0.75), (0.07, 5.8, 0, 1.15)):
        rows.append([b.verts.new((2 + dx + r * cos(2 * pi * k / n), 2 + dy + r * sin(2 * pi * k / n), z)) for k in range(n)])
    for u, v in zip(rows, rows[1:]):
        for k in range(n):
            b.faces.new((u[k], u[(k + 1) % n], v[(k + 1) % n], v[k]))
    b.faces.new(rows[-1])
    b.faces.new(rows[0][::-1])
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C)


@piece("wizard", "wizhatGold")
def _(p):
    p.lathe(2, 2, [(0.9, 3.18), (1.14, 3.15), (1.08, 3.55), (0.9, 3.55)], C, n=32)
    star_up(p, 2.95, 2, 4.0, 0.34, 0.12)
    star_up(p, 2.68, 2.1, 4.85, 0.2, 0.1)
    ball(p, 2, 3.2, 5.8, 0.18, nu=10, nv=8)
    p.lathe(2, 2, [(0, 0), (1.15, 0), (1.15, 0.18), (0.5, 0.35), (0.16, 0.55), (0.16, 2.0), (0, 2.0)], C, n=24)


@piece("wizard", "wizhatGlow")
def _(p):
    p.lathe(2, 2, [(0, 1.7), (0.5, 1.8), (0.75, 2.2), (0.7, 2.65), (0.5, 2.9), (0, 2.9)], C, n=24)


# ---- the planets turn round the sun

@piece("wizard", "wizorbBase")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.35, 0), (1.4, 0.25), (0.95, 0.5), (0.4, 0.8), (0.28, 1.4), (0.45, 1.7), (0.2, 1.95), (0.14, 3.6), (0, 3.6)], C, n=28)


@piece("wizard", "wizorbRing")
def _(p):
    for r in (1.0, 1.35, 1.7):
        ring(p, 2, 2, 4.2, r, 0.045, n=40)
    for a in (0, pi / 2):
        p.tube([(2 - 1.7 * cos(a), 2 - 1.7 * sin(a), 4.2), (2 + 1.7 * cos(a), 2 + 1.7 * sin(a), 4.2)], 0.035, C, n=6)


@piece("wizard", "wizorbSun")
def _(p):
    ball(p, 2, 2, 4.2, 0.6, nu=22, nv=14)


# (each planet has a twin across the sun, so the pair turns round its middle)
for _n, _r, _s, _a in (("Red", 1.0, 0.17, 0.3), ("Blue", 1.35, 0.24, 1.5), ("Gold", 1.7, 0.28, 2.5)):
    piece("wizard", "wizorb" + _n)(lambda p, r=_r, s=_s, a=_a: [ball(p, 2 + k * r * cos(a), 2 + k * r * sin(a), 4.2, s, nu=14, nv=10) for k in (-1, 1)])


# ---- magic circle rug

@piece("wizard", "wizrugNight")
def _(p):
    flat_disc(p, 4, 4, 3.85, 0.0, 0.1)


@piece("wizard", "wizrugPurple")
def _(p):
    flat_disc(p, 4, 4, 2.5, 0.04, 0.14)


@piece("wizard", "wizrugGold")
def _(p):
    for r in (3.6, 2.5):
        ring(p, 4, 4, 0.11, r, 0.07, n=48)
    flat_star(p, 4, 4, 0.1, 0.2, 2.2, 0.55, 8, 0.0)
    for k in range(8):
        a = 2 * pi * (k + 0.5) / 8
        if k % 2:
            flat_star(p, 4 + 3.05 * cos(a), 4 + 3.05 * sin(a), 0.06, 0.16, 0.36, 0.5, 5, a)
        else:
            flat_disc(p, 4 + 3.05 * cos(a), 4 + 3.05 * sin(a), 0.28, 0.06, 0.16)
