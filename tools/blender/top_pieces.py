# HABLOX top pieces: the Legendary, Exotic and Mythic furniture (harp,
# telescope, crystal lamp, aquarium, crystal tree, sky balloon, galaxy orb).
#
# Every piece is cut into parts of one plain colour each ("harpGold",
# "harpStrings", ...). The game paints the parts, makes some glow, twinkle or
# float (the list is in shared/Furniture, under `kit`).
#
# How to use: in Blender's Scripting tab, open this file and press Run.
# It makes its own scene called "HABLOX_Top" and never touches others.
#
# 1 unit = 1 stud, a tile is 4 studs, a piece faces +X, and (x, y) are studs
# from the corner of its first tile (y as in the game).

import json
import math
import os

import bmesh
import bpy
from mathutils import Matrix, Vector

HERE = globals().get("HERE") or os.path.dirname(os.path.abspath(__file__))
SET1 = {"__name__": "city_assets", "HERE": HERE}
with open(os.path.join(HERE, "city_assets.py")) as _f:
    exec(compile(_f.read(), "city_assets.py", "exec"), SET1)

SCENE = "HABLOX_Top"
OUT = os.path.expanduser("~/Desktop/HABLOX-assets/top")
COSY, C, WHITE, Piece = SET1["COSY"], SET1["C"], SET1["WHITE"], SET1["Piece"]
pi, sin, cos = math.pi, math.sin, math.cos

PIECES = []


def piece(name):
    def wrap(fn):
        PIECES.append((name, fn))
        return fn
    return wrap


# ------------------------------------------------------------------ helpers

def ball(p, x, y, z, r, squash=1.0, nu=16, nv=10):
    p.puff(x - r, y - r, z - r * squash, x + r, y + r, z + r * squash, C, e=1.0, nu=nu, nv=nv)


def crystal(p, x, y, z, length, r, tilt=0.0, yaw=0.0, n=6, tip=0.3):
    """A six-sided crystal growing from (x, y, z), leaning `tilt` degrees
    away from upright towards `yaw` (degrees round the upright axis)."""
    prof = [(0, 0), (r, length * tip * 0.6), (r * 0.92, length * (1 - tip)), (0, length)]
    m = Matrix.Translation((0, 0, z)) @ Matrix.Rotation(math.radians(yaw), 4, "Z") @ Matrix.Rotation(math.radians(tilt), 4, "Y")
    b = bmesh.new()
    rings = []
    for rr, zz in prof:
        if rr < 1e-4:
            rings.append([b.verts.new((0, 0, zz))])
        else:
            rings.append([b.verts.new((rr * cos(2 * pi * j / n), rr * sin(2 * pi * j / n), zz)) for j in range(n)])
    for a, c in zip(rings, rings[1:]):
        for j in range(n):
            k = (j + 1) % n
            vs = []
            for v in (a[j % len(a)], a[k % len(a)], c[k % len(c)], c[j % len(c)]):
                if v not in vs:
                    vs.append(v)
            b.faces.new(vs)
    p._take(b, C, Matrix.Translation((x, y, 0)) @ m)
    # crystals keep their flat sides
    for f in list(p.bm.faces)[-(n * 3):]:
        f.smooth = False


def star(p, x, y, z, r):
    """A six-pointed spark."""
    for tip in ((0, 0, r), (r, 0, 0), (0, r, 0)):
        tip = Vector(tip)
        up = tip.normalized()
        side = up.cross(Vector((0, 0, 1)) if abs(up.z) < 0.9 else Vector((1, 0, 0))).normalized()
        other = up.cross(side)
        b = bmesh.new()
        top, bottom = b.verts.new(tip), b.verts.new(-tip)
        ring = [b.verts.new((side * cos(pi / 4 + pi * j / 2) + other * sin(pi / 4 + pi * j / 2)) * r * 0.2) for j in range(4)]
        for j in range(4):
            k = (j + 1) % 4
            b.faces.new((ring[j], ring[k], top))
            b.faces.new((ring[k], ring[j], bottom))
        p._take(b, C, Matrix.Translation((x, y, z)))
        for f in list(p.bm.faces)[-8:]:
            f.smooth = False


