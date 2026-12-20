# Movie Night: a cinema at home, and more to see on the cinema floor. Also the
# dance floor's new neon sign. Same rules as friday_sets.py.
#
# How to use: exec it with HERE set to this folder and call run("movie").

import math
import os

import bmesh
import bpy
from mathutils import Matrix

HERE = globals().get("HERE") or os.path.dirname(os.path.abspath(__file__))
FRI = {"__name__": "friday_sets", "HERE": HERE}
with open(os.path.join(HERE, "friday_sets.py")) as _f:
    exec(compile(_f.read(), "friday_sets.py", "exec"), FRI)

C, piece, ball, cushion, slab, ring, run, along, flat_disc, flat_star, posts, star_up, puffs, gores, hoop = (
    FRI[k] for k in ("C", "piece", "ball", "cushion", "slab", "ring", "run", "along", "flat_disc", "flat_star", "posts", "star_up", "puffs", "gores", "hoop"))
pi, sin, cos = math.pi, math.sin, math.cos


def words(p, text, size, x, y, z, deep=0.18):
    """Letters standing on a wall, read from the front, centred on y."""
    cu = bpy.data.curves.new("words", "FONT")
    cu.body, cu.size, cu.extrude = text, size, deep / 2
    cu.bevel_depth, cu.bevel_resolution, cu.resolution_u = 0.02, 0, 3
    cu.align_x = cu.align_y = "CENTER"
    cu.offset, cu.space_character = 0.035 * size, 1.12
    ob = bpy.data.objects.new("words", cu)
    bpy.context.scene.collection.objects.link(ob)
    me = bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    b = bmesh.new()
    b.from_mesh(me)
    n = len(b.faces)
    p._take(b, C, Matrix(((0, 0, 1, x), (-1, 0, 0, y), (0, 1, 0, z), (0, 0, 0, 1))))
    for f in list(p.bm.faces)[-n:]:
        f.smooth = False
    bpy.data.objects.remove(ob)
    bpy.data.curves.remove(cu)
    bpy.data.meshes.remove(me)


# ---- the dance floor's sign (hangs in the old sign's frame)

@piece("movie", "vsignStageText")
def _(p):
    words(p, "DANCE STAGE", 2.1, 0.75, 0, 0)


# ---- cinema loveseat with cups in the middle

@piece("movie", "movsofaRed")
def _(p):
    for a, b in ((0.95, 3.6), (4.4, 7.05)):
        cushion(p, 0.75, a, 1.1, 3.6, b, 2.6, soft=0.4)
        cushion(p, 0.35, a, 2.1, 1.35, b, 5.3, soft=0.45)
        cushion(p, 0.5, a + 0.25, 4.5, 1.5, b - 0.25, 5.8, soft=0.6)


@piece("movie", "movsofaDark")
def _(p):
    p.box(0.35, 0.4, 0.2, 3.4, 7.6, 1.5, C, bevel=0.12)
    for y in (0.62, 7.38):
        p.box(0.4, y - 0.36, 0.2, 3.6, y + 0.36, 3.2, C, bevel=0.2)
    p.box(0.5, 3.64, 0.2, 3.6, 4.36, 3.1, C, bevel=0.15)


@piece("movie", "movsofaGold")
def _(p):
    for y in (0.62, 7.38):
        p.box(0.7, y - 0.2, 3.16, 3.3, y + 0.2, 3.28, C, bevel=0.04)
    for x in (1.6, 2.8):
        ring(p, x, 4, 3.12, 0.3, 0.06, n=20)


@piece("movie", "movsofaCup")
def _(p):
    for x in (1.6, 2.8):
        p.lathe(x, 4, [(0, 2.9), (0.22, 2.9), (0.29, 3.75), (0.31, 3.8), (0, 3.85)], C, n=16)
        p.tube([(x, 4.05, 3.8), (x + 0.05, 4.15, 4.25)], 0.035, C, n=6)


# ---- director's chair

