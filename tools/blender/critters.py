# The critters: creatures that hatch from eggs and follow you round the hotel
# (shared/Critters has their names, colours and joints; client/Critters moves
# them and gives each its own effect).
#
# Every part is drawn where it sits on the finished creature: feet on z = 0,
# facing +X, about three units tall. The game turns each part on a joint.
#
# How to use: exec it with HERE set to this folder and call run("critters").

import os

HERE = globals().get("HERE") or os.path.dirname(os.path.abspath(__file__))
GRAND = {"__name__": "grand_set", "HERE": HERE}
with open(os.path.join(HERE, "grand_set.py")) as _f:
    exec(compile(_f.read(), "grand_set.py", "exec"), GRAND)
globals().update({k: GRAND[k] for k in (
    "C", "piece", "ball", "cushion", "slab", "ring", "run", "along", "posts", "puffs", "pi", "sin", "cos", "roll", "bun", "flower", "leaf", "math", "Vector", "Matrix")})


def part(name):
    return piece("critters", "cr" + name)


def egg(p, x, y, z, rx, ry, rz, **k):
    """An ellipsoid."""
    p.puff(x - rx, y - ry, z - rz, x + rx, y + ry, z + rz, C, e=1.0, **k)


def cone(p, at, direction, r, h, n=14, tip=0.0):
    p.lathe(0, 0, [(0, 0), (r, 0), (r * 0.62, h * 0.5), (tip, h), (0, h)], C, n=n, matrix=along(*at, direction))


def pair(fn):
    for s in (-1, 1):
        fn(s)


def feet(name, dx, dy, rx=0.42, ry=0.32, rz=0.26, quad=None):
    """FootA and FootB; quad = how far the back feet are behind the front ones."""
    for k, tag in enumerate("AB"):
        def make(p, k=k):
            s = 1 if k == 0 else -1
            p.puff(dx - rx, s * dy - ry, 0, dx + rx, s * dy + ry, rz * 2, C, e=0.8)
            if quad:
                p.puff(dx - quad - rx, -s * dy - ry, 0, dx - quad + rx, -s * dy + ry, rz * 2, C, e=0.8)
        part(name + "Foot" + tag)(make)


def face(name, x, dy, z, r, group="Head", tilt=0.0):
    """Big dark eyes with a light in them."""
    @part(name + group + "Eye")
    def _(p):
        pair(lambda s: egg(p, x, s * dy, z, r * 0.45, r * 0.82, r * 1.12, nu=14, nv=10))

    @part(name + group + "Shine")
    def _(p):
        for s in (-1, 1):
            ball(p, x + r * 0.36, s * dy + r * 0.28, z + r * 0.46, r * 0.32, nu=10, nv=8)
            ball(p, x + r * 0.38, s * dy - r * 0.26, z - r * 0.42, r * 0.17, nu=8, nv=6)


def smile(p, x, z, w, r=0.05, drop=0.16, y=0.0, bend=0.12):
    pts = [(x - bend * t * t, y + w * t, z + drop * (t * t - 1)) for t in [k / 5 - 1 for k in range(11)]]
    p.tube(pts, r, C, n=8)


# ================================================================ common

# ---- Pillowpup: a pillow with a puppy inside (or the other way round)

@part("PillowBodyA")
def _(p):
    p.puff(-0.95, -1.35, 0.4, 0.95, 1.35, 2.95, C, e=0.5, nu=32, nv=16)


@part("PillowBodyB")
def _(p):
    # the piping round the edge, and buttons
    pts = []
    for k in range(41):
        a = 2 * pi * k / 40
        c, s = cos(a), sin(a)
        e = 0.42
        pts.append((0, 1.36 * math.copysign(abs(c) ** e, c), 1.68 + 1.29 * math.copysign(abs(s) ** e, s)))
    p.tube(pts, 0.1, C, n=8)
    for y, z in ((-1.3, 2.9), (1.3, 2.9), (-1.3, 0.48), (1.3, 0.48)):
        ball(p, 0, y, z, 0.2, nu=10, nv=8)
        cone(p, (0, y, z), (0, y, (z - 1.68) * 1.1), 0.2, 0.5, tip=0.16)


@part("PillowHeadEar")
def _(p):
    for s in (-1, 1):
        p.puff(-0.2, s * 1.12 - 0.36, 1.75, 0.5, s * 1.12 + 0.36, 3.1, C, e=0.8, rot=("X", s * 14))


@part("PillowHeadNose")
def _(p):
    egg(p, 1.02, 0, 1.72, 0.18, 0.24, 0.17)
    smile(p, 1.02, 1.5, 0.2, y=-0.2)
    smile(p, 1.02, 1.5, 0.2, y=0.2)


@part("PillowHeadPink")
def _(p):
    pair(lambda s: egg(p, 0.9, s * 0.86, 1.62, 0.08, 0.2, 0.13))


@part("PillowTail")
def _(p):
    p.tube([(-0.8, 0, 0.95), (-1.15, 0, 1.15), (-1.35, 0, 1.55)], 0.2, C, n=12)
    ball(p, -1.37, 0, 1.62, 0.27, nu=12, nv=8)


face("Pillow", 0.93, 0.5, 2.02, 0.24)
feet("Pillow", 0.25, 0.65)


# ---- Toastoad: a frog made of toast, with butter on top

def toast(s, z0=0.42):
    pts = [(-1.0, z0), (1.0, z0), (1.05, z0 + 1.35)]
    pts += [(1.0 + 0.32 * sin(a) - 0.1, z0 + 1.75 - 0.42 * cos(a)) for a in [pi * k / 8 for k in range(9)]]
    pts += [(0.45, z0 + 2.2), (0, z0 + 2.12), (-0.45, z0 + 2.2)]
    pts += [(-(1.0 + 0.32 * sin(a) - 0.1), z0 + 1.75 - 0.42 * cos(a)) for a in [pi - pi * k / 8 for k in range(9)]]
    pts += [(-1.05, z0 + 1.35)]
    mid = z0 + 1.1
    return [(y * s, mid + (z - mid) * s) for y, z in pts]


@part("ToastBodyCrust")
def _(p):
    slab(p, toast(1.0), -0.5, 0.42)


@part("ToastBodyBread")
def _(p):
    slab(p, toast(0.85), 0.4, 0.54)
    slab(p, toast(0.85), -0.62, -0.48)


@part("ToastHeadGreen")
def _(p):
    for s in (-1, 1):
        ball(p, 0.1, s * 0.62, 2.85, 0.48, nu=18, nv=12)
    # front legs resting on the belly
    for s in (-1, 1):
        p.tube([(0.3, s * 1.1, 1.35), (0.75, s * 1.0, 1.0), (0.78, s * 0.6, 0.95)], 0.17, C, n=10)
        for k in (-1, 0, 1):
            ball(p, 0.82, s * 0.55 + k * 0.15, 0.9 + 0.06 * abs(k), 0.12, nu=8, nv=6)


@part("ToastHeadWhite")
def _(p):
    for s in (-1, 1):
        egg(p, 0.42, s * 0.6, 2.88, 0.2, 0.36, 0.36)


@part("ToastHeadMouth")
def _(p):
    smile(p, 0.58, 1.95, 0.6, r=0.06, drop=0.26, bend=0)