def arc(a, b, bend, n=8):
    """Points from a to b along a curve that bulges by the vector `bend`."""
    a, b, bend = Vector(a), Vector(b), Vector(bend)
    return [tuple(a.lerp(b, t) + bend * (4 * t * (1 - t))) for t in [i / n for i in range(n + 1)]]


# --------------------------------------------------------------- golden harp
# The harp stands across the tile: its frame runs along y, so the strings
# show to the game's camera.

HARP_BACK = [(2.0, 2.75, 0.8), (2.0, 2.1, 3.2), (2.0, 1.45, 5.6), (2.0, 0.8, 8.0)]  # the sound box leans back from the pillar's foot


def harp_neck():
    return [(2.0, 0.8, 8.0), (2.0, 1.25, 8.8), (2.0, 1.85, 8.65), (2.0, 2.4, 8.3), (2.0, 2.85, 8.65), (2.0, 3.2, 9.35)]


def along(pts, y):
    """Height of a line of points (all at x = 2) where it passes y."""
    pts = sorted(pts, key=lambda q: q[1])
    for a, b in zip(pts, pts[1:]):
        if a[1] <= y <= b[1]:
            return a[2] + (b[2] - a[2]) * (y - a[1]) / (b[1] - a[1])
    return pts[-1][2]


@piece("harpGold")
def _(p):
    p.box(1.25, 0.5, 0, 2.75, 3.6, 0.5, C, bevel=0.16, seg=3)
    p.box(1.45, 0.7, 0.5, 2.55, 3.45, 0.78, C, bevel=0.1)
    # the pillar, with a turned foot and a crown
    p.lathe(2.0, 3.2, [(0, 0.75), (0.36, 0.75), (0.4, 1.0), (0.24, 1.3), (0.2, 1.6), (0.2, 8.9), (0.3, 9.1), (0.38, 9.35), (0.3, 9.6), (0.16, 9.75), (0, 9.75)], C, n=14)
    # the sound box: a fat leaning bar, thicker at the foot
    for (a, b, r) in ((HARP_BACK[0], HARP_BACK[1], 0.44), (HARP_BACK[1], HARP_BACK[2], 0.37), (HARP_BACK[2], HARP_BACK[3], 0.3)):
        p.tube([a, b], r, C, n=10)
    for q, r in ((HARP_BACK[0], 0.46), (HARP_BACK[1], 0.4), (HARP_BACK[2], 0.33)):
        ball(p, q[0], q[1], q[2], r, nu=10, nv=6)
    # the neck: a swan curve from the sound box to the pillar
    p.tube(harp_neck(), 0.22, C, n=10)
    ball(p, 2.0, 0.8, 8.0, 0.4, nu=12, nv=8)
    ball(p, 2.0, 3.2, 9.35, 0.34, nu=12, nv=8)


@piece("harpStrings")
def _(p):
    for i in range(9):
        y = 1.0 + i * 0.215
        p.tube([(2.0, y, along(HARP_BACK, y)), (2.0, y, along(harp_neck(), y))], 0.028, C, n=5)


@piece("harpGem")
def _(p):
    crystal(p, 2.0, 3.2, 9.7, 1.0, 0.27, n=6, tip=0.4)


# -------------------------------------------------------- stargazer telescope

TELE_AT = Vector((1.9, 2.0, 6.3))
TELE_TILT = Matrix.Rotation(math.radians(35), 4, "Y")  # leaning towards +X


def tele(profile):
    return dict(profile=profile, matrix=Matrix.Translation((0, 0, TELE_AT.z)) @ TELE_TILT)


