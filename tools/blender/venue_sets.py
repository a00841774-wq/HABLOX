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
