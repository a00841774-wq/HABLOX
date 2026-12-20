# The pieces that come from a season's free reward track and from nowhere
# else (src/shared/Season.luau). Same rules as more_sets.py.
#
# How to use: exec it with HERE set to this folder and call run("winter").

import math
import os

import bmesh
from mathutils import Matrix

HERE = globals().get("HERE") or os.path.dirname(os.path.abspath(__file__))
MORE = {"__name__": "more_sets", "HERE": HERE}
with open(os.path.join(HERE, "more_sets.py")) as _f:
    exec(compile(_f.read(), "more_sets.py", "exec"), MORE)

C, piece, ball, cushion, slab, ring, run, flat_disc = (
    MORE[k] for k in ("C", "piece", "ball", "cushion", "slab", "ring", "run", "flat_disc"))
pi, sin, cos = math.pi, math.sin, math.cos


def solid(p, verts, faces):
    b = bmesh.new()
    v = [b.verts.new(q) for q in verts]
    for f in faces:
        b.faces.new([v[i] for i in f])
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    bmesh.ops.triangulate(b, faces=[f for f in b.faces if len(f.verts) > 4])
    faces = list(b.faces)
    p._take(b, C)
    for f in list(p.bm.faces)[-len(faces):]:
        f.smooth = False


def side(p, pts, y0, y1):
    """A flat shape drawn in (x, z), from y0 to y1 thick."""
    n = len(pts)
    solid(p, [(x, y0, z) for x, z in pts] + [(x, y1, z) for x, z in pts],
          [list(range(n)), list(range(n, 2 * n))] + [[i, (i + 1) % n, (i + 1) % n + n, i + n] for i in range(n)])


def sheet(p, pts, y0, y1, t):
    """A bent plank: it follows the points (x, z) and is t thick."""
    up, low = [], []
    for i, (x, z) in enumerate(pts):
        a, b = pts[max(i - 1, 0)], pts[min(i + 1, len(pts) - 1)]
        d = math.hypot(b[0] - a[0], b[1] - a[1])
        nx, nz = -(b[1] - a[1]) / d * t / 2, (b[0] - a[0]) / d * t / 2
        up.append((x + nx, z + nz))
        low.append((x - nx, z - nz))
    side(p, up + low[::-1], y0, y1)


# =============================================================== WINTER

# ---- a snowy owl on a tree stump

@piece("winter", "winowlStump")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.5, 0), (1.25, 0.35), (1.15, 1.0), (1.2, 1.35), (0, 1.35)], C, n=14)
    for a in (0.6, 2.4, 4.3):
        p.tube([(2 + 0.9 * cos(a), 2 + 0.9 * sin(a), 0.45), (2 + 1.75 * cos(a), 2 + 1.75 * sin(a), 0.14)], 0.22, C, n=8)


@piece("winter", "winowlBody")
def _(p):
    p.puff(0.95, 0.85, 1.3, 3.05, 3.15, 4.5, C, e=0.85)
    p.puff(0.95, 0.75, 3.5, 3.1, 3.25, 5.55, C, e=0.85)
    for s in (-1, 1):
        p.puff(2.65, 2 + s * 0.5 - 0.52, 4.05, 3.2, 2 + s * 0.5 + 0.52, 5.1, C, e=0.9)
        slab(p, [(2 + s * 0.35, 5.2), (2 + s * 1.05, 5.0), (2 + s * 0.98, 5.95)], 1.7, 2.2)


@piece("winter", "winowlWing")
def _(p):
    for s in (-1, 1):
        p.puff(1.0, 2 + s * 1.15 - 0.28, 1.55, 2.6, 2 + s * 1.15 + 0.28, 3.9, C, e=0.85)
    for z, w in ((2.9, 0.55), (2.45, 0.7), (2.0, 0.5)):
        for k in (-1, 0, 1):
            ball(p, 2.98, 2 + k * w * 0.75, z, 0.11, nu=8, nv=6)
    p.puff(0.45, 1.5, 1.05, 1.3, 2.5, 2.2, C, e=0.7)


@piece("winter", "winowlGold")
def _(p):
    for s in (-1, 1):
        ball(p, 3.08, 2 + s * 0.48, 4.6, 0.27)
        for k in (-1, 0, 1):
            ball(p, 2.7, 2 + s * 0.45 + k * 0.17, 1.42, 0.14, nu=8, nv=6)
    p.puff(3.0, 1.83, 3.95, 3.42, 2.17, 4.35, C, e=0.8)


