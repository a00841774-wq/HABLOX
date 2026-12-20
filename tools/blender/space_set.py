# The Space Station furniture set: seven chunky pieces from a friendly future.
# Same rules as style_sets.py (plain-colour parts, 1 unit = 1 stud, a piece
# faces +X with its back at x = 0); the game paints the parts.
#
# How to use: exec it with HERE set to this folder and call run("space").

import os

import bmesh
import bpy
from mathutils import Matrix, Vector

HERE = globals().get("HERE") or os.path.dirname(os.path.abspath(__file__))
VENUE = {"__name__": "venue_sets", "HERE": HERE}
with open(os.path.join(HERE, "venue_sets.py")) as _f:
    exec(compile(_f.read(), "venue_sets.py", "exec"), VENUE)

C, piece, ball, cushion, slab, ring, run, words = (VENUE[k] for k in ("C", "piece", "ball", "cushion", "slab", "ring", "run", "words"))
pi, sin, cos = VENUE["pi"], VENUE["sin"], VENUE["cos"]


def along(x, y, z, direction):
    """Turns a lathe (which spins around up) to point in a direction."""
    q = Vector((0, 0, 1)).rotation_difference(Vector(direction).normalized())
    return Matrix.Translation((x, y, z)) @ q.to_matrix().to_4x4()


def spun(p, at, direction, profile, n=24):
    p.lathe(0, 0, profile, C, n=n, matrix=along(*at, direction))


# ------------------------------------------------------ Star Pod (a seat)

LEAN = (cos(0.3), 0.0, sin(0.3))
POD = (2.05, 2.0, 3.45)


def pod_at(h):
    return tuple(POD[i] + LEAN[i] * h for i in range(3))


@piece("space", "spacepodFoot")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0), (1.35, 0), (1.4, 0.1), (1.3, 0.25), (0.45, 0.45), (0.24, 0.7), (0.24, 1.6), (0, 1.6)], C, n=26)


@piece("space", "spacepodShell")
def _(p):
    R, t = 2.1, 0.16
    prof = [(0, -R)]
    for k in range(1, 12):  # outside, from the back to the rim
        a = -pi / 2 + (pi / 2 + 0.36) * k / 11
        prof.append((R * cos(a), R * sin(a)))
    for k in range(11, 0, -1):  # and back along the inside
        a = -pi / 2 + (pi / 2 + 0.36) * k / 11
        prof.append(((R - t) * cos(a), (R - t) * sin(a)))
    prof.append((0, -(R - t)))
    spun(p, POD, LEAN, prof, n=30)


@piece("space", "spacepodRim")
def _(p):
    a, R, r = 0.36, 2.03, 0.14
    prof = [(R * cos(a) + r * cos(2 * pi * k / 8), R * sin(a) + r * sin(2 * pi * k / 8)) for k in range(9)]
    spun(p, POD, LEAN, prof, n=30)


@piece("space", "spacepodCushion")
def _(p):
    cushion(p, 1.0, 0.75, 1.95, 3.35, 3.25, 2.85, soft=0.6)
    cushion(p, 0.72, 0.95, 2.6, 1.45, 3.05, 4.55, soft=0.75, rot=("Y", -14))


# --------------------------------------------------- Rocket Lamp (a light)

@piece("space", "spacerocketPad")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0), (1.15, 0), (1.2, 0.1), (1.2, 0.35), (1.1, 0.45), (0, 0.45)], C, n=26)
    for k in range(3):  # three little arms that hold it up
        a = 2 * pi * k / 3 + pi / 3
        p.tube([(2 + 0.85 * cos(a), 2 + 0.85 * sin(a), 0.4), (2 + 0.62 * cos(a), 2 + 0.62 * sin(a), 2.2)], 0.08, C, n=6)


@piece("space", "spacerocketFlame")
def _(p):
    for k in range(5):
        a = 2 * pi * k / 5
        ball(p, 2 + 0.42 * cos(a), 2 + 0.42 * sin(a), 0.78, 0.4, nu=12, nv=7)
    p.lathe(2.0, 2.0, [(0, 0.7), (0.36, 0.9), (0.46, 1.5), (0.34, 2.1), (0, 2.1)], C, n=16)


@piece("space", "spacerocketBody")
def _(p):
    p.lathe(2.0, 2.0, [(0, 2.1), (0.62, 2.1), (0.86, 2.7), (1.0, 3.6), (0.98, 4.7), (0.8, 5.7), (0, 5.7)], C, n=24)