@part("ToastHeadButter")
def _(p):
    p.box(-0.45, -0.36, 2.48, 0.25, 0.36, 2.78, C, bevel=0.08)
    p.puff(0.2, -0.2, 2.15, 0.58, 0.14, 2.75, C, e=0.7)


@part("ToastHeadPink")
def _(p):
    pair(lambda s: egg(p, 0.55, s * 0.72, 1.82, 0.05, 0.17, 0.12))


face("Toast", 0.56, 0.56, 2.9, 0.22)
feet("Toast", 0.2, 0.72, rx=0.62, ry=0.38, rz=0.24)


# ---- Mopling: all mop, with a bucket for a hat

@part("MopBodyA")
def _(p):
    for ringn, (r, n, z0) in enumerate(((1.05, 16, 0.18), (0.8, 12, 0.3))):
        for k in range(n):
            a = 2 * pi * (k + 0.5 * ringn) / n
            if ringn == 0 and abs(math.atan2(sin(a), cos(a))) < 0.62:
                continue  # a gap for the face
            c, s = cos(a), sin(a)
            p.tube([(0.3 * c, 0.3 * s, 2.62), (0.8 * r * c, 0.8 * r * s, 2.3), (r * c, r * s, 1.4), (r * 1.12 * c, r * 1.12 * s, z0)], 0.25, C, n=10)
    ball(p, 0, 0, 1.7, 0.9, nu=18, nv=12)


@part("MopHeadBucket")
def _(p):
    p.lathe(0, 0, [(0, 2.45), (1.0, 2.45), (1.08, 2.5), (1.08, 2.66), (0.96, 2.7), (0.74, 3.55), (0.66, 3.62), (0, 3.62)], C, n=30)


@part("MopHeadMetal")
def _(p):
    ring(p, 0, 0, 3.1, 0.88, 0.06, n=28)
    pts = [(0, 1.02 * cos(a), 2.75 + 1.25 * sin(a)) for a in [pi * k / 14 for k in range(15)]]
    p.tube(pts, 0.06, C, n=8)


@part("MopHeadFace")
def _(p):
    p.puff(0.3, -0.62, 1.25, 1.02, 0.62, 2.35, C, e=0.8)


@part("MopHeadMouth")
def _(p):
    smile(p, 1.03, 1.55, 0.18)


face("Mop", 0.97, 0.3, 1.86, 0.2)
feet("Mop", 0.35, 0.5)


# ============================================================== uncommon

# ---- Cactabby: a cat that is a cactus, in its pot

@part("CactusBodyGreen")
def _(p):
    egg(p, 0, 0, 1.95, 0.95, 1.05, 1.15, nu=28, nv=16)
    for s in (-1, 1):
        cone(p, (0, s * 0.58, 2.75), (0.05, s * 0.45, 1), 0.36, 0.72)
        p.tube([(0, s * 0.95, 1.7), (0, s * 1.38, 1.75), (0, s * 1.45, 2.2)], 0.24, C, n=12)
        ball(p, 0, s * 1.45, 2.25, 0.24, nu=12, nv=8)


@part("CactusBodyRib")
def _(p):
    for k in range(10):
        a = 2 * pi * (k + 0.5) / 10
        if abs(math.atan2(sin(a), cos(a))) < 0.7:
            continue
        pts = [(0.97 * cos(a) * cos(t), 1.07 * sin(a) * cos(t), 1.95 + 1.17 * sin(t)) for t in [-0.6 + 1.9 * j / 8 for j in range(9)]]
        p.tube(pts, 0.055, C, n=6)


@part("CactusBodyPot")
def _(p):
    p.lathe(0, 0, [(0, 0.3), (0.72, 0.3), (0.95, 1.05), (1.1, 1.05), (1.12, 1.4), (0.98, 1.42), (0.9, 1.3), (0, 1.3)], C, n=30)


@part("CactusBodySpine")
def _(p):
    for k in range(22):
        a = k * 2.4
        t = -0.2 + 1.35 * (k / 21)
        n = Vector((cos(a) * cos(t), sin(a) * cos(t), sin(t)))
        if n.x > 0.75 and t < 0.75:
            continue
        cone(p, (0.95 * n.x, 1.05 * n.y, 1.95 + 1.15 * n.z), tuple(n), 0.045, 0.24, n=5)


@part("CactusBodyPink")
def _(p):
    for k in range(6):
        a = 2 * pi * k / 6
        egg(p, 0.3 + 0.22 * cos(a), 0.85 + 0.22 * sin(a), 3.12, 0.17, 0.17, 0.12, nu=10, nv=8)
    pair(lambda s: egg(p, 0.86, s * 0.62, 1.85, 0.06, 0.16, 0.11))
    egg(p, 0.98, 0, 2.02, 0.08, 0.11, 0.08)


@part("CactusBodyGold")
def _(p):
    ball(p, 0.3, 0.85, 3.2, 0.15, nu=10, nv=8)
    for s in (-1, 1):
        for k in (-1, 1):
            p.tube([(0.9, s * 0.35, 1.94 + 0.04 * k), (0.95, s * 0.95, 1.98 + 0.12 * k)], 0.025, C, n=5)
    smile(p, 1.0, 1.86, 0.11, r=0.035, drop=0.07, y=-0.11)
    smile(p, 1.0, 1.86, 0.11, r=0.035, drop=0.07, y=0.11)


face("Cactus", 0.86, 0.42, 2.28, 0.23, group="Body")


# ---- Wobblet: a jelly dessert, cherry and all

@part("JellyBodyA")
def _(p):
    prof = [(0, 0.12), (1.3, 0.12), (1.42, 0.3), (1.3, 0.9), (1.18, 1.5), (0.95, 2.1), (0.55, 2.42), (0, 2.5)]
    p.lathe(0, 0, prof, C, n=40)
    for k in range(10):
        a = 2 * pi * k / 10
        p.tube([(1.28 * cos(a), 1.28 * sin(a), 0.32), (1.12 * cos(a), 1.12 * sin(a), 1.4), (0.75 * cos(a), 0.75 * sin(a), 2.2)], 0.26, C, n=10)


@part("JellyBodyPlate")
def _(p):
    p.lathe(0, 0, [(0, 0.02), (1.1, 0.02), (1.75, 0.16), (1.78, 0.24), (1.1, 0.14), (0, 0.14)], C, n=36)


@part("JellyHeadCream")
def _(p):
    for r, z, n in ((0.5, 2.42, 7), (0.28, 2.68, 5)):
        for k in range(n):
            a = 2 * pi * k / n
            ball(p, r * cos(a), r * sin(a), z, 0.28, nu=12, nv=8)
    ball(p, 0, 0, 2.85, 0.26, nu=12, nv=8)


@part("JellyHeadCherry")
def _(p):
    ball(p, 0, 0, 3.2, 0.3, nu=16, nv=10)


@part("JellyHeadStem")
def _(p):
    p.tube([(0, 0, 3.45), (-0.05, 0.1, 3.75), (-0.2, 0.25, 3.95)], 0.04, C, n=6)


@part("JellyBodyMouth")
def _(p):
    smile(p, 1.42, 1.0, 0.22, drop=0.14, r=0.06)


face("Jelly", 1.3, 0.44, 1.4, 0.26, group="Body")