@piece("winter", "winowlEye")
def _(p):
    for s in (-1, 1):
        ball(p, 3.25, 2 + s * 0.48, 4.6, 0.16)


# ---- an ice fishing spot

def blob(cx, cy, r, wob, n=40, ph=0.0):
    return [(cx + (r + wob * sin(3 * t + ph) + wob * 0.6 * sin(5 * t)) * cos(t), cy + (r + wob * sin(3 * t + ph) + wob * 0.6 * sin(5 * t)) * sin(t)) for t in (2 * pi * k / n for k in range(n))]


@piece("winter", "winfishIce")
def _(p):
    p.lathe(4, 4, [(1.5, 0.0), (3.6, 0.0), (3.6, 0.3), (3.45, 0.42), (1.5, 0.42)], C, n=40)


@piece("winter", "winfishSnow")
def _(p):
    ring(p, 4, 4, 0.35, 1.6, 0.3, n=36)
    pts = blob(4, 4, 3.55, 0.1)
    p.tube([(x, y, 0.25) for x, y in pts] + [(*pts[0], 0.25)], 0.36, C, n=10)
    for x, y, r in ((1.2, 6.6, 0.8), (6.7, 1.4, 0.65), (1.4, 1.5, 0.55)):
        p.puff(x - r, y - r, 0, x + r, y + r, r * 1.2, C, e=0.9)


@piece("winter", "winfishWater")
def _(p):
    flat_disc(p, 4, 4, 1.55, 0.44, 0.5)


@piece("winter", "winfishWood")
def _(p):
    # a round stool, and the rod leaning over the hole
    p.lathe(1.9, 3.6, [(0, 1.55), (0.95, 1.55), (1.0, 1.7), (0.95, 1.9), (0, 1.9)], C, n=20)
    for a in (0.5, 2.6, 4.7):
        p.tube([(1.9 + 0.55 * cos(a), 3.6 + 0.55 * sin(a), 1.6), (1.9 + 0.85 * cos(a), 3.6 + 0.85 * sin(a), 0.4)], 0.14, C, n=8)
    p.tube([(1.2, 4.9, 0.4), (2.0, 4.8, 2.6), (2.9, 4.7, 4.2), (4.0, 4.6, 4.9)], 0.1, C, n=8)


@piece("winter", "winfishRed")
def _(p):
    p.lathe(2.2, 6.2, [(0, 0.4), (0.62, 0.4), (0.8, 1.6), (0.72, 1.6), (0.56, 0.6), (0, 0.6)], C, n=20)
    p.tube([(2.2, 5.42, 1.55), (2.2, 5.60, 2.2), (2.2, 6.20, 2.45), (2.2, 6.80, 2.2), (2.2, 6.98, 1.55)], 0.07, C, n=6)


@piece("winter", "winfishFish")
def _(p):
    # one leaps out of the hole, two wait in the bucket
    for k in range(25):
        t = k / 24
        ball(p, 4.5, 3.05 + 1.75 * t, 0.75 + 1.75 * t - 0.75 * t * t, 0.17 + 0.3 * sin(pi * min(1, 0.15 + t * 0.8)), nu=12, nv=8)
    slab(p, [(3.2, 0.95), (2.45, 1.05), (2.75, 0.6), (2.75, 0.2), (3.1, 0.35)], 4.43, 4.57)
    slab(p, [(3.6, 1.55), (4.3, 2.05), (3.75, 2.35)], 4.44, 4.56)
    for dy in (-0.25, 0.25):
        p.tube([(2.2, 6.2 + dy, 1.2), (2.2, 6.2 + dy * 1.6, 2.0)], 0.22, C, n=10)
        slab(p, [(6.2 + dy * 1.6 - 0.32, 2.35), (6.2 + dy * 1.6 + 0.32, 2.35), (6.2 + dy * 1.6, 1.85)], 2.13, 2.27)


@piece("winter", "winfishLine")
def _(p):
    p.tube([(4.0, 4.6, 4.9), (4.4, 4.78, 1.9)], 0.035, C, n=6)
    for s in (-1, 1):
        ball(p, 4.5 + s * 0.26, 4.72, 1.86, 0.09, nu=8, nv=6)