@piece("space", "spacerocketRed")
def _(p):
    p.lathe(2.0, 2.0, [(0.8, 5.7), (0.84, 5.8), (0.6, 6.6), (0.28, 7.25), (0, 7.5)], C, n=24)
    p.lathe(2.0, 2.0, [(0.64, 2.0), (0.8, 2.0), (0.9, 2.45), (0.7, 2.5)], C, n=24)
    for k in range(3):  # fins
        a = 2 * pi * k / 3
        m = Matrix.Translation((2, 2, 0)) @ Matrix.Rotation(a, 4, "Z")
        pts = [(0.85, 3.5), (1.35, 2.9), (1.62, 2.1), (1.62, 1.35), (1.4, 1.35), (1.1, 1.9), (0.72, 2.2)]
        b = bmesh.new()
        f = [b.verts.new((x, 0.11, z)) for x, z in pts]
        g = [b.verts.new((x, -0.11, z)) for x, z in pts]
        b.faces.new(f)
        b.faces.new(g[::-1])
        for i in range(len(pts)):
            j = (i + 1) % len(pts)
            b.faces.new((f[j], f[i], g[i], g[j]))
        bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
        p._take(b, C, m)
        for face in list(p.bm.faces)[-(len(pts) + 2):]:
            face.smooth = False


@piece("space", "spacerocketFrame")
def _(p):
    for d, x in ((1, 2.96), (-1, 1.04)):
        spun(p, (x, 2.0, 4.35), (d, 0, 0.0), [(0.36, -0.05), (0.5, -0.05), (0.5, 0.12), (0.36, 0.12), (0.36, -0.05)], n=18)


@piece("space", "spacerocketWindow")
def _(p):
    for d, x in ((1, 2.96), (-1, 1.04)):
        spun(p, (x, 2.0, 4.35), (d, 0, 0.0), [(0, 0.07), (0.2, 0.06), (0.37, 0.0), (0.37, -0.1), (0, -0.1)], n=18)


# ------------------------------------------------------- Planet Table

TILT = (0.28, 0.2, 1.0)


@piece("space", "spacetableFoot")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0), (0.95, 0), (1.0, 0.08), (0.9, 0.2), (0.35, 0.4), (0, 0.45)], C, n=24)
    p.lathe(2.0, 2.0, [(0, 3.2), (0.3, 3.2), (0.62, 3.74), (0.62, 3.8), (0, 3.8)], C, n=20)


@piece("space", "spacetablePlanet")
def _(p):
    ball(p, 2.0, 2.0, 1.85, 1.45, nu=26, nv=16)


@piece("space", "spacetableBands")
def _(p):
    for lat, w in ((0.62, 0.1), (-0.5, 0.13)):
        prof = []
        for k in range(5):
            a = lat - w + 2 * w * k / 4
            prof.append((1.485 * cos(a), 1.485 * sin(a)))
        for k in range(4, -1, -1):
            a = lat - w + 2 * w * k / 4
            prof.append((1.4 * cos(a), 1.4 * sin(a)))
        prof.append(prof[0])
        spun(p, (2.0, 2.0, 1.85), TILT, prof, n=26)


@piece("space", "spacetableRing")
def _(p):
    spun(p, (2.0, 2.0, 1.85), TILT, [(1.6, -0.05), (1.95, -0.05), (1.95, 0.05), (1.6, 0.05), (1.6, -0.05)], n=34)


@piece("space", "spacetableTop")
def _(p):
    p.lathe(2.0, 2.0, [(0, 3.8), (1.7, 3.8), (1.8, 3.88), (1.8, 4.02), (1.7, 4.1), (0, 4.1)], C, n=34)


# --------------------------------------------------------- Orbit Rug

def flat_disc(p, x, y, r, z0, z1, n=30):
    p.lathe(x, y, [(0, z0), (r, z0), (r, z1), (0, z1)], C, n=n)


@piece("space", "spacerugBase")
def _(p):
    flat_disc(p, 4.0, 4.0, 3.75, 0.0, 0.12, 48)