@piece("movie", "movchairWood")
def _(p):
    for x in (0.95, 3.1):
        p.tube([(x, 0.65, 0.15), (x, 3.35, 2.35)], 0.13, C, n=8)
        p.tube([(x, 3.35, 0.15), (x, 0.65, 2.35)], 0.13, C, n=8)
    for y in (0.55, 3.45):
        p.box(0.7, y - 0.15, 0, 3.4, y + 0.15, 0.28, C, bevel=0.06)
        p.box(0.7, y - 0.13, 2.25, 3.3, y + 0.13, 2.5, C, bevel=0.06)
        p.box(0.75, y - 0.13, 2.4, 1.05, y + 0.13, 5.6, C, bevel=0.06)
        p.box(3.0, y - 0.13, 2.4, 3.28, y + 0.13, 3.6, C, bevel=0.06)
        p.box(0.7, y - 0.22, 3.5, 3.45, y + 0.22, 3.72, C, bevel=0.07)


@piece("movie", "movchairCloth")
def _(p):
    p.puff(0.95, 0.62, 2.3, 3.25, 3.38, 2.62, C, e=0.25)
    p.box(0.78, 0.4, 4.1, 1.06, 3.6, 5.5, C, bevel=0.06)


@piece("movie", "movchairStar")
def _(p):
    star_up(p, 1.08, 2, 4.78, 0.55, 0.1)


# ---- popcorn tub stool

TUB = [(1.1, 0.0), (1.25, 0.9), (1.4, 1.95)]


@piece("movie", "movtubRed")
def _(p):
    gores(p, 2, 2, TUB, 16, 1, thick=0.14)
    p.lathe(2, 2, [(0, 0), (1.02, 0), (1.2, 1.7), (0, 1.7)], C, n=24)


@piece("movie", "movtubCream")
def _(p):
    gores(p, 2, 2, TUB, 16, 2, thick=0.14)
    gore = FRI["gore"]
    gore(p, 2, 2, TUB, -pi / 16, pi / 16, thick=0.14)
    ring(p, 2, 2, 1.95, 1.36, 0.1, n=32)


@piece("movie", "movtubCorn")
def _(p):
    p.lathe(2, 2, [(0, 1.7), (1.25, 1.7), (1.3, 2.1), (0.9, 2.35), (0, 2.42)], C, n=24)
    for k in range(14):
        a = 2 * pi * k / 14
        ball(p, 2 + 1.1 * cos(a), 2 + 1.1 * sin(a), 2.12 + 0.07 * (k % 3), 0.28, nu=8, nv=6)
    for k in range(7):
        a = 2 * pi * k / 7 + 0.3
        ball(p, 2 + 0.6 * cos(a), 2 + 0.6 * sin(a), 2.3, 0.26, nu=8, nv=6)


# ---- film reel table

@piece("movie", "movreelSteel")
def _(p):
    p.lathe(2, 2, [(0, 2.2), (1.8, 2.2), (1.85, 2.28), (1.8, 2.36), (0, 2.36)], C, n=36)
    p.lathe(2, 2, [(0, 0.0), (1.3, 0.0), (1.3, 0.42), (0, 0.42)], C, n=30)
    p.lathe(2, 2, [(0, 0.9), (1.3, 0.9), (1.3, 1.32), (0, 1.32)], C, n=30)


@piece("movie", "movreelFilm")
def _(p):
    for k in range(5):
        a = 2 * pi * k / 5 + 0.3
        flat_disc(p, 2 + 1.08 * cos(a), 2 + 1.08 * sin(a), 0.44, 2.3, 2.4)
    flat_disc(p, 2, 2, 0.3, 2.3, 2.42)
    p.lathe(2, 2, [(0, 1.3), (1.2, 1.3), (1.2, 2.22), (0, 2.22)], C, n=30)
    p.lathe(2, 2, [(0, 0.4), (1.22, 0.4), (1.22, 0.92), (0, 0.92)], C, n=30)


# ---- big screen with its own curtain