# ---- the grand sleigh

def sleigh_side():
    # the outline of one side: a high back that curls over, a low front that
    # curls up (x, z)
    return [(0.35, 1.5), (0.2, 3.2), (0.1, 5.0), (0.5, 5.45), (0.95, 5.0), (1.15, 3.9), (2.0, 2.95), (2.9, 2.35),
            (3.4, 2.3), (3.75, 2.55), (3.95, 2.3), (3.75, 1.75), (3.2, 1.25), (2.2, 1.0), (1.0, 1.05)]


@piece("winter", "winsleighRed")
def _(p):
    for y0 in (0.35, 7.25):
        side(p, sleigh_side(), y0, y0 + 0.4)
    # the back, the floor and the curled front between the sides
    sheet(p, [(0.45, 5.15), (0.35, 3.3), (0.6, 1.6)], 0.5, 7.5, 0.22)
    sheet(p, [(0.6, 1.35), (2.2, 1.2), (3.2, 1.5)], 0.5, 7.5, 0.22)
    sheet(p, [(3.1, 1.35), (3.6, 1.8), (3.78, 2.4)], 0.5, 7.5, 0.18)


@piece("winter", "winsleighGold")
def _(p):
    for y in (0.5, 7.5):
        p.tube([(0.35, y, 0.45), (0.3, y, 0.15), (2.0, y, 0.14), (3.4, y, 0.16), (3.85, y, 0.6), (3.7, y, 1.05), (3.4, y, 0.9)], 0.14, C, n=10)
        for x in (1.0, 2.6):
            p.tube([(x, y, 0.15), (x, y, 1.2)], 0.12, C, n=8)
        for a, b in (((0.95, 4.95), (1.15, 3.9)), ((1.15, 3.9), (2.0, 2.95)), ((2.0, 2.95), (2.9, 2.35)), ((2.9, 2.35), (3.4, 2.3)), ((0.1, 5.0), (0.5, 5.45)), ((0.5, 5.45), (0.95, 4.95)), ((3.4, 2.3), (3.75, 2.55))):
            p.tube([(a[0], y, a[1]), (b[0], y, b[1])], 0.13, C, n=8)
    p.tube([(0.5, 0.5, 5.42), (0.5, 7.5, 5.42)], 0.13, C, n=8)
    flat = [(4 + r * sin(a), 1.85 + r * cos(a)) for k in range(16) for a, r in (((k * 2 * pi / 16), 0.5 if k % 2 == 0 else 0.24),)]
    slab(p, flat, 3.62, 3.86)


@piece("winter", "winsleighCushion")
def _(p):
    cushion(p, 0.75, 0.85, 1.45, 3.1, 3.95, 2.5)
    cushion(p, 0.75, 4.05, 1.45, 3.1, 7.15, 2.5)
    for k in range(3):
        y = 0.95 + k * 2.06
        p.puff(0.5, y, 2.3, 1.2, y + 1.98, 4.9, C, e=0.5)


@piece("winter", "winsleighFur")
def _(p):
    for k in range(13):
        ball(p, 0.75, 0.85 + k * 0.525, 4.95, 0.38, nu=10, nv=8)


@piece("winter", "winsleighBell")
def _(p):
    for s in (0.22, 7.78):
        for x, z in ((1.3, 1.85), (2.0, 1.75), (2.7, 1.85)):
            ball(p, x, s, z, 0.2, nu=12, nv=9)


# ---- northern lights over a little range

def peak(p, cx, cy, r, h):
    p.lathe(cx, cy, [(0, 0.4), (r, 0.4), (r * 0.62, h * 0.42), (r * 0.3, h * 0.75), (0, h)], C, n=7)


PEAKS = ((1.7, 1.7, 1.25, 2.5), (1.9, 3.6, 1.5, 3.3), (1.6, 5.4, 1.3, 2.7), (2.2, 6.7, 0.9, 1.8))


@piece("winter", "winauroraBase")
def _(p):
    p.box(0.35, 0.3, 0, 3.65, 7.7, 0.45, C, bevel=0.14)


@piece("winter", "winauroraRock")
def _(p):
    for q in PEAKS:
        peak(p, *q)