@piece("teleDark")
def _(p):
    # three legs with rubber feet, and the head they meet in
    for k in range(3):
        a = 2 * pi * k / 3 + pi
        foot = (TELE_AT.x + 1.55 * cos(a), 2.0 + 1.55 * sin(a), 0.12)
        p.tube([(TELE_AT.x + 0.18 * cos(a), 2.0 + 0.18 * sin(a), 5.2), foot], 0.1, C, n=8)
        ball(p, foot[0], foot[1], 0.14, 0.2, squash=0.7, nu=10, nv=6)
    p.lathe(TELE_AT.x, 2.0, [(0, 4.9), (0.34, 4.9), (0.4, 5.2), (0.3, 5.5), (0.16, 5.6), (0.16, 6.0), (0, 6.0)], C, n=12)
    # the fork that holds the tube
    for side in (-1, 1):
        p.box(TELE_AT.x - 0.16, 2.0 + side * 0.66 - 0.07, 5.6, TELE_AT.x + 0.16, 2.0 + side * 0.66 + 0.07, 6.6, C, bevel=0.05)
    p.box(TELE_AT.x - 0.16, 2.0 - 0.73, 5.55, TELE_AT.x + 0.16, 2.0 + 0.73, 5.75, C, bevel=0.05)


@piece("teleTube")
def _(p):
    q = tele([(0, -2.3), (0.2, -2.3), (0.2, -1.55), (0.36, -1.5), (0.4, 0.2), (0.52, 0.25), (0.56, 2.55), (0, 2.55)])
    p.lathe(TELE_AT.x, 2.0, q["profile"], C, n=18, matrix=q["matrix"])


@piece("teleGold")
def _(p):
    for z0, z1, r in ((-2.42, -2.2, 0.27), (-1.62, -1.38, 0.43), (0.08, 0.36, 0.6), (2.3, 2.75, 0.64)):
        q = tele([(r - 0.12, z0), (r, z0), (r, z1), (r - 0.12, z1), (r - 0.12, z0)])
        p.lathe(TELE_AT.x, 2.0, q["profile"], C, n=18, matrix=q["matrix"])
    for side in (-1, 1):  # the knobs on the fork
        p.lathe(TELE_AT.x, 2.0 + side * 0.66, [(0, -0.1), (0.2, -0.1), (0.2, 0.1), (0, 0.1)], C, n=10,
                matrix=Matrix.Translation((0, 0, TELE_AT.z)) @ Matrix.Rotation(math.radians(90), 4, "X"))


@piece("teleLens")
def _(p):
    q = tele([(0, 2.6), (0.5, 2.6), (0.5, 2.68), (0, 2.72)])
    p.lathe(TELE_AT.x, 2.0, q["profile"], C, n=18, matrix=q["matrix"])


@piece("teleStar")
def _(p):
    star(p, 3.55, 2.0, 10.3, 0.55)


# --------------------------------------------------------------- crystal lamp

LAMP_ARMS = 6


@piece("clampGold")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0), (0.95, 0), (1.0, 0.18), (0.7, 0.4), (0.3, 0.55), (0.14, 0.9), (0.12, 4.0), (0.2, 4.15), (0.2, 4.35), (0.12, 4.5),
                       (0.12, 8.6), (0.28, 8.8), (0.34, 9.05), (0.16, 9.3), (0.12, 9.9), (0.22, 10.1), (0, 10.3)], C, n=16)
    for k in range(LAMP_ARMS):  # arms that sweep out and curl up
        a = 2 * pi * k / LAMP_ARMS
        d = Vector((cos(a), sin(a), 0))
        o = Vector((2.0, 2.0, 0))
        pts = [o + d * 0.15 + Vector((0, 0, 8.9)), o + d * 0.7 + Vector((0, 0, 8.55)), o + d * 1.15 + Vector((0, 0, 8.7)), o + d * 1.3 + Vector((0, 0, 9.1))]
        p.tube([tuple(q) for q in pts], 0.06, C, n=6)
        tip = o + d * 1.3
        p.lathe(tip.x, tip.y, [(0, 9.05), (0.17, 9.1), (0.2, 9.22), (0, 9.22)], C, n=8)


