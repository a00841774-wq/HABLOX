# The hotel's public floors: the dance hall, the juice lounge and the rest.
# Same rules as style_sets.py (plain-colour parts, 1 unit = 1 stud, a piece
# faces +X with its back at x = 0); the game paints the parts.
#
# How to use: in Blender's Scripting tab, open this file and press Run, or
# exec it with HERE set to this folder and call run("floors1").

import math
import os

import bmesh
import bpy
from mathutils import Matrix, Vector

HERE = globals().get("HERE") or os.path.dirname(os.path.abspath(__file__))
STYLES = {"__name__": "style_sets", "HERE": HERE}
with open(os.path.join(HERE, "style_sets.py")) as _f:
    exec(compile(_f.read(), "style_sets.py", "exec"), STYLES)

C, piece, ball, cushion, slab, ring, wall, run = (STYLES[k] for k in ("C", "piece", "ball", "cushion", "slab", "ring", "wall", "run"))
pi, sin, cos = math.pi, math.sin, math.cos


# ------------------------------------------------------------------ helpers

def flat(p, n):
    """The last n faces stay sharp (no smooth shading)."""
    for f in list(p.bm.faces)[-n:]:
        f.smooth = False


def pyramid(p, y0, z0, y1, z1, x, deep, off=(0.0, 0.0)):
    """A square stud sticking out of a wall at depth x."""
    b = bmesh.new()
    vs = [b.verts.new((x, y, z)) for y, z in ((y0, z0), (y1, z0), (y1, z1), (y0, z1))]
    tip = b.verts.new((x + deep, (y0 + y1) / 2 + off[0], (z0 + z1) / 2 + off[1]))
    b.faces.new(vs[::-1])
    for i in range(4):
        b.faces.new((vs[i], vs[(i + 1) % 4], tip))
    p._take(b, C)
    flat(p, 5)


def bar(p, a, b, r=0.1, n=6):
    p.tube([a, b], r, C, n=n)


def words(p, text, size, x, y, z, deep=0.18, font=None):
    """Letters standing on a wall, read from the front, centred on y."""
    cu = bpy.data.curves.new("words", "FONT")
    cu.body = text
    cu.size = size
    cu.extrude = deep / 2
    cu.bevel_depth = 0.02
    cu.bevel_resolution = 0
    cu.resolution_u = 3
    cu.align_x = "CENTER"
    cu.align_y = "CENTER"
    cu.offset = 0.035 * size
    cu.space_character = 1.12
    ob = bpy.data.objects.new("words", cu)
    bpy.context.scene.collection.objects.link(ob)
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
    b = bmesh.new()
    b.from_mesh(me)
    n = len(b.faces)
    # text x -> -y (reads left to right from the front), text y -> up
    m = Matrix(((0, 0, 1, x), (-1, 0, 0, y), (0, 1, 0, z), (0, 0, 0, 1)))
    p._take(b, C, m)
    flat(p, n)
    bpy.data.objects.remove(ob)
    bpy.data.curves.remove(cu)
    bpy.data.meshes.remove(me)


# ------------------------------------------------- dance hall: walls

TALL = 14.0


@piece("floors1", "vwDanceBack")
def _(p):
    p.box(-0.8, 0.0, -1.2, 0.0, 4.0, TALL, C, bevel=0.0)
    p.box(-0.8, 0.0, TALL - 0.5, 0.45, 4.0, TALL + 0.1, C, bevel=0.05)
    p.box(0.0, 0.0, 0.0, 0.3, 4.0, 0.5, C, bevel=0.04)


@piece("floors1", "vwDancePads")
def _(p):
    # a padded velvet wall you can lean on
    for k in range(4):
        p.puff(-0.15, k + 0.03, 0.5, 0.42, k + 0.97, 4.9, C, e=0.3, nu=12, nv=8)


@piece("floors1", "vwDanceStuds")
def _(p):
    for i in range(2):
        for j in range(4):
            s = 1 if (i + j) % 2 else -1
            pyramid(p, 2.0 * i, 5.4 + 2.0 * j, 2.0 * i + 2.0, 7.4 + 2.0 * j, 0.0, 0.55, (0.45 * s, 0.35 * s))


@piece("floors1", "vwDanceNeon")
def _(p):
    p.box(0.0, 0.0, 5.02, 0.22, 4.0, 5.24, C, bevel=0.03)


@piece("floors1", "vwDanceNeonTop")
def _(p):
    p.box(0.0, 0.0, TALL - 0.75, 0.3, 4.0, TALL - 0.55, C, bevel=0.03)


# ------------------------------------------------- dance hall: the stage

