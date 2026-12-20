# Dino Camp: friendly dinosaurs, eggs, bones and a small volcano.
# Same rules as friday_sets.py.
#
# How to use: exec it with HERE set to this folder and call run("dino").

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


def egg(p, x, y, z, r, h, lean=(0, 0, 1), n=24, cut=1.0):
    """An egg standing at (x, y, z); cut < 1 leaves the top off."""
    prof = [(0, 0)]
    for k in range(1, 17):
        t = k / 16 * cut
        a = pi * t
        prof.append((r * sin(a) * (1 - 0.16 * -cos(a)), h * (1 - cos(a)) / 2))
    if cut < 1:
        R, Z = prof[-1]
        prof += [(R - 0.16, Z)] + [(max(0, q - 0.18), w + 0.14) for q, w in prof[-2:1:-1]] + [(0, 0.2)]
    p.lathe(0, 0, prof, C, n=n, matrix=along(x, y, z, lean))


def bone(p, a, b, r):
    """A cartoon bone between two points."""
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    q = d.cross(Vector((0, 0, 1)))
    q = (q if q.length > 0.2 else Vector((0, 1, 0))).normalized()
    p.tube([tuple(a), tuple(b)], r, C, n=10)
    for e in (a, b):
        for s in (-1, 1):
            c = e + q * s * r * 1.05
            ball(p, c.x, c.y, c.z, r * 1.4, nu=12, nv=8)


def spike(p, x, y, z, dx, dy, dz, r, h, n=10):
    p.lathe(0, 0, [(0, -0.1), (r, -0.1), (r * 0.62, h * 0.5), (0.05, h), (0, h)], C, n=n, matrix=along(x, y, z, (dx, dy, dz)))


def foot(p, x, y, z0, z1, s):
    """A three-toed footprint, flat."""
    p.puff(x - 0.75 * s, y - 0.62 * s, z0, x + 0.45 * s, y + 0.62 * s, z1, C, e=0.9, nu=20, nv=6)
    for a in (-0.6, 0.0, 0.6):
        u, v = x + 1.0 * s * cos(a), y + 1.05 * s * sin(a)
        p.puff(u - 0.42 * s, v - 0.26 * s, z0, u + 0.42 * s, v + 0.26 * s, z1, C, e=0.9, nu=14, nv=6, rot=("Z", math.degrees(a)))


# ---- dino sofa: the back is its spiky back, the arms are its head and tail

@piece("dino", "dinosofaGreen")
def _(p):
    p.puff(0.4, 0.7, 0.35, 3.5, 7.3, 1.9, C, e=0.45)
    p.puff(0.3, 0.8, 0.9, 1.5, 7.2, 5.1, C, e=0.6, nu=28, nv=14)
    # the neck and head
    p.tube([(1.9, 7.0, 1.2), (2.0, 7.35, 2.3), (2.1, 7.3, 3.4)], 0.55, C, n=16)
    p.puff(1.25, 6.6, 3.05, 3.7, 7.95, 4.4, C, e=0.75, nu=22, nv=14)
    # the tail curls round the other side
    for k in range(12):
        t = k / 11
        ball(p, 1.5 + 1.9 * t, 1.0 - 0.35 * t, 1.5 + 0.9 * t + 1.1 * t ** 3, 0.62 - 0.4 * t, nu=14, nv=10)
    for y in (1.5, 6.5):
        p.puff(2.5, y - 0.6, 0, 3.8, y + 0.6, 0.9, C, e=0.7, nu=16, nv=10)


@piece("dino", "dinosofaBelly")
def _(p):
    for a, b in ((1.25, 4.0), (4.0, 6.75)):
        cushion(p, 1.0, a, 1.5, 3.65, b, 2.6, soft=0.45)
    ball(p, 3.2, 7.28, 3.45, 0.5, squash=0.6, nu=14, nv=8)