@piece("movie", "movscreenGold")
def _(p):
    p.box(0.3, 0.25, 0, 1.5, 7.75, 0.4, C, bevel=0.1)
    for y in (0.45, 7.55):
        p.box(0.35, y - 0.2, 0.3, 0.8, y + 0.2, 8.2, C, bevel=0.08)
        ball(p, 0.58, y, 8.4, 0.3, nu=12, nv=8)
    p.box(0.35, 0.45, 7.8, 0.8, 7.55, 8.2, C, bevel=0.08)
    p.box(0.4, 0.9, 1.5, 0.7, 7.1, 1.8, C, bevel=0.05)


@piece("movie", "movscreenBoard")
def _(p):
    p.box(0.42, 0.6, 1.7, 0.56, 7.4, 7.9, C, bevel=0.02)


@piece("movie", "movscreenPicture")
def _(p):
    p.box(0.5, 1.5, 2.1, 0.64, 6.5, 6.6, C, bevel=0.02)


@piece("movie", "movscreenCurtain")
def _(p):
    for s in (-1, 1):
        for k in range(4):
            y = 4 + s * (3.2 - k * 0.36)
            foot = 4 + s * (3.25 - k * 0.2)
            p.tube([(0.85, y, 7.7), (0.9, 4 + s * (3.22 - k * 0.24), 4.2), (0.9, foot, 2.6), (0.95, foot, 0.45)], 0.24, C, n=8)
    for k in range(4):
        y0 = 0.6 + k * 1.7
        pts = [(y0, 7.95)] + [(y0 + 1.7 * t / 8, 7.4 - 0.75 * sin(pi * t / 8)) for t in range(9)] + [(y0 + 1.7, 7.95)]
        slab(p, pts, 0.95, 1.25)


@piece("movie", "movscreenTrim")
def _(p):
    for k in range(4):
        y0 = 0.6 + k * 1.7
        p.tube([(1.1, y0 + 1.7 * t / 8, 7.36 - 0.75 * sin(pi * t / 8)) for t in range(9)], 0.09, C, n=6)
    for s in (-1, 1):
        p.tube([(0.75, 4 + s * 3.5, 4.0), (1.2, 4 + s * 2.95, 3.85), (0.75, 4 + s * 2.3, 4.0)], 0.1, C, n=6)


# ---- ticket booth

@piece("movie", "movboothRed")
def _(p):
    p.box(0.5, 0.5, 0.3, 3.3, 7.5, 2.9, C, bevel=0.1)
    p.box(0.5, 0.5, 2.8, 0.75, 7.5, 6.3, C, bevel=0.05)


@piece("movie", "movboothGold")
def _(p):
    p.box(0.4, 0.35, 0, 3.45, 7.65, 0.38, C, bevel=0.1)
    p.box(0.45, 0.35, 2.8, 3.65, 7.65, 3.05, C, bevel=0.08)
    for x in (0.65, 3.2):
        for y in (0.65, 7.35):
            p.tube([(x, y, 3.0), (x, y, 6.4 if x < 1 else 5.95)], 0.15, C, n=10)
    for y in (1.3, 4.15):
        for a, b, z0, z1 in ((y, y + 2.5, 0.75, 0.85), (y, y + 2.5, 2.35, 2.45)):
            p.box(3.28, a, z0, 3.36, b, z1, C, bevel=0.0)
        for a in (y, y + 2.4):
            p.box(3.28, a, 0.75, 3.36, a + 0.1, 2.45, C, bevel=0.0)
    star_up(p, 3.6, 4, 8.6, 0.5, 0.14)


@piece("movie", "movboothCream")
def _(p):
    p.box(3.1, 1.2, 6.45, 3.5, 6.8, 8.05, C, bevel=0.08)
    for k in range(0, 7, 2):
        awning(p, k)