@piece("clampGlow")
def _(p):
    for k in range(LAMP_ARMS):  # a candle flame on every arm
        a = 2 * pi * k / LAMP_ARMS
        x, y = 2.0 + 1.3 * cos(a), 2.0 + 1.3 * sin(a)
        p.lathe(x, y, [(0, 9.22), (0.1, 9.3), (0.12, 9.5), (0.06, 9.75), (0, 9.95)], C, n=8)
    ball(p, 2.0, 2.0, 10.45, 0.3, nu=12, nv=8)


def lamp_drops(p, odd):
    for k in range(LAMP_ARMS):
        if k % 2 != odd:
            continue
        a = 2 * pi * k / LAMP_ARMS
        x, y = 2.0 + 1.3 * cos(a), 2.0 + 1.3 * sin(a)
        crystal(p, x, y, 7.2 if odd else 6.6, 1.75 if odd else 2.35, 0.2, n=6, tip=0.35)
        # and a small one half way along the arm
        x2, y2 = 2.0 + 0.72 * cos(a), 2.0 + 0.72 * sin(a)
        crystal(p, x2, y2, 7.55, 0.9, 0.12, n=6, tip=0.4)


@piece("clampCrystalA")
def _(p):
    lamp_drops(p, 0)


@piece("clampCrystalB")
def _(p):
    lamp_drops(p, 1)


# ------------------------------------------------------------- grand aquarium
# Two tiles long: x 0..4, y 0..8.

@piece("aquaBase")
def _(p):
    p.box(0.55, 0.2, 0, 3.45, 7.8, 2.3, C, bevel=0.12)
    p.box(0.45, 0.1, 0, 3.55, 7.9, 0.35, C, bevel=0.1)
    for y0 in (0.55, 4.15):  # two cupboard doors on the front
        p.box(3.4, y0, 0.6, 3.52, y0 + 3.3, 2.05, C, bevel=0.05)
    p.box(0.5, 0.15, 7.25, 3.5, 7.85, 7.85, C, bevel=0.12)  # the lid


@piece("aquaTrim")
def _(p):
    p.box(0.42, 0.07, 2.3, 3.58, 7.93, 2.6, C, bevel=0.07)
    p.box(0.46, 0.11, 7.1, 3.54, 7.89, 7.28, C, bevel=0.05)
    for y0 in (0.55, 4.15):
        ball(p, 3.56, y0 + (2.95 if y0 < 1 else 0.35), 1.35, 0.11, nu=8, nv=6)
    for x, y in ((0.52, 0.17), (3.48, 0.17), (0.52, 7.83), (3.48, 7.83)):  # corner posts
        p.box(x - 0.07, y - 0.07, 2.6, x + 0.07, y + 0.07, 7.1, C, bevel=0.03)


@piece("aquaSand")
def _(p):
    p.box(0.66, 0.31, 2.6, 3.34, 7.69, 2.95, C, bevel=0.04)
    for x, y, r in ((1.4, 1.5, 0.55), (2.5, 5.9, 0.7), (1.6, 4.3, 0.4)):  # dunes
        p.puff(x - r, y - r * 1.4, 2.8, x + r, y + r * 1.4, 3.2, C, e=1.0, nu=12, nv=6)


@piece("aquaRock")
def _(p):
    for x, y, z, r, s in ((1.3, 1.2, 3.1, 0.42, 0.8), (1.75, 1.55, 3.05, 0.3, 0.7), (2.6, 6.3, 3.2, 0.5, 0.9), (2.2, 6.75, 3.05, 0.3, 0.75)):
        p.puff(x - r, y - r * 1.2, z - r * s, x + r, y + r * 1.2, z + r * s, C, e=0.75, nu=8, nv=5)
    # an arch the fish can swim through
    p.tube(arc((1.9, 3.3, 2.9), (1.9, 4.9, 2.9), (0, 0, 1.25), n=8), 0.2, C, n=7)


@piece("aquaPlant")
def _(p):
    for x, y, h, lean in ((1.0, 2.4, 2.9, 0.25), (1.2, 2.65, 2.1, -0.2), (2.9, 5.3, 3.3, -0.25), (2.7, 5.0, 2.3, 0.2), (2.9, 1.0, 1.9, 0.15), (1.0, 7.0, 2.5, -0.15)):
        pts = [(x, y + lean * sin(t * 4.5) * (0.4 + t), 2.9 + h * t) for t in [i / 6 for i in range(7)]]
        p.tube(pts, 0.085, C, n=5)