@piece("dino", "dinosofaSpike")
def _(p):
    for k in range(5):
        y = 1.7 + 1.15 * k
        h = 1.0 + 0.35 * sin(pi * k / 4)
        spike(p, 0.9, y, 4.75 + 0.25 * sin(pi * k / 4), -0.1, 0, 1, 0.5, h)
    for y, z, s in ((7.25, 4.25, 0.7),):
        spike(p, 1.7, y, z, -0.3, 0, 1, 0.3, s)
    for x, y in ((3.6, 1.1), (3.72, 1.5), (3.6, 1.9), (3.6, 6.1), (3.72, 6.5), (3.6, 6.9)):
        ball(p, x, y, 0.22, 0.17, nu=8, nv=6)


@piece("dino", "dinosofaEye")
def _(p):
    for y in (6.75, 7.8):
        ball(p, 2.75, y, 3.95, 0.21, nu=12, nv=8)
    for y in (7.05, 7.5):
        ball(p, 3.66, y, 3.85, 0.07, nu=8, nv=6)


# ---- egg chair

@piece("dino", "dinoeggShell")
def _(p):
    prof_r = lambda t: 1.9 * sin(pi * min(1, 0.12 + 0.62 * t)) ** 0.8
    b = bmesh.new()
    n, m = 36, 12
    outer, inner = [], []
    for i in range(n):
        a = 2 * pi * i / n
        back = (1 - cos(a)) / 2  # 0 in front, 1 behind
        top = 2.2 + 3.6 * back ** 1.2 + (0.3 if i % 4 < 2 else -0.12)
        co, ci = [], []
        for j in range(m + 1):
            t = j / m
            z = 0.25 + (top - 0.25) * t
            r = 1.82 * max(0.0, 1 - ((z - 2.35) / (2.5 if z < 2.35 else 4.4)) ** 2) ** 0.5
            co.append(b.verts.new((2 + r * cos(a), 2 + r * sin(a), z)))
            q = max(0.05, r - 0.2)
            ci.append(b.verts.new((2 + q * cos(a), 2 + q * sin(a), z)))
        outer.append(co)
        inner.append(ci)
    for i in range(n):
        u = (i + 1) % n
        for j in range(m):
            b.faces.new((outer[i][j], outer[u][j], outer[u][j + 1], outer[i][j + 1]))
            b.faces.new((inner[u][j], inner[i][j], inner[i][j + 1], inner[u][j + 1]))
        b.faces.new((outer[i][m], outer[u][m], inner[u][m], inner[i][m]))
        b.faces.new((outer[u][0], outer[i][0], inner[i][0], inner[u][0]))
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C, Matrix.Identity(4))


@piece("dino", "dinoeggSeat")
def _(p):
    p.lathe(2, 2, [(0, 0.5), (1.4, 0.8), (1.6, 1.7), (1.62, 2.1), (1.35, 2.5), (0.8, 2.62), (0, 2.62)], C, n=28)


@piece("dino", "dinoeggSpot")
def _(p):
    for a, z, s in ((0.5, 1.2, 0.34), (-0.75, 1.5, 0.42), (1.6, 2.3, 0.45), (-1.9, 2.4, 0.36), (2.5, 3.6, 0.45), (3.6, 2.2, 0.5), (-2.6, 4.3, 0.34), (0.0, 1.75, 0.2)):
        r = 1.82 * max(0.0, 1 - ((z - 2.35) / (2.5 if z < 2.35 else 4.4)) ** 2) ** 0.5
        p.lathe(0, 0, [(0, -0.12), (s, -0.12), (s * 0.85, 0.05), (0, 0.08)], C, n=16, matrix=along(2 + r * cos(a), 2 + r * sin(a), z, (cos(a), sin(a), (z - 2.35) * 0.16)))


@piece("dino", "dinoeggNest")
def _(p):
    for k in range(3):
        ring(p, 2, 2, 0.2 + 0.2 * k, 1.35 + 0.16 * k, 0.2, n=26)
    for k in range(14):
        a = 2 * pi * k / 14
        p.tube([(2 + 1.45 * cos(a), 2 + 1.45 * sin(a), 0.35), (2 + 1.75 * cos(a + 0.45), 2 + 1.75 * sin(a + 0.45), 0.62)], 0.08, C, n=6)