# ---- Dingaling: the reception bell comes to life

@part("BellBodyGold")
def _(p):
    p.lathe(0, 0, [(0, 0.72), (1.3, 0.72), (1.34, 0.85), (1.26, 1.0), (1.2, 1.5), (0.98, 2.05), (0.6, 2.42), (0, 2.55)], C, n=40)
    ring(p, 0, 0, 0.92, 1.32, 0.09, n=36)


@part("BellBodyWood")
def _(p):
    p.lathe(0, 0, [(0, 0.4), (1.4, 0.4), (1.46, 0.5), (1.46, 0.66), (1.36, 0.76), (0, 0.76)], C, n=36)


@part("BellHeadRed")
def _(p):
    p.lathe(0, 0, [(0, 2.45), (0.62, 2.45), (0.68, 3.05), (0.62, 3.12), (0, 3.14)], C, n=26, matrix=Matrix.Rotation(math.radians(-8), 4, "X"))


@part("BellHeadGold")
def _(p):
    m = Matrix.Rotation(math.radians(-8), 4, "X")
    p.lathe(0, 0, [(0.64, 2.46), (0.72, 2.46), (0.73, 2.62), (0.66, 2.62), (0.64, 2.46)], C, n=26, matrix=m)
    ball(p, 0, 0.44, 3.2, 0.14, nu=10, nv=8)
    for k in (-1, 0, 1):
        ball(p, 0.68, 0.36 + 0.28 * k, 2.82 - 0.04 * k, 0.07, nu=8, nv=6)


for tag, s in (("L", 1), ("R", -1)):
    @part("BellWing" + tag)
    def _(p, s=s):
        # a white glove
        egg(p, 0.35, s * 1.75, 1.3, 0.3, 0.26, 0.3)
        for k in (-1, 0, 1):
            egg(p, 0.58, s * 1.75 + 0.15 * k, 1.5, 0.12, 0.09, 0.2)
        egg(p, 0.5, s * 1.47, 1.28, 0.14, 0.12, 0.1)
        p.lathe(0, 0, [(0, 0), (0.22, 0), (0.22, 0.12), (0, 0.12)], C, n=14, matrix=along(0.25, s * 1.75, 0.98, (0.1, 0, 1)))


@part("BellBodyMouth")
def _(p):
    smile(p, 1.23, 1.32, 0.26, drop=0.16, r=0.06)
    egg(p, 1.2, 0, 1.2, 0.08, 0.14, 0.09)


face("Bell", 1.06, 0.42, 1.74, 0.25, group="Body")
feet("Bell", 0.25, 0.6, rz=0.22)


# ================================================================== rare

# ---- Embertail: a fox with a fire for a tail

@part("FoxBodyFur")
def _(p):
    egg(p, -0.25, 0, 1.0, 0.95, 0.66, 0.62, nu=24, nv=14)
    for x in (0.35, -0.75):
        pair(lambda s: egg(p, x, s * 0.4, 0.6, 0.24, 0.22, 0.5))


@part("FoxBodyCream")
def _(p):
    egg(p, 0.42, 0, 1.15, 0.42, 0.46, 0.55)


@part("FoxHeadFur")
def _(p):
    egg(p, 0.6, 0, 2.15, 0.85, 1.05, 0.82, nu=28, nv=16)
    for s in (-1, 1):
        p.lathe(0, 0, [(0, 0), (0.42, 0), (0.36, 0.4), (0.14, 1.0), (0, 1.12)], C, n=16, matrix=along(0.45, s * 0.6, 2.62, (-0.08, s * 0.36, 1)))


@part("FoxHeadCream")
def _(p):
    for s in (-1, 1):
        egg(p, 0.92, s * 0.5, 1.85, 0.52, 0.5, 0.42)
        cone(p, (0.64, s * 0.62, 2.85), (-0.04, s * 0.34, 1), 0.2, 0.62)
    egg(p, 1.3, 0, 1.86, 0.4, 0.3, 0.24)


@part("FoxHeadDark")
def _(p):
    egg(p, 1.68, 0, 1.96, 0.14, 0.17, 0.13)
    smile(p, 1.58, 1.76, 0.13, r=0.035, drop=0.07, y=-0.13)
    smile(p, 1.58, 1.76, 0.13, r=0.035, drop=0.07, y=0.13)


def flame(p, size, x0=-1.15, z0=1.05, lean=-0.55):
    """A tongue of fire: fat below, curling to a point."""
    pts, n = [], 15
    for k in range(n):
        t = k / (n - 1)
        pts.append((x0 + lean * t + 0.22 * sin(t * 5), 0.0, z0 + 2.15 * size * t))
    for k in range(n - 1):
        t = k / (n - 1)
        r = size * (0.62 * (sin(pi * min(1, t * 0.82 + 0.16))) ** 0.8) * (1 - t * 0.25)
        ball(p, *pts[k], max(r, 0.07), nu=16, nv=10)


@part("FoxTailFire")
def _(p):
    flame(p, 1.0)
    for s in (-1, 1):
        for k in range(6):
            t = k / 5
            ball(p, -1.25 - 0.28 * t, s * (0.28 + 0.28 * t), 1.35 + 1.0 * t, 0.36 * (1 - t) + 0.05, nu=12, nv=8)


@part("FoxTailHot")
def _(p):
    for k in range(9):
        t = k / 8
        ball(p, -0.78 - 0.42 * t + 0.14 * sin(5 * t), 0, 1.05 + 1.1 * t, 0.46 * (1 - t) + 0.1, nu=14, nv=10)
        pair(lambda s: ball(p, -1.05 - 0.4 * t, s * 0.3 * sin(pi * t), 1.1 + 0.95 * t, 0.36 * (1 - t) + 0.05, nu=10, nv=8))


face("Fox", 1.3, 0.48, 2.28, 0.23)
feet("Fox", 0.42, 0.4, rx=0.32, ry=0.26, rz=0.2, quad=1.1)


# ---- Frosthoot: a round owl with ice for feathers

@part("OwlBodyA")
def _(p):
    egg(p, 0, 0, 1.75, 1.1, 1.2, 1.3, nu=30, nv=18)


@part("OwlBodyWhite")
def _(p):
    egg(p, 0.35, 0, 1.2, 0.86, 0.85, 0.82)
    for s in (-1, 1):
        egg(p, 0.72, s * 0.47, 2.18, 0.42, 0.56, 0.56, nu=20, nv=12)


@part("OwlBodyIce")
def _(p):
    for y, h, t in ((0, 1.0, 0), (-0.42, 0.75, -0.35), (0.42, 0.75, 0.35), (-0.8, 0.5, -0.7), (0.8, 0.5, 0.7)):
        p.lathe(0, 0, [(0, 0), (0.2, 0.05), (0.24, h * 0.55), (0, h)], C, n=6, matrix=along(0.05, y, 2.85 - 0.28 * abs(y), (0, t, 1)))
    for y in (-0.35, 0, 0.35):
        p.lathe(0, 0, [(0, 0), (0.16, 0.05), (0.18, 0.4), (0, 0.8)], C, n=6, matrix=along(-0.9, y, 0.95, (-1, y * 0.6, -0.5)))