@piece("aquaGlass")
def _(p):
    p.box(0.6, 0.25, 2.6, 3.4, 7.75, 7.1, C, bevel=0.04, seg=1)


def fish(p, x, y, z, long, yaw=0.0):
    """A plump fish swimming along y (turned by yaw degrees)."""
    m = Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(yaw), 4, "Z")
    b = bmesh.new()

    def add(verts, faces):
        vs = [b.verts.new(v) for v in verts]
        for f in faces:
            b.faces.new([vs[i] for i in f])

    # body: a squashed ball, pointed at the tail
    nu, nv = 10, 8
    rings = []
    for i in range(1, nv):
        t = i / nv
        yy = (t - 0.5) * long
        r = sin(pi * t) ** 0.7
        rings.append([b.verts.new((0.17 * long * r * cos(2 * pi * j / nu), yy, 0.3 * long * r * sin(2 * pi * j / nu))) for j in range(nu)])
    for r0, r1 in zip(rings, rings[1:]):
        for j in range(nu):
            k = (j + 1) % nu
            b.faces.new((r0[j], r0[k], r1[k], r1[j]))
    nose, tail = b.verts.new((0, -0.5 * long, 0)), b.verts.new((0, 0.5 * long, 0))
    for j in range(nu):
        k = (j + 1) % nu
        b.faces.new((nose, rings[0][k], rings[0][j]))
        b.faces.new((tail, rings[-1][j], rings[-1][k]))
    # tail fin and back fin: thin wedges
    t0, w = 0.42 * long, 0.035 * long
    add([(-w, t0, 0), (w, t0, 0), (-w, t0 + 0.4 * long, 0.33 * long), (w, t0 + 0.4 * long, 0.33 * long), (-w, t0 + 0.28 * long, 0), (w, t0 + 0.28 * long, 0),
         (-w, t0 + 0.4 * long, -0.33 * long), (w, t0 + 0.4 * long, -0.33 * long)],
        [(0, 1, 3, 2), (2, 3, 5, 4), (4, 5, 7, 6), (6, 7, 1, 0), (0, 2, 4, 6), (1, 7, 5, 3)])
    add([(-w, -0.1 * long, 0.24 * long), (w, -0.1 * long, 0.24 * long), (-w, 0.2 * long, 0.22 * long), (w, 0.2 * long, 0.22 * long), (-w, 0.16 * long, 0.42 * long), (w, 0.16 * long, 0.42 * long)],
        [(0, 1, 5, 4), (4, 5, 3, 2), (0, 4, 2), (1, 3, 5), (0, 2, 3, 1)])
    p._take(b, C, m)


@piece("aquaFishA")
def _(p):
    fish(p, 1.7, 1.9, 4.5, 1.15, yaw=8)


@piece("aquaFishB")
def _(p):
    fish(p, 2.3, 4.1, 5.7, 1.0, yaw=172)


@piece("aquaFishC")
def _(p):
    fish(p, 1.5, 6.1, 4.1, 0.9, yaw=-10)
    fish(p, 2.2, 6.6, 4.6, 0.6, yaw=-4)


@piece("aquaFishD")
def _(p):
    fish(p, 2.5, 2.9, 6.3, 0.7, yaw=185)
    fish(p, 1.4, 3.6, 3.7, 0.55, yaw=14)


# ---------------------------------------------------------------- crystal tree

def tree_branches():
    """(start, end, bend) of every branch; crystals grow on the ends."""
    out = []
    for k in range(5):
        a = 2 * pi * k / 5 + 0.3
        out.append(((2.0, 2.0, 4.2 + 0.35 * (k % 2)), (2.0 + 1.25 * cos(a), 2.0 + 1.25 * sin(a), 6.2 + 0.5 * (k % 2)), (0, 0, -0.45)))
    for k in range(4):
        a = 2 * pi * k / 4 + 1.0
        out.append(((2.0, 2.0, 6.6), (2.0 + 0.85 * cos(a), 2.0 + 0.85 * sin(a), 8.6 + 0.3 * (k % 2)), (0, 0, -0.3)))
    return out