# ---- a rock to sit on

@piece("dino", "dinorockStone")
def _(p):
    p.puff(0.5, 0.5, 0, 3.5, 3.5, 2.2, C, e=0.55, nu=10, nv=6)
    p.puff(0.2, 2.3, 0, 1.5, 3.7, 0.9, C, e=0.6, nu=8, nv=5)
    p.puff(2.7, 0.3, 0, 3.8, 1.3, 0.7, C, e=0.6, nu=8, nv=5)


@piece("dino", "dinorockMoss")
def _(p):
    p.puff(0.7, 0.7, 1.75, 3.3, 3.3, 2.6, C, e=0.75)
    for k in range(9):
        a = 2 * pi * k / 9
        ball(p, 2 + 1.3 * cos(a), 2 + 1.3 * sin(a), 2.05 - 0.15 * (k % 2), 0.32, nu=10, nv=8)


# ---- stone slab on bones

@piece("dino", "dinoslabStone")
def _(p):
    p.box(0.4, 0.4, 2.35, 3.6, 7.6, 2.8, C, bevel=0.16)


@piece("dino", "dinoslabBone")
def _(p):
    for y in (1.4, 6.6):
        bone(p, (0.9, y, 0.4), (3.1, y, 2.1), 0.24)
        bone(p, (3.1, y, 0.4), (0.9, y, 2.1), 0.24)
    p.tube([(2, 1.4, 1.25), (2, 6.6, 1.25)], 0.16, C, n=10)


@piece("dino", "dinoslabPrint")
def _(p):
    foot(p, 1.8, 2.2, 2.78, 2.84, 0.7)
    foot(p, 2.2, 5.4, 2.78, 2.84, 0.7)


# ---- volcano lamp

CONE = [(1.85, 0), (1.75, 0.5), (1.35, 1.5), (1.05, 2.5), (0.85, 3.5), (0.72, 4.1), (0.6, 4.2)]

@piece("dino", "dinovolcRock")
def _(p):
    prof = [(0, 0), (1.85, 0), (1.75, 0.5), (1.35, 1.5), (1.05, 2.5), (0.85, 3.5), (0.72, 4.1), (0.5, 4.15), (0.45, 3.8), (0, 3.8)]
    p.lathe(2, 2, prof, C, n=12)
    for a, r, s in ((0.4, 1.7, 0.4), (2.0, 1.75, 0.32), (3.6, 1.65, 0.45), (5.0, 1.75, 0.3)):
        p.puff(2 + r * cos(a) - s, 2 + r * sin(a) - s, 0, 2 + r * cos(a) + s, 2 + r * sin(a) + s, s * 1.3, C, e=0.6, nu=8, nv=5)


@piece("dino", "dinovolcLava")
def _(p):
    p.lathe(2, 2, [(0, 3.75), (0.5, 3.75), (0.62, 4.12), (0.45, 4.35), (0, 4.4)], C, n=18)
    for a, z1 in ((0.0, 1.3), (1.1, 2.3), (-1.2, 1.9), (2.7, 2.2), (4.0, 1.6)):
        pts = []
        for k in range(6):
            z = 4.15 - (4.15 - z1) * k / 5
            r = next(u + (v - u) * (z - h) / (k1 - h) for (u, h), (v, k1) in zip(CONE, CONE[1:]) if h <= z <= k1) + 0.02
            b = a + 0.1 * sin(k * 1.7)
            pts.append((2 + r * cos(b), 2 + r * sin(b), z))
        p.tube(pts, 0.17, C, n=10)
        ball(p, *pts[-1], 0.25, nu=10, nv=8)