@piece("space", "spacerugOrbits")
def _(p):
    for r in (1.55, 2.45, 3.3):
        p.lathe(4.0, 4.0, [(r - 0.05, 0.1), (r + 0.05, 0.1), (r + 0.05, 0.15), (r - 0.05, 0.15), (r - 0.05, 0.1)], C, n=48)
    for x, y in ((2.2, 1.7), (6.3, 2.6), (1.4, 4.7), (4.6, 6.75), (5.3, 5.0), (3.2, 3.0)):  # far stars
        flat_disc(p, x, y, 0.09, 0.1, 0.15, 8)


@piece("space", "spacerugSun")
def _(p):
    flat_disc(p, 4.0, 4.0, 0.8, 0.1, 0.18)


def on_orbit(r, deg):
    return 4 + r * cos(deg * pi / 180), 4 + r * sin(deg * pi / 180)


@piece("space", "spacerugWarm")
def _(p):
    flat_disc(p, *on_orbit(1.55, 30), 0.34, 0.1, 0.19, 18)
    x, y = on_orbit(3.3, 150)
    flat_disc(p, x, y, 0.42, 0.1, 0.19, 22)


@piece("space", "spacerugCool")
def _(p):
    flat_disc(p, *on_orbit(2.45, 250), 0.46, 0.1, 0.19, 20)
    flat_disc(p, *on_orbit(3.3, 330), 0.3, 0.1, 0.19, 16)


# ------------------------------------------------------- Robot Buddy

@piece("space", "spacebotBody")
def _(p):
    p.box(1.15, 0.95, 1.15, 2.85, 3.05, 3.15, C, bevel=0.38, seg=4)


@piece("space", "spacebotHead")
def _(p):
    p.box(1.1, 0.8, 3.5, 2.9, 3.2, 5.0, C, bevel=0.42, seg=4)


@piece("space", "spacebotDark")
def _(p):
    # the face plate, the neck, and the tracks it rolls on
    p.box(2.78, 1.08, 3.78, 2.98, 2.92, 4.72, C, bevel=0.12, seg=3)
    p.lathe(2.0, 2.0, [(0, 3.1), (0.45, 3.1), (0.45, 3.55), (0, 3.55)], C, n=16)
    for y0 in (0.75, 2.6):
        p.box(0.85, y0, 0.0, 3.15, y0 + 0.65, 1.1, C, bevel=0.45, seg=4)


@piece("space", "spacebotEyes")
def _(p):
    for y in (1.62, 2.38):
        p.puff(2.93, y - 0.17, 4.02, 3.04, y + 0.17, 4.5, C, e=0.8, nu=14, nv=8)
    pts = [(3.0, 2 + 0.2 * sin(a), 4.02 - 0.1 * cos(a)) for a in [(-70 + 20 * k) * pi / 180 for k in range(8)]]
    p.tube(pts, 0.035, C, n=6)


@piece("space", "spacebotOrange")
def _(p):
    for y0, y1 in ((0.58, 0.85), (3.15, 3.42)):  # ears
        p.box(1.65, y0, 3.95, 2.35, y1, 4.6, C, bevel=0.12, seg=3)
    p.tube([(2.0, 2.0, 4.95), (2.0, 2.0, 5.65)], 0.055, C, n=8)
    ball(p, 2.0, 2.0, 5.8, 0.2, nu=12, nv=8)
    for s in (-1, 1):  # arms, one waving
        y = 2 + s * 1.05
        hand = (2.2, 2 + s * 1.75, 3.35) if s > 0 else (2.75, 2 + s * 1.3, 1.95)
        p.tube([(2.0, y, 2.6), (2.1, 2 + s * 1.5, 2.45 if s > 0 else 2.3), hand], 0.13, C, n=8)
        ball(p, *hand, 0.25, nu=12, nv=8)


@piece("space", "spacebotPanel")
def _(p):
    p.box(2.8, 1.45, 1.65, 2.92, 2.55, 2.6, C, bevel=0.1)


@piece("space", "spacebotHeart")
def _(p):
    pts = []
    for k in range(24):
        t = 2 * pi * k / 24
        x = 16 * sin(t) ** 3
        z = 13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t)
        pts.append((2 + x * 0.022, 2.15 + z * 0.022))
    slab(p, pts, 2.88, 2.98)


# ---------------------------------------------------- Astronaut Suit

@piece("space", "spacesuitStand")
def _(p):
    p.box(0.7, 0.6, 0.0, 3.3, 3.4, 0.4, C, bevel=0.14, seg=3)