@part("OwlBodyBeak")
def _(p):
    cone(p, (1.1, 0, 2.02), (1, 0, -0.75), 0.17, 0.36)
    for s in (-1, 1):
        for k in (-1, 0, 1):
            egg(p, 0.45, s * 0.42 + 0.15 * k, 0.42, 0.22, 0.09, 0.1)


for tag, s in (("L", 1), ("R", -1)):
    @part("OwlWing" + tag)
    def _(p, s=s):
        egg(p, -0.05, s * 1.3, 1.85, 0.6, 0.22, 0.62)
        for k in range(4):
            a = -0.7 + 0.45 * k
            p.lathe(0, 0, [(0, 0), (0.2, 0.1), (0.22, 0.7), (0, 1.15)], C, n=6, matrix=along(0.3 - 0.24 * k, s * 1.32, 1.6, (-0.3 - 0.2 * k, s * 0.75, -0.75 + 0.25 * k)))


face("Owl", 1.04, 0.44, 2.2, 0.3, group="Body")


# ================================================================== epic

# ---- Boomboom: a gorilla whose chest is a speaker

@part("BoomBodyFur")
def _(p):
    p.puff(-0.85, -1.15, 0.45, 0.75, 1.15, 2.3, C, e=0.65, nu=28, nv=16)


@part("BoomBodyRim")
def _(p):
    m = along(0.66, 0, 1.4, (1, 0, 0))
    p.lathe(0, 0, [(0.5, 0), (0.8, 0), (0.84, 0.1), (0.8, 0.2), (0.66, 0.22), (0.6, 0.12), (0.5, 0)], C, n=34, matrix=m)


@part("BoomBodyGlow")
def _(p):
    m = along(0.66, 0, 1.4, (1, 0, 0))
    p.lathe(0, 0, [(0.5, 0.06), (0.62, 0.1), (0.62, 0.17), (0.5, 0.15), (0.5, 0.06)], C, n=32, matrix=m)
    ball(p, 0.8, 0, 1.4, 0.2, nu=14, nv=10)


@part("BoomBodyCone")
def _(p):
    m = along(0.6, 0, 1.4, (1, 0, 0))
    p.lathe(0, 0, [(0, 0.04), (0.25, 0.06), (0.56, 0.2), (0.56, 0.1), (0, 0)], C, n=32, matrix=m)


@part("BoomHeadFur")
def _(p):
    egg(p, 0.25, 0, 2.85, 0.78, 0.9, 0.72, nu=26, nv=16)
    p.puff(-0.35, -0.22, 3.3, 0.45, 0.22, 3.85, C, e=0.8)


@part("BoomHeadFace")
def _(p):
    p.puff(0.62, -0.62, 2.72, 1.08, 0.62, 3.2, C, e=0.85)
    p.puff(0.62, -0.52, 2.28, 1.28, 0.52, 2.82, C, e=0.85)


@part("BoomHeadDark")
def _(p):
    pair(lambda s: egg(p, 1.26, s * 0.12, 2.68, 0.04, 0.06, 0.05))
    smile(p, 1.29, 2.52, 0.28, drop=0.1, r=0.04)


@part("BoomHeadPhones")
def _(p):
    pts = [(0.2, 1.0 * cos(a), 2.85 + 1.02 * sin(a)) for a in [pi * k / 18 for k in range(19)]]
    p.tube(pts, 0.11, C, n=10)
    for s in (-1, 1):
        p.lathe(0, 0, [(0, 0), (0.42, 0), (0.46, 0.12), (0.4, 0.3), (0, 0.34)], C, n=22, matrix=along(0.2, s * 0.84, 2.85, (0, s, 0)))


for tag, s in (("L", 1), ("R", -1)):
    @part("BoomWing" + tag)
    def _(p, s=s):
        # the big arms it walks on
        p.tube([(0.1, s * 1.05, 2.05), (0.3, s * 1.5, 1.5), (0.5, s * 1.45, 0.75)], 0.36, C, n=14)
        ball(p, 0.1, s * 1.08, 2.0, 0.46, nu=14, nv=10)
        p.puff(0.1, s * 1.45 - 0.44, 0.0, 1.0, s * 1.45 + 0.44, 0.78, C, e=0.75)


face("Boom", 1.03, 0.28, 3.02, 0.16)
feet("Boom", -0.1, 0.6, rx=0.5, ry=0.4, rz=0.28)


# ---- Galaxolotl: an axolotl that swims through space

@part("AxoBodyA")
def _(p):
    egg(p, 0.55, 0, 1.9, 0.92, 1.12, 0.82, nu=30, nv=16)
    egg(p, -0.45, 0, 1.55, 0.95, 0.66, 0.6)
    for x, z in ((0.1, 1.05), (-0.85, 1.1)):
        pair(lambda s: p.tube([(x, s * 0.45, z + 0.2), (x + 0.15, s * 0.82, z - 0.12)], 0.17, C, n=10))


@part("AxoBodyBelly")
def _(p):
    egg(p, 0.35, 0, 1.4, 0.7, 0.72, 0.42)


@part("AxoTailA")
def _(p):
    p.tube([(-1.0, 0, 1.5), (-1.6, 0, 1.6), (-2.15, 0, 1.95)], 0.3, C, n=14)
    ball(p, -2.15, 0, 1.95, 0.3, nu=12, nv=8)


@part("AxoTailFin")
def _(p):
    # a thin fin above and below the tail
    for s in (-1, 1):
        for k in range(8):
            t = k / 7
            egg(p, -0.9 - 1.5 * t, 0, 1.5 + 0.55 * t * t + s * (0.3 + 0.25 * sin(pi * t)), 0.28, 0.07, 0.3, nu=12, nv=8)
    egg(p, -2.5, 0, 2.15, 0.45, 0.08, 0.5)


@part("AxoBodyGill")
def _(p):
    for s in (-1, 1):
        for k, (dz, dx) in enumerate(((0.75, 0.0), (0.2, -0.12), (-0.35, -0.1))):
            root = (0.3 + dx, s * 0.95, 2.1 + dz * 0.6)
            tip = (0.0 + dx, s * (1.75 - 0.1 * abs(dz)), 2.15 + dz * 1.5)
            mid = tuple((a + b) / 2 + (0, 0, 0.08)[i] for i, (a, b) in enumerate(zip(root, tip)))
            p.tube([root, mid, tip], 0.11, C, n=8)
            for j in range(5):
                t = 0.25 + 0.75 * j / 4
                q = [root[i] + (tip[i] - root[i]) * t for i in range(3)]
                egg(p, *q, 0.1, 0.16, 0.2, nu=10, nv=8)


@part("AxoBodyStar")
def _(p):
    for x, y, z in ((0.2, 0.35, 2.68), (0.5, -0.4, 2.68), (-0.5, 0.45, 2.0), (-0.65, -0.3, 2.1), (-0.95, 0.15, 2.05), (-0.1, -0.75, 2.45), (0.75, 0.75, 2.45)):
        ball(p, x, y, z, 0.1, nu=8, nv=6)


@part("AxoBodyMouth")
def _(p):
    smile(p, 1.47, 1.72, 0.34, drop=0.16, r=0.045)


@part("AxoExtraPlanet")
def _(p):
    ball(p, 2.4, 0, 2.3, 0.28, nu=14, nv=10)
    ball(p, -1.6, 1.75, 2.4, 0.2, nu=12, nv=8)