@piece("dino", "dinovolcSmoke")
def _(p):
    puffs(p, [(2.0, 2.0, 5.0, 0.45), (2.3, 2.3, 5.55, 0.55), (1.8, 2.0, 6.0, 0.5), (2.15, 1.8, 6.55, 0.62)])


# ---- old palm

@piece("dino", "dinopalmTrunk")
def _(p):
    for k in range(7):
        t = k / 6
        z, r = 0.2 + 0.72 * k, 0.85 - 0.38 * t
        x = 2 - 0.25 * sin(pi * t)
        p.lathe(x, 2, [(0, z), (r * 0.8, z), (r, z + 0.62), (r * 0.7, z + 0.8), (0, z + 0.8)], C, n=12)


@piece("dino", "dinopalmLeaf")
def _(p):
    for k in range(9):
        a = 2 * pi * k / 9
        far, low = (1.85, 4.5) if k % 2 == 0 else (1.5, 5.9)
        u, v = 2 + 0.95 * cos(a), 2 + 0.95 * sin(a)
        leaf(p, 2, 2, 5.2, u, v, 6.1, 0.3)
        p.tube([(2, 2, 5.2), (u, v, 6.0), (2 + far * cos(a), 2 + far * sin(a), low)], 0.09, C, n=6)
        for j in range(5):
            t = 0.35 + 0.16 * j
            if t < 0.55:
                q = Vector((2, 2, 5.2)).lerp(Vector((u, v, 6.0)), t / 0.55)
            else:
                q = Vector((u, v, 6.0)).lerp(Vector((2 + far * cos(a), 2 + far * sin(a), low)), (t - 0.55) / 0.45)
            for s in (-1, 1):
                w = 0.62 - 0.08 * j
                leaf(p, q.x, q.y, q.z, q.x + w * cos(a + s * 1.0), q.y + w * sin(a + s * 1.0), q.z - 0.22, 0.2)
    for k in range(3):
        a = 2 * pi * k / 3 + 0.4
        ball(p, 2 + 0.3 * cos(a), 2 + 0.3 * sin(a), 5.45, 0.3, nu=10, nv=8)


# ---- skull in a rock

@piece("dino", "dinoskullRock")
def _(p):
    p.puff(0.3, 0.3, 0, 3.7, 3.7, 1.5, C, e=0.5, nu=10, nv=6)
    p.puff(0.2, 0.5, 0, 1.8, 3.2, 2.5, C, e=0.5, nu=9, nv=6)


@piece("dino", "dinoskullBone")
def _(p):
    p.puff(0.9, 0.85, 1.7, 2.5, 3.15, 4.1, C, e=0.65, nu=22, nv=14)
    p.puff(1.8, 1.15, 1.95, 3.75, 2.85, 3.1, C, e=0.55, nu=20, nv=12)
    p.puff(1.6, 1.2, 1.2, 3.55, 2.8, 1.65, C, e=0.5, nu=18, nv=8)
    for y in (1.35, 2.65):
        for k in range(5):
            x = 2.2 + 0.3 * k
            spike(p, x, y, 2.05, 0, 0, -1, 0.13, 0.4, n=8)
            if k % 2 == 0:
                spike(p, x + 0.12, y, 1.55, 0, 0, 1, 0.1, 0.3, n=8)


@piece("dino", "dinoskullDark")
def _(p):
    for s in (-1, 1):
        ball(p, 1.95, 2 + s * 0.88, 3.25, 0.42, nu=14, nv=10)
        ball(p, 3.5, 2 + s * 0.35, 2.75, 0.17, nu=10, nv=8)


# ---- ride-on triceratops

@piece("dino", "dinotrikeBlue")
def _(p):
    p.puff(0.35, 0.55, 0.55, 3.1, 3.45, 2.35, C, e=0.7, nu=26, nv=14)
    for x in (0.9, 2.5):
        for y in (0.95, 3.05):
            p.puff(x - 0.45, y - 0.42, 0, x + 0.45, y + 0.42, 1.4, C, e=0.5, nu=14, nv=10)
    p.tube([(0.6, 2, 1.4), (0.2, 2, 1.1), (0.05, 2, 0.8)], 0.3, C, n=12)
    p.puff(2.85, 1.2, 0.6, 4.25, 2.8, 1.95, C, e=0.75, nu=20, nv=12)