@piece("space", "spacesuitCloth")
def _(p):
    for s in (-1, 1):
        y = 2 + s * 0.48
        p.puff(1.55, y - 0.43, 0.8, 2.45, y + 0.43, 3.1, C, e=0.55)  # legs
        p.puff(1.5, 2 + s * 1.12 - 0.36, 2.75, 2.3, 2 + s * 1.12 + 0.36, 4.75, C, e=0.65, rot=("X", s * 10))  # arms
    p.puff(1.3, 1.0, 2.55, 2.6, 3.0, 5.0, C, e=0.5)
    ball(p, 1.95, 2.0, 5.75, 1.02, nu=24, nv=14)


@piece("space", "spacesuitOrange")
def _(p):
    for s in (-1, 1):
        y = 2 + s * 0.48
        p.box(1.45, y - 0.46, 0.38, 2.8, y + 0.46, 0.95, C, bevel=0.2, seg=3)  # boots
        ball(p, 1.95, 2 + s * 1.36, 2.62, 0.34, nu=14, nv=8)  # gloves
    p.lathe(1.95, 2.0, [(0.6, 4.78), (0.86, 4.78), (0.9, 4.9), (0.86, 5.02), (0.6, 5.02)], C, n=24)  # collar


@piece("space", "spacesuitPack")
def _(p):
    p.box(0.75, 1.15, 2.75, 1.45, 2.85, 4.9, C, bevel=0.2, seg=3)
    p.box(2.45, 1.5, 3.35, 2.75, 2.5, 4.1, C, bevel=0.08)
    for s in (-1, 1):
        ball(p, 1.95, 2 + s * 1.0, 5.75, 0.26, nu=12, nv=8)


@piece("space", "spacesuitVisor")
def _(p):
    p.puff(2.1, 1.22, 5.2, 3.06, 2.78, 6.3, C, e=0.75, nu=22, nv=12)


@piece("space", "spacesuitLights")
def _(p):
    for y in (1.72, 2.0, 2.28):
        ball(p, 2.76, y, 3.88, 0.09, nu=8, nv=6)
    p.box(2.72, 1.66, 3.46, 2.8, 2.34, 3.64, C, bevel=0.02)


# --------------------------------------------------------- Moon Flag

@piece("space", "spaceflagMoon")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0), (1.5, 0), (1.45, 0.35), (1.15, 0.8), (0.6, 1.08), (0, 1.15)], C, n=22)


@piece("space", "spaceflagCraters")
def _(p):
    for deg, r, z, s in ((20, 1.18, 0.74, 0.3), (140, 1.0, 0.88, 0.22), (255, 1.2, 0.72, 0.26)):
        a = deg * pi / 180
        at = (2 + r * cos(a), 2 + r * sin(a), z)
        spun(p, at, (0.62 * cos(a), 0.62 * sin(a), 1), [(0, 0.02), (s * 0.7, 0.04), (s, 0.1), (s * 1.1, 0.0), (0, -0.05)], n=14)


@piece("space", "spaceflagPole")
def _(p):
    p.tube([(2.0, 1.1, 0.8), (2.0, 1.1, 5.6)], 0.07, C, n=8)
    p.tube([(2.0, 1.1, 5.3), (2.0, 3.35, 5.3)], 0.05, C, n=8)
    ball(p, 2.0, 1.1, 5.68, 0.15, nu=12, nv=8)


@piece("space", "spaceflagCloth")
def _(p):
    b = bmesh.new()
    n = 12
    rows = []
    for k in range(n + 1):
        t = k / n
        x, y = 2.0 + 0.13 * sin(t * 2 * pi), 1.17 + 2.15 * t
        rows.append([b.verts.new((x + dx, y, z)) for dx, z in ((0.04, 5.28), (0.04, 3.75), (-0.04, 3.75), (-0.04, 5.28))])
    for r0, r1 in zip(rows, rows[1:]):
        for i in range(4):
            j = (i + 1) % 4
            b.faces.new((r0[i], r0[j], r1[j], r1[i]))
    b.faces.new(rows[0][::-1])
    b.faces.new(rows[-1])
    bmesh.ops.recalc_face_normals(b, faces=b.faces[:])
    p._take(b, C)


@piece("space", "spaceflagStar")
def _(p):
    pts = []
    for k in range(10):
        r = 0.5 if k % 2 == 0 else 0.22
        a = pi / 2 + k * pi / 5
        pts.append((2.25 + r * cos(a), 4.52 + r * sin(a)))
    slab(p, pts, 1.88, 2.12)