@part("AxoExtraRing")
def _(p):
    p.lathe(0, 0, [(0.36, -0.02), (0.52, -0.02), (0.52, 0.02), (0.36, 0.02), (0.36, -0.02)], C, n=24, matrix=along(2.4, 0, 2.3, (0.3, 0.3, 1)))
    ball(p, -1.5, -1.8, 1.9, 0.14, nu=10, nv=8)


face("Axo", 1.3, 0.62, 2.05, 0.22, group="Body")


# ============================================================= legendary

# ---- Thunderam: a ram with a storm cloud for wool

@part("RamBodyCloud")
def _(p):
    egg(p, -0.3, 0, 1.6, 1.15, 0.95, 0.85)
    for k in range(9):
        a = 2 * pi * k / 9
        ball(p, -0.3 + 1.0 * cos(a), 0.8 * sin(a), 1.5 + 0.12 * (k % 2), 0.5, nu=14, nv=10)
    for x, y, z, r in ((-0.1, 0.45, 2.2, 0.55), (-0.1, -0.45, 2.2, 0.55), (-0.85, 0.3, 2.1, 0.5), (-0.85, -0.3, 2.1, 0.5), (-0.4, 0, 2.45, 0.5)):
        ball(p, x, y, z, r, nu=14, nv=10)


@part("RamBodyDark")
def _(p):
    for x in (0.4, -0.95):
        pair(lambda s: p.tube([(x, s * 0.5, 1.1), (x, s * 0.52, 0.35)], 0.2, C, n=10))


@part("RamHeadDark")
def _(p):
    egg(p, 0.95, 0, 2.3, 0.6, 0.6, 0.68, nu=24, nv=14)
    egg(p, 1.35, 0, 2.02, 0.4, 0.42, 0.36)
    for s in (-1, 1):
        egg(p, 0.75, s * 0.78, 2.12, 0.18, 0.34, 0.16, rot=("X", s * -20))


@part("RamHeadCloud")
def _(p):
    for x, y, z, r in ((0.75, 0, 2.95, 0.42), (0.8, 0.32, 2.82, 0.32), (0.8, -0.32, 2.82, 0.32), (1.05, 0, 2.9, 0.3)):
        ball(p, x, y, z, r, nu=14, nv=10)


@part("RamHeadHorn")
def _(p):
    for s in (-1, 1):
        pts = []
        for k in range(17):
            t = k / 16
            a = 2.0 - 5.2 * t
            r = 0.62 * (1 - 0.35 * t)
            pts.append((0.55 - r * cos(a) * 0.9, s * (0.62 + 0.45 * t), 2.45 + r * sin(a)))
        for k, q in enumerate(pts):
            ball(p, *q, 0.25 * (1 - 0.65 * k / 16), nu=12, nv=8)


def bolt(x, y, z, h, flip=1):
    return [(y + flip * a * h, z + b * h) for a, b in ((0.1, 0), (-0.28, -0.52), (-0.04, -0.52), (-0.2, -1.0), (0.3, -0.4), (0.06, -0.4), (0.3, 0))]


@part("RamBodyBolt")
def _(p):
    for s in (-1, 1):
        outline = bolt(0, 0, 0, 1.0, s)
        for x, dy, z in ((-0.1, 1.2, 1.75), (-0.95, 1.0, 1.7)):
            # bolts stuck to the side of the wool
            pts = [(x + a, s * dy, z + b + 0.45) for a, b in bolt(0, 0, 0, 0.95, 1)]
            import bmesh
            bm = bmesh.new()
            front = [bm.verts.new((q[0], q[1] + s * 0.12, q[2])) for q in pts]
            back = [bm.verts.new((q[0], q[1] - s * 0.12, q[2])) for q in pts]
            bm.faces.new(front)
            bm.faces.new(list(reversed(back)))
            for i in range(len(pts)):
                j = (i + 1) % len(pts)
                bm.faces.new((front[i], back[i], back[j], front[j]))
            bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
            p._take(bm, C)


@part("RamTail")
def _(p):
    for x, z, r in ((-1.45, 1.75, 0.34), (-1.7, 1.95, 0.28), (-1.85, 2.2, 0.2)):
        ball(p, x, 0, z, r, nu=12, nv=8)


@part("RamHeadMouth")
def _(p):
    pair(lambda s: egg(p, 1.72, s * 0.12, 2.08, 0.03, 0.06, 0.05))
    smile(p, 1.72, 1.92, 0.2, drop=0.08, r=0.035)


face("Ram", 1.4, 0.36, 2.48, 0.19)
feet("Ram", 0.45, 0.52, rx=0.3, ry=0.26, rz=0.2, quad=1.35)


# ================================================================ mythic

# ---- Sunflare: a bird made of the morning sun

@part("SunBodyA")
def _(p):
    egg(p, 0, 0, 1.75, 0.85, 0.82, 0.98, nu=28, nv=16)


@part("SunBodyChest")
def _(p):
    egg(p, 0.35, 0, 1.55, 0.62, 0.64, 0.72)
    for r, z, n in ((0.5, 1.2, 5), (0.62, 1.6, 6), (0.56, 2.0, 5)):
        for k in range(n):
            a = -0.85 + 1.7 * k / (n - 1)
            cone(p, (0.3 + r * cos(a) * 0.95, r * 1.0 * sin(a), z), (0.4 * cos(a), 0.4 * sin(a), -1), 0.17, 0.36, n=8)


@part("SunHeadA")
def _(p):
    egg(p, 0.35, 0, 2.95, 0.72, 0.78, 0.7, nu=26, nv=16)


def feather(p, at, direction, w, h, thick=0.3):
    """A flame-shaped feather."""
    p.lathe(0, 0, [(0, 0), (w * 0.5, h * 0.08), (w, h * 0.38), (w * 0.72, h * 0.7), (0, h)], C, n=10, matrix=along(*at, direction))


@part("SunHeadFlame")
def _(p):
    for k, (t, h) in enumerate(((-0.9, 0.7), (-0.5, 1.0), (0, 1.35), (0.5, 1.0), (0.9, 0.7))):
        feather(p, (0.1, t * 0.35, 3.4), (-0.45, t * 0.75, 1), 0.22, h)


@part("SunHeadBeak")
def _(p):
    cone(p, (0.95, 0, 2.88), (1, 0, -0.35), 0.22, 0.46)
    for s in (-1, 1):
        for k in (-1, 0, 1):
            egg(p, 0.3, s * 0.32 + 0.13 * k, 0.12 + 0.02, 0.24, 0.08, 0.1)
        p.tube([(0.1, s * 0.32, 0.95), (0.12, s * 0.32, 0.15)], 0.09, C, n=8)


for tag, s in (("L", 1), ("R", -1)):
    @part("SunWing" + tag + "Hot")
    def _(p, s=s):
        for k in range(6):
            t = k / 5
            a = 1.15 - 1.75 * t
            feather(p, (-0.1 - 0.12 * t, s * (0.72 + 0.1 * t), 2.05 - 0.1 * t), (-0.25, s * cos(a), sin(a)), 0.3, 2.35 - 0.75 * t)

    @part("SunWing" + tag + "Core")
    def _(p, s=s):
        for k in range(5):
            t = k / 4
            a = 1.0 - 1.4 * t
            feather(p, (0.08 - 0.1 * t, s * (0.7 + 0.1 * t), 2.02 - 0.1 * t), (-0.12, s * cos(a), sin(a)), 0.24, 1.45 - 0.4 * t)