@piece("winter", "winauroraSnow")
def _(p):
    for cx, cy, r, h in PEAKS:
        p.lathe(cx, cy, [(0, h * 0.66), (r * 0.42, h * 0.62), (r * 0.31, h * 0.78), (0, h * 1.05)], C, n=7)
    for x, y, r in ((3.0, 1.2, 0.5), (3.1, 2.7, 0.4), (3.0, 4.7, 0.5), (3.15, 6.0, 0.42)):
        p.puff(x - r, y - r * 1.4, 0.35, x + r, y + r * 1.4, 0.35 + r * 0.8, C, e=0.9)


@piece("winter", "winauroraTree")
def _(p):
    for x, y, h in ((3.05, 1.9, 1.5), (3.1, 3.8, 1.8), (2.95, 5.4, 1.4)):
        for k in range(3):
            z = 0.55 + k * h * 0.26
            p.lathe(x, y, [(0, z), (0.46 - k * 0.11, z), (0, z + h * 0.45)], C, n=10)


def curtain(p, x, amp, ph, z0, z1, y0=0.6, y1=7.4, n=40):
    """A hanging ribbon of light: a wavy line in plan, pulled up, its lower
    and upper edges swinging too."""
    t = 0.07
    rows = []
    for k in range(n + 1):
        u = k / n
        y = y0 + (y1 - y0) * u
        cx = x + amp * sin(ph + u * 2 * pi * 1.5)
        lo = z0 + 0.35 * sin(ph + u * 2 * pi * 2)
        hi = z1 + 0.55 * sin(ph * 2 + u * 2 * pi * 1.25) - 1.0 * (2 * u - 1) ** 4
        rows.append((cx, y, lo, hi))
    verts, faces = [], []
    for cx, y, lo, hi in rows:
        verts += [(cx - t, y, lo), (cx + t, y, lo), (cx + t, y, hi), (cx - t, y, hi)]
    for k in range(n):
        q = k * 4
        faces += [[q + i, q + (i + 1) % 4, q + 4 + (i + 1) % 4, q + 4 + i] for i in range(4)]
    solid(p, verts, faces + [[0, 1, 2, 3], [n * 4 + i for i in range(4)]])


@piece("winter", "winauroraGreen")
def _(p):
    curtain(p, 1.5, 0.4, 0.0, 2.9, 5.6)


@piece("winter", "winauroraTeal")
def _(p):
    curtain(p, 0.95, 0.32, 1.4, 2.6, 6.9, 0.9, 7.1)


@piece("winter", "winauroraViolet")
def _(p):
    curtain(p, 0.5, 0.22, 2.9, 2.2, 8.1, 1.3, 6.7)


# ---- the season trophy: a snowflake of ice over a golden cup

@piece("winter", "wintrophyStone")
def _(p):
    p.box(0.6, 0.6, 0, 3.4, 3.4, 0.6, C, bevel=0.14)
    p.box(0.95, 0.95, 0.55, 3.05, 3.05, 1.1, C, bevel=0.12)


@piece("winter", "wintrophyGold")
def _(p):
    p.lathe(2, 2, [(0, 1.1), (0.75, 1.1), (0.7, 1.25), (0.25, 1.45), (0.2, 1.9), (0.5, 2.15), (0.95, 2.6), (1.1, 3.35), (1.18, 3.4), (1.0, 3.42), (0.8, 2.75), (0, 2.4)], C, n=28)
    for s in (-1, 1):
        p.tube([(2, 2 + s * (0.95 + 0.7 * sin(t)), 2.85 + 0.4 * cos(t)) for t in (0, 0.5, 1.0, 1.57, 2.1, 2.6, 3.1)], 0.12, C, n=10)
    slab(p, [(1.3, 0.2), (2.7, 0.2), (2.7, 0.45), (1.3, 0.45)], 3.3, 3.47)


@piece("winter", "wintrophySnow")
def _(p):
    p.puff(1.0, 1.0, 2.95, 3.0, 3.0, 3.75, C, e=0.95)


@piece("winter", "wintrophyFlake")
def _(p):
    cz, R = 5.45, 1.55
    for k in range(6):
        a = k * pi / 3
        dy, dz = sin(a), cos(a)
        p.tube([(2, 2, cz), (2, 2 + dy * R, cz + dz * R)], 0.15, C, n=8)
        ball(p, 2, 2 + dy * R, cz + dz * R, 0.2, nu=10, nv=8)
        for q, ln in ((0.55, 0.5), (0.8, 0.36)):
            for s in (-1, 1):
                b = a + s * pi / 3
                y, z = 2 + dy * R * q, cz + dz * R * q
                p.tube([(2, y, z), (2, y + sin(b) * ln, z + cos(b) * ln)], 0.1, C, n=6)
    ball(p, 2, 2, cz, 0.34)