@piece("ctreeBase")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0), (1.0, 0), (1.05, 0.25), (0.92, 0.45), (0.8, 0.5), (0.8, 0.72), (0.55, 0.9), (0, 0.95)], C, n=18)


@piece("ctreeTrunk")
def _(p):
    # a trunk that twists as it climbs, with roots gripping the base
    pts = [(2.0 + 0.14 * sin(t * 5.0), 2.0 + 0.14 * cos(t * 5.0) - 0.14, 0.85 + 7.0 * t) for t in [i / 10 for i in range(11)]]
    for i in range(10):
        p.tube(pts[i:i + 2], 0.34 - 0.2 * (i / 10), C, n=8)
        ball(p, *pts[i + 1], 0.33 - 0.2 * ((i + 1) / 10), nu=8, nv=6)
    for k in range(5):
        a = 2 * pi * k / 5
        p.tube([(2.0, 2.0, 1.5), (2.0 + 0.45 * cos(a), 2.0 + 0.45 * sin(a), 1.0), (2.0 + 0.72 * cos(a), 2.0 + 0.72 * sin(a), 0.72)], 0.13, C, n=6)
    for a, b, bend in tree_branches():
        p.tube(arc(a, b, bend, n=6), 0.1, C, n=6)


def tree_crystals(p, which):
    for i, (a, b, bend) in enumerate(tree_branches()):
        if i % 4 != which:
            continue
        d = Vector(b) - Vector(a)
        yaw = math.degrees(math.atan2(d.y, d.x))
        big = i < 5
        crystal(p, b[0], b[1], b[2] - 0.15, 2.0 if big else 1.5, 0.3 if big else 0.22, tilt=24 if big else 14, yaw=yaw)
        crystal(p, b[0], b[1], b[2] - 0.1, 1.0, 0.16, tilt=62, yaw=yaw + 55)
        crystal(p, b[0], b[1], b[2] - 0.1, 0.85, 0.14, tilt=58, yaw=yaw - 70)
    if which == 0:  # the crown
        crystal(p, 2.0, 1.9, 7.7, 2.9, 0.36)
    if which == 1:
        crystal(p, 2.0, 1.9, 7.8, 1.5, 0.2, tilt=34, yaw=40)
        crystal(p, 2.0, 1.9, 7.8, 1.4, 0.2, tilt=36, yaw=200)


for _i, _n in enumerate("ABCD"):
    piece("ctreeCrystal" + _n)(lambda p, _i=_i: tree_crystals(p, _i))


# ------------------------------------------------------------------ sky balloon

BALLOON = [(0.42, 8.15), (0.62, 8.5), (1.05, 9.3), (1.5, 10.3), (1.74, 11.3), (1.78, 12.0), (1.64, 12.8), (1.3, 13.45), (0.8, 13.85), (0.3, 14.0), (0, 14.02)]
GORES = 12


def gores(p, odd, swell=1.0):
    """Every second slice of the balloon, each one puffed out like cloth."""
    b = bmesh.new()
    steps = 4
    for g in range(GORES):
        if g % 2 != odd:
            continue
        cols = []
        for s in range(steps + 1):
            a = 2 * pi * (g + s / steps) / GORES
            puff = 1.0 + 0.045 * sin(pi * s / steps)  # the cloth bulges between the ropes
            cols.append([b.verts.new((r * swell * puff * cos(a), r * swell * puff * sin(a), z)) for r, z in BALLOON[:-1]])
        top = b.verts.new((0, 0, BALLOON[-1][1]))
        for c0, c1 in zip(cols, cols[1:]):
            for i in range(len(c0) - 1):
                b.faces.new((c0[i], c1[i], c1[i + 1], c0[i + 1]))
            b.faces.new((c0[-1], c1[-1], top))
    p._take(b, C, Matrix.Translation((2.0, 2.0, 0)))