def awning(p, k):
    y0, y1 = 0.35 + k * 7.3 / 7, 0.35 + (k + 1) * 7.3 / 7
    b = bmesh.new()
    prof = [(0.4, 6.7), (2.8, 6.5), (3.8, 5.9), (3.8, 5.6), (3.65, 5.6), (3.65, 5.8), (2.7, 6.3), (0.4, 6.45)]
    u = [b.verts.new((x, y0, z)) for x, z in prof]
    v = [b.verts.new((x, y1, z)) for x, z in prof]
    b.faces.new(u)
    b.faces.new(v[::-1])
    n = len(prof)
    for i in range(n):
        b.faces.new((u[i], v[i], v[(i + 1) % n], u[(i + 1) % n]))
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    bmesh.ops.triangulate(b, faces=[f for f in b.faces if len(f.verts) > 4])
    n = len(b.faces)
    p._take(b, C)
    for f in list(p.bm.faces)[-n:]:
        f.smooth = False


@piece("movie", "movboothStripe")
def _(p):
    for k in range(1, 7, 2):
        awning(p, k)


@piece("movie", "movboothText")
def _(p):
    words(p, "TICKETS", 1.15, 3.52, 4, 7.25, deep=0.12)


@piece("movie", "movboothBulb")
def _(p):
    for k in range(10):
        for z in (6.6, 7.9):
            ball(p, 3.52, 1.4 + k * 5.2 / 9, z, 0.1, nu=8, nv=6)


# ---- film camera

@piece("movie", "movcamDark")
def _(p):
    p.box(1.0, 1.35, 4.0, 3.0, 2.65, 5.4, C, bevel=0.12)
    for a in (0.0, 2.1, 4.2):
        p.tube([(2, 2, 3.7), (2 + 1.45 * cos(a), 2 + 1.45 * sin(a), 0.1)], 0.12, C, n=8)
    p.lathe(2, 2, [(0, 3.4), (0.45, 3.4), (0.5, 3.75), (0.3, 4.05), (0, 4.05)], C, n=18)
    p.lathe(0, 0, [(0, 0), (0.5, 0), (0.5, 0.5), (0.62, 0.55), (0.62, 0.85), (0.45, 0.85), (0.42, 0.6), (0, 0.6)], C, n=20, matrix=along(2.95, 2, 4.6, (1, 0, 0)))


@piece("movie", "movcamReel")
def _(p):
    for x, z, r in ((1.2, 6.15, 0.95), (2.95, 5.95, 0.75)):
        for y in (1.72, 2.2):
            p.lathe(0, 0, [(0, 0), (r, 0), (r, 0.1), (0, 0.1)], C, n=28, matrix=along(x, y, z, (0, 1, 0)))


@piece("movie", "movcamFilm")
def _(p):
    for x, z, r in ((1.2, 6.15, 0.95), (2.95, 5.95, 0.75)):
        p.lathe(0, 0, [(0, 0), (r * 0.82, 0), (r * 0.82, 0.44), (0, 0.44)], C, n=24, matrix=along(x, 1.79, z, (0, 1, 0)))
        for y, s in ((1.7, -1), (2.32, 1)):
            for k in range(4):
                a = pi / 2 * k + 0.4
                p.lathe(0, 0, [(0, 0), (r * 0.2, 0), (r * 0.2, 0.03), (0, 0.03)], C, n=10, matrix=along(x + r * 0.52 * cos(a), y, z + r * 0.52 * sin(a), (0, s, 0)))


@piece("movie", "movcamGold")
def _(p):
    p.box(1.3, 2.62, 4.35, 2.7, 2.72, 4.55, C, bevel=0.02)
    ball(p, 1.5, 2.72, 5.05, 0.16, nu=10, nv=8)
    p.tube([(1.0, 2, 4.3), (0.2, 2.2, 3.8)], 0.09, C, n=8)


@piece("movie", "movcamLens")
def _(p):
    p.lathe(0, 0, [(0, 0), (0.44, 0), (0.3, 0.1), (0, 0.14)], C, n=18, matrix=along(3.55, 2, 4.6, (1, 0, 0)))


# ---- film light on a stand