# =============================================================== SIGNATURE
# What signature rooms bring (shared/Signature): a designer's own things.

# ---- a brass plaque on an easel

@piece("sign", "sigplaqueWood")
def _(p):
    for y0, y1 in ((0.75, 1.75), (3.25, 2.25)):
        p.tube([(2.9, y0, 0.0), (1.75, y1, 5.6)], 0.15, C, n=8)
    p.tube([(0.5, 2, 0.0), (1.7, 2, 5.3)], 0.13, C, n=8)
    p.box(2.2, 0.6, 1.75, 2.95, 3.4, 2.0, C, bevel=0.06)


@piece("sign", "sigplaqueBoard")
def _(p):
    b = bmesh.new()
    bmesh.ops.create_cube(b, size=1.0)
    bmesh.ops.scale(b, vec=(0.26, 2.9, 2.6), verts=b.verts)
    bmesh.ops.bevel(b, geom=b.edges[:], offset=0.08, segments=2, affect="EDGES")
    bmesh.ops.rotate(b, cent=(0, 0, 0), matrix=Matrix.Rotation(-0.2, 3, "Y"), verts=b.verts)
    bmesh.ops.translate(b, vec=(2.25, 2, 3.3), verts=b.verts)
    p._take(b, C)


def on_board(y, z, out=0.0):
    """A point on the tilted front of the plaque, y and z from its middle."""
    return (2.25 + (0.13 + out) * cos(0.2) - z * sin(0.2), 2 + y, 3.3 + z * cos(0.2) + (0.13 + out) * sin(0.2))


@piece("sign", "sigplaqueGold")
def _(p):
    b = bmesh.new()
    star = [((0.8 if k % 2 == 0 else 0.36) * sin(k * pi / 5), 0.25 + (0.8 if k % 2 == 0 else 0.36) * cos(k * pi / 5)) for k in range(10)]
    lo = [b.verts.new(on_board(u, v)) for u, v in star]
    mid = b.verts.new(on_board(0, 0.25, 0.24))
    for k in range(10):
        b.faces.new((lo[k], lo[(k + 1) % 10], mid))
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C)
    for f in list(p.bm.faces)[-10:]:
        f.smooth = False
    for z, w in ((-0.8, 0.95), (-1.02, 0.6)):
        p.tube([on_board(-w, z, 0.02), on_board(w, z, 0.02)], 0.055, C, n=8)
    edge = [on_board(u, v, 0.0) for u, v in ((-1.32, -1.17), (1.32, -1.17), (1.32, 1.17), (-1.32, 1.17), (-1.32, -1.17))]
    for u, v in zip(edge, edge[1:]):
        p.tube([u, v], 0.07, C, n=8)


# ---- a little room under glass

@piece("sign", "sigmodelWood")
def _(p):
    p.lathe(2, 2, [(0, 0), (1.7, 0), (1.75, 0.2), (1.6, 0.45), (1.75, 0.6), (1.75, 0.95), (0, 0.95)], C, n=34)


@piece("sign", "sigmodelRoom")
def _(p):
    p.box(1.0, 1.0, 0.92, 3.0, 3.0, 1.08, C, bevel=0.03)
    p.box(1.0, 1.0, 1.05, 1.12, 3.0, 2.5, C, bevel=0.02)
    p.box(1.0, 1.0, 1.05, 3.0, 1.12, 2.5, C, bevel=0.02)


@piece("sign", "sigmodelSofa")
def _(p):
    p.puff(1.2, 1.5, 1.08, 1.85, 2.75, 1.5, C, e=0.5)
    p.puff(1.15, 1.5, 1.2, 1.45, 2.75, 1.95, C, e=0.5)


@piece("sign", "sigmodelGold")
def _(p):
    p.tube([(1.4, 1.35, 1.05), (1.4, 1.35, 1.9)], 0.04, C, n=6)
    p.lathe(1.4, 1.35, [(0, 1.8), (0.26, 1.8), (0.13, 2.15), (0, 2.15)], C, n=14)
    p.lathe(2.45, 2.1, [(0, 1.35), (0.34, 1.35), (0.34, 1.43), (0, 1.43)], C, n=18)
    p.tube([(2.45, 2.1, 1.05), (2.45, 2.1, 1.37)], 0.06, C, n=6)
    ball(p, 2, 2, 4.12, 0.2)