@piece("balloonBase")
def _(p):
    # a sandbag weight with a ring on top
    p.puff(1.35, 1.35, 0, 2.65, 2.65, 0.95, C, e=0.8, nu=14, nv=8)
    p.lathe(2.0, 2.0, [(0.1, 0.9), (0.22, 0.95), (0.22, 1.1), (0.1, 1.15), (0.1, 0.9)], C, n=10)


@piece("balloonRope")
def _(p):
    p.tube([(2.0, 2.0, 1.0), (2.06, 2.0, 2.4), (1.95, 2.0, 3.8), (2.0, 2.0, 5.1)], 0.045, C, n=6)
    p.lathe(2.0, 2.0, [(0.3, 0.5), (0.68, 0.52), (0.68, 0.62), (0.3, 0.64), (0.3, 0.5)], C, n=14)  # the tie round the bag


@piece("balloonBasket")
def _(p):
    p.box(1.42, 1.42, 5.1, 2.58, 2.58, 6.45, C, bevel=0.14, seg=3)
    for z in (5.4, 5.75, 6.1):  # woven bands
        p.box(1.38, 1.38, z, 2.62, 2.62, z + 0.14, C, bevel=0.05)


@piece("balloonLines")
def _(p):
    for sx, sy in ((-1, -1), (-1, 1), (1, -1), (1, 1)):
        p.tube([(2.0 + sx * 0.52, 2.0 + sy * 0.52, 6.5), (2.0 + sx * 0.36, 2.0 + sy * 0.36, 8.35)], 0.035, C, n=5)


@piece("balloonGold")
def _(p):
    p.box(1.36, 1.36, 6.42, 2.64, 2.64, 6.62, C, bevel=0.06)  # the basket's rim
    p.lathe(2.0, 2.0, [(0.36, 8.05), (0.5, 8.1), (0.52, 8.3), (0.4, 8.36), (0.36, 8.05)], C, n=14)  # the mouth of the balloon
    p.lathe(2.0, 2.0, [(0, 13.95), (0.26, 13.98), (0.32, 14.12), (0.16, 14.3), (0.1, 14.55), (0, 14.7)], C, n=12)  # the cap
    band = [(r * 1.07, z) for r, z in BALLOON if 10.9 <= z <= 12.2]  # a belt round the widest part
    p.lathe(2.0, 2.0, [(band[0][0] - 0.05, band[0][1])] + band + [(band[-1][0] - 0.05, band[-1][1])], C, n=36)
    p.box(1.86, 1.86, 6.62, 2.14, 2.14, 7.0, C, bevel=0.05)  # the burner


@piece("balloonFlame")
def _(p):
    p.lathe(2.0, 2.0, [(0, 6.95), (0.13, 7.1), (0.17, 7.4), (0.08, 7.85), (0, 8.15)], C, n=8)


@piece("balloonClothA")
def _(p):
    gores(p, 0)


@piece("balloonClothB")
def _(p):
    gores(p, 1)


# ------------------------------------------------------------------ galaxy orb

ORB = Vector((2.0, 2.0, 6.3))


@piece("orbStand")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0), (1.05, 0), (1.1, 0.22), (0.95, 0.5), (0.62, 0.72), (0.5, 1.2), (0.44, 2.2), (0.5, 2.75), (0.7, 3.0), (0.76, 3.2), (0, 3.2)], C, n=20)


@piece("orbGold")
def _(p):
    p.lathe(2.0, 2.0, [(0, 3.2), (0.82, 3.2), (0.9, 3.3), (0.9, 3.42), (0.6, 3.5), (0.34, 3.62), (0, 3.6)], C, n=20)
    p.lathe(2.0, 2.0, [(0.5, 1.2), (0.58, 1.24), (0.58, 1.36), (0.5, 1.4), (0.5, 1.2)], C, n=16)
    # three claws reaching up towards the orb
    for k in range(3):
        a = 2 * pi * k / 3 + 0.5
        d = Vector((cos(a), sin(a), 0))
        o = Vector((2.0, 2.0, 0))
        p.tube([tuple(o + d * 0.7 + Vector((0, 0, 3.4))), tuple(o + d * 1.15 + Vector((0, 0, 3.9))), tuple(o + d * 1.2 + Vector((0, 0, 4.5))), tuple(o + d * 1.0 + Vector((0, 0, 4.95)))], 0.07, C, n=6)