@piece("dino", "dinotrikeFrill")
def _(p):
    m = along(2.85, 2, 1.7, (0.9, 0, 0.35))
    p.lathe(0, 0, [(0, 0), (1.35, 0), (1.45, 0.1), (1.35, 0.24), (0, 0.24)], C, n=26, matrix=m)
    for k in range(9):
        a = pi * (k + 0.5) / 9
        v = m @ Vector((0, 0, 0.12))
        q = (m.to_3x3() @ Vector((1, 0, 0))).normalized()
        w = (m.to_3x3() @ Vector((0, 1, 0))).normalized()
        c = Vector((v.x, v.y, v.z)) + Vector((0, 1, 0)) * 1.4 * cos(a) + (Vector((-0.36, 0, 0.93)) * 1.4 * sin(a))
        ball(p, c.x, c.y, c.z, 0.2, nu=10, nv=8)


@piece("dino", "dinotrikeHorn")
def _(p):
    for y in (1.5, 2.5):
        spike(p, 3.5, y, 1.75, 0.75, 0, 0.7, 0.17, 0.85)
    spike(p, 4.1, 2, 1.45, 0.6, 0, 0.8, 0.14, 0.4)
    for x in (1.25, 2.85):
        for y in (0.95, 3.05):
            for s in (-0.22, 0, 0.22):
                ball(p, x + 0.07, y + s, 0.14, 0.12, nu=8, nv=6)


@piece("dino", "dinotrikeEye")
def _(p):
    for y in (1.27, 2.73):
        ball(p, 3.65, y, 1.45, 0.16, nu=10, nv=8)


@piece("dino", "dinotrikeSaddle")
def _(p):
    p.puff(0.75, 0.75, 1.75, 2.55, 3.25, 2.6, C, e=0.6)
    for y in (0.5, 3.5):
        p.box(1.4, y - 0.08, 0.9, 1.9, y + 0.08, 1.9, C, bevel=0.05)


# ---- nest with eggs, and one has hatched

@piece("dino", "dinonestStraw")
def _(p):
    for k in range(4):
        ring(p, 2, 2, 0.25 + 0.26 * k, 1.3 + 0.14 * k, 0.24, n=26)
    p.lathe(2, 2, [(0, 0.1), (1.35, 0.1), (1.5, 0.75), (0, 0.6)], C, n=22)
    for k in range(20):
        a = 2 * pi * k / 20
        p.tube([(2 + 1.5 * cos(a), 2 + 1.5 * sin(a), 0.5 + 0.2 * (k % 3)), (2 + 1.85 * cos(a + 0.5), 2 + 1.85 * sin(a + 0.5), 0.8 + 0.25 * (k % 2))], 0.07, C, n=6)


@piece("dino", "dinonestEgg")
def _(p):
    egg(p, 1.45, 1.35, 0.7, 0.62, 1.7, lean=(-0.15, -0.2, 1))
    egg(p, 1.35, 2.7, 0.7, 0.62, 1.7, lean=(-0.15, 0.2, 1))
    egg(p, 2.75, 2.0, 0.65, 0.78, 1.9, cut=0.55)


@piece("dino", "dinonestSpot")
def _(p):
    for x, y, z, r in ((2.0, 1.25, 1.5, 0.2), (1.8, 0.95, 2.05, 0.14), (1.9, 2.75, 1.6, 0.2), (1.75, 3.0, 2.1, 0.13), (3.5, 2.1, 1.2, 0.2), (3.3, 1.5, 1.45, 0.15)):
        ball(p, x, y, z, r, nu=10, nv=8)