@piece("sign", "sigmodelRug")
def _(p):
    p.lathe(2.35, 2.1, [(0, 1.08), (0.58, 1.08), (0.58, 1.12), (0, 1.12)], C, n=24)
    p.box(1.1, 1.75, 2.0, 1.17, 2.4, 2.35, C)


@piece("sign", "sigmodelGlass")
def _(p):
    p.lathe(2, 2, [(1.55, 0.95), (1.55, 2.4), (1.4, 3.1), (1.0, 3.65), (0.5, 3.93), (0, 4.0)], C, n=34)


# ---- the drafting table

def tilt(x, y, z):
    """From the table top's own flat space into the room: up at the back."""
    a = 0.5
    return (2.0 + (x - 2.0) * cos(a) + z * sin(a), y, 3.1 - (x - 2.0) * sin(a) + z * cos(a))


def board(p, x0, y0, x1, y1, z0, z1):
    solid(p, [tilt(x, y, z) for z in (z0, z1) for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))],
          [[0, 1, 2, 3], [4, 5, 6, 7], [0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]])


@piece("sign", "sigdeskWood")
def _(p):
    board(p, 0.3, 0.5, 3.7, 7.5, -0.15, 0.1)
    board(p, 3.55, 0.5, 3.8, 7.5, 0.1, 0.32)
    for y in (1.2, 6.8):
        p.box(0.6, y - 0.16, 0, 3.5, y + 0.16, 0.3, C, bevel=0.06)
        p.tube([(0.9, y, 0.25), (2.6, y, 2.75)], 0.15, C, n=8)
        p.tube([(3.1, y, 0.25), (1.3, y, 3.1)], 0.15, C, n=8)
    p.tube([(2.0, 1.2, 1.75), (2.0, 6.8, 1.75)], 0.12, C, n=8)


@piece("sign", "sigdeskPaper")
def _(p):
    board(p, 0.65, 1.2, 3.3, 5.4, 0.1, 0.14)
    for x, y0, y1 in ((2.9, 5.75, 7.2), (2.45, 5.9, 7.1)):
        p.tube([tilt(x, y0, 0.3), tilt(x, y1, 0.3)], 0.2, C, n=12)


@piece("sign", "sigdeskLine")
def _(p):
    def ln(x0, y0, x1, y1, w=0.05):
        board(p, min(x0, x1) - w, min(y0, y1) - w, max(x0, x1) + w, max(y0, y1) + w, 0.14, 0.17)
    ln(1.0, 1.6, 1.0, 5.0)
    ln(2.95, 1.6, 2.95, 3.4)
    ln(2.95, 4.1, 2.95, 5.0)
    ln(1.0, 1.6, 2.95, 1.6)
    ln(1.0, 5.0, 2.95, 5.0)
    ln(1.0, 3.2, 1.9, 3.2)
    ln(1.3, 1.95, 1.3, 2.9)
    ln(1.75, 1.95, 1.75, 2.9)
    ln(1.3, 1.95, 1.75, 1.95)
    ln(1.3, 2.9, 1.75, 2.9)


@piece("sign", "sigdeskGold")
def _(p):
    a, b, c = tilt(2.6, 3.6, 0.22), tilt(1.4, 4.7, 0.22), tilt(2.75, 4.6, 0.22)
    p.tube([a, b], 0.07, C, n=8)
    p.tube([b, c], 0.07, C, n=8)
    p.tube([c, a], 0.07, C, n=8)
    top = tilt(0.45, 6.9, 0.1)
    p.tube([(top[0], 6.9, top[2] - 0.1), (top[0], 6.9, 5.7)], 0.09, C, n=8)
    ball(p, top[0], 6.9, 5.7, 0.15)
    p.tube([(top[0], 6.9, 5.7), (1.25, 6.5, 6.15)], 0.08, C, n=8)
    p.tube([(1.25, 6.5, 6.15), (2.0, 6.1, 6.7)], 0.08, C, n=8)
    p.lathe(2.05, 6.1, [(0, 6.75), (0.2, 6.75), (0.62, 6.15), (0.55, 6.1), (0, 6.45)], C, n=20)