@piece("floors1", "vstageFrame")
def _(p):
    # lighting truss: two towers and a beam of crossed bars
    def truss(a, b, w=0.45):
        a, b = Vector(a), Vector(b)
        d = (b - a).normalized()
        u = Vector((1, 0, 0))
        v = d.cross(u)
        cs = [a + u * sx * w + v * sv * w for sx, sv in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        L = (b - a).length
        for c in cs:
            bar(p, c, c + d * L, 0.1)
        n = max(2, int(L / 1.6))
        for i in range(n):
            t0, t1 = L * i / n, L * (i + 1) / n
            for k in range(4):
                c0, c1 = cs[k], cs[(k + 1) % 4]
                bar(p, c0 + d * t0, c1 + d * t1, 0.055, 5)
    truss((1.6, 0.8, 0.2), (1.6, 0.8, 13.6))
    truss((1.6, 31.2, 0.2), (1.6, 31.2, 13.6))
    truss((1.6, 0.8, 13.2), (1.6, 31.2, 13.2))
    for y in (0.8, 31.2):
        p.box(0.6, y - 0.8, 0.0, 2.6, min(y + 0.8, 32.0), 0.25, C, bevel=0.05)


@piece("floors1", "vstageScreen")
def _(p):
    p.box(0.1, 3.0, 0.6, 0.7, 29.0, 11.6, C, bevel=0.1)


@piece("floors1", "vstageBorder")
def _(p):
    for z in (0.55, 11.65):
        p.box(0.2, 2.9, z - 0.12, 0.85, 29.1, z + 0.12, C, bevel=0.04)
    for y in (2.9, 29.1):
        p.box(0.2, y - 0.12, 0.5, 0.85, y + 0.12, 11.7, C, bevel=0.04)


@piece("floors1", "vstageBar")
def _(p):
    # one column of the equaliser; the game repeats it along the screen
    for k in range(9):
        p.box(0.7, 3.75, 1.0 + 1.1 * k, 0.92, 5.0, 1.86 + 1.1 * k, C, bevel=0.05)


HEADS = (5.2, 10.6, 16.0, 21.4, 26.8)


@piece("floors1", "vstageLamps")
def _(p):
    for y in HEADS:
        p.box(1.35, y - 0.4, 12.45, 1.85, y + 0.4, 12.7, C, bevel=0.05)
        for s in (-1, 1):
            p.box(1.45, y + s * 0.62 - 0.08, 11.5, 1.75, y + s * 0.62 + 0.08, 12.6, C, bevel=0.03)
        m = Matrix.Translation((1.75, 0, 11.6)) @ Matrix.Rotation(math.radians(145), 4, "Y")
        p.lathe(0, y, [(0, -0.6), (0.42, -0.6), (0.5, -0.3), (0.5, 0.55), (0.58, 0.6), (0.58, 0.75), (0.45, 0.75), (0.45, 0.6), (0, 0.6)], C, n=14, matrix=m)


@piece("floors1", "vstageLenses")
def _(p):
    for y in HEADS:
        m = Matrix.Translation((1.75, 0, 11.6)) @ Matrix.Rotation(math.radians(145), 4, "Y")
        p.lathe(0, y, [(0, 0.6), (0.44, 0.6), (0.4, 0.7), (0, 0.78)], C, n=14, matrix=m)


# ---- the DJ booth, four tiles long

@piece("floors1", "vboothBody")
def _(p):
    p.box(0.7, 0.3, 0.0, 2.9, 15.7, 3.5, C, bevel=0.12)
    p.box(0.9, 0.1, 0.0, 3.25, 15.9, 0.35, C, bevel=0.08)


@piece("floors1", "vboothFacets")
def _(p):
    for k in range(6):
        y = 0.5 + 2.5 * k
        pyramid(p, y, 0.55, y + 2.5, 3.2, 2.88, 0.55, (0.5 if k % 2 else -0.5, 0.4 if k % 2 else -0.4))


@piece("floors1", "vboothNeon")
def _(p):
    p.box(2.8, 0.2, 3.25, 3.15, 15.8, 3.42, C, bevel=0.04)
    p.box(3.1, 0.2, 0.36, 3.28, 15.8, 0.5, C, bevel=0.04)
    for k in range(7):
        y = 0.5 + 2.5 * k
        bar(p, (3.0, y, 0.45), (3.0, y, 3.3), 0.07)


@piece("floors1", "vboothTop")
def _(p):
    p.box(0.5, 0.0, 3.45, 3.3, 16.0, 3.8, C, bevel=0.1)
    for y in (5.0, 11.0):
        p.box(0.9, y - 1.15, 3.8, 2.8, y + 1.15, 4.0, C, bevel=0.06)


@piece("floors1", "vboothMetal")
def _(p):
    p.box(1.1, 6.9, 3.8, 2.6, 9.1, 4.1, C, bevel=0.06)
    for y in (7.3, 8.0, 8.7):
        p.lathe(1.5, y, [(0, 4.1), (0.12, 4.1), (0.09, 4.3), (0, 4.3)], C, n=8)
        p.box(1.95, y - 0.06, 4.1, 2.35, y + 0.06, 4.2, C, bevel=0.02)
    for y in (5.0, 11.0):
        bar(p, (1.2, y + 0.85, 4.1), (2.0, y + 0.45, 4.12), 0.05)
    # a laptop
    p.box(1.2, 12.9, 3.8, 2.3, 14.5, 3.9, C, bevel=0.03)
    p.box(2.2, 12.9, 3.85, 2.32, 14.5, 4.95, C, bevel=0.03, rot=("Y", 14))


@piece("floors1", "vboothRecords")
def _(p):
    for y in (5.0, 11.0):
        p.lathe(1.85, y, [(0, 4.0), (0.82, 4.0), (0.82, 4.1), (0, 4.1)], C, n=22)


@piece("floors1", "vboothLabels")
def _(p):
    for y in (5.0, 11.0):
        p.lathe(1.85, y, [(0, 4.1), (0.28, 4.1), (0.26, 4.14), (0, 4.14)], C, n=14)
    p.box(2.08, 13.05, 4.05, 2.14, 14.35, 4.85, C, bevel=0.0, rot=("Y", 14))


# ---- a tower of speakers

@piece("floors1", "vspeakerBox")
def _(p):
    p.box(0.5, 0.35, 0.0, 3.1, 3.65, 4.6, C, bevel=0.14)
    p.box(0.6, 0.45, 4.7, 3.0, 3.55, 8.2, C, bevel=0.14)
    p.box(0.7, 0.6, 8.3, 2.9, 3.4, 10.2, C, bevel=0.14)


def cone(p, y, z, r, x=3.1):
    m = Matrix.Translation((x, 0, z)) @ Matrix.Rotation(pi / 2, 4, "Y")
    p.lathe(0, y, [(r, -0.02), (r * 0.92, 0.08), (r * 0.35, -0.22), (r * 0.28, -0.05), (0, 0.02)], C, n=18, matrix=m)


@piece("floors1", "vspeakerCones")
def _(p):
    cone(p, 2.0, 2.3, 1.35)
    cone(p, 2.0, 6.1, 1.1, 3.0)
    cone(p, 1.3, 9.25, 0.45, 2.9)
    cone(p, 2.7, 9.25, 0.45, 2.9)


@piece("floors1", "vspeakerRings")
def _(p):
    for y, z, r, x in ((2.0, 2.3, 1.42, 3.12), (2.0, 6.1, 1.17, 3.02)):
        m = Matrix.Translation((x, 0, z)) @ Matrix.Rotation(pi / 2, 4, "Y")
        prof = [(r + 0.08 * cos(2 * pi * k / 6), 0.08 * sin(2 * pi * k / 6)) for k in range(6)]
        p.lathe(0, y, prof + prof[:1], C, n=24, matrix=m)


# ---- a mirror ball (hung by client/Vibe; its middle is at 0, 0, 0)

@piece("floors1", "vmirrorBall")
def _(p):
    n = len(p.bm.faces)
    R, rows = 1.7, 13
    for i in range(rows):
        t0, t1 = -pi / 2 + pi * i / rows, -pi / 2 + pi * (i + 1) / rows
        k = max(4, int(26 * cos((t0 + t1) / 2)))
        b = bmesh.new()
        for j in range(k):
            a0, a1 = 2 * pi * j / k + 0.02, 2 * pi * (j + 1) / k - 0.02
            q = [(a0, t0 + 0.02), (a1, t0 + 0.02), (a1, t1 - 0.02), (a0, t1 - 0.02)]
            b.faces.new([b.verts.new((R * cos(t) * cos(a), R * cos(t) * sin(a), R * sin(t))) for a, t in q])
        p._take(b, C)
    flat(p, len(p.bm.faces) - n)


@piece("floors1", "vmirrorCore")
def _(p):
    ball(p, 0, 0, 0, 1.64, nu=18, nv=12)
    p.lathe(0, 0, [(0, 1.6), (0.3, 1.6), (0.26, 1.95), (0, 1.95)], C, n=10)
    bar(p, (0, 0, 1.9), (0, 0, 12.0), 0.06)


# ---- a rope on two brass posts

@piece("floors1", "vropePosts")
def _(p):
    for y in (0.7, 7.3):
        p.lathe(2.0, y, [(0, 0), (0.62, 0), (0.62, 0.12), (0.2, 0.3), (0.12, 0.45), (0.12, 3.1), (0.2, 3.15), (0.2, 3.3), (0.1, 3.4), (0, 3.4)], C, n=14)
        ball(p, 2.0, y, 3.55, 0.24, nu=12, nv=8)


@piece("floors1", "vropeRope")
def _(p):
    pts = []
    for k in range(13):
        t = k / 12
        pts.append((2.0, 0.85 + 6.3 * t, 3.05 - 1.1 * 4 * t * (1 - t)))
    p.tube(pts, 0.16, C, n=8)


# ------------------------------------------------- a booth for three

@piece("floors1", "vseatBase")
def _(p):
    p.box(0.35, 0.2, 0.25, 3.3, 11.8, 1.5, C, bevel=0.1)
    for y0, y1 in ((0.05, 0.75), (11.25, 11.95)):
        p.box(0.1, y0, 0.0, 3.3, y1, 4.1, C, bevel=0.22, seg=3)


@piece("floors1", "vseatCushion")
def _(p):
    for k in range(3):
        y = 0.78 + 3.48 * k
        p.puff(0.7, y, 1.35, 3.5, y + 3.46, 2.62, C, e=0.3, nu=18, nv=8)


@piece("floors1", "vseatBack")
def _(p):
    # upright channels, rounded at the top
    for k in range(12):
        y = 0.72 + 0.88 * k
        h = 6.2 + 0.35 * sin(pi * (k + 0.5) / 12)
        p.puff(0.05, y, 1.2, 1.15, y + 0.88, h, C, e=0.42, nu=12, nv=10)


@piece("floors1", "vseatTrim")
def _(p):
    p.box(0.3, 0.15, 0.0, 3.38, 11.85, 0.14, C, bevel=0.03)
    for y in (0.4, 11.6):
        bar(p, (0.3, y, 4.14), (3.1, y, 4.14), 0.08)


@piece("floors1", "vseatGlow")
def _(p):
    p.box(3.26, 0.8, 0.2, 3.4, 11.2, 0.34, C, bevel=0.03)


# ---- a round table with a small lamp

@piece("floors1", "vtableBase")
def _(p):
    p.lathe(2, 2, [(0, 0), (0.95, 0), (0.95, 0.12), (0.3, 0.35), (0.18, 0.7), (0.18, 3.0), (0.6, 3.3), (0, 3.3)], C, n=18)
    ring(p, 2, 2, 3.45, 1.52, 0.07, n=28, m=6)


@piece("floors1", "vtableTop")
def _(p):
    p.lathe(2, 2, [(0, 3.3), (1.5, 3.3), (1.52, 3.4), (1.5, 3.55), (0, 3.55)], C, n=28)


@piece("floors1", "vtableLamp")
def _(p):
    p.lathe(2, 2, [(0, 3.75), (0.3, 3.75), (0.36, 4.0), (0.28, 4.45), (0.1, 4.6), (0, 4.6)], C, n=14)


@piece("floors1", "vtableStand")
def _(p):
    p.lathe(2, 2, [(0, 3.55), (0.34, 3.55), (0.3, 3.7), (0.22, 3.75), (0, 3.75)], C, n=14)


# ------------------------------------------------- juice lounge: walls

@piece("floors1", "vwJuiceBack")
def _(p):
    p.box(-0.8, 0.0, -1.2, 0.0, 4.0, TALL, C, bevel=0.0)


@piece("floors1", "vwJuiceWood")
def _(p):
    p.box(0.0, 0.0, 0.0, 0.32, 4.0, 0.6, C, bevel=0.05)
    for k in range(8):
        p.puff(-0.2, 0.5 * k + 0.02, 0.5, 0.2, 0.5 * k + 0.48, 4.5, C, e=0.5, nu=8, nv=6)
    p.box(0.0, 0.0, 4.35, 0.35, 4.0, 4.6, C, bevel=0.05)
    p.box(0.0, 0.0, TALL - 0.9, 0.5, 4.0, TALL + 0.1, C, bevel=0.12)


@piece("floors1", "vwJuiceBrass")
def _(p):
    p.box(0.0, 0.0, 4.62, 0.28, 4.0, 4.74, C, bevel=0.03)
    p.box(0.0, 0.0, TALL - 1.1, 0.3, 4.0, TALL - 0.95, C, bevel=0.03)
    # an arch with a fan of thin lines
    pts = [(0.1, 0.45, 4.8), (0.1, 0.45, 10.3)]
    pts += [(0.1, 2.0 - 1.55 * cos(pi * k / 10), 10.3 + 1.55 * sin(pi * k / 10)) for k in range(1, 10)]
    pts += [(0.1, 3.55, 10.3), (0.1, 3.55, 4.8)]
    p.tube(pts, 0.07, C, n=6)
    for k in range(1, 6):
        a = pi * k / 6
        bar(p, (0.08, 2.0 - 0.45 * cos(a), 10.3 + 0.45 * sin(a)), (0.08, 2.0 - 1.5 * cos(a), 10.3 + 1.5 * sin(a)), 0.045, 5)


# a wall lamp, put on every other tile
@piece("floors1", "vsconceBrass")
def _(p):
    p.lathe(0, 2.0, [(0, 0), (0.4, 0), (0.36, 0.12), (0, 0.16)], C, n=14, matrix=Matrix.Translation((0.02, 0, 7.4)) @ Matrix.Rotation(pi / 2, 4, "Y"))
    p.tube([(0.1, 2.0, 7.4), (0.5, 2.0, 7.2), (0.75, 2.0, 7.4)], 0.07, C, n=6)
    p.lathe(0.75, 2.0, [(0, 7.35), (0.3, 7.4), (0.34, 7.55), (0, 7.55)], C, n=14)


@piece("floors1", "vsconceGlobe")
def _(p):
    ball(p, 0.75, 2.0, 8.05, 0.55, nu=14, nv=10)


# ------------------------------------------------- juice lounge: the counter

@piece("floors1", "vbarBody")
def _(p):
    p.box(0.9, 0.2, 0.0, 2.9, 19.8, 3.9, C, bevel=0.1)


@piece("floors1", "vbarFlutes")
def _(p):
    for k in range(28):
        y = 0.3 + 0.695 * k
        p.puff(2.6, y, 0.45, 3.15, y + 0.66, 3.6, C, e=0.5, nu=8, nv=6)
    p.box(0.8, 0.1, 0.0, 3.1, 19.9, 0.4, C, bevel=0.06)


@piece("floors1", "vbarTop")
def _(p):
    p.box(0.5, 0.0, 3.9, 3.75, 20.0, 4.25, C, bevel=0.12)


@piece("floors1", "vbarBrass")
def _(p):
    bar(p, (3.5, 0.5, 0.9), (3.5, 19.5, 0.9), 0.09)
    for y in (1.0, 5.5, 10.0, 14.5, 19.0):
        bar(p, (3.05, y, 0.9), (3.5, y, 0.9), 0.06)
    p.box(2.8, 0.1, 3.62, 3.3, 19.9, 3.78, C, bevel=0.04)
    # the soda fountain: an arch with three taps
    for y in (9.0, 11.0):
        bar(p, (1.6, y, 4.25), (1.6, y, 5.5), 0.12, 8)
    p.tube([(1.6, 8.6, 5.55), (1.6, 11.4, 5.55)], 0.24, C, n=10)
    for y in (9.2, 10.0, 10.8):
        p.tube([(1.7, y, 5.55), (2.15, y, 5.5), (2.2, y, 5.15)], 0.07, C, n=6)
    # the cake stand
    p.lathe(2.0, 16.6, [(0, 4.25), (0.45, 4.25), (0.12, 4.4), (0.12, 4.75), (0.85, 4.85), (0.85, 4.95), (0, 4.95)], C, n=18)


@piece("floors1", "vbarKnobs")
def _(p):
    for y in (9.2, 10.0, 10.8):
        p.lathe(1.7, y, [(0, 5.78), (0.08, 5.78), (0.16, 6.3), (0, 6.42)], C, n=8)


@piece("floors1", "vbarGlass")
def _(p):
    p.lathe(2.0, 16.6, [(0.72, 4.96), (0.74, 5.5), (0.5, 5.85), (0.08, 5.98), (0.08, 6.12), (0, 6.12)], C, n=18)
    p.lathe(2.1, 3.0, [(0, 4.26), (0.32, 4.26), (0.36, 4.5), (0.36, 5.2), (0.3, 5.3)], C, n=14)


@piece("floors1", "vbarCake")
def _(p):
    p.lathe(2.0, 16.6, [(0, 4.96), (0.6, 4.96), (0.62, 5.2), (0.55, 5.35), (0, 5.4)], C, n=16)


@piece("floors1", "vbarStraws")
def _(p):
    for k in range(8):
        a = 2 * pi * k / 8
        bar(p, (2.1 + 0.15 * cos(a), 3.0 + 0.15 * sin(a), 4.35), (2.1 + 0.42 * cos(a), 3.0 + 0.42 * sin(a), 5.85 + 0.15 * (k % 3)), 0.045, 5)


@piece("floors1", "vbarFruit")
def _(p):
    for x, y, z in ((1.9, 5.6, 4.75), (2.4, 5.9, 4.75), (1.8, 6.2, 4.75), (2.3, 6.45, 4.75), (2.1, 6.0, 5.15)):
        ball(p, x, y, z, 0.33, nu=12, nv=8)


@piece("floors1", "vbarBowl")
def _(p):
    p.lathe(2.1, 6.0, [(0, 4.25), (0.4, 4.25), (0.95, 4.65), (0.98, 4.8), (0.88, 4.78), (0.4, 4.4), (0, 4.4)], C, n=18)


# ---- the shelves behind it

@piece("floors1", "vshelfFrame")
def _(p):
    p.box(0.0, 0.0, 0.0, 1.9, 20.0, 3.4, C, bevel=0.08)
    p.box(0.0, 0.1, 3.3, 0.25, 19.9, 11.2, C, bevel=0.05)
    for y in (0.1, 6.6, 13.1, 19.6):
        p.box(0.0, y, 3.3, 1.35, y + 0.3, 11.2, C, bevel=0.05)
    p.box(0.0, 0.0, 11.1, 1.6, 20.0, 11.5, C, bevel=0.08)
    for k in range(5):
        p.box(1.85, 0.3 + 3.92 * k, 0.5, 1.98, 3.95 + 3.92 * k, 3.0, C, bevel=0.04)


@piece("floors1", "vshelfTop")
def _(p):
    p.box(0.0, -0.05, 3.38, 2.15, 20.05, 3.62, C, bevel=0.06)
    for z in (6.3, 8.7):
        p.box(0.1, 0.3, z, 1.3, 19.7, z + 0.18, C, bevel=0.03)


@piece("floors1", "vshelfLight")
def _(p):
    for z in (6.2, 8.6, 11.0):
        for y in (0.5, 7.0, 13.5):
            p.box(0.25, y, z - 0.06, 0.45, y + 6.0, z + 0.06, C, bevel=0.02)


def jar(p, y, z, r=0.42, h=1.15):
    p.lathe(0.75, y, [(0, z), (r, z), (r, z + h * 0.8), (r * 0.75, z + h), (0, z + h)], C, n=12)


JARS = [(i, 0.95 + 1.05 * i + (0.45 if i > 5 else 0) + (0.45 if i > 11 else 0)) for i in range(17)]


def jars(p, which):
    for i, y in JARS:
        if i % 3 == which:
            jar(p, y, 8.88)
        if (i + 1) % 3 == which and not 6 <= i <= 11:
            jar(p, y, 6.48, 0.4, 1.3)


@piece("floors1", "vshelfJarsA")
def _(p):
    jars(p, 0)


@piece("floors1", "vshelfJarsB")
def _(p):
    jars(p, 1)


@piece("floors1", "vshelfJarsC")
def _(p):
    jars(p, 2)


@piece("floors1", "vshelfLids")
def _(p):
    for i, y in JARS:
        p.lathe(0.75, y, [(0, 10.03), (0.34, 10.03), (0.34, 10.18), (0, 10.22)], C, n=12)
        if not 6 <= i <= 11:
            p.lathe(0.75, y, [(0, 7.78), (0.33, 7.78), (0.33, 7.93), (0, 7.97)], C, n=12)


@piece("floors1", "vshelfCups")
def _(p):
    for k in range(6):
        y = 7.6 + 0.95 * k
        p.lathe(0.8, y, [(0, 6.48), (0.2, 6.48), (0.34, 7.3), (0.28, 7.3), (0.16, 6.6), (0, 6.6)], C, n=10)


@piece("floors1", "vshelfMachine")
def _(p):
    # two milkshake mixers and a coffee machine
    for y in (2.2, 4.4):
        p.box(0.4, y - 0.5, 3.62, 1.7, y + 0.5, 3.85, C, bevel=0.06)
        p.box(0.4, y - 0.28, 3.8, 0.85, y + 0.28, 5.7, C, bevel=0.1)
        p.box(0.4, y - 0.4, 5.3, 1.6, y + 0.4, 5.85, C, bevel=0.16, seg=3)
        p.lathe(1.25, y, [(0, 3.88), (0.26, 3.88), (0.36, 5.0), (0, 5.0)], C, n=12)
    p.box(0.3, 14.4, 3.62, 1.8, 18.2, 5.7, C, bevel=0.16, seg=3)
    for y in (15.4, 17.2):
        p.lathe(1.95, y, [(0, 4.75), (0.18, 4.75), (0.22, 5.0), (0, 5.0)], C, n=10)
    ball(p, 1.0, 16.3, 5.75, 0.8, squash=0.6, nu=14, nv=8)


# ------------------------------------------------- a grand piano (two by two)

def grand(inset=0.0):
    """The outline seen from above: keys on the +x side."""
    pts = [(7.3, 0.5), (7.3, 7.5), (4.2, 7.5), (2.6, 7.3), (1.4, 6.6), (0.8, 5.6), (0.9, 4.6), (1.8, 3.9), (3.0, 3.4), (3.8, 2.6), (4.1, 1.6), (4.2, 0.5)]
    cx, cy = 4.6, 4.2
    return [(cx + (x - cx) * (1 - inset), cy + (y - cy) * (1 - inset)) for x, y in pts]


plate = STYLES["plate"]
legs = STYLES["legs"]


@piece("floors1", "vgrandBody")
def _(p):
    plate(p, grand(), 2.7, 4.0)
    p.box(6.2, 0.3, 2.5, 7.9, 7.7, 2.85, C, bevel=0.08)
    for y0, y1 in ((0.3, 0.8), (7.2, 7.7)):
        p.box(6.4, y0, 2.5, 7.9, y1, 3.7, C, bevel=0.1)
    for x, y in ((6.6, 1.2), (6.6, 6.8), (2.0, 5.6)):
        p.lathe(x, y, [(0.16, 0.25), (0.2, 0.5), (0.3, 1.6), (0.34, 2.7), (0, 2.7)], C, n=10)


@piece("floors1", "vgrandLid")
def _(p):
    b = bmesh.new()
    out = grand(-0.01)
    lo = [b.verts.new((x, y, 0.0)) for x, y in out]
    hi = [b.verts.new((x, y, 0.14)) for x, y in out]
    b.faces.new(lo[::-1])
    b.faces.new(hi)
    for i in range(len(out)):
        j = (i + 1) % len(out)
        b.faces.new((lo[i], lo[j], hi[j], hi[i]))
    # hinged on the long straight side, at y = 7.5
    m = Matrix.Translation((0, 7.5, 4.02)) @ Matrix.Rotation(math.radians(-38), 4, "X") @ Matrix.Translation((0, -7.5, 0))
    p._take(b, C, m)
    flat(p, len(out) + 2)


@piece("floors1", "vgrandBrass")
def _(p):
    plate(p, grand(0.12), 4.0, 4.06)
    bar(p, (4.6, 2.0, 4.0), (4.6, 3.2, 7.0), 0.05)
    for x, y in ((6.6, 1.2), (6.6, 6.8), (2.0, 5.6)):
        ball(p, x, y, 0.2, 0.2, nu=8, nv=6)
    for y in (3.7, 4.0, 4.3):
        p.box(6.9, y - 0.08, 0.2, 7.4, y + 0.08, 0.28, C, bevel=0.02)


@piece("floors1", "vgrandStrings")
def _(p):
    for k in range(14):
        y = 1.0 + 0.46 * k
        bar(p, (6.2, y, 4.1), (4.3 if y < 3 else 2.2, min(7.0, y + 0.5), 4.1), 0.025, 4)


@piece("floors1", "vgrandKeys")
def _(p):
    p.box(6.95, 0.85, 2.85, 7.8, 7.15, 3.1, C, bevel=0.03)


@piece("floors1", "vgrandSharps")
def _(p):
    y, k = 1.0, 0
    while y < 7.0:
        if k % 7 not in (2, 6):
            p.box(6.95, y, 3.1, 7.45, y + 0.1, 3.2, C, bevel=0.01)
        y += 0.18
        k += 1


@piece("floors1", "vgrandSheet")
def _(p):
    p.box(6.25, 2.7, 4.1, 6.4, 5.3, 5.5, C, bevel=0.03, rot=("Y", -14))


# ------------------------------------------------- neon signs for the walls

@piece("floors1", "vsignDanceText")
def _(p):
    words(p, "DANCE HALL", 2.3, 0.75, 0, 0)


@piece("floors1", "vsignDanceFrame")
def _(p):
    for s in (-1, 1):
        for k, w in enumerate((8.9, 7.9)):
            z = s * (1.45 + 0.35 * k)
            bar(p, (0.7, -w, z), (0.7, w, z), 0.08)
        for y in (-6.5, 0.0, 6.5):
            bar(p, (0.0, y, s * 1.45), (0.7, y, s * 1.45), 0.06)


@piece("floors1", "vsignJuiceText")
def _(p):
    words(p, "JUICE LOUNGE", 1.7, 0.75, -0.9, 0)


@piece("floors1", "vsignJuiceGlass")
def _(p):
    # a glass outline with a straw and a slice of orange
    y = 8.6
    p.tube([(0.7, y - 0.75, 0.9), (0.7, y - 0.5, -1.3), (0.7, y + 0.5, -1.3), (0.7, y + 0.75, 0.9), (0.7, y - 0.75, 0.9)], 0.1, C, n=6)
    bar(p, (0.7, y - 0.1, -0.9), (0.7, y - 0.75, 2.1), 0.08)


@piece("floors1", "vsignJuiceFruit")
def _(p):
    y, z, r = 9.35, 1.0, 0.62
    p.tube([(0.75, y + r * cos(2 * pi * k / 16), z + r * sin(2 * pi * k / 16)) for k in range(17)], 0.09, C, n=6)
    for k in range(3):
        a = pi * k / 3
        bar(p, (0.75, y - r * cos(a), z - r * sin(a)), (0.75, y + r * cos(a), z + r * sin(a)), 0.05, 5)


# ------------------------------------------------- drinks to hold
# The middle of the glass is at 0, 0, 0 and it stands along z.

def glass(p, r0, r1, z0, z1, n=14, t=0.05):
    p.lathe(0, 0, [(0, z0), (r0, z0), (r1, z1), (r1 - t, z1), (r0 - t, z0 + 0.08), (0, z0 + 0.08)], C, n=n)


def fill(p, r0, r1, z0, z1, n=14):
    p.lathe(0, 0, [(0, z0), (r0, z0), (r1, z1), (0, z1)], C, n=n)


@piece("floors1", "dShakeGlass")
def _(p):
    p.lathe(0, 0, [(0, -0.85), (0.3, -0.85), (0.3, -0.78), (0.1, -0.7), (0.1, -0.6), (0.28, -0.45), (0.42, 0.5), (0.38, 0.5), (0.24, -0.4), (0, -0.45)], C, n=14)


@piece("floors1", "dShakeFill")
def _(p):
    fill(p, 0.22, 0.37, -0.42, 0.46)


@piece("floors1", "dShakeCream")
def _(p):
    for r, z in ((0.36, 0.55), (0.27, 0.74), (0.16, 0.9)):
        p.puff(-r, -r, z - 0.14, r, r, z + 0.14, C, e=0.8, nu=12, nv=6)


@piece("floors1", "dShakeCherry")
def _(p):
    ball(p, 0.02, 0, 1.08, 0.12, nu=10, nv=6)


@piece("floors1", "dShakeStraw")
def _(p):
    p.tube([(-0.05, 0.1, -0.2), (-0.16, 0.22, 1.05), (-0.16, 0.42, 1.22)], 0.05, C, n=6)


@piece("floors1", "dFizzGlass")
def _(p):
    glass(p, 0.26, 0.36, -0.85, 0.75)


@piece("floors1", "dFizzLow")
def _(p):
    fill(p, 0.2, 0.25, -0.76, -0.15)


@piece("floors1", "dFizzHigh")
def _(p):
    fill(p, 0.25, 0.3, -0.15, 0.55)


@piece("floors1", "dFizzSlice")
def _(p):
    m = Matrix.Translation((0, 0.36, 0.78)) @ Matrix.Rotation(pi / 2, 4, "Y")
    p.lathe(0, 0, [(0, -0.05), (0.27, -0.05), (0.27, 0.05), (0, 0.05)], C, n=16, matrix=m)


@piece("floors1", "dMugCup")
def _(p):
    p.lathe(0, 0, [(0, -0.45), (0.3, -0.45), (0.38, -0.3), (0.4, 0.35), (0.34, 0.35), (0.32, 0.18), (0, 0.18)], C, n=16)
    p.tube([(0, -0.38, 0.22), (0, -0.66, 0.18), (0, -0.68, -0.15), (0, -0.36, -0.22)], 0.06, C, n=6)


@piece("floors1", "dMugFoam")
def _(p):
    p.puff(-0.33, -0.33, 0.14, 0.33, 0.33, 0.36, C, e=0.8, nu=14, nv=6)


# ------------------------------------------------- things the staff wear
# Around a head or a chest whose middle is at 0, 0, 0, looking along +x.

@piece("floors1", "npcPhonesBand")
def _(p):
    p.tube([(0, 0.72 * cos(a), 0.1 + 0.78 * sin(a)) for a in [pi * k / 10 for k in range(11)]], 0.09, C, n=8)


@piece("floors1", "npcPhonesCups")
def _(p):
    for s in (-1, 1):
        m = Matrix.Translation((0, s * 0.72, 0)) @ Matrix.Rotation(-s * pi / 2, 4, "X")
        p.lathe(0, 0, [(0, -0.1), (0.3, -0.1), (0.34, 0.0), (0.28, 0.14), (0, 0.16)], C, n=14, matrix=m)


@piece("floors1", "npcShades")
def _(p):
    for s in (-1, 1):
        p.box(0.5, s * 0.28 - 0.22, 0.0, 0.68, s * 0.28 + 0.22, 0.3, C, bevel=0.06)
        bar(p, (0.58, s * 0.5, 0.2), (0.05, s * 0.66, 0.2), 0.04)
    p.box(0.58, -0.1, 0.16, 0.66, 0.1, 0.24, C, bevel=0.02)


@piece("floors1", "npcApron")
def _(p):
    p.box(0.5, -0.62, -1.3, 0.58, 0.62, 0.45, C, bevel=0.03)
    p.box(0.56, -0.35, -0.95, 0.64, 0.35, -0.45, C, bevel=0.03)
    for s in (-1, 1):
        p.tube([(0.54, s * 0.45, 0.4), (0.42, s * 0.42, 0.85), (0.0, s * 0.4, 0.95), (-0.5, s * 0.4, 0.8)], 0.06, C, n=6)


@piece("floors1", "npcBow")
def _(p):
    for s in (-1, 1):
        p.puff(0.5, min(0, s * 0.36), 0.56, 0.66, max(0, s * 0.36), 0.84, C, e=0.6, nu=10, nv=6)
    ball(p, 0.6, 0, 0.7, 0.08, nu=8, nv=6)


@piece("floors1", "npcDinerHat")
def _(p):
    p.puff(-0.42, -0.6, 0.5, 0.42, 0.6, 0.98, C, e=0.35, nu=18, nv=8)


@piece("floors1", "npcDinerBand")
def _(p):
    p.puff(-0.47, -0.65, 0.48, 0.47, 0.65, 0.7, C, e=0.3, nu=18, nv=6)


# =================================================================== ARCADE

def side(p, pts, y0, y1):
    """A flat shape drawn in (x, z), from y0 to y1 wide."""
    b = bmesh.new()
    one = [b.verts.new((x, y0, z)) for x, z in pts]
    two = [b.verts.new((x, y1, z)) for x, z in pts]
    b.faces.new(one)
    b.faces.new(two[::-1])
    for i in range(len(pts)):
        j = (i + 1) % len(pts)
        b.faces.new((one[j], one[i], two[i], two[j]))
    p._take(b, C)
    flat(p, len(pts) + 2)


def pixels(p, rows, x, y_mid, z_top, size, deep=0.16):
    """A little picture of square blocks on a wall, read from the front."""
    w = len(rows[0])
    for r, row in enumerate(rows):
        c = 0
        while c < w:
            if row[c] == "#":
                e = c
                while e < w and row[e] == "#":
                    e += 1
                # read from the front: left is +y
                p.box(x, y_mid + (w / 2 - e) * size, z_top - (r + 1) * size, x + deep, y_mid + (w / 2 - c) * size, z_top - r * size, C, bevel=0.0)
                c = e
            else:
                c += 1


CAT = ["#.....#", "##...##", "#######", "#.###.#", "#######", "##.#.##", ".#####."]
STAR = ["...#...", "...#...", "#######", ".#####.", "..###..", ".##.##.", ".#...#."]


@piece("floors2", "vwArcBack")
def _(p):
    p.box(-0.8, 0.0, -1.2, 0.0, 4.0, TALL, C, bevel=0.0)
    p.box(-0.8, 0.0, TALL - 0.5, 0.45, 4.0, TALL + 0.1, C, bevel=0.05)


@piece("floors2", "vwArcPanel")
def _(p):
    p.box(0.0, 0.0, 0.0, 0.35, 4.0, 0.6, C, bevel=0.04)
    for k in range(2):
        p.box(0.0, 2 * k + 0.08, 0.75, 0.3, 2 * k + 1.92, 3.9, C, bevel=0.14)


@piece("floors2", "vwArcStepA")
def _(p):
    # a staircase of blocks running along the wall
    for k, z in enumerate((4.5, 5.0, 5.5, 5.0)):
        p.box(0.0, k, z, 0.22, k + 1.0, z + 0.5, C, bevel=0.0)


@piece("floors2", "vwArcStepB")
def _(p):
    for k, z in enumerate((5.1, 5.6, 6.1, 5.6)):
        p.box(0.0, k, z, 0.18, k + 1.0, z + 0.25, C, bevel=0.0)


@piece("floors2", "vwArcLine")
def _(p):
    p.box(0.0, 0.0, TALL - 0.75, 0.3, 4.0, TALL - 0.55, C, bevel=0.03)


@piece("floors2", "vwArcCat")
def _(p):
    pixels(p, CAT, 0.0, 2.0, 10.9, 0.36)


@piece("floors2", "vwArcStar")
def _(p):
    pixels(p, STAR, 0.0, 2.0, 10.9, 0.36)


# ---- the carpet: loose shapes lying on a tile (its middle is 0, 0, 0)

@piece("floors2", "vfArcA")
def _(p):
    for cx, cy, r, a in ((-1.1, 0.9, 0.5, 0.3), (1.2, -1.0, 0.36, 1.5)):
        pts = [(cx + r * cos(a + 2 * pi * k / 3), cy + r * sin(a + 2 * pi * k / 3)) for k in range(3)]
        b = bmesh.new()
        lo = [b.verts.new((x, y, 0.0)) for x, y in pts]
        hi = [b.verts.new((x, y, 0.03)) for x, y in pts]
        b.faces.new(hi)
        for i in range(3):
            j = (i + 1) % 3
            b.faces.new((lo[i], lo[j], hi[j], hi[i]))
        p._take(b, C)
        flat(p, 4)


@piece("floors2", "vfArcB")
def _(p):
    pts = [(0.2, 1.5), (0.6, 1.2), (0.3, 0.8), (0.75, 0.5), (0.45, 0.1), (0.9, -0.2)]
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        L = math.hypot(x1 - x0, y1 - y0)
        m = Matrix.Translation(((x0 + x1) / 2, (y0 + y1) / 2, 0.015)) @ Matrix.Rotation(math.atan2(y1 - y0, x1 - x0), 4, "Z") @ Matrix.Diagonal((L + 0.1, 0.14, 0.03, 1))
        b = bmesh.new()
        bmesh.ops.create_cube(b, size=1.0)
        p._take(b, C, m)
        flat(p, 6)


@piece("floors2", "vfArcC")
def _(p):
    for x, y, r in ((-0.9, -1.1, 0.34), (-0.1, 0.1, 0.16), (1.4, 1.3, 0.22)):
        p.lathe(x, y, [(0, 0.0), (r, 0.0), (r, 0.03), (0, 0.03)], C, n=14)


# ---- the cabinets: one body, three games

CAB = [(0.35, 0.0), (3.1, 0.0), (3.1, 2.9), (3.55, 3.5), (3.5, 3.85), (2.5, 4.25), (1.95, 6.5), (2.9, 6.9), (2.9, 8.0), (0.35, 8.0)]


@piece("floors2", "vcabBody")
def _(p):
    inner = [(0.4, 0.15), (2.9, 0.15), (2.9, 3.0), (3.3, 3.55), (2.4, 4.0), (1.8, 6.5), (2.7, 6.95), (2.7, 7.9), (0.4, 7.9)]
    side(p, inner, 0.55, 3.45)
    p.box(2.85, 1.2, 0.9, 2.98, 2.8, 2.4, C, bevel=0.05)


@piece("floors2", "vcabSides")
def _(p):
    side(p, CAB, 0.3, 0.62)
    side(p, CAB, 3.38, 3.7)


@piece("floors2", "vcabScreen")
def _(p):
    side(p, [(2.42, 4.3), (2.46, 4.32), (1.96, 6.36), (1.9, 6.34)], 0.85, 3.15)


@piece("floors2", "vcabGlow")
def _(p):
    p.box(2.7, 0.66, 7.0, 2.84, 3.34, 7.85, C, bevel=0.04)
    for y in (0.46, 3.54):
        bar(p, (3.12, y, 0.1), (3.12, y, 2.9), 0.05)


@piece("floors2", "vcabStick")
def _(p):
    bar(p, (2.95, 2.85, 3.7), (3.0, 2.85, 4.25), 0.06)
    ball(p, 3.0, 2.85, 4.35, 0.19)


@piece("floors2", "vcabButtons")
def _(p):
    for k in range(3):
        p.lathe(2.95, 2.0 - 0.48 * k, [(0, 3.7), (0.17, 3.7), (0.15, 3.92), (0, 3.95)], C, n=10)
    for y in (1.65, 2.35):
        p.box(2.95, y - 0.14, 1.6, 3.06, y + 0.14, 2.1, C, bevel=0.02)


def marquee(name, text, size):
    @piece("floors2", name)
    def _(p):
        words(p, text, size, 2.9, 2.0, 7.42, deep=0.1)


marquee("vcabTower", "TOWER", 0.72)

# the picture on the cabinet's screen: a wobbly tower of blocks


@piece("floors2", "vcabTowerArt")
def _(p):
    for k, dy in enumerate((0.0, 0.06, -0.08, 0.05, 0.2)):
        z = 4.5 + 0.36 * k
        x = 2.47 - (z - 4.32) * 0.2451
        p.box(x - 0.06, 1.55 + dy, z, x + 0.06, 2.45 + dy, z + 0.3, C, bevel=0.0)


# ---- the beat machine: a screen, two speakers and a pad to dance on (2 x 2)

@piece("floors2", "vbeatBody")
def _(p):
    side(p, [(0.3, 0.0), (2.6, 0.0), (2.6, 3.6), (2.1, 4.4), (1.8, 8.2), (2.4, 8.5), (2.4, 9.6), (0.3, 9.6)], 1.3, 6.7)
    for y in (0.75, 7.25):
        p.box(0.4, y - 0.6, 0.0, 2.3, y + 0.6, 7.4, C, bevel=0.15)


@piece("floors2", "vbeatScreen")
def _(p):
    side(p, [(2.12, 4.6), (2.18, 4.62), (1.88, 8.0), (1.8, 8.0)], 1.8, 6.2)


@piece("floors2", "vbeatCones")
def _(p):
    for y in (0.75, 7.25):
        for z, r in ((1.6, 0.48), (3.6, 0.48), (5.6, 0.4)):
            cone(p, y, z, r, 2.32)


@piece("floors2", "vbeatNeon")
def _(p):
    for y in (1.36, 6.64):
        bar(p, (2.66, y, 0.2), (2.66, y, 3.6), 0.08)
    for y in (0.75, 7.25):
        for z, r in ((1.6, 0.54), (3.6, 0.54), (5.6, 0.46)):
            m = Matrix.Translation((2.34, 0, z)) @ Matrix.Rotation(pi / 2, 4, "Y")
            prof = [(r + 0.05 * cos(2 * pi * k / 6), 0.05 * sin(2 * pi * k / 6)) for k in range(6)]
            p.lathe(0, y, prof + prof[:1], C, n=20, matrix=m)


@piece("floors2", "vbeatSign")
def _(p):
    words(p, "BEAT", 1.15, 2.46, 4.0, 9.05, deep=0.14)


@piece("floors2", "vbeatPad")
def _(p):
    p.box(3.0, 1.3, 0.0, 7.8, 6.7, 0.35, C, bevel=0.1)
    # the bar behind the dancer
    p.tube([(7.4, 1.7, 0.2), (7.4, 1.7, 2.6), (7.4, 2.1, 3.0), (7.4, 5.9, 3.0), (7.4, 6.3, 2.6), (7.4, 6.3, 0.2)], 0.13, C, n=8)


ARROWS = {"N": (0.0, (3.9, 4.0)), "S": (pi, (6.5, 4.0)), "E": (pi / 2, (5.2, 2.55)), "W": (-pi / 2, (5.2, 5.45))}


def arrow(p, cx, cy, a, s, z0, z1):
    pts = [(-0.55, 0.0), (0.05, 0.6), (0.05, 0.22), (0.55, 0.22), (0.55, -0.22), (0.05, -0.22), (0.05, -0.6)]
    b = bmesh.new()
    vs = [(cx + s * (x * cos(a) - y * sin(a)), cy + s * (x * sin(a) + y * cos(a))) for x, y in pts]
    lo = [b.verts.new((x, y, z0)) for x, y in vs]
    hi = [b.verts.new((x, y, z1)) for x, y in vs]
    b.faces.new(hi)
    b.faces.new(lo[::-1])
    for i in range(7):
        j = (i + 1) % 7
        b.faces.new((lo[i], lo[j], hi[j], hi[i]))
    p._take(b, C)
    flat(p, 9)


@piece("floors2", "vbeatArrowsA")
def _(p):
    for k in ("N", "S"):
        a, (x, y) = ARROWS[k]
        arrow(p, x, y, a, 1.0, 0.33, 0.43)


@piece("floors2", "vbeatArrowsB")
def _(p):
    for k in ("E", "W"):
        a, (x, y) = ARROWS[k]
        arrow(p, x, y, a, 1.0, 0.33, 0.43)


# ---- the suitcase game: a table with holes and cases popping out (1 x 2)

@piece("floors2", "vbagsBody")
def _(p):
    side(p, [(0.5, 0.0), (3.1, 0.0), (3.3, 2.7), (0.5, 3.5)], 0.4, 7.6)
    side(p, [(0.3, 0.0), (0.95, 0.0), (0.95, 7.0), (0.3, 7.0)], 0.4, 7.6)


@piece("floors2", "vbagsTrim")
def _(p):
    p.box(0.2, 0.25, 6.9, 1.1, 7.75, 7.3, C, bevel=0.08)
    for y in (0.33, 7.67):
        side(p, [(0.35, 0.0), (3.2, 0.0), (3.45, 2.85), (0.35, 3.75)], y - 0.12, y + 0.12)


def tabletop(x):
    return 3.5 - (x - 0.5) * 0.8 / 2.8


@piece("floors2", "vbagsHoles")
def _(p):
    for x in (1.5, 2.6):
        for y in (1.6, 3.2, 4.8, 6.4):
            z = tabletop(x)
            p.lathe(x, y, [(0, z - 0.05), (0.46, z - 0.05), (0.46, z + 0.07), (0, z + 0.07)], C, n=14)


def suitcase(p, x, y, part):
    z = tabletop(x)
    if part == "case":
        p.box(x - 0.2, y - 0.4, z, x + 0.2, y + 0.4, z + 0.62, C, bevel=0.07)
    else:
        for s in (-0.22, 0.22):
            p.box(x - 0.22, y + s - 0.05, z, x + 0.22, y + s + 0.05, z + 0.64, C, bevel=0.01)
        p.tube([(x, y - 0.14, z + 0.6), (x, y - 0.14, z + 0.78), (x, y + 0.14, z + 0.78), (x, y + 0.14, z + 0.6)], 0.04, C, n=6)


@piece("floors2", "vbagsCasesA")
def _(p):
    suitcase(p, 1.5, 1.6, "case")
    suitcase(p, 2.6, 4.8, "case")


@piece("floors2", "vbagsCasesB")
def _(p):
    suitcase(p, 1.5, 4.8, "case")
    suitcase(p, 2.6, 1.6, "case")
    suitcase(p, 1.5, 6.4, "case")


@piece("floors2", "vbagsStraps")
def _(p):
    for x, y in ((1.5, 1.6), (2.6, 4.8), (1.5, 4.8), (2.6, 1.6), (1.5, 6.4)):
        suitcase(p, x, y, "strap")


@piece("floors2", "vbagsSign")
def _(p):
    words(p, "BAG DASH", 1.05, 1.0, 4.0, 5.6, deep=0.14)


# ---- the prize counter (1 x 4) and the shelf of plush cats behind it

@piece("floors2", "vprizeBody")
def _(p):
    p.box(0.8, 0.2, 0.0, 3.1, 15.8, 0.5, C, bevel=0.06)
    p.box(0.7, 0.1, 2.9, 3.2, 15.9, 3.2, C, bevel=0.08)
    for y in (0.35, 5.3, 10.7, 15.65):
        p.box(0.8, y - 0.15, 0.5, 3.1, y + 0.15, 2.9, C, bevel=0.03)
    p.box(0.8, 0.3, 0.5, 1.0, 15.7, 2.9, C, bevel=0.0)


@piece("floors2", "vprizeGlass")
def _(p):
    p.box(2.95, 0.5, 0.5, 3.03, 15.5, 2.9, C, bevel=0.0)


@piece("floors2", "vprizeNeon")
def _(p):
    p.box(3.08, 0.2, 2.72, 3.24, 15.8, 2.86, C, bevel=0.02)
    p.box(3.08, 0.2, 0.2, 3.2, 15.8, 0.34, C, bevel=0.02)


def plush(p, x, y, z, s, part):
    if part == "body":
        ball(p, x, y, z + 0.42 * s, 0.42 * s, nu=12, nv=8)
        ball(p, x + 0.04, y, z + 1.05 * s, 0.4 * s, nu=14, nv=8)
        for d in (-1, 1):
            p.lathe(x, y + d * 0.24 * s, [(0.15 * s, z + 1.28 * s), (0.0, z + 1.65 * s)], C, n=6)
            ball(p, x + 0.32 * s, y + d * 0.2 * s, z + 0.14 * s, 0.15 * s, nu=8, nv=6)
    else:
        for d in (-1, 1):
            ball(p, x + 0.38 * s + 0.04, y + d * 0.15 * s, z + 1.1 * s, 0.06 * s, nu=8, nv=6)
        ball(p, x + 0.42 * s + 0.02, y, z + 0.98 * s, 0.05 * s, nu=8, nv=6)


SHELF_Y = [1.2 + 1.95 * k for k in range(8)]


@piece("floors2", "vplushShelf")
def _(p):
    for z in (6.0, 8.6):
        p.box(0.0, 0.2, z, 1.3, 15.8, z + 0.25, C, bevel=0.05)
    for y in (0.2, 15.6):
        p.box(0.0, y, 5.4, 1.1, y + 0.2, 10.6, C, bevel=0.05)


def plush_row(name, pick, part):
    @piece("floors2", name)
    def _(p):
        for k, y in enumerate(SHELF_Y):
            for r, z in enumerate((6.25, 8.85)):
                if part == "face" or (k + r) % 3 == pick:
                    plush(p, 0.62, y, z, 1.0, part)


plush_row("vplushA", 0, "body")
plush_row("vplushB", 1, "body")
plush_row("vplushC", 2, "body")
plush_row("vplushFaces", 0, "face")


# one plush on its own (the cat that jumps out in Bag Dash)
@piece("floors2", "vcatBody")
def _(p):
    plush(p, 0.0, 0.0, -0.8, 1.0, "body")


@piece("floors2", "vcatFace")
def _(p):
    plush(p, 0.0, 0.0, -0.8, 1.0, "face")


@piece("floors2", "vbagCase")
def _(p):
    p.box(-0.35, -0.75, -0.6, 0.35, 0.75, 0.5, C, bevel=0.12)


@piece("floors2", "vbagTrim")
def _(p):
    for s in (-0.42, 0.42):
        p.box(-0.38, s - 0.09, -0.62, 0.38, s + 0.09, 0.53, C, bevel=0.02)
    p.tube([(0, -0.25, 0.48), (0, -0.25, 0.8), (0, 0.25, 0.8), (0, 0.25, 0.48)], 0.07, C, n=8)


# ---- a gumball machine

@piece("floors2", "vgumBase")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0), (0.95, 0), (0.95, 0.2), (0.3, 0.45), (0.25, 2.2), (0.75, 2.5), (0.85, 3.5), (0.7, 3.7), (0, 3.7)], C, n=18)
    p.lathe(2.0, 2.0, [(0, 5.75), (0.7, 5.75), (0.6, 6.05), (0.15, 6.2), (0, 6.3)], C, n=18)