@part("SunTailHot")
def _(p):
    for y, h in ((-0.75, 1.9), (-0.38, 2.4), (0, 2.75), (0.38, 2.4), (0.75, 1.9)):
        feather(p, (-0.55, y * 0.4, 1.35), (-1, y * 0.85, -0.25 + 0.1 * abs(y)), 0.27, h)


@part("SunTailCore")
def _(p):
    for y, h in ((-0.55, 1.2), (0, 1.75), (0.55, 1.2)):
        feather(p, (-0.5, y * 0.4, 1.5), (-1, y * 0.85, -0.12), 0.2, h)


@part("SunHeadGem")
def _(p):
    p.lathe(0, 0, [(0, -0.2), (0.17, 0), (0, 0.24)], C, n=6, matrix=along(0.98, 0, 3.22, (1, 0, 0.4)))


face("Sun", 0.95, 0.4, 3.02, 0.22)


# ========================================================= for Robux only

# ---- Discodile: a crocodile that swallowed a disco ball

@part("DiscoBodyGreen")
def _(p):
    egg(p, -0.1, 0, 1.35, 0.8, 0.98, 1.0, nu=26, nv=14)
    for s in (-1, 1):
        p.tube([(0.05, s * 0.85, 1.75), (0.35, s * 1.35, 1.75), (0.5, s * 1.5, 2.2)], 0.19, C, n=10)
        ball(p, 0.5, s * 1.5, 2.28, 0.24, nu=12, nv=8)


@part("DiscoBodyBall")
def _(p):
    # flat little mirrors all over the tummy
    cx, cz, r = 0.18, 1.3, 0.82
    for j in range(9):
        t = -1.25 + 2.5 * j / 8
        n = max(5, int(16 * cos(t)))
        for k in range(n):
            a = -1.35 + 2.7 * (k + 0.5) / n
            d = Vector((cos(a) * cos(t), sin(a) * cos(t), sin(t)))
            w = 1.22 * cos(t) / n * r * 1.0
            m = along(cx + r * d.x, r * d.y * 1.02, cz + r * d.z, tuple(d)) @ Matrix.Rotation(pi / 4, 4, "Z")
            p.lathe(0, 0, [(0, -0.06), (0.15, -0.06), (0.12, 0.05), (0, 0.05)], C, n=4, matrix=m)


@part("DiscoHeadGreen")
def _(p):
    egg(p, 0.15, 0, 2.75, 0.75, 0.8, 0.62, nu=24, nv=14)
    p.puff(0.2, -0.52, 2.45, 2.05, 0.52, 2.95, C, e=0.6)
    pair(lambda s: ball(p, 0.3, s * 0.42, 3.2, 0.32, nu=14, nv=10))
    pair(lambda s: ball(p, 1.85, s * 0.24, 2.95, 0.15, nu=10, nv=8))


@part("DiscoHeadJaw")
def _(p):
    p.puff(0.1, -0.46, 2.12, 1.9, 0.46, 2.48, C, e=0.6, rot=("Y", 8))


@part("DiscoHeadTooth")
def _(p):
    for s in (-1, 1):
        for k in range(5):
            cone(p, (0.75 + 0.27 * k, s * (0.5 - 0.02 * k), 2.56), (0, 0, -1), 0.09, 0.24, n=8)


@part("DiscoHeadShades")
def _(p):
    # star glasses
    import bmesh
    for s in (-1, 1):
        pts = []
        for k in range(10):
            a = pi / 2 + 2 * pi * k / 10
            r = 0.5 if k % 2 == 0 else 0.27
            pts.append((s * 0.45 + r * cos(a), 3.22 + r * sin(a)))
        slab(p, pts, 0.62, 0.78)
    p.box(0.64, -0.15, 3.16, 0.74, 0.15, 3.28, C, bevel=0.02)


@part("DiscoHeadSpike")
def _(p):
    for x, z, r in ((-0.35, 3.15, 0.2), (-0.62, 2.75, 0.22), (-0.8, 2.2, 0.24), (-0.9, 1.65, 0.24)):
        cone(p, (x, 0, z), (-0.8, 0, 0.7), r, 0.42, n=8)


@part("DiscoTailGreen")
def _(p):
    for k in range(9):
        t = k / 8
        ball(p, -0.7 - 1.5 * t, 0, 0.85 - 0.35 * t + 0.55 * t * t, 0.46 * (1 - t) + 0.1, nu=14, nv=10)


@part("DiscoExtraBall")
def _(p):
    # its own little mirror ball, over its head
    for j in range(7):
        t = -1.2 + 2.4 * j / 6
        n = max(4, int(12 * cos(t)))
        for k in range(n):
            a = 2 * pi * k / n
            d = Vector((cos(a) * cos(t), sin(a) * cos(t), sin(t)))
            m = along(0.2 + 0.42 * d.x, 0.42 * d.y, 4.35 + 0.42 * d.z, tuple(d)) @ Matrix.Rotation(pi / 4, 4, "Z")
            p.lathe(0, 0, [(0, -0.05), (0.14, -0.05), (0.115, 0.04), (0, 0.04)], C, n=4, matrix=m)
    ball(p, 0.2, 0, 4.35, 0.4, nu=14, nv=10)


feet("Disco", 0.2, 0.55, rx=0.55, ry=0.36, rz=0.24)


# ---- Cloudicorn: a cloud with a horn and a rainbow mane

@part("CloudBodyWhite")
def _(p):
    egg(p, -0.3, 0, 1.45, 1.05, 0.85, 0.75)
    for k in range(8):
        a = 2 * pi * k / 8
        ball(p, -0.3 + 0.9 * cos(a), 0.7 * sin(a), 1.3, 0.48, nu=14, nv=10)
    for x, y, z, r in ((-0.6, 0.35, 1.95, 0.5), (-0.6, -0.35, 1.95, 0.5), (0.0, 0, 2.0, 0.5), (-1.05, 0, 1.8, 0.45)):
        ball(p, x, y, z, r, nu=14, nv=10)
    for x in (0.35, -0.9):
        pair(lambda s: p.tube([(x, s * 0.45, 1.0), (x, s * 0.47, 0.4)], 0.23, C, n=10))


@part("CloudHeadWhite")
def _(p):
    p.tube([(0.35, 0, 1.75), (0.6, 0, 2.3), (0.72, 0, 2.75)], 0.42, C, n=14)
    egg(p, 0.85, 0, 2.95, 0.68, 0.72, 0.66, nu=26, nv=16)
    egg(p, 1.35, 0, 2.72, 0.42, 0.42, 0.34)
    for s in (-1, 1):
        cone(p, (0.6, s * 0.48, 3.35), (-0.1, s * 0.5, 1), 0.2, 0.52)


@part("CloudHeadGold")
def _(p):
    for k in range(7):
        t = k / 6
        m = along(1.05 + 0.32 * t, 0, 3.5 + 0.85 * t, (0.35, 0, 1))
        r = 0.2 * (1 - t) + 0.02
        p.lathe(0, 0, [(0, 0), (r, 0), (r * 1.15, 0.07), (r * 0.8, 0.17), (0, 0.17)], C, n=14, matrix=m)