@piece("sign", "sigdeskGlow")
def _(p):
    ball(p, 2.05, 6.1, 6.25, 0.26)


# ---- the swatch wall: every colour of the hotel

@piece("sign", "sigwallWood")
def _(p):
    p.box(1.4, 0.4, 0.45, 1.75, 7.6, 6.6, C, bevel=0.08)
    for y in (0.4, 7.35):
        p.box(1.3, y, 0, 2.05, y + 0.25, 6.75, C, bevel=0.06)
        p.box(0.8, y, 0, 3.2, y + 0.25, 0.3, C, bevel=0.06)
    p.box(1.3, 0.4, 6.5, 2.05, 7.6, 6.75, C, bevel=0.06)
    p.box(1.7, 0.65, 1.2, 2.6, 7.35, 1.4, C, bevel=0.05)


SWATCH = {"Red": ((0, 0), (3, 2)), "Gold": ((1, 0), (4, 1)), "Green": ((2, 0), (0, 2), (3, 1)), "Blue": ((3, 0), (1, 2)), "Pink": ((4, 0), (2, 1)), "White": ((0, 1), (4, 2)), "Violet": ((1, 1), (2, 2))}
for _name, _cells in SWATCH.items():
    def _swatch(p, cells=_cells):
        for c, r in cells:
            y, z = 0.95 + c * 1.26, 5.05 - r * 1.35
            p.box(1.7, y, z, 1.92, y + 1.06, z + 1.1, C, bevel=0.07)
    piece("sign", "sigwall" + _name)(_swatch)


@piece("sign", "sigwallPot")
def _(p):
    for k, y in enumerate((1.3, 2.35, 5.2, 6.4)):
        p.lathe(2.2, y, [(0, 1.4), (0.3, 1.4), (0.34, 1.95), (0.38, 2.0), (0.28, 2.0), (0.26, 1.85), (0, 1.85)], C, n=18)


# ---- the golden key of the hotel

def hoop(p, x, y, z, big, small, n=26, m=10):
    """A round ring standing up, facing the front."""
    b = bmesh.new()
    rows = []
    for k in range(n):
        a = 2 * pi * k / n
        row = []
        for i in range(m):
            q = 2 * pi * i / m
            d = big + small * cos(q)
            row.append(b.verts.new((x + small * sin(q), y + d * sin(a), z + d * cos(a))))
        rows.append(row)
    for k in range(n):
        for i in range(m):
            u, v = rows[k], rows[(k + 1) % n]
            b.faces.new((u[i], u[(i + 1) % m], v[(i + 1) % m], v[i]))
    bmesh.ops.recalc_face_normals(b, faces=b.faces)
    p._take(b, C)


@piece("sign", "sigkeyStone")
def _(p):
    p.box(0.55, 0.55, 0, 3.45, 3.45, 0.5, C, bevel=0.12)
    p.box(0.85, 0.85, 0.45, 3.15, 3.15, 1.7, C, bevel=0.1)
    p.box(0.65, 0.65, 1.65, 3.35, 3.35, 1.95, C, bevel=0.1)


@piece("sign", "sigkeyVelvet")
def _(p):
    cushion(p, 0.8, 0.8, 1.9, 3.2, 3.2, 2.65)


@piece("sign", "sigkeyGold")
def _(p):
    p.tube([(2, 2, 2.45), (2, 2, 5.2)], 0.2, C, n=14)
    for z in (4.75, 5.1):
        p.lathe(2, 2, [(0, z - 0.14), (0.34, z - 0.14), (0.4, z), (0.34, z + 0.14), (0, z + 0.14)], C, n=18)
    p.box(1.85, 2.1, 2.75, 2.15, 3.0, 3.1, C, bevel=0.05)
    p.box(1.85, 2.1, 3.35, 2.15, 2.75, 3.7, C, bevel=0.05)
    for y, z in ((2, 6.75), (1.35, 5.8), (2.65, 5.8)):
        hoop(p, 2, y, z, 0.55, 0.19)
    for y in (0.9, 3.1):
        for x in (0.9, 3.1):
            ball(p, x, y, 2.1, 0.17)


@piece("sign", "sigkeyGem")
def _(p):
    p.puff(1.68, 1.68, 5.78, 2.32, 2.32, 6.42, C, e=1.0)