@piece("dino", "dinonestBaby")
def _(p):
    p.puff(2.25, 1.5, 1.2, 3.25, 2.5, 2.5, C, e=0.9, nu=16, nv=10)
    p.puff(2.2, 1.35, 2.2, 3.55, 2.65, 3.35, C, e=0.85, nu=20, nv=14)
    for y in (1.45, 2.55):
        p.puff(3.05, y - 0.15, 1.85, 3.5, y + 0.15, 2.1, C, e=0.8, nu=10, nv=8)


@piece("dino", "dinonestFace")
def _(p):
    for y in (1.55, 2.45):
        ball(p, 3.3, y, 2.9, 0.13, nu=10, nv=8)
    for y in (1.85, 2.15):
        ball(p, 3.54, y, 2.8, 0.045, nu=6, nv=5)


@piece("dino", "dinonestHat")
def _(p):
    m = along(2.85, 2.0, 3.1, (0.05, -0.12, 1))
    p.lathe(0, 0, [(0.6, 0.02), (0.62, 0.1), (0.5, 0.42), (0.22, 0.62), (0, 0.66), (0, 0.5), (0.42, 0.3), (0.5, 0.02), (0.6, 0.02)], C, n=9, matrix=m)


# ---- bone fence

@piece("dino", "dinofenceBone")
def _(p):
    for k in range(5):
        y = 0.7 + 1.65 * k
        bone(p, (2, y, 0.35), (2, y, 2.9 + 0.35 * (k % 2)), 0.22)


@piece("dino", "dinofenceRope")
def _(p):
    for z in (1.1, 2.15):
        for k in range(4):
            y = 0.7 + 1.65 * k
            p.tube([(2.22, y, z), (2.26, y + 0.82, z - 0.12), (2.22, y + 1.65, z)], 0.1, C, n=8)
        for k in range(5):
            ring(p, 2, 0.7 + 1.65 * k, z, 0.26, 0.1, n=14)


# ---- camp sign

@piece("dino", "dinosignWood")
def _(p):
    for y in (0.9, 7.1):
        p.lathe(1.9, y, [(0, 0), (0.28, 0), (0.24, 5.6), (0.1, 5.85), (0, 5.85)], C, n=10)
    p.box(1.65, 0.5, 2.9, 2.1, 7.5, 5.2, C, bevel=0.12)


@piece("dino", "dinosignText")
def _(p):
    words(p, "DINO CAMP", 1.05, 2.15, 4, 3.95)


@piece("dino", "dinosignLeaf")
def _(p):
    for y in (0.9, 7.1):
        for k in range(6):
            a = 2 * pi * k / 6
            leaf(p, 1.9, y, 5.7, 1.9 + 0.85 * cos(a), y + 0.75 * sin(a), 5.75 + 0.2 * (k % 2), 0.2)
        ball(p, 1.9, y + (0.4 if y < 4 else -0.4), 0.25, 0.4, squash=0.8, nu=10, nv=8)


@piece("dino", "dinosignHead")
def _(p):
    # a small dinosaur looks over the top
    p.puff(1.3, 3.2, 4.9, 2.9, 4.8, 6.5, C, e=0.8, nu=22, nv=14)
    for y in (3.0, 5.0):
        p.puff(1.95, y - 0.25, 4.95, 2.35, y + 0.25, 5.35, C, e=0.7, nu=10, nv=8)


@piece("dino", "dinosignEye")
def _(p):
    for y in (3.5, 4.5):
        ball(p, 2.68, y, 5.95, 0.17, nu=10, nv=8)
    for y in (3.85, 4.15):
        ball(p, 2.89, y, 5.7, 0.05, nu=6, nv=5)


@piece("dino", "dinosignSpike")
def _(p):
    for x, h in ((2.3, 0.45), (1.85, 0.6), (1.45, 0.5)):
        spike(p, x, 4, 6.4 - 0.12 * abs(x - 2), -0.15, 0, 1, 0.22, h)


# ---- footprint rug