@piece("floors2", "vgumGlass")
def _(p):
    ball(p, 2.0, 2.0, 4.75, 1.2, nu=20, nv=12)


def gums(name, seed):
    @piece("floors2", name)
    def _(p):
        import random
        rnd = random.Random(seed)
        for _k in range(9):
            a, r, z = rnd.uniform(0, 2 * pi), rnd.uniform(0.1, 0.85), rnd.uniform(3.95, 4.75)
            r *= min(1.0, math.sqrt(max(0.05, 1.1 - (z - 4.75) ** 2)) - 0.15)
            ball(p, 2.0 + r * cos(a), 2.0 + r * sin(a), z, 0.22, nu=8, nv=6)


gums("vgumBallsA", 1)
gums("vgumBallsB", 2)
gums("vgumBallsC", 3)


@piece("floors2", "vgumMetal")
def _(p):
    p.box(2.7, 1.65, 2.6, 2.95, 2.35, 3.3, C, bevel=0.05)
    p.lathe(0, 0, [(0, -0.1), (0.2, -0.1), (0.2, 0.1), (0, 0.1)], C, n=10, matrix=Matrix.Translation((3.0, 2.0, 2.95)) @ Matrix.Rotation(pi / 2, 4, "Y"))


# ---- the high-score board (1 x 3, hangs on the wall; text is drawn in game)