for i, (tag, off) in enumerate((("ManeR", 0.3), ("ManeY", 0.1), ("ManeB", -0.1), ("ManeV", -0.3))):
    @part("CloudHead" + tag)
    def _(p, off=off, i=i):
        pts = [(1.05 - 0.1 * i, off * 0.6, 3.62), (0.55 - 0.1 * i, off, 3.78 - 0.04 * i), (0.1 - 0.12 * i, off * 1.6, 3.3), (-0.05 - 0.12 * i, off * 2.1, 2.6), (-0.2 - 0.1 * i, off * 2.5, 2.1)]
        p.tube(pts, 0.2, C, n=10)
        ball(p, *pts[0], 0.22, nu=10, nv=8)
        ball(p, *pts[-1], 0.22, nu=10, nv=8)

    @part("CloudTail" + tag)
    def _(p, off=off):
        pts = [(-1.3, off * 0.4, 1.75), (-1.75, off, 2.0), (-2.15, off * 1.6, 1.65), (-2.3, off * 2, 1.05)]
        p.tube(pts, 0.17, C, n=10)
        ball(p, *pts[-1], 0.19, nu=10, nv=8)


@part("CloudHeadPink")
def _(p):
    pair(lambda s: egg(p, 1.3, s * 0.5, 2.78, 0.08, 0.16, 0.11))
    pair(lambda s: egg(p, 1.75, s * 0.13, 2.8, 0.03, 0.05, 0.04))
    smile(p, 1.73, 2.62, 0.17, drop=0.08, r=0.035)


face("Cloud", 1.38, 0.4, 3.08, 0.22)
feet("Cloud", 0.38, 0.47, rx=0.3, ry=0.28, rz=0.2, quad=1.25)


# ---- Royal Drake: a young dragon with a crown and a cape

@part("DrakeBodyA")
def _(p):
    egg(p, -0.05, 0, 1.45, 0.85, 0.88, 1.05, nu=28, nv=16)
    for s in (-1, 1):
        egg(p, -0.1, s * 0.6, 0.72, 0.5, 0.38, 0.52)
        p.tube([(0.45, s * 0.7, 1.85), (0.85, s * 0.85, 1.55), (1.05, s * 0.6, 1.55)], 0.17, C, n=10)


@part("DrakeBodyGold")
def _(p):
    for k in range(5):
        z = 0.75 + 0.33 * k
        w = 0.62 * sin(pi * (0.22 + 0.13 * k + 0.08))
        egg(p, 0.5 + 0.2 * sin(pi * (k + 1) / 6), 0, z, 0.3, w, 0.2)


@part("DrakeHeadA")
def _(p):
    egg(p, 0.3, 0, 2.85, 0.88, 0.95, 0.78, nu=28, nv=16)
    p.puff(0.75, -0.52, 2.35, 1.6, 0.52, 2.88, C, e=0.8)
    for s in (-1, 1):
        # ears like little wings
        p.lathe(0, 0, [(0, 0), (0.22, 0.1), (0.26, 0.4), (0, 0.9)], C, n=8, matrix=along(0.0, s * 0.8, 2.9, (-0.6, s, 0.25)))


@part("DrakeHeadGold")
def _(p):
    # the crown: a band and five points
    p.lathe(0, 0, [(0.5, 0), (0.62, 0), (0.62, 0.26), (0.5, 0.26), (0.5, 0)], C, n=24, matrix=along(0.15, 0, 3.5, (-0.1, 0, 1)))
    for k in range(6):
        a = 2 * pi * k / 6
        cone(p, (0.13 + 0.56 * cos(a), 0.56 * sin(a), 3.7), (cos(a) * 0.25 - 0.1, sin(a) * 0.25, 1), 0.2, 0.48, n=4)
    for s in (-1, 1):
        pts = [(-0.1, s * 0.5, 3.3), (-0.5, s * 0.68, 3.5), (-0.85, s * 0.72, 3.85)]
        for k in range(7):
            t = k / 6
            q = [pts[0][i] * (1 - t) ** 2 + 2 * pts[1][i] * t * (1 - t) + pts[2][i] * t * t for i in range(3)]
            ball(p, *q, 0.19 * (1 - t) + 0.05, nu=10, nv=8)


@part("DrakeHeadGem")
def _(p):
    ball(p, 0.78, 0, 3.6, 0.13, nu=8, nv=6)
    for k in range(6):
        a = 2 * pi * k / 6
        ball(p, 0.05 + 0.7 * cos(a), 0.7 * sin(a), 4.2, 0.1, nu=8, nv=6)


@part("DrakeHeadDark")
def _(p):
    pair(lambda s: egg(p, 1.56, s * 0.2, 2.75, 0.05, 0.07, 0.06))
    smile(p, 1.6, 2.58, 0.34, drop=0.12, r=0.04)


@part("DrakeBodyCape")
def _(p):
    prof = []
    for k in range(9):
        y = -1.05 + 2.1 * k / 8
        p.tube([(-0.35 - 0.12 * cos(y), y * 0.6, 2.2), (-0.95 - 0.1 * (k % 2), y * 0.85, 1.4), (-1.35 - 0.16 * (k % 2), y * 1.1, 0.3)], 0.19, C, n=8)


@part("DrakeBodyTrim")
def _(p):
    for k in range(9):
        y = -1.05 + 2.1 * k / 8
        ball(p, -1.36 - 0.16 * (k % 2), y * 1.1, 0.26, 0.22, nu=10, nv=8)
    pts = [(0.62 * cos(a) + 0.02, 0.68 * sin(a), 2.2 - 0.05 * cos(a)) for a in [2 * pi * k / 20 for k in range(21)]]
    p.tube(pts, 0.17, C, n=10)