@piece("movie", "movlightDark")
def _(p):
    for a in (0.0, 2.1, 4.2):
        p.tube([(2, 2, 1.1), (2 + 1.4 * cos(a), 2 + 1.4 * sin(a), 0.1)], 0.1, C, n=8)
    p.tube([(2, 2, 0.9), (2, 2, 5.3)], 0.12, C, n=10)
    p.lathe(0, 0, [(0, 0), (0.55, 0.05), (0.85, 0.35), (0.95, 1.3), (1.0, 1.35), (1.0, 1.5), (0.86, 1.5), (0.8, 1.1), (0, 1.1)], C, n=24, matrix=along(1.3, 2, 6.0, (1, 0, -0.22)))
    for s in (-1, 1):
        p.tube([(2, 2, 5.2), (2, 2 + s * 1.12, 5.45), (2, 2 + s * 1.12, 5.95)], 0.08, C, n=8)


@piece("movie", "movlightFlap")
def _(p):
    for s in (-1, 1):
        p.box(2.75, 2 + s * 1.15 - 0.05, 5.0, 3.6, 2 + s * 1.15 + 0.05, 6.5, C, bevel=0.03, rot=("Z", s * 25))
    p.box(2.75, 1.2, 6.65, 3.6, 2.8, 6.75, C, bevel=0.03, rot=("Y", -35))


@piece("movie", "movlightGlow")
def _(p):
    p.lathe(0, 0, [(0, 0), (0.84, 0), (0.6, 0.16), (0, 0.24)], C, n=22, matrix=along(2.48, 2, 5.74, (1, 0, -0.22)))


# ---- giant clapperboard

@piece("movie", "movclapDark")
def _(p):
    p.box(1.4, 0.3, 0.15, 1.8, 3.7, 3.6, C, bevel=0.08)
    p.box(0.7, 0.5, 0, 2.5, 3.5, 0.22, C, bevel=0.08)
    p.box(1.38, 0.3, 3.62, 1.82, 3.7, 4.2, C, bevel=0.05)
    p.box(1.38, 0.3, 4.75, 1.82, 3.7, 5.33, C, bevel=0.05, rot=("X", -20))


@piece("movie", "movclapWhite")
def _(p):
    t = math.radians(-20)
    for k in range(4):
        y = 0.45 + k * 0.82
        slab(p, [(y, 3.64), (y + 0.38, 3.64), (y + 0.62, 4.18), (y + 0.24, 4.18)], 1.8, 1.87)
        pts = []
        for u, v in ((y + 0.24, 4.78), (y + 0.62, 4.78), (y + 0.38, 5.3), (y, 5.3)):
            du, dv = u - 2, v - 5.04
            pts.append((2 + du * cos(t) - dv * sin(t), 5.04 + du * sin(t) + dv * cos(t)))
        slab(p, pts, 1.8, 1.87)
    for z in (2.7, 1.75):
        p.box(1.78, 0.5, z, 1.84, 3.5, z + 0.07, C, bevel=0.0)
    p.box(1.78, 1.95, 1.8, 1.84, 2.02, 2.7, C, bevel=0.0)
    words(p, "TAKE 1", 0.62, 1.84, 2, 3.15, deep=0.06)


@piece("movie", "movclapGold")
def _(p):
    star_up(p, 1.82, 2, 1.0, 0.55, 0.1)
    ball(p, 1.85, 3.45, 4.42, 0.2, nu=10, nv=8)


# ---- velvet rope

@piece("movie", "movropeGold")
def _(p):
    for y in (0.8, 7.2):
        p.lathe(2, y, [(0, 0), (0.75, 0), (0.75, 0.15), (0.35, 0.32), (0.13, 0.5), (0.13, 2.9), (0.26, 3.0), (0.26, 3.2), (0.16, 3.3), (0, 3.3)], C, n=20)
        ball(p, 2, y, 3.5, 0.3, nu=14, nv=10)
        s = 1 if y < 4 else -1
        p.tube([(2, y, 3.1), (2, y + s * 0.35, 3.0)], 0.12, C, n=8)