@piece("floors2", "vscoreFrame")
def _(p):
    p.box(0.0, 0.2, 3.6, 0.5, 11.8, 12.0, C, bevel=0.14)


@piece("floors2", "vscoreBulbs")
def _(p):
    for k in range(13):
        y = 0.5 + 11.0 * k / 12
        for z in (3.88, 11.72):
            ball(p, 0.52, y, z, 0.15, nu=8, nv=6)
    for k in range(1, 9):
        z = 3.88 + 7.84 * k / 9
        for y in (0.5, 11.5):
            ball(p, 0.52, y, z, 0.15, nu=8, nv=6)


@piece("floors2", "vscoreGlass")
def _(p):
    p.box(0.48, 0.85, 4.2, 0.6, 11.15, 11.4, C, bevel=0.0)


# ---- the sign, and the keeper's cap

@piece("floors2", "vsignArcadeText")
def _(p):
    words(p, "ARCADE", 2.0, 0.35, 0.0, 0.0, deep=0.2)


@piece("floors2", "vsignArcadeFrame")
def _(p):
    for z in (-1.35, 1.35):
        y = -5.0
        for k in range(10):
            p.box(0.1, y + k, z - 0.1 + (0.2 if k % 2 else 0), 0.3, y + k + 1.0, z + 0.1 + (0.2 if k % 2 else 0), C, bevel=0.0)


@piece("floors2", "npcCap")
def _(p):
    p.puff(-0.66, -0.66, 0.28, 0.66, 0.66, 0.98, C, e=0.75, nu=18, nv=10)
    p.puff(0.3, -0.5, 0.34, 1.15, 0.5, 0.48, C, e=0.7, nu=16, nv=6)


# =================================================================== GARDEN
import random as _random


def leaves(p, spots, size=0.5, seed=1, flat_=0.35):
    """A bunch of simple leaves (bent diamonds) at the given points."""
    rnd = _random.Random(seed)
    b = bmesh.new()
    for x, y, z in spots:
        yaw, tip = rnd.uniform(0, 2 * pi), rnd.uniform(-0.5, 0.5)
        s = size * rnd.uniform(0.75, 1.2)
        m = Matrix.Translation((x, y, z)) @ Matrix.Rotation(yaw, 4, "Z") @ Matrix.Rotation(tip, 4, "Y")
        pts = [(-0.5, 0, 0), (0, -0.36, 0.08), (0.6, 0, -0.06), (0, 0.36, 0.08)]
        hi = [b.verts.new(m @ Vector((a * s, c * s, d * s + 0.03))) for a, c, d in pts]
        lo = [b.verts.new(m @ Vector((a * s, c * s, d * s - 0.03))) for a, c, d in pts]
        b.faces.new(hi)
        b.faces.new(lo[::-1])
        for i in range(4):
            j = (i + 1) % 4
            b.faces.new((lo[i], lo[j], hi[j], hi[i]))
    n = len(b.faces)
    p._take(b, C)
    flat(p, n)


