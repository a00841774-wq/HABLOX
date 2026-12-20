# Room pets: a kitten, a puppy and a bunny, in parts that the game moves
# (client/Pets). Every part is drawn around the joint it turns on, looking
# along +X, and the game paints it: one mesh, many coats.
#
# How to use: exec it with HERE set to this folder and call run("pets").

import os

HERE = globals().get("HERE") or os.path.dirname(os.path.abspath(__file__))
SETS = {"__name__": "more_sets", "HERE": HERE}
with open(os.path.join(HERE, "more_sets.py")) as _f:
    exec(compile(_f.read(), "more_sets.py", "exec"), SETS)
C, piece, spun, run = (SETS[k] for k in ("C", "piece", "spun", "run"))


def torus(p, at, direction, r, thick):
    from math import cos, sin, pi
    prof = [(r + thick * cos(a), thick * sin(a)) for a in (2 * pi * k / 10 for k in range(11))]
    spun(p, at, direction, prof, n=28)


# ------------------------------------------------- shared by all three

@piece("pets", "petLegFur")
def _(p):
    p.puff(-0.25, -0.24, -0.78, 0.25, 0.24, 0.2, C, e=0.65)


@piece("pets", "petLegPaw")
def _(p):
    p.puff(-0.27, -0.28, -0.92, 0.42, 0.28, -0.56, C, e=0.65)


@piece("pets", "petCollar")
def _(p):
    torus(p, (0.82, 0, 0.36), (0.8, 0, 0.62), 0.63, 0.11)


@piece("pets", "petTag")
def _(p):
    p.puff(1.2, -0.17, -0.42, 1.36, 0.17, -0.08, C, e=0.9)


@piece("pets", "petEyes")
def _(p):
    for s in (1, -1):
        y = 0.47 * s
        p.puff(0.76, y - 0.16, 0.5, 1.02, y + 0.16, 0.96, C, e=0.95)


@piece("pets", "petShine")
def _(p):
    for s in (1, -1):
        y = 0.47 * s
        p.puff(0.95, y - 0.02, 0.74, 1.05, y + 0.12, 0.9, C, e=0.95, nu=12, nv=8)


@piece("pets", "petSleep")
def _(p):
    for s in (1, -1):
        pts = []
        for k in range(7):
            t = -1 + k / 3
            y = 0.47 * s + 0.2 * t
            pts.append((0.99 - 0.12 * abs(y) ** 2, y, 0.62 + 0.11 * t * t))
        p.tube(pts, 0.045, C, n=8)


# ------------------------------------------------------------- kitten

@piece("pets", "catBodyFur")
def _(p):
    p.puff(-1.25, -0.72, -0.66, 1.1, 0.72, 0.68, C, e=0.8)


@piece("pets", "catBodyCream")
def _(p):
    p.puff(0.35, -0.52, -0.62, 1.2, 0.52, 0.3, C, e=0.85)


@piece("pets", "catHeadFur")
def _(p):
    p.puff(-0.58, -0.98, -0.2, 1.0, 0.98, 1.36, C, e=0.85)
    for s in (1, -1):
        spun(p, (0.12, 0.58 * s, 0.98), (-0.08, 0.42 * s, 1), [(0, 0), (0.42, 0), (0.36, 0.3), (0.2, 0.58), (0.08, 0.76), (0, 0.8)], n=18)


@piece("pets", "catHeadPink")
def _(p):
    for s in (1, -1):
        spun(p, (0.3, 0.6 * s, 1.1), (-0.02, 0.4 * s, 1), [(0, 0), (0.26, 0), (0.22, 0.2), (0.1, 0.42), (0, 0.5)], n=14)
    p.puff(1.14, -0.12, 0.43, 1.28, 0.12, 0.58, C, e=0.8)


@piece("pets", "catHeadCream")
def _(p):
    for s in (1, -1):
        p.puff(0.72, 0.17 * s - 0.27, 0.1, 1.22, 0.17 * s + 0.27, 0.54, C, e=0.95)
    p.puff(0.75, -0.2, 0.02, 1.1, 0.2, 0.32, C, e=0.95)


@piece("pets", "catTailFur")
def _(p):
    p.tube([(0.2, 0, -0.05), (-0.25, 0, 0.02), (-0.6, 0, 0.25), (-0.82, 0, 0.62), (-0.84, 0, 1.02), (-0.7, 0, 1.35)], 0.19, C, n=14)


@piece("pets", "catTailTip")
def _(p):
    p.puff(-0.92, -0.23, 1.18, -0.42, 0.23, 1.75, C, e=0.9, rot=("Y", 25))


# -------------------------------------------------------------- puppy

@piece("pets", "dogBodyFur")
def _(p):
    p.puff(-1.35, -0.74, -0.66, 1.1, 0.74, 0.7, C, e=0.75)