for tag, s in (("L", 1), ("R", -1)):
    @part("DrakeWing" + tag + "A")
    def _(p, s=s):
        root, elbow = (-0.6, s * 0.5, 2.0), (-0.95, s * 1.5, 3.0)
        p.tube([root, elbow], 0.14, C, n=10)
        for tip in ((-1.0, s * 2.65, 2.75), (-1.0, s * 2.35, 1.95), (-0.9, s * 1.6, 1.5)):
            p.tube([elbow, tuple((a + b) / 2 + (0, 0, 0.12)[i] for i, (a, b) in enumerate(zip(elbow, tip))), tip], 0.09, C, n=8)

    @part("DrakeWing" + tag + "Gold")
    def _(p, s=s):
        # the skin between the fingers
        import bmesh
        edge = [(-0.6, s * 0.5, 2.0), (-0.95, s * 1.5, 3.0), (-1.0, s * 2.65, 2.75), (-1.0, s * 2.4, 2.4), (-1.0, s * 2.35, 1.95), (-0.98, s * 1.95, 1.9), (-0.9, s * 1.6, 1.5), (-0.85, s * 1.1, 1.65)]
        bm = bmesh.new()
        a = [bm.verts.new((x + 0.05, y, z)) for x, y, z in edge]
        b = [bm.verts.new((x - 0.05, y, z)) for x, y, z in edge]
        bm.faces.new(a)
        bm.faces.new(list(reversed(b)))
        for i in range(len(edge)):
            j = (i + 1) % len(edge)
            bm.faces.new((a[i], b[i], b[j], a[j]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        p._take(bm, C)


@part("DrakeTailA")
def _(p):
    for k in range(10):
        t = k / 9
        ball(p, -0.6 - 1.7 * t, 0, 0.7 - 0.3 * sin(pi * t) + 0.75 * t * t, 0.42 * (1 - t) + 0.12, nu=14, nv=10)


@part("DrakeTailGold")
def _(p):
    p.lathe(0, 0, [(0, 0), (0.34, 0.3), (0, 0.75)], C, n=4, matrix=along(-2.25, 0, 1.15, (-0.7, 0, 1)))


face("Drake", 1.02, 0.45, 3.02, 0.24)
feet("Drake", 0.15, 0.58, rx=0.5, ry=0.34, rz=0.24)


# ================================================================== eggs

EGG = [(0, 0), (0.45, 0.06), (0.85, 0.35), (1.08, 0.85), (1.1, 1.3), (0.95, 1.85), (0.65, 2.35), (0.3, 2.65), (0, 2.72)]


def shell(z):
    for (r0, z0), (r1, z1) in zip(EGG, EGG[1:]):
        if z0 <= z <= z1:
            t = (z - z0) / max(z1 - z0, 1e-6)
            return r0 + (r1 - r0) * t
    return 0


@part("EggShell")
def _(p):
    p.lathe(0, 0, EGG, C, n=40)


@part("EggCosy")
def _(p):
    # a knitted jumper: zigzags and a band
    for z, amp in ((0.75, 0.14), (1.75, 0.12)):
        pts = []
        for k in range(49):
            a = 2 * pi * k / 48
            h = z + (amp if k % 4 < 2 else -amp) * (1 if k % 2 == 0 else 0)
            r = shell(h) + 0.02
            pts.append((r * cos(a), r * sin(a), h))
        p.tube(pts, 0.075, C, n=8)
    for z in (1.1, 1.42):
        ring(p, 0, 0, z, shell(z) + 0.01, 0.08, n=36)


@part("EggWild")
def _(p):
    for k in range(16):
        a = k * 2.4
        z = 0.35 + 2.0 * k / 15
        r = shell(z)
        s = 0.2 + 0.1 * (k % 3) / 2
        p.lathe(0, 0, [(0, -0.06), (s, -0.06), (s * 0.8, 0.05), (0, 0.07)], C, n=14, matrix=along(r * cos(a), r * sin(a), z, (cos(a), sin(a), (z - 1.1) * 0.45)))


@part("EggStar")
def _(p):
    import bmesh
    for k in range(14):
        a = k * 2.4
        z = 0.4 + 1.9 * k / 13
        r = shell(z)
        s = 0.2 + 0.1 * (k % 3) / 2
        m = along(r * cos(a), r * sin(a), z, (cos(a), sin(a), (z - 1.1) * 0.45))
        bm = bmesh.new()
        rim = []
        for j in range(10):
            b = 2 * pi * j / 10
            q = s if j % 2 == 0 else s * 0.45
            rim.append(bm.verts.new((q * cos(b), q * sin(b), -0.05)))
        top, low = bm.verts.new((0, 0, 0.08)), bm.verts.new((0, 0, -0.1))
        for j in range(10):
            bm.faces.new((rim[j], rim[(j + 1) % 10], top))
            bm.faces.new((rim[(j + 1) % 10], rim[j], low))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        p._take(bm, C, m)
    ring(p, 0, 0, 1.1, shell(1.1) + 0.03, 0.05, n=36)


# ---- the incubator in the lobby: two tiles wide, three nests under a lamp

@piece("critters", "crincuWood")
def _(p):
    p.box(0.4, 0.3, 0, 3.6, 7.7, 0.35, C, bevel=0.08)
    p.box(0.5, 0.4, 0.3, 3.5, 7.6, 2.1, C, bevel=0.12)
    p.box(0.4, 0.4, 2.0, 0.8, 7.6, 6.6, C, bevel=0.08)


@piece("critters", "crincuGold")
def _(p):
    p.box(0.35, 0.25, 2.05, 3.65, 7.75, 2.3, C, bevel=0.07)
    p.box(0.35, 0.3, 6.45, 1.0, 7.7, 6.75, C, bevel=0.07)
    for y in (1.6, 4, 6.4):
        ring(p, 2.1, y, 2.4, 0.95, 0.12, n=24)
        p.tube([(0.7, y, 6.2), (1.5, y, 6.4), (2.1, y, 6.05)], 0.08, C, n=8)
        p.lathe(2.1, y, [(0, 6.05), (0.2, 6.05), (0.6, 5.55), (0.62, 5.45), (0.5, 5.45), (0.1, 5.9), (0, 5.9)], C, n=20)
    for y in (1.6, 4, 6.4):
        p.lathe(0, 0, [(0, 0), (0.3, 0), (0.3, 0.06), (0, 0.1)], C, n=20, matrix=along(3.48, y, 1.2, (1, 0, 0)))


@piece("critters", "crincuStraw")
def _(p):
    for y in (1.6, 4, 6.4):
        for k in range(16):
            a = k * 2.4
            r = 0.62 + 0.12 * (k % 3)
            c, s = cos(a), sin(a)
            p.tube([(2.1 + r * c, y + r * s, 2.34 + 0.05 * (k % 4)), (2.1 + r * cos(a + 0.9), y + r * sin(a + 0.9), 2.5 + 0.05 * (k % 3))], 0.1, C, n=6)
        p.lathe(2.1, y, [(0, 2.3), (0.8, 2.3), (0.7, 2.45), (0, 2.4)], C, n=16)


@piece("critters", "crincuGlow")
def _(p):
    for y in (1.6, 4, 6.4):
        ball(p, 2.1, y, 5.55, 0.3, nu=14, nv=10)


for tag, y, deco in (("Cosy", 1.6, "EggCosy"), ("Wild", 4.0, "EggWild"), ("Star", 6.4, "EggStar")):
    @piece("critters", "crincu" + tag)
    def _(p, y=y):
        k = 0.78
        p.lathe(2.1, y, [(r * k, 2.4 + z * k) for r, z in EGG], C, n=32)

    @piece("critters", "crincu" + tag + "Deco")
    def _(p, y=y, tag=tag):
        k = 0.78
        if tag == "Cosy":
            for z in (0.8, 1.15, 1.75):
                ring(p, 2.1, y, 2.4 + z * k, shell(z) * k + 0.01, 0.06, n=30)
            for j in range(12):
                a = 2 * pi * j / 12
                ball(p, 2.1 + shell(1.45) * k * cos(a), y + shell(1.45) * k * sin(a), 2.4 + 1.45 * k, 0.08, nu=8, nv=6)
        else:
            n = 4 if tag == "Star" else 12
            for j in range(15):
                a = j * 2.4
                z = 0.4 + 1.9 * j / 14
                r = shell(z) * k
                s = (0.16 + 0.07 * (j % 3) / 2)
                p.lathe(0, 0, [(0, -0.05), (s, -0.05), (s * 0.75, 0.04), (0, 0.06)], C, n=n, matrix=along(2.1 + r * cos(a), y + r * sin(a), 2.4 + z * k, (cos(a), sin(a), (z - 1.1) * 0.45)))