def simple_back(style, name):
    @piece(style, name)
    def _(p):
        p.box(-0.8, 0.0, -1.2, 0.0, 4.0, TALL, C, bevel=0.0)
        p.box(-0.8, 0.0, TALL - 0.5, 0.45, 4.0, TALL + 0.1, C, bevel=0.05)


simple_back("floors3", "vwGarBack")


@piece("floors3", "vwGarBase")
def _(p):
    p.box(0.0, 0.0, 0.0, 0.4, 4.0, 0.4, C, bevel=0.04)
    for r in range(3):
        for k in range(3):
            y0 = k * 2.0 - (1.0 if r % 2 else 0.0)
            a, b = max(0.0, y0) + 0.04, min(4.0, y0 + 2.0) - 0.04
            if b - a > 0.2:
                p.box(0.0, a, 0.45 + 0.85 * r, 0.32, b, 1.22 + 0.85 * r, C, bevel=0.07)


@piece("floors3", "vwGarFrame")
def _(p):
    p.box(0.0, 0.0, 3.05, 0.7, 4.0, 3.4, C, bevel=0.05)
    for y0, y1 in ((0.0, 0.2), (3.8, 4.0), (1.92, 2.08)):
        p.box(0.0, y0, 3.4, 0.3, y1, 13.4, C, bevel=0.02)
    for z in (6.2, 9.0):
        p.box(0.0, 0.0, z, 0.24, 4.0, z + 0.16, C, bevel=0.02)
    pts = [(0.18, 2.0 + 1.8 * cos(a), 11.4 + 1.6 * sin(a)) for a in [pi * k / 12 for k in range(13)]]
    p.tube(pts, 0.1, C, n=6)
    p.box(0.0, 0.0, 11.32, 0.24, 4.0, 11.48, C, bevel=0.02)


@piece("floors3", "vwGarGlass")
def _(p):
    p.box(0.0, 0.1, 3.4, 0.08, 3.9, 13.4, C, bevel=0.0)


@piece("floors3", "vwGarIvy")
def _(p):
    rnd = _random.Random(4)
    spots = []
    for y, depth in ((0.5, 5.5), (1.1, 3.6), (3.3, 4.6), (3.8, 2.6), (2.3, 1.6)):
        z = 13.6
        while z > 13.6 - depth:
            spots.append((0.35 + rnd.uniform(0, 0.15), min(3.8, max(0.2, y + rnd.uniform(-0.3, 0.3))), z))
            z -= 0.32
    leaves(p, spots, 0.75, 5)


@piece("floors3", "vfGrass")
def _(p):
    rnd = _random.Random(9)
    for _k in range(9):
        x, y = rnd.uniform(-1.7, 1.7), rnd.uniform(-1.7, 1.7)
        for d in (-1, 0, 1):
            p.lathe(x + d * 0.1, y, [(0.06, 0.0), (0.0, 0.34 - abs(d) * 0.1)], C, n=4)


@piece("floors3", "vfDaisy")
def _(p):
    for x, y in ((-1.1, 0.8), (0.9, -1.2), (1.3, 1.0)):
        for k in range(5):
            a = 2 * pi * k / 5
            p.lathe(x + 0.13 * cos(a), y + 0.13 * sin(a), [(0, 0.16), (0.09, 0.17), (0, 0.21)], C, n=6)


@piece("floors3", "vfPaving")
def _(p):
    # four flat stones on a tile of grass
    for x0, y0, x1, y1 in ((-1.9, -1.85, -0.1, 0.35), (0.05, -1.9, 1.85, -0.15), (-1.8, 0.5, 0.25, 1.9), (0.4, 0.0, 1.9, 1.8)):
        p.box(x0, y0, 0.0, x1, y1, 0.07, C, bevel=0.05)


# ---- a blossom tree (2 x 2)

@piece("floors3", "gTreeTrunk")
def _(p):
    p.tube([(4, 4, 0), (4.1, 3.9, 1.6), (3.9, 4.1, 3.4), (4.0, 4.0, 5.0)], 0.5, C, n=10)
    p.tube([(3.95, 4.05, 3.2), (2.9, 3.1, 4.6), (2.3, 2.7, 6.0)], 0.28, C, n=8)
    p.tube([(4.0, 4.0, 3.6), (5.2, 4.8, 5.0), (5.7, 5.3, 6.2)], 0.28, C, n=8)
    p.lathe(4, 4, [(0.95, 0.0), (0.7, 0.2), (0.48, 0.8)], C, n=10)


PUFFS = [(4.9, 3.6, 9.2, 1.2), (3.1, 4.6, 9.1, 1.25), (3.6, 2.4, 8.3, 1.3), (5.0, 5.7, 8.4, 1.25), (1.5, 4.0, 7.0, 1.1), (6.6, 4.0, 7.2, 1.1), (4.0, 4.0, 8.2, 2.2), (2.3, 2.9, 7.0, 1.7), (5.7, 5.1, 7.1, 1.75), (5.4, 2.6, 7.4, 1.5), (2.7, 5.5, 7.5, 1.55), (4.1, 4.0, 9.8, 1.4)]


@piece("floors3", "gTreeLeaves")
def _(p):
    for x, y, z, r in PUFFS:
        ball(p, x, y, z, r, squash=0.8, nu=12, nv=8)


@piece("floors3", "gTreeBloom")
def _(p):
    rnd = _random.Random(2)
    for x, y, z, r in PUFFS:
        for _k in range(10):
            a, t = rnd.uniform(0, 2 * pi), rnd.uniform(-0.4, 1.3)
            ball(p, x + r * cos(t) * cos(a), y + r * cos(t) * sin(a), z + 0.8 * r * sin(t), 0.24, nu=6, nv=4)


@piece("floors3", "gTreeBed")
def _(p):
    p.lathe(4, 4, [(0, 0), (3.2, 0), (3.2, 0.7), (2.6, 0.7), (2.6, 0.45), (0, 0.45)], C, n=20)


@piece("floors3", "gTreeSoil")
def _(p):
    p.lathe(4, 4, [(0, 0.4), (2.62, 0.4), (2.4, 0.62), (0, 0.66)], C, n=20)


# ---- a box hedge and a flower bed (1 x 2)

@piece("floors3", "gHedgeBox")
def _(p):
    p.box(0.7, 0.3, 0.0, 3.3, 7.7, 1.1, C, bevel=0.1)
    p.box(0.55, 0.15, 0.9, 3.45, 7.85, 1.2, C, bevel=0.06)


@piece("floors3", "gHedgeLeaves")
def _(p):
    for k in range(4):
        p.puff(0.8, 0.35 + 1.83 * k, 0.9, 3.2, 2.2 + 1.83 * k, 3.3, C, e=0.5, nu=14, nv=8)


@piece("floors3", "gBedSoil")
def _(p):
    p.box(0.9, 0.5, 1.1, 3.1, 7.5, 1.3, C, bevel=0.05)


@piece("floors3", "gBedLeaves")
def _(p):
    rnd = _random.Random(7)
    leaves(p, [(rnd.uniform(0.9, 3.1), rnd.uniform(0.5, 7.5), rnd.uniform(1.35, 2.0)) for _k in range(110)], 0.8, 8)


def blooms(name, seed):
    @piece("floors3", name)
    def _(p):
        rnd = _random.Random(seed)
        for _k in range(8):
            x, y, z = rnd.uniform(1.0, 3.0), rnd.uniform(0.6, 7.4), rnd.uniform(2.0, 2.9)
            for j in range(5):
                a = 2 * pi * j / 5
                ball(p, x + 0.2 * cos(a), y + 0.2 * sin(a), z, 0.17, squash=0.7, nu=6, nv=4)


blooms("gBedBloomA", 11)
blooms("gBedBloomB", 12)


@piece("floors3", "gBedStems")
def _(p):
    for seed in (11, 12):
        rnd = _random.Random(seed)
        for _k in range(8):
            x, y, z = rnd.uniform(1.0, 3.0), rnd.uniform(0.6, 7.4), rnd.uniform(2.0, 2.9)
            bar(p, (x, y, 1.1), (x, y, z), 0.05, 4)
            ball(p, x, y, z + 0.12, 0.13, nu=6, nv=4)


# ---- a swing bench under a little roof of leaves (1 x 3)

@piece("floors3", "gSwingFrame")
def _(p):
    for y in (0.5, 11.5):
        for x in (0.5, 3.5):
            p.box(x - 0.18, y - 0.18, 0.0, x + 0.18, y + 0.18, 8.0, C, bevel=0.04)
        p.box(0.2, y - 0.16, 7.8, 3.8, y + 0.16, 8.2, C, bevel=0.04)
    for x in (0.7, 1.5, 2.3, 3.1):
        p.box(x - 0.1, 0.0, 8.2, x + 0.1, 12.0, 8.5, C, bevel=0.03)


@piece("floors3", "gSwingSeat")
def _(p):
    for k in range(4):
        p.box(1.2 + 0.55 * k, 1.5, 2.3, 1.65 + 0.55 * k, 10.5, 2.5, C, bevel=0.04)
    for k in range(3):
        p.box(1.05, 1.5, 2.8 + 0.6 * k, 1.2, 10.5, 3.25 + 0.6 * k, C, bevel=0.04)
    for y in (1.6, 10.4):
        p.box(1.0, y - 0.12, 2.15, 3.4, y + 0.12, 2.35, C, bevel=0.03)


@piece("floors3", "gSwingRopes")
def _(p):
    for y in (1.6, 10.4):
        for x in (1.1, 3.3):
            bar(p, (x, y, 2.3), (2.1 + (x - 2.1) * 0.6, y, 8.2), 0.06, 6)


@piece("floors3", "gSwingCushion")
def _(p):
    for k in range(3):
        p.puff(1.15, 1.7 + 2.95 * k, 2.35, 3.45, 4.55 + 2.95 * k, 2.95, C, e=0.35, nu=16, nv=6)


@piece("floors3", "gSwingLeaves")
def _(p):
    rnd = _random.Random(14)
    spots = [(rnd.uniform(0.2, 3.8), rnd.uniform(0.1, 11.9), rnd.uniform(8.3, 8.9)) for _k in range(80)]
    for _k in range(10):
        x, y = rnd.uniform(0.2, 0.9), rnd.uniform(0.3, 11.7)
        spots += [(x, y, 8.2 - 0.35 * j) for j in range(rnd.randint(2, 6))]
    leaves(p, spots, 0.85, 15)


# ---- the garden's drink cart (1 x 3)

@piece("floors3", "gCartWood")
def _(p):
    p.box(0.9, 0.5, 0.9, 3.1, 11.5, 3.0, C, bevel=0.08)
    for y in (0.6, 11.4):
        for x in (1.1, 2.9):
            p.box(x - 0.12, y - 0.12, 3.0, x + 0.12, y + 0.12, 8.0, C, bevel=0.03)


@piece("floors3", "gCartTop")
def _(p):
    p.box(0.7, 0.2, 2.95, 3.4, 11.8, 3.25, C, bevel=0.06)
    for k in range(6):
        p.box(3.08, 0.8 + 1.8 * k, 1.1, 3.16, 2.2 + 1.8 * k, 2.8, C, bevel=0.03)


def awning(name, pick):
    @piece("floors3", name)
    def _(p):
        for k in range(8):
            if k % 2 == pick:
                y0, y1 = 1.5 * k, 1.5 * k + 1.5
                side(p, [(0.3, 8.6), (2.0, 9.4), (4.0, 7.9), (4.0, 7.75), (2.0, 9.2), (0.3, 8.4)], y0, y1)
                p.lathe(0, 0, [(0, 0.0), (0.75, 0.0), (0.75, 0.12), (0, 0.12)], C, n=12, matrix=Matrix.Translation((3.95, (y0 + y1) / 2, 7.8)) @ Matrix.Rotation(pi / 2, 4, "Y") @ Matrix.Diagonal((0.65, 1, 1, 1)))


awning("gCartAwningA", 0)
awning("gCartAwningB", 1)


@piece("floors3", "gCartWheels")
def _(p):
    for y in (2.4, 9.6):
        m = Matrix.Translation((3.2, y, 1.1)) @ Matrix.Rotation(pi / 2, 4, "Y")
        prof = [(1.0 + 0.1 * cos(2 * pi * k / 6), 0.1 * sin(2 * pi * k / 6)) for k in range(6)]
        p.lathe(0, 0, prof + prof[:1], C, n=20, matrix=m)
        p.lathe(0, 0, [(0, -0.12), (0.22, -0.12), (0.22, 0.14), (0, 0.18)], C, n=10, matrix=m)
        for k in range(4):
            a = pi * k / 4
            bar(p, (3.2, y - cos(a), 1.1 - sin(a)), (3.2, y + cos(a), 1.1 + sin(a)), 0.05, 5)


@piece("floors3", "gCartJars")
def _(p):
    for y in (1.6, 3.2, 8.8, 10.4):
        p.lathe(1.9, y, [(0, 3.25), (0.5, 3.25), (0.55, 4.3), (0.3, 4.6), (0.3, 4.75), (0, 4.75)], C, n=14)


@piece("floors3", "gCartFruit")
def _(p):
    for dx, dy, dz in ((0, 0, 0), (0.45, 0.2, 0), (0.1, 0.5, 0), (-0.4, 0.25, 0), (0.05, 0.25, 0.4)):
        ball(p, 2.2 + dx, 5.9 + dy, 3.55 + dz, 0.28, nu=10, nv=6)


# ---- a lily pond (2 x 2)

@piece("floors3", "gPondStones")
def _(p):
    rnd = _random.Random(3)
    for k in range(16):
        a = 2 * pi * k / 16
        r = 3.35
        x, y = 4 + r * cos(a), 4 + r * sin(a)
        p.puff(x - 0.62, y - 0.62, -0.1, x + 0.62, y + 0.62, rnd.uniform(0.45, 0.8), C, e=0.6, nu=9, nv=6)


@piece("floors3", "gPondWater")
def _(p):
    p.lathe(4, 4, [(0, 0.0), (3.2, 0.0), (3.2, 0.22), (0, 0.22)], C, n=24)


@piece("floors3", "gPondLily")
def _(p):
    for x, y, r, a0 in ((3.0, 3.2, 0.7, 0.5), (5.2, 4.6, 0.85, 2.2), (3.7, 5.5, 0.55, 4.0)):
        pts = [(x, y)] + [(x + r * cos(a0 + 5.6 * k / 12), y + r * sin(a0 + 5.6 * k / 12)) for k in range(13)]
        b = bmesh.new()
        hi = [b.verts.new((px, py, 0.3)) for px, py in pts]
        lo = [b.verts.new((px, py, 0.22)) for px, py in pts]
        b.faces.new(hi)
        for i in range(len(pts)):
            j = (i + 1) % len(pts)
            b.faces.new((lo[i], lo[j], hi[j], hi[i]))
        n = len(b.faces)
        p._take(b, C)
        flat(p, n)