@piece("pets", "dogBodyCream")
def _(p):
    p.puff(0.35, -0.54, -0.64, 1.2, 0.54, 0.3, C, e=0.85)


@piece("pets", "dogHeadFur")
def _(p):
    p.puff(-0.6, -0.92, -0.2, 0.98, 0.92, 1.36, C, e=0.78)


@piece("pets", "dogHeadEar")
def _(p):
    for s in (1, -1):
        p.puff(-0.32, 0.98 * s - 0.17, -0.12, 0.42, 0.98 * s + 0.17, 1.22, C, e=0.75, rot=("X", 9 * s))
        p.puff(-0.3, 0.75 * s - 0.28, 0.98, 0.36, 0.75 * s + 0.28, 1.34, C, e=0.8, rot=("X", -18 * s))


@piece("pets", "dogHeadCream")
def _(p):
    p.puff(0.6, -0.46, -0.02, 1.46, 0.46, 0.56, C, e=0.8)
    p.puff(0.5, -0.17, 0.4, 1.05, 0.17, 1.3, C, e=0.85)


@piece("pets", "dogHeadNose")
def _(p):
    p.puff(1.3, -0.2, 0.36, 1.56, 0.2, 0.62, C, e=0.8)


@piece("pets", "dogHeadTongue")
def _(p):
    p.puff(1.12, -0.16, -0.22, 1.36, 0.16, 0.1, C, e=0.7, rot=("Y", 10))


@piece("pets", "dogTailFur")
def _(p):
    p.tube([(0.2, 0, -0.05), (-0.2, 0, 0.12), (-0.45, 0, 0.45), (-0.5, 0, 0.8)], 0.21, C, n=14)


@piece("pets", "dogTailTip")
def _(p):
    p.puff(-0.73, -0.24, 0.62, -0.22, 0.24, 1.2, C, e=0.9, rot=("Y", 12))


# -------------------------------------------------------------- bunny

@piece("pets", "bunBodyFur")
def _(p):
    p.puff(-1.15, -0.8, -0.72, 1.05, 0.8, 0.78, C, e=0.88)
    for s in (1, -1):
        p.puff(-1.0, 0.62 * s - 0.28, -0.75, 0.05, 0.62 * s + 0.28, 0.3, C, e=0.9)


@piece("pets", "bunBodyCream")
def _(p):
    p.puff(0.35, -0.54, -0.64, 1.18, 0.54, 0.3, C, e=0.88)


@piece("pets", "bunHeadFur")
def _(p):
    p.puff(-0.58, -0.94, -0.2, 1.0, 0.94, 1.32, C, e=0.88)
    for s in (1, -1):
        p.puff(-0.22, 0.42 * s - 0.27, 0.95, 0.14, 0.42 * s + 0.27, 2.75, C, e=0.85, rot=("X", -7 * s))


@piece("pets", "bunHeadPink")
def _(p):
    for s in (1, -1):
        p.puff(0.02, 0.43 * s - 0.15, 1.3, 0.2, 0.43 * s + 0.15, 2.5, C, e=0.85, rot=("X", -7 * s))
    p.puff(1.12, -0.12, 0.42, 1.27, 0.12, 0.57, C, e=0.8)


@piece("pets", "bunHeadCream")
def _(p):
    for s in (1, -1):
        p.puff(0.72, 0.18 * s - 0.28, 0.08, 1.2, 0.18 * s + 0.28, 0.54, C, e=0.95)
    for s in (1, -1):  # two small teeth
        p.puff(1.04, 0.08 * s - 0.07, -0.08, 1.14, 0.08 * s + 0.07, 0.16, C, e=0.5)


@piece("pets", "bunTailTip")
def _(p):
    p.puff(-0.5, -0.4, -0.25, 0.28, 0.4, 0.55, C, e=0.95)


# ------------------------------------------------------------ their things

@piece("pets", "petBowl")
def _(p):
    p.lathe(0, 0, [(0, 0), (0.78, 0), (0.82, 0.08), (0.62, 0.46), (0.54, 0.46), (0.46, 0.16), (0, 0.16)], C, n=26)


@piece("pets", "petBowlFood")
def _(p):
    p.puff(-0.5, -0.5, 0.1, 0.5, 0.5, 0.52, C, e=0.95)
    for x, y in ((0.2, 0.1), (-0.2, 0.18), (0.0, -0.24), (0.28, -0.18), (-0.28, -0.12)):
        p.puff(x - 0.12, y - 0.12, 0.4, x + 0.12, y + 0.12, 0.6, C, e=0.8, nu=10, nv=6)


@piece("pets", "petBall")
def _(p):
    p.puff(-0.42, -0.42, -0.42, 0.42, 0.42, 0.42, C, e=1.0)


@piece("pets", "petBallStripe")
def _(p):
    torus(p, (0, 0, 0), (0, 0, 1), 0.385, 0.075)