@piece("dino", "dinorugSand")
def _(p):
    p.box(0.3, 0.3, 0, 7.7, 7.7, 0.12, C, bevel=0.05)


@piece("dino", "dinorugGreen")
def _(p):
    foot(p, 3.9, 4, 0.1, 0.17, 2.3)


@piece("dino", "dinorugEdge")
def _(p):
    for k in range(8):
        t = 0.9 + 0.886 * k
        for x, y in ((t, 0.62), (t, 7.38), (0.62, t), (7.38, t)):
            flat_disc(p, x, y, 0.2, 0.1, 0.17, n=12)


# ---- friendly T. rex

@piece("dino", "dinorexGreen")
def _(p):
    p.puff(0.7, 0.75, 0.9, 2.9, 3.25, 4.6, C, e=0.85, nu=26, nv=16)
    for y in (0.95, 3.05):
        p.puff(0.8, y - 0.6, 0.35, 2.4, y + 0.6, 2.3, C, e=0.75, nu=18, nv=12)
        p.puff(1.1, y - 0.5, 0, 3.0, y + 0.5, 0.65, C, e=0.6, nu=16, nv=8)
        p.tube([(2.5, y, 3.4), (3.1, y + (0.12 if y < 2 else -0.12), 3.25), (3.35, y + (0.2 if y < 2 else -0.2), 3.5)], 0.18, C, n=10)
    p.tube([(1.1, 2, 1.7), (0.55, 2.1, 1.1), (0.3, 2.7, 0.7), (0.5, 3.4, 0.6)], 0.42, C, n=12)
    ball(p, 0.5, 3.4, 0.6, 0.4, nu=12, nv=8)


@piece("dino", "dinorexHead")
def _(p):
    p.puff(0.6, 0.7, 4.3, 3.0, 3.3, 7.1, C, e=0.65, nu=26, nv=16)
    p.puff(1.8, 0.85, 4.95, 3.9, 3.15, 6.3, C, e=0.6, nu=24, nv=14)
    p.puff(1.5, 1.0, 4.3, 3.6, 3.0, 4.95, C, e=0.6, nu=20, nv=10)


@piece("dino", "dinorexBelly")
def _(p):
    p.puff(1.6, 1.15, 1.1, 3.05, 2.85, 4.2, C, e=0.85, nu=20, nv=14)


@piece("dino", "dinorexWhite")
def _(p):
    for y in (1.2, 2.8):
        for k in range(4):
            spike(p, 2.2 + 0.42 * k, y - 0.12 if y < 2 else y + 0.12, 5.12, 0, 0, -1, 0.15, 0.42, n=8)
    for y in (1.55, 2.0, 2.45):
        spike(p, 3.68, y, 5.15, 0, 0, -1, 0.15, 0.4, n=8)
    for y in (0.95, 3.05):
        for s in (-0.28, 0, 0.28):
            ball(p, 2.95, y + s, 0.18, 0.17, nu=8, nv=6)


@piece("dino", "dinorexEye")
def _(p):
    for y in (0.95, 3.05):
        ball(p, 2.45, y, 6.45, 0.24, nu=12, nv=8)
    for y in (1.6, 2.4):
        ball(p, 3.8, y, 5.95, 0.09, nu=8, nv=6)


@piece("dino", "dinorexSpike")
def _(p):
    for x, z, dx, dz, h in ((1.9, 6.95, 0.1, 1, 0.5), (1.2, 6.9, -0.35, 1, 0.65), (0.72, 6.2, -1, 0.5, 0.6), (0.7, 5.2, -1, 0.15, 0.5), (0.8, 3.9, -1, 0.2, 0.5), (0.72, 3.0, -1, 0, 0.5)):
        spike(p, x, 2, z, dx, 0, dz, 0.3, h)
    # a little neckerchief
    p.lathe(1.85, 2, [(0.95, 4.35), (1.22, 4.2), (1.22, 4.5), (0.95, 4.6), (0.95, 4.35)], C, n=24)