@piece("floors3", "gPondBloom")
def _(p):
    for x, y in ((5.2, 4.6), (3.0, 3.2)):
        for ring_, n, lean in ((0.16, 6, 0.5), (0.3, 8, 1.0)):
            for k in range(n):
                a = 2 * pi * k / n
                m = Matrix.Translation((x, y, 0.35)) @ Matrix.Rotation(a, 4, "Z") @ Matrix.Rotation(lean, 4, "Y") @ Matrix.Diagonal((0.4, 1, 1, 1))
                p.lathe(0, 0, [(0, 0), (0.16, 0.2), (0, 0.55)], C, n=6, matrix=m)


@piece("floors3", "vsignGardenText")
def _(p):
    words(p, "GARDEN CAFE", 1.55, 0.45, 0.0, 0.0, deep=0.2)


@piece("floors3", "vsignGardenBoard")
def _(p):
    p.box(0.1, -6.4, -1.15, 0.4, 6.4, 1.15, C, bevel=0.14)


@piece("floors3", "npcStraw")
def _(p):
    p.lathe(0, 0, [(0, 0.5), (1.15, 0.42), (1.15, 0.5), (0.64, 0.6), (0.58, 1.02), (0, 1.1)], C, n=18)


@piece("floors3", "npcStrawBand")
def _(p):
    p.lathe(0, 0, [(0.66, 0.58), (0.68, 0.58), (0.66, 0.78), (0.6, 0.78)], C, n=18)


# one butterfly, middle at 0, 0, 0: the two wings beat in the game
@piece("floors3", "gFlyWing")
def _(p):
    b = bmesh.new()
    for pts in ([(0.3, 0.04), (0.42, 0.5), (0.1, 0.62), (-0.02, 0.06)], [(0.0, 0.06), (-0.04, 0.46), (-0.34, 0.4), (-0.24, 0.04)]):
        hi = [b.verts.new((x, y, 0.015)) for x, y in pts]
        lo = [b.verts.new((x, y, -0.015)) for x, y in pts]
        b.faces.new(hi)
        b.faces.new(lo[::-1])
        for i in range(4):
            j = (i + 1) % 4
            b.faces.new((lo[i], lo[j], hi[j], hi[i]))
    p._take(b, C)
    flat(p, 12)


# ================================================================== GALLERY

simple_back("floors3", "vwGalBack")


@piece("floors3", "vwGalPanel")
def _(p):
    p.box(0.0, 0.0, 0.0, 0.4, 4.0, 0.7, C, bevel=0.05)
    p.box(0.0, 0.0, 3.0, 0.4, 4.0, 3.3, C, bevel=0.05)
    for (y0, z0, y1, z1) in ((0.35, 0.95, 3.65, 1.12), (0.35, 2.6, 3.65, 2.77), (0.35, 0.95, 0.52, 2.77), (3.48, 0.95, 3.65, 2.77)):
        p.box(0.0, y0, z0, 0.18, y1, z1, C, bevel=0.03)


@piece("floors3", "vwGalRail")
def _(p):
    p.box(0.0, 0.0, 12.2, 0.35, 4.0, 12.45, C, bevel=0.05)
    p.box(0.0, 0.0, 12.95, 0.3, 4.0, 13.1, C, bevel=0.03)


FRAME = (0.7, 4.6, 7.3, 9.9)  # y0, z0, y1, z1 of the picture itself


@piece("floors3", "gFrameGold")
def _(p):
    y0, z0, y1, z1 = FRAME
    for w, d in ((0.5, 0.3), (0.28, 0.5)):
        p.box(0.0, y0 - w, z0 - w, d, y1 + w, z0, C, bevel=0.08)
        p.box(0.0, y0 - w, z1, d, y1 + w, z1 + w, C, bevel=0.08)
        p.box(0.0, y0 - w, z0 - w, d, y0, z1 + w, C, bevel=0.08)
        p.box(0.0, y1, z0 - w, d, y1 + w, z1 + w, C, bevel=0.08)
    for y in (y0 - 0.3, y1 + 0.3):
        for z in (z0 - 0.3, z1 + 0.3):
            ball(p, 0.4, y, z, 0.34, nu=10, nv=6)
    # a crown in the middle of the top
    p.puff(0.1, 3.3, z1 + 0.25, 0.6, 4.7, z1 + 0.95, C, e=0.7, nu=12, nv=6)


@piece("floors3", "gFrameBack")
def _(p):
    y0, z0, y1, z1 = FRAME
    p.box(0.0, y0 - 0.1, z0 - 0.1, 0.16, y1 + 0.1, z1 + 0.1, C, bevel=0.0)


@piece("floors3", "gFrameLamp")
def _(p):
    p.tube([(0.2, 4.0, 11.4), (0.9, 4.0, 11.6), (1.15, 4.0, 11.3)], 0.07, C, n=6)
    m = Matrix.Translation((1.15, 4.0, 11.2)) @ Matrix.Rotation(pi / 2, 4, "X")
    p.lathe(0, 0, [(0, -1.1), (0.2, -1.1), (0.2, 1.1), (0, 1.1)], C, n=10, matrix=m)


@piece("floors3", "gFramePlaque")
def _(p):
    p.box(0.0, 3.0, 3.45, 0.2, 5.0, 3.9, C, bevel=0.05)


# ---- a round velvet sofa to look at pictures from (2 x 2)

@piece("floors3", "gRoundBase")
def _(p):
    p.lathe(4, 4, [(0, 0.15), (3.2, 0.15), (3.3, 0.4), (3.3, 1.1), (0, 1.1)], C, n=28)
    for k in range(8):
        a = 2 * pi * k / 8
        ball(p, 4 + 2.8 * cos(a), 4 + 2.8 * sin(a), 0.15, 0.22, nu=8, nv=6)


@piece("floors3", "gRoundSeat")
def _(p):
    for k in range(8):
        a = 2 * pi * (k + 0.5) / 8
        x, y = 4 + 2.35 * cos(a), 4 + 2.35 * sin(a)
        p.puff(x - 1.1, y - 1.1, 0.95, x + 1.1, y + 1.1, 2.45, C, e=0.7, nu=14, nv=8)


@piece("floors3", "gRoundBack")
def _(p):
    p.lathe(4, 4, [(0, 1.0), (1.45, 1.0), (1.3, 2.4), (0.95, 3.9), (0.75, 4.6), (0, 4.7)], C, n=16)


@piece("floors3", "gRoundVase")
def _(p):
    p.lathe(4, 4, [(0, 4.65), (0.4, 4.65), (0.62, 5.1), (0.4, 5.6), (0.5, 5.8), (0, 5.8)], C, n=14)


@piece("floors3", "gRoundPlant")
def _(p):
    rnd = _random.Random(6)
    leaves(p, [(4 + rnd.uniform(-0.9, 0.9), 4 + rnd.uniform(-0.9, 0.9), rnd.uniform(5.8, 7.4)) for _k in range(34)], 1.0, 9)


# ---- statues on a stand (1 x 1)

@piece("floors3", "gPedestal")
def _(p):
    p.box(0.75, 0.75, 0.0, 3.25, 3.25, 0.4, C, bevel=0.06)
    p.box(1.0, 1.0, 0.4, 3.0, 3.0, 3.6, C, bevel=0.05)
    p.box(0.8, 0.8, 3.6, 3.2, 3.2, 3.95, C, bevel=0.06)


@piece("floors3", "gStatueKnot")
def _(p):
    pts = []
    for k in range(49):
        t = 2 * pi * k / 48
        r = 0.75 + 0.3 * cos(3 * t)
        pts.append((2 + r * cos(2 * t), 2 + r * sin(2 * t), 5.35 + 0.75 * sin(3 * t)))
    p.tube(pts, 0.24, C, n=8)
    p.lathe(2, 2, [(0, 3.95), (0.6, 3.95), (0.2, 4.3), (0.14, 4.6), (0, 4.6)], C, n=12)


@piece("floors3", "gStatueCat")
def _(p):
    # a sitting cat, long neck, very proud
    p.puff(1.2, 1.35, 3.9, 2.9, 2.65, 5.6, C, e=0.8, nu=14, nv=10)
    for k in range(20):
        ball(p, 2.2 + 0.021 * k, 2, 5.1 + 0.081 * k, 0.62 - 0.0115 * k, nu=14, nv=8)
    ball(p, 2.6, 2, 6.8, 0.52, nu=14, nv=10)
    for s in (-1, 1):
        p.lathe(2.5, 2 + s * 0.28, [(0.2, 7.05), (0.0, 7.65)], C, n=6)
        bar(p, (2.7, 2 + s * 0.28, 5.3), (2.85, 2 + s * 0.28, 4.0), 0.17, 8)
    p.tube([(1.3, 2, 4.15), (0.9, 2.5, 4.1), (1.3, 3.0, 4.1), (2.0, 3.0, 4.1)], 0.14, C, n=8)


@piece("floors3", "vsignGalleryText")
def _(p):
    words(p, "GALLERY", 1.7, 0.2, 0.0, 0.0, deep=0.24)


# =================================================================== CINEMA

simple_back("floors3", "vwCinBack")


def drape(p, x0, y0, y1, z0, z1, folds, deep=0.35):
    n = folds * 8
    b = bmesh.new()
    low, top = [], []
    for k in range(n + 1):
        y = y0 + (y1 - y0) * k / n
        x = x0 + deep * (0.5 + 0.5 * cos(2 * pi * folds * k / n))
        low.append(b.verts.new((x, y, z0)))
        top.append(b.verts.new((x, y, z1)))
    for k in range(n):
        b.faces.new((low[k], low[k + 1], top[k + 1], top[k]))
    # a back, so the curtain is solid
    q = [b.verts.new(v) for v in ((x0 - 0.05, y0, z0), (x0 - 0.05, y1, z0), (x0 - 0.05, y1, z1), (x0 - 0.05, y0, z1))]
    b.faces.new(q)
    p._take(b, C)


@piece("floors3", "vwCinDrape")
def _(p):
    drape(p, 0.02, 0.0, 4.0, 0.6, 12.2, 4)


@piece("floors3", "vwCinGold")
def _(p):
    p.box(0.0, 0.0, 0.0, 0.5, 4.0, 0.6, C, bevel=0.05)
    for k in range(4):
        m = Matrix.Translation((0.1, k + 0.5, 12.3)) @ Matrix.Rotation(pi / 2, 4, "Y")
        p.lathe(0, 0, [(0, 0.0), (0.5, 0.0), (0.5, 0.45), (0, 0.5)], C, n=14, matrix=m)
    p.box(0.0, 0.0, 12.3, 0.62, 4.0, 13.0, C, bevel=0.05)


@piece("floors3", "cLampGlow")
def _(p):
    p.lathe(0.5, 2.0, [(0, 7.6), (0.35, 7.6), (0.62, 9.0), (0, 9.0)], C, n=12)


@piece("floors3", "cLampGold")
def _(p):
    p.lathe(0.5, 2.0, [(0, 7.0), (0.16, 7.2), (0.4, 7.5), (0.4, 7.7), (0, 7.7)], C, n=12)
    for s in (-1, 1):
        p.box(0.3, 2.0 + s * 0.62 - 0.06, 7.5, 0.7, 2.0 + s * 0.62 + 0.06, 9.3, C, bevel=0.02)


# ---- the big screen (1 x 8) with its curtains

@piece("floors3", "cScreenFrame")
def _(p):
    p.box(0.3, 3.4, 2.5, 0.8, 28.6, 3.0, C, bevel=0.08)
    p.box(0.3, 3.4, 12.6, 0.8, 28.6, 13.1, C, bevel=0.08)
    for y in (3.4, 28.1):
        p.box(0.3, y, 2.5, 0.8, y + 0.5, 13.1, C, bevel=0.08)
    p.box(0.2, 0.2, 0.0, 3.4, 31.8, 1.0, C, bevel=0.1)


@piece("floors3", "cScreenCloth")
def _(p):
    p.box(0.3, 3.8, 2.9, 0.55, 28.2, 12.7, C, bevel=0.0)


@piece("floors3", "cScreenCurtain")
def _(p):
    drape(p, 0.75, 0.3, 4.6, 1.0, 13.2, 5, 0.55)
    drape(p, 0.75, 27.4, 31.7, 1.0, 13.2, 5, 0.55)
    for k in range(8):
        # scallops along the top
        y = 2.0 + 4.0 * k
        pts = [(y - 2.0, 13.6)] + [(y - 2.0 * cos(pi * j / 10), 12.6 - 1.1 * sin(pi * j / 10)) for j in range(11)] + [(y + 2.0, 13.6)]
        slab(p, pts, 1.3, 1.6)


@piece("floors3", "cScreenFringe")
def _(p):
    for k in range(8):
        y = 2.0 + 4.0 * k
        p.tube([(1.5, y - 2.0 * cos(pi * j / 10), 12.55 - 1.1 * sin(pi * j / 10)) for j in range(11)], 0.12, C, n=6)
    for y in (3.9, 28.1):
        m = Matrix.Translation((1.05, y, 5.0))
        p.lathe(0, 0, [(0.7, -0.15), (0.78, 0.0), (0.7, 0.15)], C, n=12, matrix=m)


# ---- a cinema seat

@piece("floors3", "cSeatBody")
def _(p):
    p.box(0.7, 0.55, 0.0, 3.0, 3.45, 1.4, C, bevel=0.1)
    for y0, y1 in ((0.15, 0.7), (3.3, 3.85)):
        p.box(0.5, y0, 0.0, 3.3, y1, 3.1, C, bevel=0.2, seg=3)


@piece("floors3", "cSeatCushion")
def _(p):
    p.puff(0.9, 0.7, 1.2, 3.5, 3.3, 2.5, C, e=0.35, nu=18, nv=8)
    p.puff(0.2, 0.65, 2.0, 1.35, 3.35, 5.4, C, e=0.4, nu=18, nv=10)


@piece("floors3", "cSeatGold")
def _(p):
    for y in (0.42, 3.58):
        p.lathe(2.7, y, [(0.2, 3.05), (0.27, 3.05), (0.27, 3.3), (0.2, 3.3)], C, n=12)
    p.box(0.28, 1.6, 5.3, 0.9, 2.4, 5.5, C, bevel=0.05)


# ---- the old projector

@piece("floors3", "cProjStand")
def _(p):
    legs(p, [(1.4, 1.4), (1.4, 2.6), (2.6, 1.4), (2.6, 2.6)], 3.2, r=0.1, splay=0.8)
    p.box(0.8, 1.0, 3.1, 3.2, 3.0, 3.35, C, bevel=0.06)


@piece("floors3", "cProjBody")
def _(p):
    p.box(0.9, 1.2, 3.35, 3.0, 2.8, 5.1, C, bevel=0.12)
    p.lathe(0, 0, [(0, 0.0), (0.4, 0.0), (0.34, 0.5), (0.46, 0.7), (0.46, 0.9), (0, 0.9)], C, n=14, matrix=Matrix.Translation((2.95, 2.0, 4.3)) @ Matrix.Rotation(pi / 2, 4, "Y"))