@piece("movie", "movropeRed")
def _(p):
    p.tube([(2, 1.1 + 5.8 * t / 16, 3.0 - 1.25 * sin(pi * t / 16)) for t in range(17)], 0.22, C, n=10)


# ---- golden star award

@piece("movie", "movstarGold")
def _(p):
    star_up(p, 2, 2, 5.0, 1.5, 0.4)
    p.lathe(2, 2, [(0, 2.0), (0.8, 2.0), (0.35, 2.4), (0.18, 3.0), (0.28, 3.6), (0.2, 4.0), (0.16, 4.45), (0, 4.45)], C, n=20)
    p.box(3.1, 1.2, 0.75, 3.2, 2.8, 1.4, C, bevel=0.03)


@piece("movie", "movstarDark")
def _(p):
    p.box(0.7, 0.7, 0, 3.3, 3.3, 0.35, C, bevel=0.08)
    p.box(0.9, 0.9, 0.3, 3.1, 3.1, 1.75, C, bevel=0.08)
    p.lathe(2, 2, [(0, 1.7), (1.0, 1.7), (0.95, 2.05), (0, 2.05)], C, n=24)


# ---- candy counter

@piece("movie", "movcandyRed")
def _(p):
    p.box(0.6, 0.4, 0.2, 3.4, 3.6, 2.5, C, bevel=0.1)


@piece("movie", "movcandyCream")
def _(p):
    p.box(0.5, 0.3, 2.45, 3.5, 3.7, 2.7, C, bevel=0.07)
    p.box(0.5, 0.3, 0, 3.5, 3.7, 0.25, C, bevel=0.06)
    star_up(p, 3.42, 2, 1.4, 0.65, 0.1)


JARS = ((1.4, 1.05), (1.4, 2.95), (2.6, 2.0))


@piece("movie", "movcandyGlass")
def _(p):
    for x, y in JARS:
        p.lathe(x, y, [(0, 2.7), (0.7, 2.7), (0.82, 3.0), (0.82, 3.9), (0.6, 4.2), (0.52, 4.2), (0.74, 3.85), (0.74, 3.05), (0.64, 2.8), (0, 2.8)], C, n=22)


@piece("movie", "movcandyGold")
def _(p):
    for x, y in JARS:
        p.lathe(x, y, [(0, 4.18), (0.64, 4.18), (0.64, 4.35), (0.3, 4.5), (0, 4.5)], C, n=20)
        ball(p, x, y, 4.62, 0.16, nu=10, nv=8)


for _n, _k in (("Pink", 0), ("Blue", 1), ("Yellow", 2)):
    def _sweets(p, k=_k):
        x, y = JARS[k]
        for lev in range(3):
            for j in range(5):
                a = 2 * pi * (j + lev * 0.5) / 5
                ball(p, x + 0.42 * cos(a), y + 0.42 * sin(a), 2.98 + lev * 0.32, 0.23, nu=8, nv=6)
        ball(p, x, y, 3.65, 0.3, nu=8, nv=6)
    piece("movie", "movcandy" + _n)(_sweets)


# ---- red carpet with a star

@piece("movie", "movrugRed")
def _(p):
    p.box(0.1, 0.1, 0, 7.9, 7.9, 0.12, C, bevel=0.03)


@piece("movie", "movrugGold")
def _(p):
    for a, b in ((0.45, 0.65), (7.35, 7.55)):
        p.box(a, 0.45, 0.08, b, 7.55, 0.17, C, bevel=0.0)
        p.box(0.45, a, 0.08, 7.55, b, 0.17, C, bevel=0.0)
    flat_star(p, 4, 4, 0.1, 0.2, 2.3, 0.48, 5, 0.0)
    for x in (1.4, 6.6):
        for y in (1.4, 6.6):
            flat_star(p, x, y, 0.1, 0.18, 0.5, 0.48, 5, 0.0)


@piece("movie", "movrugPink")
def _(p):
    flat_star(p, 4, 4, 0.16, 0.24, 1.5, 0.48, 5, 0.0)