@piece("orbCore")
def _(p):
    ball(p, ORB.x, ORB.y, ORB.z, 1.12, nu=24, nv=14)


def spiral(p, turn, lift):
    """One arm of the galaxy: a ribbon that winds out from the orb."""
    b = bmesh.new()
    top, bot, n = [], [], 26
    for i in range(n + 1):
        t = i / n
        a = turn + t * 2.6 * pi / 1.6
        r = 1.18 + 0.75 * t
        w = 0.24 * sin(pi * min(1.0, t * 1.15 + 0.08)) ** 0.7 + 0.02
        z = lift * (1 - t) * 0.5
        top.append((b.verts.new(((r - w) * cos(a), (r - w) * sin(a), z + 0.035)), b.verts.new(((r + w) * cos(a), (r + w) * sin(a), z + 0.035))))
        bot.append((b.verts.new(((r - w) * cos(a), (r - w) * sin(a), z - 0.035)), b.verts.new(((r + w) * cos(a), (r + w) * sin(a), z - 0.035))))
    for i in range(n):
        b.faces.new((top[i][0], top[i][1], top[i + 1][1], top[i + 1][0]))
        b.faces.new((bot[i][0], bot[i + 1][0], bot[i + 1][1], bot[i][1]))
        b.faces.new((top[i][0], top[i + 1][0], bot[i + 1][0], bot[i][0]))
        b.faces.new((top[i][1], bot[i][1], bot[i + 1][1], top[i + 1][1]))
    b.faces.new((top[0][0], bot[0][0], bot[0][1], top[0][1]))
    b.faces.new((top[n][0], top[n][1], bot[n][1], bot[n][0]))
    p._take(b, C, Matrix.Translation(ORB) @ Matrix.Rotation(math.radians(18), 4, "Y") @ Matrix.Rotation(math.radians(-10), 4, "X"))


@piece("orbArmA")
def _(p):
    spiral(p, 0.0, 0.5)


@piece("orbArmB")
def _(p):
    spiral(p, pi, -0.5)


@piece("orbStars")
def _(p):
    for x, y, z, r in ((0.6, 3.2, 7.9, 0.3), (3.4, 0.9, 5.3, 0.24), (3.1, 3.3, 8.6, 0.2), (0.8, 0.9, 6.9, 0.17), (2.2, 0.5, 8.3, 0.22), (3.5, 2.4, 7.3, 0.15)):
        star(p, x, y, z, r)


# ------------------------------------------------------------------- build

def build():
    scene = bpy.data.scenes.get(SCENE) or bpy.data.scenes.new(SCENE)
    for ob in list(scene.collection.objects):
        if ob.type == "MESH":
            me = ob.data
            bpy.data.objects.remove(ob)
            if me.users == 0:
                bpy.data.meshes.remove(me)
    obs = []
    for name, fn in PIECES:
        p = Piece(name, 64, plain_color=WHITE)
        fn(p)
        obs.append(p.finish(scene, (0, 0, 0)))
    return scene, obs


def run():
    os.makedirs(OUT, exist_ok=True)
    scene, obs = build()
    old = bpy.context.window.scene
    bpy.context.window.scene = scene
    COSY["shade_and_unwrap"](scene, obs)
    for ob in obs:
        COSY["final_material"](ob)
    COSY["OUT"] = OUT
    COSY["export"](scene, obs, "hablox_top_set1.fbx")
    bpy.context.window.scene = old
    with open(os.path.join(OUT, "top_set1.json"), "w") as f:
        json.dump(SET1["data"](obs), f)
    return obs


if __name__ == "__main__":
    run()