@piece("floors3", "cProjReels")
def _(p):
    for x, z in ((1.1, 6.2), (2.8, 6.1)):
        m = Matrix.Translation((x, 2.0, z)) @ Matrix.Rotation(pi / 2, 4, "X")
        for dz in (-0.3, 0.2):
            p.lathe(0, 0, [(0.2, dz), (0.9, dz), (0.9, dz + 0.1), (0.2, dz + 0.1)], C, n=18, matrix=m)
        p.lathe(0, 0, [(0, -0.25), (0.45, -0.25), (0.45, 0.25), (0, 0.25)], C, n=12, matrix=m)


@piece("floors3", "cProjLens")
def _(p):
    p.lathe(0, 0, [(0, 0.88), (0.36, 0.88), (0.3, 0.98), (0, 1.02)], C, n=12, matrix=Matrix.Translation((2.95, 2.0, 4.3)) @ Matrix.Rotation(pi / 2, 4, "Y"))


# ---- a poster in a frame of bulbs (hangs on the wall)

@piece("floors3", "cPosterFrame")
def _(p):
    p.box(0.0, 0.3, 4.0, 0.45, 3.7, 9.4, C, bevel=0.1)


@piece("floors3", "cPosterSheet")
def _(p):
    p.box(0.4, 0.7, 4.4, 0.5, 3.3, 9.0, C, bevel=0.0)


@piece("floors3", "cPosterBulbs")
def _(p):
    for k in range(7):
        for z in (4.2, 9.2):
            ball(p, 0.48, 0.5 + 0.5 * k, z, 0.12, nu=8, nv=6)
    for k in range(1, 9):
        for y in (0.5, 3.5):
            ball(p, 0.48, y, 4.2 + 5.0 * k / 9, 0.12, nu=8, nv=6)


def art(name, fn):
    @piece("floors3", name)
    def _(p):
        fn(p)


art("cPosterMoon", lambda p: (p.lathe(0, 0, [(0, 0), (0.75, 0), (0.75, 0.06), (0, 0.06)], C, n=20, matrix=Matrix.Translation((0.5, 2.5, 7.8)) @ Matrix.Rotation(pi / 2, 4, "Y")),))
art("cPosterTown", lambda p: [p.box(0.5, 0.75 + 0.5 * k, 4.45, 0.58, 1.2 + 0.5 * k, 4.45 + h, C, bevel=0.0) for k, h in enumerate((1.6, 2.6, 1.2, 3.0, 1.9))])
art("cPosterCat", lambda p: pixels(p, CAT, 0.5, 2.0, 7.4, 0.3, 0.08))

# ---- the popcorn stand (1 x 3)

@piece("floors3", "cSnackBody")
def _(p):
    p.box(0.9, 0.3, 0.0, 3.0, 11.7, 3.0, C, bevel=0.08)


@piece("floors3", "cSnackStripes")
def _(p):
    for k in range(6):
        p.box(2.95, 0.7 + 1.85 * k, 0.2, 3.08, 1.6 + 1.85 * k, 2.85, C, bevel=0.02)


@piece("floors3", "cSnackTop")
def _(p):
    p.box(0.7, 0.1, 2.95, 3.3, 11.9, 3.3, C, bevel=0.08)
    p.box(0.9, 3.4, 7.4, 3.1, 8.6, 8.0, C, bevel=0.1)
    for y in (3.5, 8.5):
        for x in (1.0, 3.0):
            p.box(x - 0.1, y - 0.1, 3.3, x + 0.1, y + 0.1, 7.5, C, bevel=0.02)


@piece("floors3", "cSnackGlass")
def _(p):
    p.box(1.0, 3.5, 3.35, 3.0, 8.5, 7.4, C, bevel=0.0)


def corn(p, x0, y0, z0, x1, y1, z1, n, r, seed):
    rnd = _random.Random(seed)
    for _k in range(n):
        x, y = rnd.uniform(x0, x1), rnd.uniform(y0, y1)
        h = 1 - abs((y - (y0 + y1) / 2) / ((y1 - y0) / 2)) ** 2 * 0.6
        ball(p, x, y, z0 + rnd.uniform(0.3, 1.0) * (z1 - z0) * h, r * rnd.uniform(0.8, 1.2), nu=6, nv=4)


@piece("floors3", "cSnackCorn")
def _(p):
    p.puff(1.15, 3.7, 2.9, 2.85, 8.3, 5.0, C, e=0.7, nu=14, nv=8)
    corn(p, 1.2, 3.9, 3.6, 2.8, 8.1, 5.5, 60, 0.2, 5)


@piece("floors3", "cSnackSign")
def _(p):
    words(p, "POPCORN", 0.85, 3.12, 6.0, 7.7, deep=0.1)


@piece("floors3", "cSnackTubs")
def _(p):
    for y in (1.3, 2.4, 9.7, 10.8):
        p.lathe(2.1, y, [(0, 3.3), (0.32, 3.3), (0.46, 4.2), (0, 4.2)], C, n=12)


@piece("floors3", "cSnackTubCorn")
def _(p):
    for k, y in enumerate((1.3, 2.4, 9.7, 10.8)):
        corn(p, 1.8, y - 0.3, 4.1, 2.4, y + 0.3, 4.6, 8, 0.17, 20 + k)


# a tub in somebody's hand, middle at 0, 0, 0
@piece("floors3", "dTubPaper")
def _(p):
    p.lathe(0, 0, [(0, -0.6), (0.36, -0.6), (0.52, 0.35), (0, 0.35)], C, n=16)


@piece("floors3", "dTubStripes")
def _(p):
    for k in range(8):
        a = 2 * pi * k / 8
        bar(p, (0.36 * cos(a), 0.36 * sin(a), -0.58), (0.52 * cos(a), 0.52 * sin(a), 0.34), 0.07, 4)


@piece("floors3", "dTubCorn")
def _(p):
    corn(p, -0.36, -0.36, 0.2, 0.36, 0.36, 0.75, 18, 0.16, 8)


@piece("floors3", "vsignCinemaText")
def _(p):
    words(p, "CINEMA", 1.8, 0.75, 0.0, 0.0, deep=0.2)


@piece("floors3", "vsignCinemaBoard")
def _(p):
    p.box(0.3, -4.6, -1.35, 0.68, 4.6, 1.35, C, bevel=0.16)


@piece("floors3", "vsignCinemaBulbs")
def _(p):
    for k in range(15):
        for z in (-1.15, 1.15):
            ball(p, 0.7, -4.3 + 8.6 * k / 14, z, 0.13, nu=8, nv=6)


# ================================================================== ROOFTOP

@piece("floors3", "vwRoofBrick")
def _(p):
    p.box(-0.8, 0.0, -1.2, -0.1, 4.0, 2.6, C, bevel=0.0)
    for r in range(4):
        for k in range(4):
            y0 = 1.34 * k - (0.67 if r % 2 else 0.0)
            a, b = max(0.0, y0) + 0.04, min(4.0, y0 + 1.34) - 0.04
            if b - a > 0.15:
                p.box(-0.12, a, 0.08 + 0.62 * r, 0.0, b, 0.64 + 0.62 * r, C, bevel=0.03)


@piece("floors3", "vwRoofCap")
def _(p):
    p.box(-1.0, 0.0, 2.6, 0.25, 4.0, 3.0, C, bevel=0.08)


@piece("floors3", "vwRoofLight")
def _(p):
    p.box(0.02, 0.0, 2.4, 0.14, 4.0, 2.55, C, bevel=0.02)


@piece("floors3", "rHut")
def _(p):
    # the little house the elevator comes up in (its door is the lift's)
    p.box(-4.6, -0.7, -1.2, -0.75, 4.7, 9.2, C, bevel=0.06)
    for y0, y1 in ((-0.7, 0.0), (4.0, 4.7)):
        p.box(-0.9, y0, -1.2, 0.35, y1, 9.2, C, bevel=0.06)
    p.box(-0.9, -0.7, 8.0, 0.35, 4.7, 9.2, C, bevel=0.06)


@piece("floors3", "rHutRoof")
def _(p):
    p.box(-5.1, -1.2, 9.1, 0.9, 5.2, 9.6, C, bevel=0.1)
    p.box(-4.0, 0.6, 9.6, -1.6, 3.4, 10.7, C, bevel=0.1)


@piece("floors3", "rSignFrame")
def _(p):
    # a tall neon sign on iron legs, read from the front (1 x 1, next to the wall)
    for y in (0.7, 3.3):
        bar(p, (0.6, y, 0.0), (0.6, y, 18.4), 0.12)
        bar(p, (-0.6, y, 0.0), (0.6, y, 9.0), 0.08)
    for k in range(9):
        bar(p, (0.6, 0.7, 2.0 * k + 1.0), (0.6, 3.3, 2.0 * k + (2.4 if k % 2 else 1.0)), 0.06, 5)
    p.box(0.62, 0.3, 3.6, 0.95, 3.7, 18.2, C, bevel=0.12)


@piece("floors3", "rSignText")
def _(p):
    for k, ch in enumerate("HOTEL"):
        words(p, ch, 3.0, 1.05, 2.0, 16.4 - 2.8 * k, deep=0.2)


@piece("floors3", "rSignLine")
def _(p):
    for y in (0.5, 3.5):
        bar(p, (1.02, y, 3.9), (1.02, y, 17.9), 0.07)
    for z in (3.9, 17.9):
        bar(p, (1.02, 0.5, z), (1.02, 3.5, z), 0.07)


# ---- a fire bowl (2 x 2)

@piece("floors3", "rFireBowl")
def _(p):
    p.lathe(4, 4, [(0, 0.0), (1.6, 0.0), (1.8, 0.3), (2.6, 1.5), (2.7, 1.8), (2.3, 1.8), (2.1, 1.4), (0, 1.3)], C, n=24)


@piece("floors3", "rFireStones")
def _(p):
    rnd = _random.Random(31)
    for _k in range(26):
        a, r = rnd.uniform(0, 2 * pi), rnd.uniform(0, 1.9)
        ball(p, 4 + r * cos(a), 4 + r * sin(a), 1.5, 0.3, squash=0.7, nu=7, nv=5)


def flames(name, seed, n, tall, r):
    @piece("floors3", name)
    def _(p):
        rnd = _random.Random(seed)
        for k in range(n):
            a, d = 2 * pi * k / n + rnd.uniform(-0.3, 0.3), rnd.uniform(0.3, 1.0) * r
            x, y, h = 4 + d * cos(a), 4 + d * sin(a), tall * rnd.uniform(0.7, 1.1)
            p.lathe(x, y, [(0.0, 1.5), (0.52, 2.0), (0.36, 1.9 + h * 0.45), (0.0, 1.9 + h)], C, n=7)


flames("rFireRed", 1, 9, 3.0, 1.5)
flames("rFireGold", 2, 6, 2.1, 1.0)


# ---- a lounger (1 x 2, lying along y)

@piece("floors3", "rLoungeWood")
def _(p):
    for x in (0.7, 3.3):
        p.box(x - 0.1, 0.6, 1.1, x + 0.1, 7.4, 1.35, C, bevel=0.04)
        for y in (0.9, 7.0):
            p.box(x - 0.12, y - 0.12, 0.0, x + 0.12, y + 0.12, 1.2, C, bevel=0.03)
    for k in range(9):
        p.box(0.6, 2.6 + 0.54 * k, 1.35, 3.4, 2.98 + 0.54 * k, 1.5, C, bevel=0.03)


@piece("floors3", "rLoungePad")
def _(p):
    p.puff(0.75, 2.3, 1.4, 3.25, 7.4, 2.2, C, e=0.3, nu=18, nv=6)
    p.puff(0.75, 0.05, 2.5, 3.25, 3.15, 3.25, C, e=0.3, rot=("X", -42), nu=18, nv=6)


@piece("floors3", "rLoungeBack")
def _(p):
    for x in (0.75, 3.25):
        bar(p, (x, 2.7, 1.45), (x, 0.35, 3.6), 0.11, 6)
        bar(p, (x, 1.3, 2.75), (x, 0.8, 1.3), 0.08, 6)


# ---- lights on a string between two posts (1 x 2)

@piece("floors3", "rStringPosts")
def _(p):
    for y in (0.6, 7.4):
        p.lathe(2.0, y, [(0, 0), (0.7, 0), (0.7, 0.35), (0.14, 0.5), (0.12, 8.6), (0.2, 8.8), (0, 8.9)], C, n=10)


def string_pts():
    return [(2.0, 0.6 + 6.8 * k / 8, 8.5 - 1.6 * 4 * (k / 8) * (1 - k / 8)) for k in range(9)]


@piece("floors3", "rStringWire")
def _(p):
    p.tube(string_pts(), 0.05, C, n=5)


@piece("floors3", "rStringBulbs")
def _(p):
    for x, y, z in string_pts()[1:-1]:
        ball(p, x, y, z - 0.3, 0.24, nu=10, nv=8)


# ---- the telescope (1 x 1)

@piece("floors3", "rScopeLegs")
def _(p):
    for k in range(3):
        a = 2 * pi * k / 3 + 0.5
        bar(p, (2, 2, 4.0), (2 + 1.2 * cos(a), 2 + 1.2 * sin(a), 0.0), 0.11, 8)
    ball(p, 2, 2, 4.1, 0.3, nu=10, nv=8)


@piece("floors3", "rScopeTube")
def _(p):
    m = Matrix.Translation((2, 2, 4.8)) @ Matrix.Rotation(math.radians(68), 4, "Y")
    p.lathe(0, 0, [(0, -1.5), (0.26, -1.5), (0.26, -0.5), (0.38, -0.4), (0.38, 1.6), (0, 1.6)], C, n=14, matrix=m)


@piece("floors3", "rScopeBrass")
def _(p):
    m = Matrix.Translation((2, 2, 4.8)) @ Matrix.Rotation(math.radians(68), 4, "Y")
    for z0, z1, r in ((-1.9, -1.5, 0.18), (-0.6, -0.4, 0.42), (1.5, 1.8, 0.46)):
        p.lathe(0, 0, [(0, z0), (r, z0), (r, z1), (0, z1)], C, n=14, matrix=m)


# ---- a planter with tall grass (1 x 2)

@piece("floors3", "rPlanter")
def _(p):
    p.box(0.8, 0.3, 0.0, 3.2, 7.7, 1.9, C, bevel=0.1)


@piece("floors3", "rPlanterGrass")
def _(p):
    rnd = _random.Random(17)
    for _k in range(60):
        x, y = rnd.uniform(1.1, 2.9), rnd.uniform(0.6, 7.4)
        h, lx, ly = rnd.uniform(1.8, 3.4), rnd.uniform(-0.6, 0.6), rnd.uniform(-0.6, 0.6)
        b = bmesh.new()
        tip = b.verts.new((x + lx, y + ly, 1.8 + h))
        foot = [b.verts.new((x + 0.13 * cos(a), y + 0.13 * sin(a), 1.75)) for a in (0, 2.1, 4.2)]
        for i in range(3):
            b.faces.new((foot[i], foot[(i + 1) % 3], tip))
        p._take(b, C)


# ---- the skyline: towers around the hotel. Middle at 0, 0; foot at z = 0.

def tower_windows(p, boxes, seed, lit, w=0.9, h=1.3, gap=1.9, up=2.4):
    """Flat window panes on the four sides; `lit` is the share that glow."""
    rnd = _random.Random(seed)
    b = bmesh.new()
    for x0, y0, x1, y1, z0, z1 in boxes:
        for axis in range(4):
            a0, a1 = (y0, y1) if axis < 2 else (x0, x1)
            n = int((a1 - a0 - 0.6) / gap)
            pad_ = (a1 - a0 - n * gap) / 2
            z = z0 + 1.2
            while z + h < z1 - 0.6:
                for k in range(n):
                    if rnd.random() < lit:
                        c0 = a0 + pad_ + k * gap + (gap - w) / 2
                        c1 = c0 + w
                        e = 0.05
                        if axis == 0:
                            q = [(x1 + e, c0, z), (x1 + e, c1, z), (x1 + e, c1, z + h), (x1 + e, c0, z + h)]
                        elif axis == 1:
                            q = [(x0 - e, c1, z), (x0 - e, c0, z), (x0 - e, c0, z + h), (x0 - e, c1, z + h)]
                        elif axis == 2:
                            q = [(c1, y1 + e, z), (c0, y1 + e, z), (c0, y1 + e, z + h), (c1, y1 + e, z + h)]
                        else:
                            q = [(c0, y0 - e, z), (c1, y0 - e, z), (c1, y0 - e, z + h), (c0, y0 - e, z + h)]
                        b.faces.new([b.verts.new(v) for v in q])
                z += up
    # every pane by itself: recalc_face_normals would not know which way is out
    n = len(b.faces)
    bmesh.ops.transform(b, matrix=Matrix.Diagonal((1, -1, 1, 1)), verts=b.verts)
    for f in b.faces:
        f.material_index = p._mat(C)
        f.normal_flip()
    me = bpy.data.meshes.new("win")
    b.to_mesh(me)
    b.free()
    p.bm.from_mesh(me)
    bpy.data.meshes.remove(me)
    flat(p, n)


TOWERS = {
    "A": [(-8, -8, 8, 8, 0, 44), (-6, -6, 6, 6, 44, 58), (-3.5, -3.5, 3.5, 3.5, 58, 68)],
    "B": [(-6, -10, 6, 10, 0, 52)],
    "C": [(-9, -9, 9, 9, 0, 30), (-9, -2, 2, 9, 30, 40)],
    "D": [(-5, -5, 5, 5, 0, 74)],
}


def tower(key, boxes):
    @piece("floors3", "sTower" + key)
    def _(p):
        for x0, y0, x1, y1, z0, z1 in boxes:
            p.box(x0, y0, z0, x1, y1, z1, C, bevel=0.0)
            p.box(x0 - 0.35, y0 - 0.35, z1 - 0.8, x1 + 0.35, y1 + 0.35, z1 + 0.2, C, bevel=0.0)
        if key == "A":
            p.lathe(0, 0, [(1.6, 68), (0.5, 74), (0.12, 84), (0, 84)], C, n=8)
        elif key == "C":
            p.lathe(4, -5, [(0, 33), (2.4, 33), (2.4, 37.5), (0, 39.5)], C, n=12)
            for dx, dy in ((-1.6, -1.6), (1.6, -1.6), (-1.6, 1.6), (1.6, 1.6)):
                bar(p, (4 + dx, -5 + dy, 30), (4 + dx, -5 + dy, 33.2), 0.2, 5)
        elif key == "D":
            bar(p, (0, 0, 74), (0, 0, 86), 0.25, 6)

    @piece("floors3", "sTower" + key + "Lit")
    def _(p):
        tower_windows(p, boxes, ord(key), 0.42)


for _key, _boxes in TOWERS.items():
    tower(_key, _boxes)


@piece("floors3", "vsignRoofText")
def _(p):
    words(p, "ROOFTOP", 1.5, 0.3, 0.0, 0.0, deep=0.2)


# ------------------------------------------------- the hallways' atrium
# The hallways go round an open hall inside the hotel (client/Atrium).

@piece("atrium", "aRailWood")
def _(p):
    # one tile of railing (along y), standing on the edge at x = 0
    p.box(-0.3, 0.0, 0.0, 0.3, 4.0, 0.35, C, bevel=0.05)
    p.box(-0.34, 0.0, 2.75, 0.34, 4.0, 3.1, C, bevel=0.12)
    p.box(-0.42, -0.42, 0.0, 0.42, 0.42, 3.45, C, bevel=0.08)
    p.box(-0.52, -0.52, 3.45, 0.52, 0.52, 3.65, C, bevel=0.06)


@piece("atrium", "aRailTurned")
def _(p):
    prof = [(0.12, 0.35), (0.2, 0.45), (0.2, 0.6), (0.1, 0.72), (0.24, 1.15), (0.2, 1.5), (0.09, 1.95), (0.16, 2.1), (0.16, 2.3), (0.1, 2.4), (0.12, 2.75)]
    for k in range(5):
        p.lathe(0.0, 0.86 + 0.64 * k, prof, C, n=10)


@piece("atrium", "aRailBall")
def _(p):
    ball(p, 0.0, 0.0, 4.0, 0.42, nu=12, nv=8)


@piece("atrium", "aEdge")
def _(p):
    # the moulding round the edge of each floor, hanging below it
    p.box(-0.35, 0.0, -1.0, 0.35, 4.0, 0.0, C, bevel=0.06)
    p.box(-0.35, 0.0, -1.5, 0.18, 4.0, -1.0, C, bevel=0.08)
    for k in range(2):
        p.box(-0.3, 0.7 + 2.0 * k, -2.3, 0.3, 1.3 + 2.0 * k, -1.4, C, bevel=0.1)


@piece("atrium", "aEdgeGold")
def _(p):
    p.box(-0.4, 0.0, -0.62, 0.42, 4.0, -0.38, C, bevel=0.04)


@piece("atrium", "aColumn")
def _(p):
    # holds up one floor: 14 studs
    p.box(-1.0, -1.0, 0.0, 1.0, 1.0, 0.6, C, bevel=0.08)
    p.lathe(0, 0, [(0.95, 0.6), (0.95, 0.9), (0.72, 1.1), (0.66, 6.0), (0.6, 11.3), (0.72, 11.5), (0.95, 12.0)], C, n=18)
    p.box(-1.05, -1.05, 12.0, 1.05, 1.05, 12.6, C, bevel=0.08)


@piece("atrium", "aColumnGold")
def _(p):
    for z in (1.1, 11.3):
        p.ring(0, 0, z, 0.74, 0.12, 0.12, C, n=18)


CHAN = ((5.2, 0.0, 12), (3.5, 2.6, 8), (1.9, 4.8, 5))  # radius, height, lamps


@piece("atrium", "aChanGold")
def _(p):
    p.lathe(0, 0, [(0, -1.6), (0.35, -1.2), (0.6, -0.5), (0.25, 0.2), (0.2, 2.4), (0.45, 2.8), (0.2, 3.2), (0.16, 4.6), (0.4, 5.0), (0.14, 5.6), (0.14, 6.6), (0, 6.7)], C, n=12)
    for r, z, n in CHAN:
        p.ring(0, 0, z, r, 0.16, 0.22, C, n=36)
        for k in range(n):
            a = 2 * pi * k / n
            x, y = r * cos(a), r * sin(a)
            p.lathe(x, y, [(0, z + 0.1), (0.34, z + 0.3), (0.38, z + 0.45), (0, z + 0.45)], C, n=8)
            if k % 2 == 0:
                bar(p, (0.15 * cos(a), 0.15 * sin(a), z + 0.9), (x, y, z + 0.15), 0.07, 5)
    for k in range(16):  # the chain
        p.ring(0, 0, 7.0 + 1.1 * k, 0.2, 0.06, 0.3, C, n=8)
    bar(p, (0, 0, 6.6), (0, 0, 24.5), 0.08, 5)


@piece("atrium", "aChanGlow")
def _(p):
    for r, z, n in CHAN:
        for k in range(n):
            a = 2 * pi * k / n
            p.lathe(r * cos(a), r * sin(a), [(0.16, z + 0.45), (0.3, z + 0.8), (0.24, z + 1.15), (0, z + 1.5)], C, n=8)


@piece("atrium", "aChanDrops")
def _(p):
    for r, z, n in CHAN:
        for k in range(n * 2):
            a = 2 * pi * (k + 0.5) / (n * 2)
            ln = 0.9 if k % 2 else 0.6
            p.lathe(r * cos(a), r * sin(a), [(0, z - 0.2 - ln), (0.14, z - 0.2 - ln * 0.65), (0, z - 0.15)], C, n=5)


# the ground floor: 60 x 60 studs of checked marble with a star in the open part
def checks(p, odd):
    for i in range(15):
        for j in range(15):
            if (i + j) % 2 == odd:
                p.box(i * 4 + 0.03, j * 4 + 0.03, -0.25, i * 4 + 3.97, j * 4 + 3.97, 0.0, C, bevel=0.0)


@piece("atrium", "aFloorA")
def _(p):
    checks(p, 0)


@piece("atrium", "aFloorB")
def _(p):
    checks(p, 1)


def star(p, r0, r1, n, z, turn=0.0):
    b = bmesh.new()
    mid = b.verts.new((0, 0, z))
    vs = []
    for k in range(n * 2):
        a = pi * k / n + turn
        r = r1 if k % 2 else r0
        vs.append(b.verts.new((r * cos(a), r * sin(a), z)))
    for k in range(n * 2):
        b.faces.new((mid, vs[k], vs[(k + 1) % (n * 2)]))
    p._take(b, C)
    flat(p, n * 2)


@piece("atrium", "aStarDisc")
def _(p):
    p.lathe(0, 0, [(0, 0.0), (13.2, 0.0), (13.2, 0.06), (0, 0.06)], C, n=48)


@piece("atrium", "aStarGold")
def _(p):
    p.lathe(0, 0, [(12.2, 0.02), (12.7, 0.02), (12.7, 0.12), (12.2, 0.12), (12.2, 0.02)], C, n=48)
    star(p, 11.6, 3.6, 8, 0.11)


@piece("atrium", "aStarRed")
def _(p):
    star(p, 8.6, 3.2, 8, 0.15, pi / 8)


# ================================================================ PASSPORT
# The prize for a full Hotel Passport: a little hotel with one row of lit
# windows for each public floor, every row in that floor's colour.

LH0, LH1 = 0.82, 3.18  # the walls of the tower
LHROW = 0.86  # one storey


def lh_row(i):
    return 1.35 + i * LHROW


@piece("passport", "lhotelBase")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (1.9, 0.0), (1.96, 0.12), (1.9, 0.34), (1.8, 0.4), (0, 0.4)], C, n=32)


@piece("passport", "lhotelBrick")
def _(p):
    top = lh_row(7) + 0.1
    p.box(LH0, LH0, 0.4, LH1, LH1, top, C, bevel=0.05)
    p.box(1.25, 1.25, top, 2.1, 2.1, top + 0.62, C, bevel=0.05)  # the lift house


@piece("passport", "lhotelTrim")
def _(p):
    top = lh_row(7) + 0.1
    p.box(LH0 - 0.1, LH0 - 0.1, 0.4, LH1 + 0.1, LH1 + 0.1, 0.62, C, bevel=0.03)
    p.box(LH0 - 0.08, LH0 - 0.08, 1.16, LH1 + 0.08, LH1 + 0.08, 1.3, C, bevel=0.03)
    p.box(LH0 - 0.16, LH0 - 0.16, top - 0.06, LH1 + 0.16, LH1 + 0.16, top + 0.16, C, bevel=0.05)
    p.box(1.18, 1.18, top + 0.58, 2.17, 2.17, top + 0.7, C, bevel=0.03)
    for i in range(1, 7):  # a thin ledge under each storey
        z = lh_row(i) - 0.07
        p.box(LH0 - 0.04, LH0 - 0.04, z - 0.035, LH1 + 0.04, LH1 + 0.04, z + 0.035, C, bevel=0.01)


@piece("passport", "lhotelGold")
def _(p):
    top = lh_row(7) + 0.16
    # the canopy over the door, its posts, and the plate on the base
    p.box(LH1, 1.5, 0.98, LH1 + 0.5, 2.5, 1.1, C, bevel=0.03)
    for y in (1.58, 2.42):
        p.tube([(LH1 + 0.42, y, 0.4), (LH1 + 0.42, y, 1.0)], 0.04, C, n=8)
    p.box(3.7, 1.62, 0.1, 4.0, 2.38, 0.32, C, bevel=0.03)
    # the flag pole on the lift house
    p.tube([(1.68, 1.68, top + 0.5), (1.68, 1.68, top + 1.75)], 0.04, C, n=8)
    ball(p, 1.68, 1.68, top + 1.8, 0.09, nu=10, nv=6)


@piece("passport", "lhotelFlag")
def _(p):
    top = lh_row(7) + 0.16
    p.box(1.65, 1.7, top + 1.22, 1.71, 2.5, top + 1.68, C, bevel=0.02)


@piece("passport", "lhotelSign")
def _(p):
    # H O T E L down the front corner, standing off the wall
    for i, ch in enumerate("HOTEL"):
        words(p, ch, 0.78, LH1 + 0.2, 2.9, lh_row(5) + 0.55 - i * 0.68, deep=0.1)


@piece("passport", "lhotelSignBack")
def _(p):
    z1 = lh_row(5) + 0.98
    p.box(LH1, 2.6, z1 - 3.55, LH1 + 0.12, 3.2, z1, C, bevel=0.04)


@piece("passport", "lhotelDoor")
def _(p):
    p.box(LH1 - 0.02, 1.68, 0.5, LH1 + 0.05, 2.32, 0.96, C, bevel=0.02)
    for y0 in (1.0, 2.55):
        p.box(LH1 - 0.02, y0, 0.68, LH1 + 0.05, y0 + 0.45, 1.06, C, bevel=0.02)


def lh_windows(i):
    @piece("passport", "lhotelRow%d" % (i + 1))
    def _(p, i=i):
        z0, z1 = lh_row(i) + 0.14, lh_row(i) + 0.66
        for k in range(3):
            a = LH0 + 0.22 + k * 0.76
            b = a + 0.42
            if not (k == 2 and 2 <= i <= 5):  # (the sign hangs there)
                p.box(LH1 - 0.02, a, z0, LH1 + 0.05, b, z1, C, bevel=0.02)
            p.box(LH0 - 0.05, a, z0, LH0 + 0.02, b, z1, C, bevel=0.02)
            p.box(a, LH1 - 0.02, z0, b, LH1 + 0.05, z1, C, bevel=0.02)
            p.box(a, LH0 - 0.05, z0, b, LH0 + 0.02, z1, C, bevel=0.02)


for _i in range(7):
    lh_windows(_i)
