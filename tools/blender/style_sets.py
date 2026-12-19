# HABLOX furniture styles: Modern first, the other styles follow in this file.
#
# Every piece is cut into parts of one plain colour each ("modernSofaFabric",
# "modernSofaLegs", ...). The game paints the parts (shared/Furniture, `kit`),
# so one model can come in many colours.
#
# How to use: in Blender's Scripting tab, open this file and press Run.
# It makes its own scene called "HABLOX_Styles" and never touches others.
# run("modern") builds one style and writes its FBX and sizes.
#
# 1 unit = 1 stud, a tile is 4 studs. A piece faces +X: its back is at x = 0
# and (x, y) are studs from the corner of its first tile (y as in the game).
# A sofa or a shelf is two tiles long along y.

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

SCENE = "HABLOX_Styles"
OUT = os.path.expanduser("~/Desktop/HABLOX-assets/styles")
COSY, C, WHITE, Piece = SET1["COSY"], SET1["C"], SET1["WHITE"], SET1["Piece"]
pi, sin, cos = math.pi, math.sin, math.cos

PIECES = []  # (style, part name, builder)


def piece(style, name):
    def wrap(fn):
        PIECES.append((style, name, fn))
        return fn
    return wrap


# ------------------------------------------------------------------ helpers

def ball(p, x, y, z, r, squash=1.0, nu=14, nv=8):
    p.puff(x - r, y - r, z - r * squash, x + r, y + r, z + r * squash, C, e=1.0, nu=nu, nv=nv)


def cushion(p, x0, y0, z0, x1, y1, z1, soft=0.45, rot=None):
    p.puff(x0, y0, z0, x1, y1, z1, C, e=soft, rot=rot, nu=20, nv=10)


def legs(p, corners, top, r=0.09, splay=0.0, mid=(2.0, 2.0), foot=0.0):
    """A thin leg from each corner of the underside down to the floor,
    leaning outwards by `splay` studs."""
    for x, y in corners:
        dx, dy = x - mid[0], y - mid[1]
        n = math.hypot(dx, dy) or 1.0
        p.tube([(x, y, top), (x + dx / n * splay, y + dy / n * splay, foot)], r, C, n=8)


def slab(p, pts, x0, x1):
    """A flat shape drawn in (y, z), from x0 to x1 thick."""
    b = bmesh.new()
    front = [b.verts.new((x1, y, z)) for y, z in pts]
    back = [b.verts.new((x0, y, z)) for y, z in pts]
    b.faces.new(front)
    b.faces.new(back[::-1])
    for i in range(len(pts)):
        j = (i + 1) % len(pts)
        b.faces.new((front[j], front[i], back[i], back[j]))
    p._take(b, C)
    for f in list(p.bm.faces)[-(len(pts) + 2):]:
        f.smooth = False


# =================================================================== MODERN
# Clean lines, soft rounded cushions, thin metal legs, warm walnut.

# ---- sofa (two tiles long)

@piece("modern", "modernSofaBase")
def _(p):
    p.box(0.45, 0.4, 0.85, 3.5, 7.6, 1.5, C, bevel=0.12, seg=3)


@piece("modern", "modernSofaLegs")
def _(p):
    legs(p, [(0.8, 0.8), (3.15, 0.8), (0.8, 7.2), (3.15, 7.2)], 0.9, r=0.1, splay=0.18, mid=(2.0, 4.0))


@piece("modern", "modernSofaFabric")
def _(p):
    for y0 in (0.95, 4.05):  # seat and back, one pair for each person
        cushion(p, 1.0, y0, 1.45, 3.68, y0 + 3.0, 2.8)
        cushion(p, 0.3, y0, 1.6, 1.42, y0 + 3.0, 5.1, soft=0.5, rot=("Y", -7))
    for y0 in (0.3, 7.05):  # arms
        cushion(p, 0.35, y0, 1.35, 3.62, y0 + 0.68, 3.7, soft=0.4)


@piece("modern", "modernSofaPillow")
def _(p):
    cushion(p, 1.25, 1.1, 2.75, 1.95, 2.45, 4.1, soft=0.55, rot=(("Y", -18), ("Z", 12)))
    cushion(p, 1.25, 5.7, 2.75, 1.9, 6.9, 3.95, soft=0.55, rot=(("Y", -18), ("Z", -10)))


# ---- armchair

@piece("modern", "modernArmchairLegs")
def _(p):
    legs(p, [(0.95, 0.95), (3.05, 0.95), (0.95, 3.05), (3.05, 3.05)], 1.2, r=0.11, splay=0.3)
    p.box(0.7, 0.7, 1.05, 3.3, 3.3, 1.35, C, bevel=0.1)


@piece("modern", "modernArmchairFabric")
def _(p):
    cushion(p, 1.0, 0.95, 1.3, 3.62, 3.05, 2.8)
    cushion(p, 0.35, 0.8, 1.5, 1.45, 3.2, 5.2, soft=0.5, rot=("Y", -8))
    for y0 in (0.35, 3.02):
        cushion(p, 0.45, y0, 1.3, 3.5, y0 + 0.63, 3.75, soft=0.4)


@piece("modern", "modernArmchairPillow")
def _(p):
    cushion(p, 1.25, 1.35, 2.75, 1.95, 2.65, 4.05, soft=0.55, rot=("Y", -18))


# ---- dining chair

@piece("modern", "modernChairLegs")
def _(p):
    legs(p, [(1.25, 1.25), (2.75, 1.25), (1.25, 2.75), (2.75, 2.75)], 2.35, r=0.1, splay=0.55)
    for y in (1.3, 2.7):  # the bars that carry the back
        p.tube([(1.2, y, 2.4), (0.95, y, 3.4), (0.85, y, 4.6)], 0.07, C, n=6)
    p.box(1.15, 1.15, 2.2, 2.85, 2.85, 2.38, C, bevel=0.05)


@piece("modern", "modernChairShell")
def _(p):
    cushion(p, 0.95, 0.85, 2.32, 3.3, 3.15, 2.82, soft=0.5)
    cushion(p, 0.62, 0.9, 3.5, 1.12, 3.1, 5.6, soft=0.5, rot=("Y", -8))


# ---- dining table (two tiles long)

@piece("modern", "modernTableTop")
def _(p):
    p.box(0.4, 0.3, 4.0, 3.6, 7.7, 4.32, C, bevel=0.14, seg=3)


@piece("modern", "modernTableLegs")
def _(p):
    for y in (1.1, 6.9):  # a trestle at each end
        p.tube([(0.7, y, 0.0), (1.0, y, 4.0)], 0.1, C, n=8)
        p.tube([(3.3, y, 0.0), (3.0, y, 4.0)], 0.1, C, n=8)
        p.tube([(0.78, y, 1.0), (3.22, y, 1.0)], 0.07, C, n=6)
    p.tube([(2.0, 1.1, 1.0), (2.0, 6.9, 1.0)], 0.07, C, n=6)


# ---- round coffee table

@piece("modern", "modernCoffeeTop")
def _(p):
    p.lathe(2.0, 2.0, [(0, 1.9), (1.5, 1.9), (1.58, 1.98), (1.58, 2.1), (1.5, 2.18), (0, 2.18)], C, n=28)
    p.lathe(2.0, 2.0, [(0, 0.7), (1.0, 0.7), (1.04, 0.76), (1.0, 0.82), (0, 0.82)], C, n=22)  # a small shelf below


@piece("modern", "modernCoffeeLegs")
def _(p):
    for k in range(3):
        a = 2 * pi * k / 3 + 0.5
        p.tube([(2.0 + 1.2 * cos(a), 2.0 + 1.2 * sin(a), 1.92), (2.0 + 1.0 * cos(a), 2.0 + 1.0 * sin(a), 0.76), (2.0 + 1.3 * cos(a), 2.0 + 1.3 * sin(a), 0.0)], 0.07, C, n=6)


@piece("modern", "modernCoffeeDecor")
def _(p):
    # a short vase and a stack of two books
    p.lathe(1.6, 2.4, [(0, 2.18), (0.22, 2.18), (0.3, 2.45), (0.24, 2.85), (0.13, 3.0), (0.16, 3.12), (0, 3.12)], C, n=12)
    p.box(2.0, 1.25, 2.18, 2.75, 1.85, 2.32, C, bevel=0.03)
    p.box(2.05, 1.3, 2.32, 2.65, 1.78, 2.44, C, bevel=0.03)


# ---- arc floor lamp

@piece("modern", "modernLampBase")
def _(p):
    p.lathe(0.95, 2.0, [(0, 0), (0.8, 0), (0.85, 0.1), (0.85, 0.3), (0.78, 0.38), (0, 0.38)], C, n=22)


@piece("modern", "modernLampArm")
def _(p):
    pts = [(0.95, 2.0, 0.38), (0.95, 2.0, 5.2)]
    for i in range(1, 11):  # the arc
        a = pi * i / 10 * 0.62
        pts.append((0.95 + 1.9 * (1 - cos(a)), 2.0, 5.2 + 3.1 * sin(a) * 1.02))
    p.tube(pts, 0.075, C, n=8)
    p.lathe(0.95, 2.0, [(0.11, 0.38), (0.14, 0.5), (0.14, 0.9), (0.11, 1.0)], C, n=10)


def lamp_tip():
    a = pi * 0.62
    return 0.95 + 1.9 * (1 - cos(a)), 5.2 + 3.1 * sin(a) * 1.02


@piece("modern", "modernLampShade")
def _(p):
    x, z = lamp_tip()
    p.lathe(x + 0.25, 2.0, [(0.1, z + 0.12), (0.5, z + 0.02), (0.9, z - 0.4), (1.02, z - 0.95), (0.96, z - 0.95), (0.84, z - 0.45), (0.46, z - 0.08), (0.1, z + 0.02)], C, n=24)


@piece("modern", "modernLampGlow")
def _(p):
    x, z = lamp_tip()
    ball(p, x + 0.25, 2.0, z - 0.62, 0.36)


# ---- open shelf (two tiles long, stands against the wall)

SHELF_Z = (0.45, 3.3, 6.15, 9.0)


@piece("modern", "modernShelfFrame")
def _(p):
    for x in (0.42, 1.92):
        for y in (0.5, 7.5):
            p.box(x - 0.07, y - 0.07, 0, x + 0.07, y + 0.07, 9.3, C, bevel=0.02)
    for y in (0.5, 7.5):
        p.box(0.42, y - 0.05, 9.2, 1.92, y + 0.05, 9.3, C, bevel=0.02)
        p.tube([(0.42, y, 0.5), (1.92, y, 3.3)], 0.035, C, n=5)  # a thin cross brace


@piece("modern", "modernShelfBoards")
def _(p):
    for z in SHELF_Z:
        p.box(0.32, 0.42, z, 2.02, 7.58, z + 0.2, C, bevel=0.05)


def books(p, y, z, heights, lean=None):
    for i, h in enumerate(heights):
        w = 0.24 + 0.06 * (i % 3)
        rot = ("X", lean) if lean and i == len(heights) - 1 else None
        p.box(0.6, y, z + 0.2, 1.75 - 0.12 * (i % 2), y + w, z + 0.2 + h, C, bevel=0.03, rot=rot)
        y += w + 0.03


@piece("modern", "modernShelfBooksA")
def _(p):
    books(p, 0.8, SHELF_Z[1], [1.9, 2.2, 1.7, 2.0, 1.8], lean=-12)
    books(p, 4.6, SHELF_Z[2], [2.0, 1.75, 2.15, 1.9])
    p.box(0.6, 4.4, SHELF_Z[0] + 0.2, 1.8, 6.9, SHELF_Z[0] + 1.7, C, bevel=0.1)  # a storage box


@piece("modern", "modernShelfBooksB")
def _(p):
    books(p, 5.0, SHELF_Z[1], [1.6, 2.1, 1.85])
    books(p, 0.85, SHELF_Z[2], [1.7, 2.1, 1.9, 1.6], lean=-14)
    for i in range(3):  # books lying flat
        p.box(0.65, 1.0 + 0.06 * i, SHELF_Z[0] + 0.2 + 0.3 * i, 1.75, 2.9 - 0.08 * i, SHELF_Z[0] + 0.47 + 0.3 * i, C, bevel=0.03)


@piece("modern", "modernShelfDecor")
def _(p):
    p.lathe(1.15, 3.6, [(0, 3.5), (0.3, 3.5), (0.46, 3.9), (0.42, 4.6), (0.2, 5.0), (0.2, 5.25), (0.27, 5.32), (0, 5.32)], C, n=14)
    p.lathe(1.15, 3.2, [(0, 9.2), (0.42, 9.2), (0.5, 9.55), (0.5, 10.0), (0, 10.0)], C, n=14)  # the pot on top
    ball(p, 1.15, 3.75, 6.75, 0.4)


@piece("modern", "modernShelfLeaf")
def _(p):
    for k in range(7):
        a = 2 * pi * k / 7
        p.leaf((1.15, 3.2, 9.95), a, 1.25 + 0.25 * (k % 2), 0.42, 1.2, 1.0 + 0.5 * (k % 2), C)


# ---- rug (two by two tiles)

@piece("modern", "modernRugBase")
def _(p):
    p.box(0.3, 0.3, 0, 7.7, 7.7, 0.16, C, bevel=0.07)


def outline(p, x0, y0, x1, y1, w, z=0.2):
    p.box(x0, y0, 0.05, x1, y0 + w, z, C, bevel=0.02)
    p.box(x0, y1 - w, 0.05, x1, y1, z, C, bevel=0.02)
    p.box(x0, y0, 0.05, x0 + w, y1, z, C, bevel=0.02)
    p.box(x1 - w, y0, 0.05, x1, y1, z, C, bevel=0.02)


@piece("modern", "modernRugLinesA")
def _(p):
    outline(p, 0.9, 0.9, 5.3, 5.3, 0.26)


@piece("modern", "modernRugLinesB")
def _(p):
    outline(p, 2.7, 2.7, 7.1, 7.1, 0.26)
    p.lathe(4.0, 4.0, [(0, 0.05), (0.62, 0.05), (0.62, 0.2), (0, 0.2)], C, n=24)


# ---- plant on a stand

@piece("modern", "modernPlantStand")
def _(p):
    for k in range(3):
        a = 2 * pi * k / 3 + 0.4
        p.tube([(2.0 + 0.72 * cos(a), 2.0 + 0.72 * sin(a), 1.75), (2.0 + 1.05 * cos(a), 2.0 + 1.05 * sin(a), 0.0)], 0.085, C, n=7)
    p.lathe(2.0, 2.0, [(0.66, 1.05), (0.8, 1.05), (0.8, 1.2), (0.66, 1.2), (0.66, 1.05)], C, n=20)
    # the trunk
    p.tube([(2.0, 2.0, 2.7), (2.08, 2.05, 4.2), (1.95, 1.95, 5.7), (2.03, 2.0, 7.3)], 0.1, C, n=7)


@piece("modern", "modernPlantPot")
def _(p):
    p.lathe(2.0, 2.0, [(0, 1.15), (0.6, 1.15), (0.74, 1.3), (0.86, 2.75), (0.9, 2.9), (0.78, 2.9), (0.74, 2.72), (0, 2.72)], C, n=22)


@piece("modern", "modernPlantLeaf")
def _(p):
    k = 0
    for z in (3.7, 4.5, 5.3, 6.1, 6.8, 7.3):
        for _ in range(2):
            a = k * 2.4  # the golden angle keeps the leaves apart
            size = 1.0 - 0.06 * (k // 2)
            p.leaf((2.0, 2.0, z), a, 1.75 * size, 1.05 * size, 0.9, 0.75, C)
            k += 1
    p.leaf((2.0, 2.0, 7.3), 0.6, 1.3, 0.8, 1.5, 0.3, C)


# ---- sideboard (two tiles long)

@piece("modern", "modernSideboardBody")
def _(p):
    p.box(0.4, 0.35, 1.1, 2.3, 7.65, 3.7, C, bevel=0.1, seg=3)


@piece("modern", "modernSideboardDoors")
def _(p):
    for i in range(3):
        y0 = 0.55 + i * 2.33
        p.box(2.26, y0, 1.32, 2.4, y0 + 2.23, 3.48, C, bevel=0.05)


@piece("modern", "modernSideboardMetal")
def _(p):
    legs(p, [(0.75, 0.8), (1.95, 0.8), (0.75, 7.2), (1.95, 7.2)], 1.15, r=0.09, splay=0.22, mid=(1.35, 4.0))
    for i in range(3):  # a slim handle on every door
        y = 0.55 + i * 2.33 + (1.9 if i != 1 else 1.1)
        p.tube([(2.46, y, 2.0), (2.46, y, 2.8)], 0.05, C, n=6)
    # a tray and a small sculpture on top
    p.lathe(1.35, 5.9, [(0, 3.7), (0.6, 3.7), (0.66, 3.8), (0.6, 3.82), (0, 3.78)], C, n=18)
    p.lathe(1.35, 2.0, [(0.42, 4.25), (0.52, 4.3), (0.52, 4.42), (0.42, 4.47), (0.42, 4.25)], C, n=18,
            matrix=Matrix.Translation((0, 0, 0.35)) @ Matrix.Rotation(math.radians(90), 4, "X") @ Matrix.Translation((0, 0, -4.36)))
    p.box(1.15, 1.8, 3.7, 1.55, 2.2, 3.95, C, bevel=0.04)


# ---- standing mirror

ARCH = [(0.95, 0.12)] + [(2.0 + 1.05 * cos(pi - pi * i / 14), 6.0 + 1.05 * sin(pi * i / 14)) for i in range(15)] + [(3.05, 0.12)]


@piece("modern", "modernMirrorFrame")
def _(p):
    # the mirror leans back a little against its stand
    lean = lambda y, z: (0.95 - z * 0.07, y, z)
    p.tube([lean(y, z) for y, z in ARCH], 0.13, C, n=8)
    p.tube([lean(0.95, 0.12), lean(3.05, 0.12)], 0.13, C, n=8)
    p.tube([(0.6, 2.0, 5.0), (0.25, 2.0, 0.0)], 0.07, C, n=6)  # the prop behind


@piece("modern", "modernMirrorGlass")
def _(p):
    b = bmesh.new()
    pts = ARCH
    front = [b.verts.new((0.95 - z * 0.07 + 0.04, y, z)) for y, z in pts]
    back = [b.verts.new((0.95 - z * 0.07 - 0.04, y, z)) for y, z in pts]
    b.faces.new(front)
    b.faces.new(back[::-1])
    for i in range(len(pts)):
        j = (i + 1) % len(pts)
        b.faces.new((front[j], front[i], back[i], back[j]))
    p._take(b, C)


# ============================================================= SCANDINAVIAN
# Style sheet (from reading about the real style; the designs are our own):
#   light birch wood, white and pale grey, wool and sheepskin; round tapered
#   legs that splay outwards; spindle backs; soft round shapes; one plant and
#   a woven basket; nothing shiny. Lighter and airier than Modern.

def round_legs(p, cx, cy, r, top, n=4, splay=0.35, thick=0.1, turn=pi / 4):
    for k in range(n):
        a = turn + 2 * pi * k / n
        p.tube([(cx + r * cos(a), cy + r * sin(a), top), (cx + (r + splay) * cos(a), cy + (r + splay) * sin(a), 0.0)], thick, C, n=8)
        p.tube([(cx + r * cos(a), cy + r * sin(a), top), (cx + (r + splay * 0.5) * cos(a), cy + (r + splay * 0.5) * sin(a), top * 0.5)], thick * 1.25, C, n=8)


# ---- sofa (two tiles long): a wooden frame you can see, loose cushions

@piece("scandi", "scandiSofaWood")
def _(p):
    p.box(0.5, 0.45, 1.25, 3.45, 7.55, 1.55, C, bevel=0.08)
    for x, y in ((0.75, 0.7), (3.2, 0.7), (0.75, 7.3), (3.2, 7.3)):
        dx = -0.18 if x < 2 else 0.18
        p.tube([(x, y, 1.3), (x + dx, y, 0.0)], 0.11, C, n=8)
    for y in (0.45, 7.4):  # arm frames with three slats
        y1 = y + 0.15
        p.box(0.5, y, 1.5, 0.68, y1, 3.5, C, bevel=0.04)
        p.box(3.27, y, 1.5, 3.45, y1, 3.5, C, bevel=0.04)
        p.box(0.4, y - 0.05, 3.45, 3.55, y1 + 0.05, 3.68, C, bevel=0.06)
        for x in (1.25, 1.95, 2.65):
            p.box(x, y + 0.03, 1.5, x + 0.14, y1 - 0.03, 3.5, C, bevel=0.03)
    for y in (0.7, 2.35, 4.0, 5.65, 7.3):  # the back rail
        p.tube([(0.62, y, 1.5), (0.3, y, 4.6)], 0.07, C, n=6)
    p.tube([(0.28, 0.5, 4.65), (0.28, 7.5, 4.65)], 0.11, C, n=8)


@piece("scandi", "scandiSofaFabric")
def _(p):
    for y0 in (0.72, 4.02):
        cushion(p, 0.95, y0, 1.5, 3.6, y0 + 3.26, 2.75)
        cushion(p, 0.5, y0, 2.1, 1.5, y0 + 3.26, 4.95, soft=0.5, rot=("Y", -8))


@piece("scandi", "scandiSofaThrow")
def _(p):
    # a folded wool blanket over one arm and a round pillow
    p.box(0.9, 7.2, 2.6, 2.9, 7.75, 3.8, C, bevel=0.12, seg=3)
    p.box(0.9, 7.3, 3.7, 2.9, 7.2 + 0.2, 3.82, C, bevel=0.05)
    p.puff(1.2, 1.0, 2.7, 1.85, 2.4, 4.1, C, e=1.0, rot=("Y", -15), nu=16, nv=8)


# ---- spindle chair

def chair_arc(r, z, lean, a0=-62, a1=62, n=9):
    pts = []
    for i in range(n):
        a = math.radians(a0 + (a1 - a0) * i / (n - 1))
        pts.append((2.05 - r * cos(a) - lean, 2.0 + r * sin(a), z))
    return pts


@piece("scandi", "scandiChairWood")
def _(p):
    p.lathe(2.05, 2.0, [(0, 2.25), (1.05, 2.25), (1.16, 2.33), (1.16, 2.45), (1.05, 2.52), (0, 2.52)], C, n=24)
    round_legs(p, 2.05, 2.0, 0.72, 2.3, splay=0.45, thick=0.085)
    low, high = chair_arc(0.98, 2.5, 0.0, n=7), chair_arc(1.12, 5.3, 0.3, n=7)
    for a, b in zip(low, high):
        p.tube([a, b], 0.055, C, n=6)
    p.tube(chair_arc(1.12, 5.3, 0.3, a0=-70, a1=70, n=13), 0.12, C, n=8)


@piece("scandi", "scandiChairPad")
def _(p):
    p.lathe(2.1, 2.0, [(0, 2.5), (0.92, 2.5), (1.0, 2.6), (0.9, 2.72), (0, 2.76)], C, n=20)


# ---- round dining table

@piece("scandi", "scandiTableTop")
def _(p):
    p.lathe(2.0, 2.0, [(0, 4.0), (1.72, 4.0), (1.82, 4.08), (1.82, 4.22), (1.74, 4.3), (0, 4.3)], C, n=32)


@piece("scandi", "scandiTableLegs")
def _(p):
    round_legs(p, 2.0, 2.0, 1.05, 4.02, splay=0.5, thick=0.1)
    p.lathe(2.0, 2.0, [(0, 3.82), (1.25, 3.82), (1.25, 4.0), (0, 4.0)], C, n=20)


@piece("scandi", "scandiTableDecor")
def _(p):
    # a little vase with a twig, and a cup
    p.lathe(1.75, 2.2, [(0, 4.3), (0.2, 4.3), (0.3, 4.6), (0.24, 5.0), (0.1, 5.2), (0.12, 5.3), (0, 5.3)], C, n=12)
    p.lathe(2.5, 1.6, [(0, 4.3), (0.17, 4.3), (0.2, 4.62), (0.15, 4.62), (0.13, 4.36), (0, 4.36)], C, n=10)


@piece("scandi", "scandiTableLeaf")
def _(p):
    p.tube([(1.75, 2.2, 5.25), (1.7, 2.25, 6.0), (1.82, 2.1, 6.6)], 0.03, C, n=5)
    for i, z in enumerate((5.7, 6.05, 6.4, 6.65)):
        p.leaf((1.74 + 0.03 * i, 2.2 - 0.03 * i, z), i * 2.4, 0.5, 0.26, 0.5, 0.1, C)


# ---- tripod floor lamp

@piece("scandi", "scandiLampLegs")
def _(p):
    for k in range(3):
        a = 2 * pi * k / 3 + 0.3
        p.tube([(2.0 + 0.12 * cos(a), 2.0 + 0.12 * sin(a), 6.3), (2.0 + 1.25 * cos(a), 2.0 + 1.25 * sin(a), 0.0)], 0.09, C, n=8)
    p.lathe(2.0, 2.0, [(0, 6.1), (0.24, 6.1), (0.26, 6.3), (0.16, 6.45), (0.1, 7.2), (0, 7.2)], C, n=12)
    p.lathe(2.0, 2.0, [(0.45, 3.0), (0.52, 3.0), (0.52, 3.1), (0.45, 3.1), (0.45, 3.0)], C, n=14)


@piece("scandi", "scandiLampShade")
def _(p):
    p.lathe(2.0, 2.0, [(0.1, 9.0), (0.95, 9.0), (1.2, 6.9), (1.12, 6.9), (0.9, 8.86), (0.1, 8.9)], C, n=28)
    ball(p, 2.0, 2.0, 7.7, 0.45)


# ---- leaning ladder shelf

@piece("scandi", "scandiShelfWood")
def _(p):
    for y in (0.75, 3.25):
        p.tube([(2.25, y, 0.0), (0.45, y, 9.2)], 0.1, C, n=8)
    for i, z in enumerate((1.3, 3.5, 5.6, 7.6)):
        deep = 1.75 - 0.34 * i
        back = 2.25 - z * (1.8 / 9.2)
        p.box(back - 0.25, 0.75, z, back + deep, 3.25, z + 0.16, C, bevel=0.05)
        p.box(back - 0.25, 0.75, z, back - 0.12, 3.25, z + 0.5, C, bevel=0.04)


def shelf_back(z):
    return 2.25 - z * (1.8 / 9.2)


@piece("scandi", "scandiShelfDecor")
def _(p):
    x = shelf_back(1.3) + 0.2
    p.box(x, 1.0, 1.46, x + 1.1, 2.3, 2.5, C, bevel=0.1)  # a storage box
    x = shelf_back(3.5) + 0.25
    books(p, 0.95, 3.46, [1.45, 1.7, 1.3, 1.55])
    x = shelf_back(5.6) + 0.45
    p.lathe(x + 0.2, 1.4, [(0, 5.76), (0.3, 5.76), (0.42, 6.1), (0.3, 6.6), (0.16, 6.75), (0, 6.75)], C, n=12)
    p.box(x - 0.05, 2.0, 5.76, x + 0.12, 3.0, 7.0, C, bevel=0.03, rot=("Y", -8))  # a picture frame
    x = shelf_back(7.6) + 0.3
    p.lathe(x + 0.1, 2.0, [(0, 7.76), (0.36, 7.76), (0.44, 8.05), (0.44, 8.4), (0, 8.4)], C, n=14)


@piece("scandi", "scandiShelfLeaf")
def _(p):
    x = shelf_back(7.6) + 0.4
    for k in range(7):
        p.leaf((x, 2.0, 8.35), 2 * pi * k / 7, 1.0 + 0.3 * (k % 2), 0.36, 1.0, 1.2, C)


# ---- round rug (two by two tiles)

@piece("scandi", "scandiRugBase")
def _(p):
    p.lathe(4.0, 4.0, [(0, 0), (3.55, 0), (3.65, 0.06), (3.6, 0.15), (0, 0.15)], C, n=48)


@piece("scandi", "scandiRugRing")
def _(p):
    for r0, r1 in ((3.0, 3.25), (1.9, 2.1), (0.0, 0.8)):
        p.lathe(4.0, 4.0, [(r0, 0.05), (r1, 0.05), (r1, 0.19), (r0, 0.19), (r0, 0.05)], C, n=48)


# ---- three-leg stool

@piece("scandi", "scandiStoolWood")
def _(p):
    p.lathe(2.0, 2.0, [(0, 2.3), (0.95, 2.3), (1.05, 2.4), (1.05, 2.52), (0.95, 2.6), (0, 2.6)], C, n=24)
    round_legs(p, 2.0, 2.0, 0.6, 2.35, n=3, splay=0.5, thick=0.09, turn=0.5)


@piece("scandi", "scandiStoolFleece")
def _(p):
    # a sheepskin thrown over the seat
    p.puff(1.0, 0.95, 2.5, 3.0, 3.05, 2.95, C, e=1.0, nu=18, nv=8)
    p.puff(2.3, 1.3, 1.9, 3.2, 2.7, 2.8, C, e=0.8, nu=14, nv=8)


# ---- bench with a basket (two tiles long)

@piece("scandi", "scandiBenchWood")
def _(p):
    p.box(0.7, 0.4, 2.1, 3.3, 7.6, 2.4, C, bevel=0.1, seg=2)
    for x, y in ((1.0, 0.9), (3.0, 0.9), (1.0, 7.1), (3.0, 7.1)):
        dx = -0.2 if x < 2 else 0.2
        dy = -0.2 if y < 4 else 0.2
        p.tube([(x, y, 2.15), (x + dx, y + dy, 0.0)], 0.11, C, n=8)
    p.tube([(2.0, 0.8, 0.9), (2.0, 7.2, 0.9)], 0.07, C, n=6)
    for y in (0.8, 7.2):
        p.tube([(0.9, y, 0.9), (3.1, y, 0.9)], 0.07, C, n=6)


@piece("scandi", "scandiBenchPad")
def _(p):
    cushion(p, 0.8, 0.55, 2.35, 3.2, 5.0, 2.85, soft=0.5)
    p.puff(0.9, 5.4, 2.35, 3.1, 7.4, 3.35, C, e=1.0, nu=16, nv=8)  # a round pillow


@piece("scandi", "scandiBenchBasket")
def _(p):
    p.lathe(2.0, 2.4, [(0, 0.0), (0.85, 0.0), (1.0, 0.25), (1.05, 1.5), (0.95, 1.5), (0.9, 0.3), (0, 0.2)], C, n=20)
    for z in (0.5, 0.85, 1.2):
        p.lathe(2.0, 2.4, [(1.02, z), (1.09, z + 0.07), (1.02, z + 0.14), (1.02, z)], C, n=20)


# ---- plant in a woven basket

@piece("scandi", "scandiPlantBasket")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.85, 0.0), (1.05, 0.3), (1.1, 2.0), (1.0, 2.15), (0.92, 2.0), (0, 1.9)], C, n=22)
    for z in (0.45, 0.85, 1.25, 1.65):
        p.lathe(2.0, 2.0, [(1.06, z), (1.14, z + 0.08), (1.06, z + 0.16), (1.06, z)], C, n=22)


@piece("scandi", "scandiPlantLeaf")
def _(p):
    for k in range(11):
        a = k * 2.4
        long = 2.6 + 0.9 * (k % 3)
        p.leaf((2.0, 2.0, 1.9), a, long * 0.62, 0.5, long, 0.9 + 0.5 * (k % 2), C)


# ---- chest of drawers (two tiles long)

@piece("scandi", "scandiDresserBody")
def _(p):
    p.box(0.4, 0.4, 1.3, 2.3, 7.6, 4.4, C, bevel=0.14, seg=3)
    for i in range(2):
        for j in range(3):
            y0 = 0.62 + j * 2.3
            z0 = 1.55 + i * 1.4
            p.box(2.26, y0, z0, 2.4, y0 + 2.16, z0 + 1.25, C, bevel=0.05)


@piece("scandi", "scandiDresserWood")
def _(p):
    for x, y in ((0.8, 0.9), (1.95, 0.9), (0.8, 7.1), (1.95, 7.1)):
        dy = -0.22 if y < 4 else 0.22
        p.tube([(x, y, 1.35), (x, y + dy, 0.0)], 0.11, C, n=8)
    for i in range(2):
        for j in range(3):
            ball(p, 2.46, 1.7 + j * 2.3, 2.18 + i * 1.4, 0.13, nu=10, nv=6)
    p.box(0.35, 0.35, 4.36, 2.38, 7.65, 4.52, C, bevel=0.06)  # the wooden top
    # a candle holder and a bowl on top
    p.lathe(1.3, 6.2, [(0, 4.52), (0.5, 4.52), (0.62, 4.75), (0.55, 4.78), (0.45, 4.6), (0, 4.6)], C, n=16)
    p.lathe(1.3, 1.8, [(0, 4.52), (0.28, 4.52), (0.1, 4.62), (0.08, 5.3), (0.16, 5.36), (0, 5.36)], C, n=12)


# ======================================================= MID-CENTURY MODERN
# From tools/blender/style-sheets.md: everything floats on splayed tapered
# peg legs with brass caps, so the floor shows underneath; warm teak; kidney
# and shell shapes; mustard, burnt orange and teal.

def peg(p, x, y, top, dx=0.0, dy=0.0, thick=0.13):
    """A tapered wooden peg leg leaning by (dx, dy), down to the brass cap."""
    p.tube([(x, y, top), (x + dx * 0.5, y + dy * 0.5, top * 0.5)], thick, C, n=8)
    p.tube([(x + dx * 0.45, y + dy * 0.45, top * 0.55), (x + dx * 0.88, y + dy * 0.88, top * 0.12)], thick * 0.72, C, n=8)


def cap(p, x, y, top, dx=0.0, dy=0.0, thick=0.13):
    p.tube([(x + dx * 0.86, y + dy * 0.86, top * 0.14), (x + dx, y + dy, 0.0)], thick * 0.6, C, n=8)


def plate(p, pts, z0, z1):
    """A flat shape drawn in (x, y), from z0 to z1 thick."""
    b = bmesh.new()
    top = [b.verts.new((x, y, z1)) for x, y in pts]
    bot = [b.verts.new((x, y, z0)) for x, y in pts]
    b.faces.new(top)
    b.faces.new(bot[::-1])
    for i in range(len(pts)):
        j = (i + 1) % len(pts)
        b.faces.new((top[i], top[j], bot[j], bot[i]))
    p._take(b, C)


def tilt(axis, deg, zc):
    return Matrix.Translation((0, 0, zc)) @ Matrix.Rotation(math.radians(deg), 4, axis) @ Matrix.Translation((0, 0, -zc))


def four(fn, p, pts, top, splay, mid, **kw):
    for x, y in pts:
        dx, dy = x - mid[0], y - mid[1]
        n = math.hypot(dx, dy) or 1.0
        fn(p, x, y, top, dx / n * splay, dy / n * splay, **kw)


# ---- sofa (two tiles long): long, low and lifted on six legs

MCM_SOFA_LEGS = [(0.85, 0.8), (3.1, 0.8), (0.85, 4.0), (3.1, 4.0), (0.85, 7.2), (3.1, 7.2)]


@piece("mcm", "mcmSofaWood")
def _(p):
    p.box(0.5, 0.4, 1.5, 3.45, 7.6, 1.85, C, bevel=0.1)
    four(peg, p, MCM_SOFA_LEGS, 1.55, 0.4, (2.0, 4.0))
    for y in (0.4, 7.42):  # thin wooden arm rails
        p.box(0.6, y, 3.15, 3.4, y + 0.18, 3.38, C, bevel=0.07)
        p.tube([(3.2, y + 0.09, 1.8), (3.25, y + 0.09, 3.2)], 0.08, C, n=6)
        p.tube([(0.8, y + 0.09, 1.8), (0.7, y + 0.09, 3.2)], 0.08, C, n=6)


@piece("mcm", "mcmSofaMetal")
def _(p):
    four(cap, p, MCM_SOFA_LEGS, 1.55, 0.4, (2.0, 4.0))


@piece("mcm", "mcmSofaFabric")
def _(p):
    for y0 in (0.68, 2.92, 5.16):  # three tight cushions
        p.box(1.0, y0, 1.8, 3.5, y0 + 2.16, 2.55, C, bevel=0.14, seg=3)
        p.box(0.45, y0, 2.35, 1.1, y0 + 2.16, 4.5, C, bevel=0.14, seg=3, rot=("Y", -9))


@piece("mcm", "mcmSofaButtons")
def _(p):
    for y0 in (0.68, 2.92, 5.16):
        for dy in (0.6, 1.56):
            ball(p, 1.08, y0 + dy, 3.75, 0.1, nu=8, nv=5)
    p.puff(1.2, 6.0, 2.5, 1.8, 7.2, 3.7, C, e=0.6, rot=("Y", -15), nu=14, nv=8)  # a bolster pillow


# ---- open-arm lounge chair

MCM_CHAIR_LEGS = [(1.0, 0.85), (3.1, 0.85), (1.0, 3.15), (3.1, 3.15)]


@piece("mcm", "mcmArmchairWood")
def _(p):
    four(peg, p, MCM_CHAIR_LEGS, 1.6, 0.4, (2.0, 2.0), thick=0.12)
    for y in (0.72, 3.28):  # the floating arm frames
        p.tube([(3.15, y, 1.5), (3.3, y, 3.0), (2.9, y, 3.25), (1.0, y, 3.1), (0.55, y, 2.6), (0.85, y, 1.5)], 0.11, C, n=8)
    p.box(0.85, 0.75, 1.45, 3.3, 3.25, 1.7, C, bevel=0.08)
    p.tube([(0.55, 0.72, 2.6), (0.2, 0.9, 4.9)], 0.09, C, n=6)
    p.tube([(0.55, 3.28, 2.6), (0.2, 3.1, 4.9)], 0.09, C, n=6)


@piece("mcm", "mcmArmchairMetal")
def _(p):
    four(cap, p, MCM_CHAIR_LEGS, 1.6, 0.4, (2.0, 2.0), thick=0.12)


@piece("mcm", "mcmArmchairFabric")
def _(p):
    p.box(0.95, 0.95, 1.65, 3.45, 3.05, 2.4, C, bevel=0.16, seg=3, rot=("Y", 4))
    p.box(0.25, 0.95, 2.2, 0.95, 3.05, 5.0, C, bevel=0.16, seg=3, rot=("Y", -14))


# ---- shell chair

@piece("mcm", "mcmChairShell")
def _(p):
    p.puff(1.0, 0.9, 2.35, 3.25, 3.1, 2.85, C, e=0.75, nu=20, nv=8)
    p.puff(0.6, 0.95, 2.6, 1.25, 3.05, 5.3, C, e=0.75, rot=("Y", -10), nu=20, nv=8)
    p.puff(0.8, 1.1, 2.4, 1.5, 2.9, 3.2, C, e=0.9, rot=("Y", -30), nu=14, nv=8)  # the curve that joins them


@piece("mcm", "mcmChairLegs")
def _(p):
    four(peg, p, [(1.45, 1.35), (2.75, 1.35), (1.45, 2.65), (2.75, 2.65)], 2.45, 0.55, (2.1, 2.0), thick=0.1)
    p.tube([(1.45, 1.35, 2.3), (2.75, 2.65, 2.3)], 0.05, C, n=5)
    p.tube([(2.75, 1.35, 2.3), (1.45, 2.65, 2.3)], 0.05, C, n=5)


# ---- pod chair: a wide open bowl on a star base

@piece("mcm", "mcmPodShell")
def _(p):
    prof = [(0.0, 0.0), (0.7, 0.08), (1.25, 0.4), (1.6, 0.95), (1.68, 1.6), (1.6, 1.62), (1.5, 1.0), (1.15, 0.52), (0.65, 0.24), (0.0, 0.16)]
    p.lathe(1.9, 2.0, [(r, z + 2.3) for r, z in prof], C, n=28, matrix=tilt("Y", -38, 3.2))


@piece("mcm", "mcmPodFabric")
def _(p):
    p.puff(1.2, 1.05, 2.2, 3.1, 2.95, 2.95, C, e=0.9, nu=18, nv=8)
    p.puff(0.75, 1.15, 2.7, 1.6, 2.85, 4.4, C, e=0.9, rot=("Y", -22), nu=18, nv=8)


@piece("mcm", "mcmPodBase")
def _(p):
    p.lathe(2.0, 2.0, [(0.0, 0.5), (0.14, 0.5), (0.12, 2.1), (0.3, 2.25), (0.0, 2.25)], C, n=12)
    for k in range(4):
        a = pi / 4 + k * pi / 2
        p.tube([(2.0, 2.0, 0.55), (2.0 + 1.2 * cos(a), 2.0 + 1.2 * sin(a), 0.1)], 0.09, C, n=6)
        ball(p, 2.0 + 1.2 * cos(a), 2.0 + 1.2 * sin(a), 0.1, 0.12, nu=8, nv=5)


# ---- tulip table: a round top on one flared foot

@piece("mcm", "mcmTableTop")
def _(p):
    p.lathe(2.0, 2.0, [(0, 4.05), (1.7, 4.05), (1.85, 4.2), (1.7, 4.3), (0, 4.3)], C, n=32)


@piece("mcm", "mcmTableFoot")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0), (1.15, 0), (1.2, 0.08), (0.7, 0.35), (0.3, 0.9), (0.2, 2.2), (0.28, 3.4), (0.7, 3.95), (1.0, 4.05), (0, 4.05)], C, n=28)


@piece("mcm", "mcmTableDecor")
def _(p):
    p.lathe(2.0, 2.0, [(0, 4.3), (0.55, 4.3), (0.75, 4.5), (0.8, 4.75), (0.72, 4.75), (0.66, 4.55), (0, 4.42)], C, n=18)  # a fruit bowl
    for dx, dy in ((0.0, 0.15), (0.3, -0.15), (-0.25, -0.1)):
        ball(p, 2.0 + dx, 2.0 + dy, 4.72, 0.22, nu=10, nv=6)


# ---- kidney coffee table

def kidney(cx, cy, n=36):
    pts = []
    for i in range(n):
        a = 2 * pi * i / n
        r = 1.0 + 0.32 * cos(a) - 0.22 * cos(2 * a)
        pts.append((cx + 0.95 * r * sin(a) * 1.0, cy + 1.45 * r * cos(a) - 0.3))
    return pts


@piece("mcm", "mcmCoffeeTop")
def _(p):
    plate(p, kidney(2.0, 2.0), 1.75, 1.98)


@piece("mcm", "mcmCoffeeLegs")
def _(p):
    four(peg, p, [(1.6, 1.0), (2.5, 1.2), (2.4, 3.0), (1.5, 2.9)], 1.78, 0.4, (2.0, 2.0), thick=0.1)
    # a magazine and a little dish on top
    p.box(1.5, 1.2, 1.98, 2.3, 1.85, 2.05, C, bevel=0.02, rot=("Z", 14))
    p.lathe(2.1, 2.7, [(0, 1.98), (0.3, 1.98), (0.4, 2.12), (0.32, 2.12), (0, 2.04)], C, n=12)


# ---- cone lamp on a brass stem

@piece("mcm", "mcmLampStem")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0), (0.75, 0), (0.8, 0.08), (0.3, 0.3), (0.08, 0.5), (0.07, 6.4), (0, 6.4)], C, n=18)
    p.tube([(2.0, 2.0, 6.3), (2.5, 2.0, 7.1)], 0.06, C, n=6)
    p.tube([(2.0, 2.0, 5.2), (1.55, 2.0, 5.9)], 0.06, C, n=6)


@piece("mcm", "mcmLampShadeA")
def _(p):
    p.lathe(0, 0, [(0.12, 0.9), (0.8, 0.0), (0.72, 0.0), (0.1, 0.8)], C, n=20, matrix=Matrix.Translation((2.75, 2.0, 6.7)) @ Matrix.Rotation(math.radians(35), 4, "Y"))


@piece("mcm", "mcmLampShadeB")
def _(p):
    p.lathe(0, 0, [(0.1, 0.75), (0.65, 0.0), (0.58, 0.0), (0.08, 0.66)], C, n=20, matrix=Matrix.Translation((1.3, 2.0, 5.6)) @ Matrix.Rotation(math.radians(-40), 4, "Y"))


@piece("mcm", "mcmLampGlow")
def _(p):
    ball(p, 2.95, 2.0, 6.95, 0.3, nu=10, nv=6)
    ball(p, 1.12, 2.0, 5.85, 0.26, nu=10, nv=6)


# ---- credenza with a record player (two tiles long)

MCM_CRED_LEGS = [(0.8, 0.9), (2.0, 0.9), (0.8, 7.1), (2.0, 7.1)]


@piece("mcm", "mcmCredenzaWood")
def _(p):
    p.box(0.4, 0.35, 1.7, 2.4, 7.65, 4.3, C, bevel=0.1, seg=2)
    four(peg, p, MCM_CRED_LEGS, 1.75, 0.35, (1.4, 4.0))
    p.box(0.7, 0.9, 4.3, 2.1, 2.7, 4.5, C, bevel=0.05)  # the record player's plinth


@piece("mcm", "mcmCredenzaDoorA")
def _(p):
    p.box(2.36, 2.95, 1.95, 2.5, 5.2, 4.05, C, bevel=0.04)


@piece("mcm", "mcmCredenzaDoorB")
def _(p):
    p.box(2.36, 5.3, 1.95, 2.5, 7.4, 4.05, C, bevel=0.04)
    for i in range(5):  # records standing in the open nook
        p.box(1.0, 0.75 + i * 0.36, 1.95, 2.3, 0.95 + i * 0.36, 3.5 + 0.12 * (i % 2), C, bevel=0.02)


@piece("mcm", "mcmCredenzaDark")
def _(p):
    p.box(2.3, 0.6, 1.9, 2.36, 2.85, 4.1, C, bevel=0.01)  # the shadow of the open nook
    p.lathe(1.4, 1.8, [(0, 4.5), (0.6, 4.5), (0.6, 4.56), (0, 4.56)], C, n=20)  # a record
    p.box(2.5, 3.9, 2.85, 2.56, 4.25, 3.15, C, bevel=0.02)  # the cut-out pulls
    p.box(2.5, 6.2, 2.85, 2.56, 6.55, 3.15, C, bevel=0.02)


@piece("mcm", "mcmCredenzaMetal")
def _(p):
    four(cap, p, MCM_CRED_LEGS, 1.75, 0.35, (1.4, 4.0))
    p.tube([(1.95, 2.5, 4.55), (1.5, 2.0, 4.62)], 0.035, C, n=5)  # the tone arm
    ball(p, 1.95, 2.5, 4.58, 0.09, nu=8, nv=5)
    p.lathe(1.4, 1.8, [(0, 4.56), (0.16, 4.56), (0.16, 4.6), (0, 4.6)], C, n=10)
    # a small vase of brass on the right
    p.lathe(1.4, 6.3, [(0, 4.3), (0.25, 4.3), (0.38, 4.7), (0.14, 5.3), (0.2, 5.5), (0, 5.5)], C, n=12)


# ---- atomic rug (two by two tiles)

@piece("mcm", "mcmRugBase")
def _(p):
    p.box(0.3, 0.3, 0, 7.7, 7.7, 0.16, C, bevel=0.07)


def diamond(p, cx, cy, r, z=0.2):
    plate(p, [(cx + r, cy), (cx, cy + r * 0.62), (cx - r, cy), (cx, cy - r * 0.62)], 0.05, z)


@piece("mcm", "mcmRugShapesA")
def _(p):
    for cx, cy in ((2.0, 2.2), (6.0, 2.2), (4.0, 5.8)):
        diamond(p, cx, cy, 1.5)


@piece("mcm", "mcmRugShapesB")
def _(p):
    for cx, cy in ((4.0, 2.2), (2.0, 5.8), (6.0, 5.8)):
        diamond(p, cx, cy, 1.5)
    for cx, cy in ((2.0, 2.2), (6.0, 2.2), (4.0, 5.8)):
        p.lathe(cx, cy, [(0, 0.05), (0.34, 0.05), (0.34, 0.24), (0, 0.24)], C, n=12)


# ---- snake plant in a planter on legs

@piece("mcm", "mcmPlantWood")
def _(p):
    for k in range(3):
        a = 2 * pi * k / 3 + 0.5
        peg(p, 2.0 + 0.6 * cos(a), 2.0 + 0.6 * sin(a), 1.9, 0.5 * cos(a), 0.5 * sin(a), thick=0.1)
    p.lathe(2.0, 2.0, [(0.72, 1.3), (0.84, 1.3), (0.84, 1.45), (0.72, 1.45), (0.72, 1.3)], C, n=18)


@piece("mcm", "mcmPlantPot")
def _(p):
    p.lathe(2.0, 2.0, [(0, 1.4), (0.55, 1.4), (0.8, 1.9), (0.95, 3.1), (0.85, 3.1), (0.8, 2.95), (0, 2.95)], C, n=22)


@piece("mcm", "mcmPlantLeaf")
def _(p):
    for k in range(9):
        a = k * 2.4
        r = 0.15 + 0.07 * (k % 4)
        tall = 2.6 + 0.55 * (k % 3)
        p.leaf((2.0 + r * cos(a), 2.0 + r * sin(a), 2.9), a, 0.45, 0.42, tall, -0.1, C)


# ---- bar cart with boomerang shelves

def boomerang(cx, cy, n=30):
    pts = []
    for i in range(n):
        a = 2 * pi * i / n
        r = 1.0 - 0.3 * cos(2 * a) + 0.18 * cos(a)
        pts.append((cx + 0.85 * r * sin(a), cy + 1.35 * r * cos(a)))
    return pts


@piece("mcm", "mcmCartWood")
def _(p):
    plate(p, boomerang(2.0, 2.0), 1.1, 1.28)
    plate(p, boomerang(2.0, 2.0), 3.2, 3.38)


@piece("mcm", "mcmCartMetal")
def _(p):
    for x, y in ((1.5, 1.0), (2.5, 1.0), (1.5, 3.0), (2.5, 3.0)):
        p.tube([(x, y, 0.35), (x, y, 3.6)], 0.06, C, n=6)
    p.tube([(1.5, 3.0, 3.6), (1.5, 3.45, 3.9), (2.5, 3.45, 3.9), (2.5, 3.0, 3.6)], 0.06, C, n=6)  # the handle
    for x in (1.5, 2.5):
        p.lathe(0, 0, [(0, -0.06), (0.36, -0.06), (0.36, 0.06), (0, 0.06)], C, n=14, matrix=Matrix.Translation((x, 1.0, 0.36)) @ Matrix.Rotation(math.radians(90), 4, "Y"))
        ball(p, x, 3.0, 0.14, 0.14, nu=8, nv=5)
    p.tube([(1.5, 3.0, 0.3), (1.5, 3.0, 0.1)], 0.05, C, n=5)
    p.tube([(2.5, 3.0, 0.3), (2.5, 3.0, 0.1)], 0.05, C, n=5)


@piece("mcm", "mcmCartGlass")
def _(p):
    # a juice jug, two glasses and a bowl of oranges
    p.lathe(1.9, 1.6, [(0, 3.38), (0.3, 3.38), (0.34, 4.2), (0.2, 4.5), (0.22, 4.7), (0, 4.7)], C, n=12)
    for dy in (0.0, 0.5):
        p.lathe(2.3, 2.3 + dy, [(0, 3.38), (0.14, 3.38), (0.17, 3.85), (0, 3.85)], C, n=10)
    p.lathe(2.0, 2.0, [(0, 1.28), (0.5, 1.28), (0.66, 1.6), (0.58, 1.6), (0, 1.4)], C, n=14)


@piece("mcm", "mcmCartFruit")
def _(p):
    for dx, dy in ((0.0, 0.18), (0.25, -0.12), (-0.22, -0.1)):
        ball(p, 2.0 + dx, 2.0 + dy, 1.62, 0.2, nu=10, nv=6)


# ================================================================== JAPANDI
# From the style sheet: the lowest line. Everything sits on a plinth or on
# short square block feet, so almost no floor shows underneath. Oiled oak and
# smoked walnut, oat linen, charcoal, paper lanterns, slatted wood, no shine.

def slats(p, x0, x1, y0, y1, z0, z1, n, along="y", thick=0.5):
    """n flat slats with clear gaps, standing side by side."""
    span = (y1 - y0) if along == "y" else (x1 - x0)
    step = span / n
    for i in range(n):
        a = (y0 if along == "y" else x0) + i * step + step * (1 - thick) / 2
        if along == "y":
            p.box(x0, a, z0, x1, a + step * thick, z1, C, bevel=0.03)
        else:
            p.box(a, y0, z0, a + step * thick, y1, z1, C, bevel=0.03)


# ---- sofa (two tiles long): a low box of oak with loose flat cushions

@piece("japandi", "japandiSofaFrame")
def _(p):
    p.box(0.45, 0.3, 0.25, 3.6, 7.7, 1.05, C, bevel=0.06)  # the platform
    for y in (0.3, 7.15):  # wide flat arms, good as a shelf
        p.box(0.45, y, 1.0, 3.6, y + 0.55, 2.45, C, bevel=0.07)
    p.box(0.3, 0.3, 1.0, 0.55, 7.7, 3.6, C, bevel=0.05)
    slats(p, 0.22, 0.34, 0.5, 7.5, 1.2, 3.5, 12)


@piece("japandi", "japandiSofaFeet")
def _(p):
    p.box(0.75, 0.6, 0.0, 3.3, 7.4, 0.3, C, bevel=0.03)  # a dark set-back plinth


@piece("japandi", "japandiSofaFabric")
def _(p):
    for y0 in (0.92, 3.02, 5.12):
        p.box(1.0, y0, 1.05, 3.65, y0 + 2.0, 1.6, C, bevel=0.16, seg=3)
    for y0 in (0.92, 4.05):
        p.box(0.55, y0, 1.55, 1.2, y0 + 3.05, 3.3, C, bevel=0.18, seg=3, rot=("Y", -6))


@piece("japandi", "japandiSofaBolster")
def _(p):
    p.lathe(0, 0, [(0, -0.9), (0.32, -0.9), (0.38, -0.8), (0.38, 0.8), (0.32, 0.9), (0, 0.9)], C, n=14, matrix=Matrix.Translation((1.75, 2.0, 1.95)) @ Matrix.Rotation(math.radians(90), 4, "X"))


# ---- chair: square legs, one curved back rail, a woven seat

@piece("japandi", "japandiChairFrame")
def _(p):
    for x, y in ((1.1, 1.05), (2.9, 1.05), (1.1, 2.95), (2.9, 2.95)):
        p.box(x - 0.11, y - 0.11, 0.0, x + 0.11, y + 0.11, 2.3 if x > 2 else 4.6, C, bevel=0.03)
    p.box(1.0, 0.95, 2.05, 3.0, 3.05, 2.3, C, bevel=0.04)
    pts = [(1.1 - 0.28 * sin(pi * i / 8), 1.05 + 1.9 * i / 8, 4.45) for i in range(9)]
    for dz in (0.0, 0.26):
        p.tube([(x, y, z + dz) for x, y, z in pts], 0.12, C, n=6)
    p.tube([(1.1, 1.05, 1.0), (2.9, 1.05, 1.0)], 0.06, C, n=4)
    p.tube([(1.1, 2.95, 1.0), (2.9, 2.95, 1.0)], 0.06, C, n=4)


@piece("japandi", "japandiChairSeat")
def _(p):
    p.box(1.12, 1.07, 2.26, 2.92, 2.93, 2.42, C, bevel=0.05)
    for i in range(5):  # the weave, as raised bands
        y = 1.2 + i * 0.36
        p.box(1.15, y, 2.4, 2.89, y + 0.2, 2.47, C, bevel=0.02)


# ---- floor cushion

@piece("japandi", "japandiCushionBase")
def _(p):
    p.box(0.9, 0.9, 0.0, 3.1, 3.1, 0.3, C, bevel=0.06)  # a thin woven mat underneath


@piece("japandi", "japandiCushionFabric")
def _(p):
    p.puff(1.0, 1.0, 0.25, 3.0, 3.0, 1.15, C, e=0.5, nu=20, nv=8)
    ball(p, 2.0, 2.0, 1.1, 0.12, squash=0.5, nu=8, nv=5)


# ---- tea table: a charcoal top set into an oak frame, almost on the floor

@piece("japandi", "japandiTeaFrame")
def _(p):
    p.box(0.55, 0.55, 1.05, 3.45, 3.45, 1.4, C, bevel=0.06)
    p.box(0.95, 0.95, 0.0, 3.05, 3.05, 1.1, C, bevel=0.04)


@piece("japandi", "japandiTeaTop")
def _(p):
    p.box(0.85, 0.85, 1.36, 3.15, 3.15, 1.45, C, bevel=0.03)


@piece("japandi", "japandiTeaSet")
def _(p):
    # a round teapot and two cups
    ball(p, 1.9, 2.1, 1.82, 0.4, squash=0.85)
    p.lathe(1.9, 2.1, [(0, 2.12), (0.2, 2.12), (0.2, 2.2), (0.06, 2.22), (0.06, 2.3), (0, 2.3)], C, n=10)
    p.tube([(2.25, 2.1, 1.85), (2.6, 2.1, 2.05)], 0.06, C, n=6)
    for x, y in ((2.6, 1.35), (1.4, 2.8)):
        p.lathe(x, y, [(0, 1.45), (0.16, 1.45), (0.2, 1.7), (0.15, 1.7), (0, 1.52)], C, n=10)


# ---- dining table (two tiles long): a thick top on two slab ends

@piece("japandi", "japandiTableFrame")
def _(p):
    p.box(0.45, 0.3, 3.3, 3.55, 7.7, 3.85, C, bevel=0.08)
    for y in (1.0, 6.55):
        p.box(0.8, y, 0.0, 3.2, y + 0.45, 3.32, C, bevel=0.05)
    p.box(1.8, 1.3, 0.9, 2.2, 6.7, 1.25, C, bevel=0.04)


@piece("japandi", "japandiTableDecor")
def _(p):
    # a wide dark bowl and a runner
    p.box(1.4, 1.2, 3.85, 2.6, 6.8, 3.9, C, bevel=0.02)
    p.lathe(2.0, 4.0, [(0, 3.9), (0.5, 3.9), (0.85, 4.15), (0.9, 4.3), (0.8, 4.3), (0, 4.02)], C, n=18)


# ---- paper lantern lamp

@piece("japandi", "japandiLampFrame")
def _(p):
    p.box(1.3, 1.3, 0.0, 2.7, 2.7, 0.22, C, bevel=0.05)
    p.box(1.9, 1.9, 0.2, 2.1, 2.1, 3.2, C, bevel=0.03)
    p.lathe(2.0, 2.0, [(0.35, 3.1), (0.5, 3.1), (0.5, 3.25), (0.35, 3.25), (0.35, 3.1)], C, n=14)
    p.lathe(2.0, 2.0, [(0.3, 6.15), (0.45, 6.15), (0.45, 6.3), (0.3, 6.3), (0.3, 6.15)], C, n=14)


@piece("japandi", "japandiLampPaper")
def _(p):
    prof = []
    for i in range(13):
        t = i / 12
        z = 3.2 + 3.0 * t
        r = 0.35 + 1.2 * sin(pi * t) ** 0.8 + (0.04 if i % 2 else 0.0)  # soft ribs
        prof.append((r, z))
    p.lathe(2.0, 2.0, [(0, 3.2)] + prof + [(0, 6.2)], C, n=24)


# ---- low shelf (two tiles long) with slatted ends

@piece("japandi", "japandiShelfFrame")
def _(p):
    for z in (0.3, 2.3, 4.2):
        p.box(0.4, 0.3, z, 2.3, 7.7, z + 0.22, C, bevel=0.05)
    for y0 in (0.35, 7.4):
        slats(p, 0.5, 2.2, y0, y0 + 0.25, 0.5, 4.2, 5, along="x")
    p.box(1.2, 3.9, 0.5, 1.5, 4.1, 4.2, C, bevel=0.03)
    p.box(0.6, 0.6, 0.0, 2.1, 7.4, 0.32, C, bevel=0.03)


@piece("japandi", "japandiShelfCeramic")
def _(p):
    p.lathe(1.3, 1.6, [(0, 4.42), (0.35, 4.42), (0.62, 4.9), (0.55, 5.5), (0.25, 5.8), (0.3, 5.95), (0, 5.95)], C, n=16)
    p.lathe(1.35, 2.7, [(0, 4.42), (0.25, 4.42), (0.42, 4.7), (0.3, 5.05), (0.18, 5.1), (0, 5.1)], C, n=14)
    p.lathe(1.3, 5.6, [(0, 2.52), (0.4, 2.52), (0.7, 2.9), (0.72, 3.2), (0.62, 3.2), (0, 2.66)], C, n=16)
    for i in range(3):
        p.box(0.7, 1.0, 2.52 + 0.28 * i, 1.95, 2.9 - 0.1 * i, 2.76 + 0.28 * i, C, bevel=0.03)


@piece("japandi", "japandiShelfDark")
def _(p):
    p.box(0.7, 4.6, 0.52, 2.0, 6.9, 1.7, C, bevel=0.08)  # a charcoal box
    p.lathe(1.3, 6.6, [(0, 4.42), (0.3, 4.42), (0.45, 4.75), (0.2, 5.3), (0.24, 5.4), (0, 5.4)], C, n=12)
    p.tube([(1.3, 1.6, 5.9), (1.25, 1.5, 6.9), (1.5, 1.2, 7.6)], 0.035, C, n=5)  # a bare branch
    p.tube([(1.25, 1.5, 6.9), (1.0, 1.9, 7.5)], 0.03, C, n=5)


# ---- rug (two by two tiles): oat, one charcoal border line

@piece("japandi", "japandiRugBase")
def _(p):
    p.box(0.3, 0.3, 0, 7.7, 7.7, 0.15, C, bevel=0.06)


@piece("japandi", "japandiRugLine")
def _(p):
    outline(p, 0.8, 0.8, 7.2, 7.2, 0.2, z=0.19)


# ---- bonsai in a wide clay bowl

@piece("japandi", "japandiBonsaiBowl")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.7, 0.0), (0.75, 0.25), (1.25, 0.6), (1.3, 0.95), (1.18, 0.95), (1.1, 0.75), (0, 0.75)], C, n=24)
    p.box(1.3, 1.5, 0.0, 2.7, 2.5, 0.1, C, bevel=0.02)


@piece("japandi", "japandiBonsaiTrunk")
def _(p):
    p.tube([(2.0, 2.0, 0.7), (2.25, 2.1, 1.6), (1.85, 2.3, 2.5), (2.1, 1.9, 3.3)], 0.2, C, n=8)
    p.tube([(1.85, 2.3, 2.5), (1.3, 2.8, 3.0)], 0.12, C, n=6)
    p.tube([(2.25, 2.1, 1.6), (2.9, 1.5, 2.3)], 0.12, C, n=6)
    p.tube([(2.1, 1.9, 3.3), (2.3, 2.2, 4.0)], 0.1, C, n=6)


@piece("japandi", "japandiBonsaiLeaf")
def _(p):
    for x, y, z, r in ((1.2, 2.9, 3.1, 0.75), (3.0, 1.4, 2.5, 0.7), (2.3, 2.2, 4.2, 0.95), (1.7, 1.7, 3.7, 0.6)):
        p.puff(x - r, y - r, z - r * 0.45, x + r, y + r, z + r * 0.45, C, e=0.9, nu=14, nv=8)


# ---- sideboard (two tiles long): slatted sliding doors, sits on the floor

@piece("japandi", "japandiSideboardFrame")
def _(p):
    p.box(0.4, 0.3, 0.3, 2.4, 7.7, 3.4, C, bevel=0.07)
    p.box(0.35, 0.25, 3.35, 2.45, 7.75, 3.6, C, bevel=0.06)


@piece("japandi", "japandiSideboardSlats")
def _(p):
    slats(p, 2.38, 2.5, 0.55, 3.95, 0.55, 3.15, 9)
    slats(p, 2.38, 2.5, 4.05, 7.45, 0.55, 3.15, 9)


@piece("japandi", "japandiSideboardDark")
def _(p):
    p.box(0.65, 0.55, 0.0, 2.2, 7.45, 0.32, C, bevel=0.03)
    p.box(2.34, 0.5, 0.5, 2.4, 7.5, 3.2, C, bevel=0.01)
    p.lathe(1.4, 5.9, [(0, 3.6), (0.45, 3.6), (0.75, 3.95), (0.6, 4.6), (0.3, 4.9), (0.36, 5.05), (0, 5.05)], C, n=16)


@piece("japandi", "japandiSideboardCeramic")
def _(p):
    p.lathe(1.4, 2.0, [(0, 3.6), (0.5, 3.6), (0.8, 3.8), (0.84, 3.95), (0.74, 3.95), (0, 3.7)], C, n=16)
    p.lathe(1.3, 3.3, [(0, 3.6), (0.22, 3.6), (0.34, 3.9), (0.2, 4.2), (0, 4.2)], C, n=12)


# ---- folding screen (two tiles long): a thin wooden grid with paper panels

SCREEN = [((1.0, 0.4), (1.9, 2.75)), ((1.9, 2.75), (1.0, 5.25)), ((1.0, 5.25), (1.9, 7.6))]


def panel(p, a, b, x_off, z0, z1, w):
    (x0, y0), (x1, y1) = a, b
    n = math.hypot(x1 - x0, y1 - y0)
    nx, ny = -(y1 - y0) / n * w, (x1 - x0) / n * w
    plate(p, [(x0 + nx, y0 + ny), (x1 + nx, y1 + ny), (x1 - nx, y1 - ny), (x0 - nx, y0 - ny)], z0, z1)


@piece("japandi", "japandiScreenFrame")
def _(p):
    for a, b in SCREEN:
        for t in (0.0, 0.5, 1.0):  # uprights
            x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
            p.box(x - 0.08, y - 0.08, 0.0, x + 0.08, y + 0.08, 6.6, C, bevel=0.02)
        for z in (0.25, 1.8, 3.35, 4.9, 6.45):  # rails
            panel(p, a, b, 0, z - 0.07, z + 0.07, 0.075)


@piece("japandi", "japandiScreenPaper")
def _(p):
    for a, b in SCREEN:
        panel(p, a, b, 0, 0.3, 6.4, 0.025)


# =============================================================== INDUSTRIAL
# From the style sheet: black pipe frames with fat joints, thick plank tops
# with board gaps, cart wheels, X-braces, worn cognac leather, cage lamps.

def pipe(p, pts, r=0.1):
    """A pipe run with a chunky joint at every corner and end."""
    p.tube(pts, r, C, n=8)
    for x, y, z in pts:
        ball(p, x, y, z, r * 1.55, nu=8, nv=6)


def planks(p, x0, y0, x1, y1, z0, z1, n, along="y"):
    """A top made of n boards with small gaps between them."""
    if along == "y":  # boards run along y, side by side in x
        w = (x1 - x0) / n
        for i in range(n):
            p.box(x0 + i * w + 0.03, y0, z0, x0 + (i + 1) * w - 0.03, y1, z1, C, bevel=0.04)
    else:
        w = (y1 - y0) / n
        for i in range(n):
            p.box(x0, y0 + i * w + 0.03, z0, x1, y0 + (i + 1) * w - 0.03, z1, C, bevel=0.04)


def wheel(p, x, y, z, r, axis="Y"):
    m = Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(90), 4, "X" if axis == "Y" else "Y")
    p.lathe(0, 0, [(r * 0.82, -0.09), (r, -0.09), (r, 0.09), (r * 0.82, 0.09), (r * 0.82, -0.09)], C, n=18, matrix=m)
    p.lathe(0, 0, [(0, -0.12), (r * 0.22, -0.12), (r * 0.22, 0.12), (0, 0.12)], C, n=10, matrix=m)
    for k in range(6):
        a = pi * k / 3
        if axis == "Y":
            p.tube([(x, y, z), (x + r * 0.85 * cos(a), y, z + r * 0.85 * sin(a))], 0.04, C, n=4)
        else:
            p.tube([(x, y, z), (x, y + r * 0.85 * cos(a), z + r * 0.85 * sin(a))], 0.04, C, n=4)


# ---- sofa (two tiles long): worn leather on a steel frame

@piece("indus", "indusSofaMetal")
def _(p):
    for y in (0.5, 7.5):
        pipe(p, [(0.6, y, 0.0), (0.6, y, 0.95), (3.4, y, 0.95), (3.4, y, 0.0)], 0.09)
    p.tube([(0.6, 0.5, 0.95), (0.6, 7.5, 0.95)], 0.08, C, n=6)
    p.tube([(3.4, 0.5, 0.95), (3.4, 7.5, 0.95)], 0.08, C, n=6)
    for y in (4.0,):
        p.tube([(0.6, y, 0.95), (3.4, y, 0.95)], 0.07, C, n=6)


@piece("indus", "indusSofaLeather")
def _(p):
    p.box(0.5, 0.45, 1.0, 3.5, 7.55, 1.55, C, bevel=0.12, seg=2)
    for y0 in (1.15, 4.02):  # slumped seat and back cushions
        p.puff(1.0, y0, 1.45, 3.65, y0 + 2.83, 2.6, C, e=0.5, nu=20, nv=10)
        p.puff(0.4, y0, 2.2, 1.4, y0 + 2.83, 4.7, C, e=0.5, rot=("Y", -8), nu=20, nv=10)
    for y0 in (0.35, 6.9):  # thick square arms
        p.box(0.45, y0, 1.4, 3.55, y0 + 0.75, 3.4, C, bevel=0.2, seg=3)


@piece("indus", "indusSofaThrow")
def _(p):
    p.puff(1.2, 1.3, 2.5, 1.9, 2.6, 3.8, C, e=0.55, rot=(("Y", -18), ("Z", 10)), nu=14, nv=8)  # a canvas pillow
    p.box(2.2, 6.8, 3.3, 3.5, 7.75, 3.48, C, bevel=0.06)  # a blanket over the arm
    p.box(3.45, 6.85, 2.2, 3.62, 7.7, 3.45, C, bevel=0.06)


# ---- frame armchair: a leather seat hung in a square steel frame

@piece("indus", "indusArmchairMetal")
def _(p):
    for y in (0.6, 3.4):
        pipe(p, [(3.3, y, 0.0), (3.3, y, 2.9), (0.7, y, 2.9), (0.7, y, 0.0)], 0.09)
        p.tube([(0.7, y, 0.9), (3.3, y, 0.9)], 0.07, C, n=6)
    p.tube([(0.7, 0.6, 0.9), (0.7, 3.4, 0.9)], 0.07, C, n=6)
    p.tube([(3.3, 0.6, 1.5), (3.3, 3.4, 1.5)], 0.07, C, n=6)
    pipe(p, [(0.7, 0.6, 2.9), (0.35, 0.6, 4.6), (0.35, 3.4, 4.6), (0.7, 3.4, 2.9)], 0.08)


@piece("indus", "indusArmchairLeather")
def _(p):
    p.puff(0.95, 0.85, 1.45, 3.45, 3.15, 2.35, C, e=0.5, rot=("Y", 5), nu=18, nv=8)
    p.puff(0.3, 0.85, 2.0, 1.05, 3.15, 4.65, C, e=0.5, rot=("Y", -12), nu=18, nv=8)
    for y in (0.6, 3.4):  # leather arm straps
        p.box(1.2, y - 0.2, 2.85, 2.8, y + 0.2, 3.05, C, bevel=0.06)


# ---- metal cafe chair

@piece("indus", "indusChairMetal")
def _(p):
    for x, y in ((1.2, 1.15), (2.9, 1.15), (1.2, 2.85), (2.9, 2.85)):
        dx = -0.15 if x < 2 else 0.15
        p.tube([(x, y, 2.3), (x + dx, y + (-0.12 if y < 2 else 0.12), 0.0)], 0.09, C, n=6)
    for y in (1.2, 2.8):
        p.tube([(1.2, y, 2.4), (0.95, y, 4.0)], 0.08, C, n=6)
    p.tube([(1.05, 1.05, 1.0), (3.05, 1.05, 1.0), (3.05, 2.95, 1.0), (1.05, 2.95, 1.0), (1.05, 1.05, 1.0)], 0.05, C, n=5)
    p.puff(0.75, 1.05, 3.9, 1.1, 2.95, 5.2, C, e=0.5, rot=("Y", -8), nu=14, nv=8)  # the curved back panel


@piece("indus", "indusChairSeat")
def _(p):
    p.box(1.05, 1.0, 2.25, 3.05, 3.0, 2.5, C, bevel=0.08)


# ---- trestle dining table (two tiles long)

@piece("indus", "indusTableWood")
def _(p):
    planks(p, 0.45, 0.25, 3.55, 7.75, 3.75, 4.15, 4)


@piece("indus", "indusTableMetal")
def _(p):
    for y in (1.1, 6.9):
        pipe(p, [(0.8, y, 0.0), (3.2, y, 3.72)], 0.09)
        pipe(p, [(3.2, y, 0.0), (0.8, y, 3.72)], 0.09)
        p.tube([(0.7, y, 3.7), (3.3, y, 3.7)], 0.08, C, n=6)
    pipe(p, [(2.0, 1.1, 1.86), (2.0, 6.9, 1.86)], 0.08)


# ---- cart coffee table on iron wheels

@piece("indus", "indusCartWood")
def _(p):
    planks(p, 0.7, 0.5, 3.3, 3.5, 1.5, 1.85, 3)


@piece("indus", "indusCartMetal")
def _(p):
    p.tube([(0.8, 0.6, 1.45), (3.2, 0.6, 1.45), (3.2, 3.4, 1.45), (0.8, 3.4, 1.45), (0.8, 0.6, 1.45)], 0.07, C, n=6)
    for y in (0.75, 3.25):  # short legs at one end
        pipe(p, [(1.0, y, 1.45), (1.0, y, 0.0)], 0.09)
    p.tube([(2.8, 0.35, 0.82), (2.8, 3.65, 0.82)], 0.07, C, n=6)  # the axle
    for y in (0.75, 3.25):
        p.tube([(2.8, y, 0.82), (2.8, y, 1.45)], 0.07, C, n=6)
    for x, y in ((0.75, 0.55), (3.25, 0.55), (0.75, 3.45), (3.25, 3.45)):  # corner plates
        p.box(x - 0.2, y - 0.2, 1.84, x + 0.2, y + 0.2, 1.9, C, bevel=0.02)


@piece("indus", "indusCartWheels")
def _(p):
    wheel(p, 2.8, 0.4, 0.82, 0.82)
    wheel(p, 2.8, 3.6, 0.82, 0.82)


# ---- tripod lamp with a cage and a bare bulb

@piece("indus", "indusLampMetal")
def _(p):
    for k in range(3):
        a = 2 * pi * k / 3 + 0.3
        pipe(p, [(2.0 + 0.15 * cos(a), 2.0 + 0.15 * sin(a), 5.6), (2.0 + 1.3 * cos(a), 2.0 + 1.3 * sin(a), 0.0)], 0.08)
    p.lathe(2.0, 2.0, [(0, 5.5), (0.3, 5.5), (0.3, 6.1), (0.12, 6.3), (0, 6.3)], C, n=12)
    # the dome shade and its cage
    p.lathe(2.0, 2.0, [(0.12, 8.7), (0.6, 8.6), (1.05, 8.1), (1.2, 7.5), (1.12, 7.5), (0.98, 8.02), (0.55, 8.5), (0.12, 8.58)], C, n=22)
    for k in range(6):
        a = pi * k / 3
        p.tube([(2.0 + 0.3 * cos(a), 2.0 + 0.3 * sin(a), 6.25), (2.0 + 0.7 * cos(a), 2.0 + 0.7 * sin(a), 6.7), (2.0 + 0.75 * cos(a), 2.0 + 0.75 * sin(a), 7.5)], 0.035, C, n=4)
    p.lathe(2.0, 2.0, [(0.7, 6.95), (0.76, 6.95), (0.76, 7.03), (0.7, 7.03), (0.7, 6.95)], C, n=14)


@piece("indus", "indusLampBulb")
def _(p):
    ball(p, 2.0, 2.0, 7.25, 0.42, squash=1.2)


# ---- tall pipe shelf (two tiles long)

INDUS_SHELF_Z = (0.7, 3.1, 5.5, 7.9)


@piece("indus", "indusShelfMetal")
def _(p):
    for y in (0.6, 7.4):
        for x in (0.5, 2.0):
            pipe(p, [(x, y, 0.0)] + [(x, y, z) for z in INDUS_SHELF_Z] + [(x, y, 9.6)], 0.09)
        pipe(p, [(0.5, y, 9.6), (2.0, y, 9.6)], 0.09)
    p.tube([(0.5, 0.6, 0.8), (0.5, 7.4, 5.4)], 0.05, C, n=5)
    p.tube([(0.5, 7.4, 0.8), (0.5, 0.6, 5.4)], 0.05, C, n=5)


@piece("indus", "indusShelfWood")
def _(p):
    for z in INDUS_SHELF_Z:
        planks(p, 0.3, 0.35, 2.2, 7.65, z, z + 0.28, 2)


@piece("indus", "indusShelfStuff")
def _(p):
    # crates, a row of binders and a metal box
    p.box(0.5, 0.9, 0.98, 2.0, 3.0, 2.3, C, bevel=0.05)
    p.box(0.5, 4.6, 3.38, 1.95, 6.9, 4.5, C, bevel=0.05)
    books(p, 1.0, INDUS_SHELF_Z[2] + 0.08, [1.7, 1.9, 1.6, 1.85, 1.7])
    p.box(0.6, 4.4, 8.18, 1.9, 6.6, 9.0, C, bevel=0.05)


@piece("indus", "indusShelfAccent")
def _(p):
    books(p, 1.1, INDUS_SHELF_Z[1] + 0.08, [1.6, 1.8, 1.5])
    p.lathe(1.25, 5.6, [(0, 5.78), (0.5, 5.78), (0.55, 6.7), (0.45, 6.7), (0.42, 5.9), (0, 5.9)], C, n=14)  # a copper pot
    p.lathe(1.25, 1.9, [(0, 8.18), (0.4, 8.18), (0.5, 8.6), (0.3, 9.1), (0.34, 9.2), (0, 9.2)], C, n=12)
    p.box(0.52, 3.6, 0.98, 1.9, 6.2, 2.0, C, bevel=0.05)


# ---- rug (two by two tiles): a faded old pattern

@piece("indus", "indusRugBase")
def _(p):
    p.box(0.3, 0.3, 0, 7.7, 7.7, 0.14, C, bevel=0.06)


@piece("indus", "indusRugPattern")
def _(p):
    outline(p, 0.8, 0.8, 7.2, 7.2, 0.35, z=0.18)
    diamond(p, 4.0, 4.0, 2.3, z=0.18)
    for cx, cy in ((1.9, 1.9), (6.1, 1.9), (1.9, 6.1), (6.1, 6.1)):
        diamond(p, cx, cy, 0.6, z=0.18)


@piece("indus", "indusRugWorn")
def _(p):
    diamond(p, 4.0, 4.0, 1.2, z=0.21)
    outline(p, 1.5, 1.5, 6.5, 6.5, 0.12, z=0.18)


# ---- plant in a steel bucket

@piece("indus", "indusPlantBucket")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.7, 0.0), (0.72, 0.1), (0.95, 1.9), (1.02, 1.95), (1.02, 2.05), (0.9, 2.05), (0.86, 1.9), (0, 1.8)], C, n=22)
    for z in (0.6, 1.3):
        r = 0.72 + (0.95 - 0.72) * z / 1.9
        p.lathe(2.0, 2.0, [(r, z), (r + 0.05, z + 0.05), (r, z + 0.1), (r, z)], C, n=22)
    p.tube([(2.0, 1.0, 1.9), (2.0, 0.85, 2.5), (2.0, 2.0, 2.9), (2.0, 3.15, 2.5), (2.0, 3.0, 1.9)], 0.04, C, n=5)  # the handle


@piece("indus", "indusPlantLeaf")
def _(p):
    for k in range(10):
        a = k * 2.4
        tall = 2.2 + 0.7 * (k % 3)
        p.leaf((2.0 + 0.2 * cos(a), 2.0 + 0.2 * sin(a), 1.8), a, 0.9 + 0.2 * (k % 2), 0.36, tall, 0.2, C)


# ---- locker bank

@piece("indus", "indusLockerBody")
def _(p):
    p.box(0.4, 0.35, 0.3, 2.4, 3.65, 8.2, C, bevel=0.06)
    for x, y in ((0.6, 0.55), (2.2, 0.55), (0.6, 3.45), (2.2, 3.45)):
        p.box(x - 0.12, y - 0.12, 0.0, x + 0.12, y + 0.12, 0.35, C, bevel=0.02)


@piece("indus", "indusLockerDoors")
def _(p):
    for i in range(2):
        y0 = 0.5 + i * 1.55
        p.box(2.36, y0, 0.55, 2.5, y0 + 1.45, 7.95, C, bevel=0.04)


@piece("indus", "indusLockerDark")
def _(p):
    for i in range(2):
        y0 = 0.5 + i * 1.55
        for k in range(3):  # vent slots near the top
            p.box(2.5, y0 + 0.3, 7.0 + k * 0.25, 2.54, y0 + 1.15, 7.1 + k * 0.25, C, bevel=0.01)
        p.box(2.5, y0 + 1.1, 3.9, 2.62, y0 + 1.25, 4.7, C, bevel=0.03)  # bar handle
        p.box(2.5, y0 + 0.4, 5.6, 2.54, y0 + 1.05, 6.3, C, bevel=0.01)  # the number plate


# ---- flat-file chest (two tiles long): rows of shallow drawers

@piece("indus", "indusChestMetal")
def _(p):
    p.box(0.4, 0.4, 0.6, 2.4, 7.6, 3.6, C, bevel=0.06)
    for x, y in ((0.6, 0.6), (2.2, 0.6), (0.6, 7.4), (2.2, 7.4)):
        pipe(p, [(x, y, 0.62), (x, y, 0.0)], 0.1)


@piece("indus", "indusChestDrawers")
def _(p):
    for i in range(4):
        for j in range(2):
            y0 = 0.6 + j * 3.45
            z0 = 0.8 + i * 0.68
            p.box(2.36, y0, z0, 2.5, y0 + 3.35, z0 + 0.58, C, bevel=0.03)


@piece("indus", "indusChestWood")
def _(p):
    planks(p, 0.3, 0.3, 2.5, 7.7, 3.6, 3.9, 2)


@piece("indus", "indusChestAccent")
def _(p):
    for i in range(4):
        for j in range(2):
            y0 = 0.6 + j * 3.45 + 1.3
            z0 = 0.8 + i * 0.68 + 0.18
            p.box(2.5, y0, z0, 2.56, y0 + 0.75, z0 + 0.24, C, bevel=0.02)  # label plates
    # a desk fan shape: a ring on a stand
    p.lathe(0, 0, [(0.55, -0.08), (0.65, -0.08), (0.65, 0.08), (0.55, 0.08), (0.55, -0.08)], C, n=18, matrix=Matrix.Translation((1.4, 2.0, 4.85)) @ Matrix.Rotation(math.radians(90), 4, "Y"))
    p.lathe(1.4, 2.0, [(0, 3.9), (0.4, 3.9), (0.4, 4.0), (0.08, 4.05), (0.08, 4.3), (0, 4.3)], C, n=12)
    for k in range(3):
        a = 2 * pi * k / 3
        p.tube([(1.4, 2.0, 4.85), (1.4, 2.0 + 0.5 * cos(a), 4.85 + 0.5 * sin(a))], 0.07, C, n=4)


# ================================================================== BAUHAUS
# From the style sheet: one chrome tube bent at right angles does the whole
# structure, seats and tops are thin flat slabs floating inside it, and flat
# blocks of red, yellow and blue carry the style from far away.

def bent(p, pts, r=0.1, rad=0.3, closed=False):
    """A tube through pts with every corner rounded to one radius."""
    from mathutils import Vector
    v = [Vector(q) for q in pts]
    n = len(v)
    out = []
    for i in range(n):
        if not closed and i in (0, n - 1):
            out.append(v[i])
            continue
        a, b, c = v[(i - 1) % n], v[i], v[(i + 1) % n]
        d1, d2 = (a - b), (c - b)
        k = min(rad, d1.length * 0.45, d2.length * 0.45)
        p1, p2 = b + d1.normalized() * k, b + d2.normalized() * k
        for j in range(5):  # a quadratic curve through the corner
            t = j / 4
            out.append(p1.lerp(b, t).lerp(b.lerp(p2, t), t))
    if closed:
        out.append(out[0])
    p.tube([tuple(q) for q in out], r, C, n=8)


# ---- sofa (two tiles long): box cushions inside a tube cage

@piece("bau", "bauSofaMetal")
def _(p):
    for y in (0.45, 7.55):  # each end: runner, front upright, arm, back upright
        bent(p, [(0.5, y, 4.3), (0.5, y, 0.1), (3.5, y, 0.1), (3.5, y, 2.7), (0.5, y, 2.7)], 0.1)
    bent(p, [(0.5, 0.45, 4.3), (0.5, 7.55, 4.3)], 0.1)
    p.tube([(0.5, 0.45, 1.15), (0.5, 7.55, 1.15)], 0.08, C, n=6)
    p.tube([(3.5, 0.45, 1.15), (3.5, 7.55, 1.15)], 0.08, C, n=6)


@piece("bau", "bauSofaLeather")
def _(p):
    for y0 in (0.75, 4.05):
        p.box(0.75, y0, 1.2, 3.6, y0 + 3.2, 2.0, C, bevel=0.12, seg=2)
        p.box(0.55, y0, 1.95, 1.2, y0 + 3.2, 4.2, C, bevel=0.12, seg=2, rot=("Y", -6))


@piece("bau", "bauSofaAccent")
def _(p):
    p.box(1.15, 0.9, 2.0, 1.75, 2.2, 3.3, C, bevel=0.1, seg=2, rot=("Y", -10))  # one square cushion
    for y in (0.45, 7.55):  # flat arm straps
        p.box(1.0, y - 0.22, 2.78, 3.0, y + 0.22, 2.86, C, bevel=0.02)


# ---- armchair: a cube of tube with slings

@piece("bau", "bauArmchairMetal")
def _(p):
    for y in (0.55, 3.45):
        bent(p, [(0.6, y, 4.4), (0.6, y, 0.1), (3.4, y, 0.1), (3.4, y, 2.8), (0.6, y, 2.8)], 0.1)
    p.tube([(0.6, 0.55, 4.4), (0.6, 3.45, 4.4)], 0.1, C, n=8)
    p.tube([(3.3, 0.55, 1.5), (3.3, 3.45, 1.5)], 0.08, C, n=6)
    p.tube([(0.7, 0.55, 1.2), (0.7, 3.45, 1.2)], 0.08, C, n=6)


@piece("bau", "bauArmchairSling")
def _(p):
    p.box(0.75, 0.75, 1.15, 3.35, 3.25, 1.4, C, bevel=0.06, rot=("Y", 6))  # the seat, tilted back
    p.box(0.52, 0.75, 2.2, 0.7, 3.25, 4.35, C, bevel=0.06)  # the back
    for y in (0.55, 3.45):
        p.box(0.9, y - 0.2, 2.75, 3.1, y + 0.2, 2.86, C, bevel=0.03)


# ---- cantilever chair: no back legs

@piece("bau", "bauChairMetal")
def _(p):
    pts = [(1.1, 1.05, 5.0), (1.1, 1.05, 2.4), (3.0, 1.05, 2.4), (3.0, 1.05, 0.1), (1.0, 1.05, 0.1),
           (1.0, 2.95, 0.1), (3.0, 2.95, 0.1), (3.0, 2.95, 2.4), (1.1, 2.95, 2.4), (1.1, 2.95, 5.0)]
    bent(p, pts, 0.09, rad=0.28)


@piece("bau", "bauChairSling")
def _(p):
    p.box(1.05, 1.0, 2.42, 2.95, 3.0, 2.62, C, bevel=0.06)
    p.box(0.98, 1.0, 3.7, 1.18, 3.0, 4.95, C, bevel=0.06)


# ---- loop stool: two closed loops and a square pad

@piece("bau", "bauStoolMetal")
def _(p):
    for y in (1.05, 2.95):
        bent(p, [(1.0, y, 0.1), (3.0, y, 0.1), (3.0, y, 1.7), (1.0, y, 1.7)], 0.09, rad=0.3, closed=True)
    p.tube([(1.2, 1.05, 1.7), (1.2, 2.95, 1.7)], 0.07, C, n=6)
    p.tube([(2.8, 1.05, 1.7), (2.8, 2.95, 1.7)], 0.07, C, n=6)


@piece("bau", "bauStoolPad")
def _(p):
    p.box(0.95, 0.95, 1.72, 3.05, 3.05, 2.15, C, bevel=0.12, seg=2)


# ---- dining table (two tiles long): a white top on two U legs and a floor bar

@piece("bau", "bauTableMetal")
def _(p):
    for y in (1.0, 7.0):
        bent(p, [(0.7, y, 3.7), (0.7, y, 0.1), (3.3, y, 0.1), (3.3, y, 3.7)], 0.1, rad=0.35)
        p.tube([(0.7, y, 3.7), (3.3, y, 3.7)], 0.08, C, n=6)
    p.tube([(2.0, 1.0, 0.1), (2.0, 7.0, 0.1)], 0.09, C, n=8)


@piece("bau", "bauTableTop")
def _(p):
    p.box(0.45, 0.3, 3.75, 3.55, 7.7, 3.98, C, bevel=0.05)


@piece("bau", "bauTableDecor")
def _(p):
    # three plain solids: a ball, a cube and a cone
    ball(p, 2.0, 2.6, 4.4, 0.42)
    p.box(1.65, 3.7, 3.98, 2.35, 4.4, 4.68, C, bevel=0.03)
    p.lathe(2.0, 5.4, [(0, 3.98), (0.45, 3.98), (0, 4.9)], C, n=20)


# ---- round glass coffee table on a tube cross

@piece("bau", "bauCoffeeMetal")
def _(p):
    bent(p, [(0.9, 0.9, 0.1), (0.9, 0.9, 1.5), (3.1, 3.1, 1.5), (3.1, 3.1, 0.1)], 0.09, rad=0.3)
    bent(p, [(3.1, 0.9, 0.1), (3.1, 0.9, 1.5), (0.9, 3.1, 1.5), (0.9, 3.1, 0.1)], 0.09, rad=0.3)


@piece("bau", "bauCoffeeGlass")
def _(p):
    p.lathe(2.0, 2.0, [(0, 1.6), (1.62, 1.6), (1.65, 1.63), (1.65, 1.75), (1.62, 1.78), (0, 1.78)], C, n=32)


# ---- dome lamp: disc, rod, half sphere

@piece("bau", "bauLampMetal")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.95, 0.0), (0.95, 0.16), (0.12, 0.2), (0.1, 6.0), (0, 6.0)], C, n=24)
    p.lathe(2.0, 2.0, [(1.12, 5.95), (1.24, 5.95), (1.24, 6.15), (1.12, 6.15), (1.12, 5.95)], C, n=28)  # the rim ring


@piece("bau", "bauLampShade")
def _(p):
    prof = [(1.15 * cos(pi / 2 * i / 8), 6.1 + 1.15 * sin(pi / 2 * i / 8)) for i in range(9)]
    p.lathe(2.0, 2.0, [(0, 6.1)] + prof, C, n=28)


# ---- grid shelf (two tiles long): black tube grid, white shelves, colour backs

BAU_Z = (0.3, 2.6, 4.9, 7.2)
BAU_Y = (0.4, 2.8, 5.2, 7.6)


@piece("bau", "bauShelfMetal")
def _(p):
    for y in BAU_Y:
        for x in (0.5, 2.0):
            p.tube([(x, y, 0.0), (x, y, 7.45)], 0.08, C, n=6)
    for z in BAU_Z:
        for x in (0.5, 2.0):
            p.tube([(x, 0.4, z), (x, 7.6, z)], 0.06, C, n=6)
        for y in BAU_Y:
            p.tube([(0.5, y, z), (2.0, y, z)], 0.06, C, n=6)


@piece("bau", "bauShelfWhite")
def _(p):
    for z in BAU_Z:
        p.box(0.45, 0.45, z + 0.06, 2.05, 7.55, z + 0.2, C, bevel=0.03)
    p.lathe(1.25, 4.0, [(0, 5.1), (0.4, 5.1), (0.4, 6.3), (0.3, 6.3), (0.3, 5.2), (0, 5.2)], C, n=16)  # a cylinder vase
    books(p, 5.5, 2.6, [1.6, 1.8, 1.5, 1.7])


@piece("bau", "bauShelfRed")
def _(p):
    p.box(0.42, 0.5, 2.85, 0.52, 2.7, 4.85, C, bevel=0.01)  # a red back panel
    books(p, 0.7, 4.9, [1.7, 1.5, 1.8])
    p.box(0.7, 5.5, 0.5, 1.9, 7.3, 1.5, C, bevel=0.04)


@piece("bau", "bauShelfYellow")
def _(p):
    p.box(0.42, 5.3, 5.15, 0.52, 7.5, 7.15, C, bevel=0.01)
    ball(p, 1.25, 1.6, 3.3, 0.5)
    books(p, 3.0, 0.3, [1.6, 1.4])


@piece("bau", "bauShelfBlue")
def _(p):
    p.box(0.42, 2.9, 0.55, 0.52, 5.1, 2.55, C, bevel=0.01)
    p.box(0.8, 6.0, 5.1, 1.8, 7.0, 6.1, C, bevel=0.03)
    p.lathe(1.25, 6.3, [(0, 2.8), (0.5, 2.8), (0, 3.9)], C, n=18)


# ---- rug (two by two tiles): a colour-block composition

@piece("bau", "bauRugBase")
def _(p):
    p.box(0.3, 0.3, 0, 7.7, 7.7, 0.14, C, bevel=0.05)


@piece("bau", "bauRugRed")
def _(p):
    p.lathe(5.3, 2.7, [(0, 0.12), (1.7, 0.12), (1.7, 0.2), (0, 0.2)], C, n=36)


@piece("bau", "bauRugYellow")
def _(p):
    plate(p, [(1.0, 4.3), (4.2, 4.3), (2.6, 7.0)], 0.12, 0.19)


@piece("bau", "bauRugBlue")
def _(p):
    p.box(1.0, 1.0, 0.1, 3.4, 3.4, 0.19, C, bevel=0.02)


@piece("bau", "bauRugLine")
def _(p):
    p.box(0.7, 3.75, 0.1, 7.3, 3.95, 0.215, C, bevel=0.02)
    p.box(4.5, 0.7, 0.1, 4.7, 7.3, 0.215, C, bevel=0.02)
    p.box(5.4, 5.0, 0.1, 7.0, 5.2, 0.2, C, bevel=0.02)
    p.box(5.4, 5.6, 0.1, 7.0, 5.8, 0.2, C, bevel=0.02)
    p.box(5.4, 6.2, 0.1, 7.0, 6.4, 0.2, C, bevel=0.02)


# ---- plant: straight blades in a plain cylinder

@piece("bau", "bauPlantPot")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.9, 0.0), (0.9, 1.9), (0.78, 1.9), (0.78, 1.7), (0, 1.7)], C, n=24)


@piece("bau", "bauPlantLeaf")
def _(p):
    for k in range(9):
        a = k * 2.4
        tall = 2.6 + 0.6 * (k % 3)
        p.leaf((2.0 + 0.3 * cos(a), 2.0 + 0.3 * sin(a), 1.7), a, 0.35, 0.34, tall, 0.05, C)


# ---- primary block cabinet (two tiles long)

@piece("bau", "bauCabinetBody")
def _(p):
    p.box(0.4, 0.35, 0.9, 2.4, 7.65, 3.9, C, bevel=0.05)


@piece("bau", "bauCabinetMetal")
def _(p):
    for y in (0.9, 7.1):
        bent(p, [(0.7, y, 0.95), (0.7, y, 0.1), (2.1, y, 0.1), (2.1, y, 0.95)], 0.09, rad=0.25)
    # dark finger slots between the doors
    p.box(2.38, 0.5, 2.36, 2.47, 7.5, 2.44, C, bevel=0.01)


def bau_door(p, i, j):
    y0 = 0.5 + j * 1.76
    z0 = 1.05 + i * 1.42
    p.box(2.36, y0, z0, 2.5, y0 + 1.7, z0 + 1.3, C, bevel=0.03)


@piece("bau", "bauCabinetWhite")
def _(p):
    for i, j in ((0, 1), (1, 0), (1, 2), (0, 3)):
        bau_door(p, i, j)


@piece("bau", "bauCabinetRed")
def _(p):
    bau_door(p, 0, 0)
    bau_door(p, 1, 3)


@piece("bau", "bauCabinetYellow")
def _(p):
    bau_door(p, 1, 1)
    p.lathe(1.4, 6.2, [(0, 3.9), (0.5, 3.9), (0.5, 4.0), (0.1, 4.05), (0.1, 5.0), (0, 5.0)], C, n=16)  # a small desk lamp stem
    p.lathe(1.4, 6.2, [(0, 5.5)] + [(0.6 * cos(pi / 2 * k / 6), 5.0 + 0.6 * sin(pi / 2 * k / 6)) for k in range(6, -1, -1)][::-1], C, n=18)


@piece("bau", "bauCabinetBlue")
def _(p):
    bau_door(p, 0, 2)
    p.box(1.0, 1.2, 3.9, 1.9, 2.6, 4.15, C, bevel=0.03)  # two flat books
    p.box(1.05, 1.3, 4.15, 1.85, 2.5, 4.35, C, bevel=0.03)


# ================================================================= ART DECO
# From the style sheet: heavy solid bodies on plinths with one brass band,
# stepped skyscraper tops, sunbursts made of a few thick rays, round tub
# backs with bold flutes, black and gold with jewel velvet.

def stadium(x0, y0, x1, y1, n=10):
    """A racetrack outline: straight sides along y, round ends."""
    r = (x1 - x0) / 2
    cx = (x0 + x1) / 2
    pts = [(cx + r * cos(pi + pi * i / n), y0 + r + r * sin(pi + pi * i / n)) for i in range(n + 1)]
    pts += [(cx + r * cos(pi * i / n), y1 - r + r * sin(pi * i / n)) for i in range(n + 1)]
    return pts


def roundrect(x0, y0, x1, y1, r, n=5):
    pts = []
    for cx, cy, a0 in ((x1 - r, y1 - r, 0), (x0 + r, y1 - r, 90), (x0 + r, y0 + r, 180), (x1 - r, y0 + r, 270)):
        for i in range(n + 1):
            a = math.radians(a0 + 90 * i / n)
            pts.append((cx + r * cos(a), cy + r * sin(a)))
    return pts


def flute(p, x, y, z0, z1, r=0.36):
    """One fat upright roll with a round top."""
    p.lathe(x, y, [(0, z0), (r, z0), (r, z1 - r * 0.6), (r * 0.8, z1 - r * 0.2), (r * 0.4, z1), (0, z1)], C, n=10)


def ray(p, x0, x1, oy, oz, deg, r0, r1, w):
    """A straight bar on an upright face, pointing out from (oy, oz)."""
    a = math.radians(deg)
    d = (r0 + r1) / 2
    cy, cz, half = oy + d * cos(a), oz + d * sin(a), (r1 - r0) / 2
    p.box(x0, cy - half, cz - w / 2, x1, cy + half, cz + w / 2, C, bevel=0.02, rot=("X", deg))


# ---- sofa (two tiles long): round ends, a fluted back, a plinth with a band

@piece("deco", "decoSofaVelvet")
def _(p):
    plate(p, stadium(0.75, 0.35, 3.45, 7.65), 0.5, 1.55)
    for i in range(8):
        flute(p, 1.05, 1.7 + i * 0.657, 1.0, 4.1)
    for k, deg in enumerate((215, 250, 285)):
        a = math.radians(deg)
        h = 3.7 - 0.45 * k
        flute(p, 2.1 + 1.05 * cos(a), 1.7 + 1.05 * sin(a), 1.0, h)
        flute(p, 2.1 + 1.05 * cos(a), 6.3 - 1.05 * sin(a), 1.0, h)
    for y0 in (1.0, 4.05):
        p.puff(1.35, y0, 1.45, 3.4, y0 + 2.95, 2.05, C, e=0.45, nu=20, nv=8)


@piece("deco", "decoSofaPlinth")
def _(p):
    plate(p, stadium(0.9, 0.5, 3.3, 7.5), 0.0, 0.52)


@piece("deco", "decoSofaBrass")
def _(p):
    plate(p, stadium(0.82, 0.42, 3.38, 7.58), 0.3, 0.46)


@piece("deco", "decoSofaCushion")
def _(p):
    p.lathe(0, 0, [(0, -1.0), (0.4, -1.0), (0.46, -0.9), (0.46, 0.9), (0.4, 1.0), (0, 1.0)], C, n=14, matrix=Matrix.Translation((1.75, 4.0, 2.4)) @ Matrix.Rotation(math.radians(90), 4, "X"))


# ---- tub chair: one round wall of flutes

@piece("deco", "decoTubVelvet")
def _(p):
    for k, deg in enumerate((75, 105, 135, 165, 195, 225, 255, 285)):
        a = math.radians(deg)
        h = 4.0 - 0.5 * abs(k - 3.5) / 3.5 * 2
        flute(p, 2.1 + 1.2 * cos(a), 2.0 + 1.2 * sin(a), 0.9, h, r=0.37)
    p.lathe(2.1, 2.0, [(0, 0.5), (1.4, 0.5), (1.45, 1.5), (0, 1.5)], C, n=24)
    p.lathe(2.25, 2.0, [(0, 1.45), (1.0, 1.45), (1.12, 1.7), (1.0, 1.95), (0, 2.02)], C, n=24)


@piece("deco", "decoTubPlinth")
def _(p):
    p.lathe(2.1, 2.0, [(0, 0.0), (1.3, 0.0), (1.3, 0.52), (0, 0.52)], C, n=24)


@piece("deco", "decoTubBrass")
def _(p):
    p.lathe(2.1, 2.0, [(1.2, 0.3), (1.38, 0.3), (1.38, 0.46), (1.2, 0.46), (1.2, 0.3)], C, n=24)


# ---- dining chair with a fan back

@piece("deco", "decoChairFrame")
def _(p):
    for x, y in ((1.15, 1.15), (2.85, 1.15), (1.15, 2.85), (2.85, 2.85)):
        p.lathe(x, y, [(0, 0.3), (0.1, 0.3), (0.17, 2.2), (0, 2.2)], C, n=4)
    p.box(1.0, 1.0, 2.15, 3.0, 3.0, 2.4, C, bevel=0.05)
    p.box(0.95, 1.5, 2.3, 1.2, 2.5, 3.0, C, bevel=0.04)


@piece("deco", "decoChairVelvet")
def _(p):
    p.box(1.02, 1.02, 2.38, 2.98, 2.98, 2.75, C, bevel=0.14, seg=2)
    for deg in (60, 90, 120):
        ray(p, 0.95, 1.2, 2.0, 2.5, deg, 0.5, 2.7, 0.78)


@piece("deco", "decoChairBrass")
def _(p):
    for x, y in ((1.15, 1.15), (2.85, 1.15), (1.15, 2.85), (2.85, 2.85)):
        p.lathe(x, y, [(0, 0.0), (0.08, 0.0), (0.11, 0.32), (0, 0.32)], C, n=4)
    ball(p, 1.08, 2.0, 2.85, 0.3, nu=10, nv=6)


# ---- dining table (two tiles long): a racetrack top on a stepped pedestal

@piece("deco", "decoTableLacquer")
def _(p):
    plate(p, stadium(0.5, 0.3, 3.5, 7.7, n=12), 3.7, 3.95)
    p.box(1.0, 2.0, 0.0, 3.0, 6.0, 0.5, C, bevel=0.04)
    p.box(1.3, 2.6, 0.5, 2.7, 5.4, 1.0, C, bevel=0.04)
    p.box(1.6, 3.2, 1.0, 2.4, 4.8, 3.2, C, bevel=0.04)
    p.box(1.3, 2.6, 3.2, 2.7, 5.4, 3.7, C, bevel=0.04)


@piece("deco", "decoTableBrass")
def _(p):
    plate(p, stadium(0.43, 0.23, 3.57, 7.77, n=12), 3.76, 3.89)
    p.box(0.95, 1.95, 0.18, 3.05, 6.05, 0.32, C, bevel=0.02)
    p.box(1.55, 3.15, 2.0, 2.45, 4.85, 2.14, C, bevel=0.02)
    # a low fan centrepiece
    p.lathe(2.0, 4.0, [(0, 3.95), (0.5, 3.95), (0.2, 4.1), (0.75, 4.5), (0.65, 4.5), (0, 4.15)], C, n=18)


# ---- coffee table: marble on a stepped black base

@piece("deco", "decoCoffeeStone")
def _(p):
    plate(p, roundrect(0.55, 0.55, 3.45, 3.45, 0.6), 1.5, 1.75)


@piece("deco", "decoCoffeeBase")
def _(p):
    plate(p, roundrect(0.9, 0.9, 3.1, 3.1, 0.4), 0.0, 0.5)
    plate(p, roundrect(1.2, 1.2, 2.8, 2.8, 0.3), 0.5, 1.1)
    plate(p, roundrect(0.9, 0.9, 3.1, 3.1, 0.4), 1.1, 1.5)


@piece("deco", "decoCoffeeBrass")
def _(p):
    plate(p, roundrect(0.84, 0.84, 3.16, 3.16, 0.44), 0.2, 0.34)
    plate(p, roundrect(0.48, 0.48, 3.52, 3.52, 0.64), 1.56, 1.66)


# ---- floor lamp: stepped base, brass column, tiered glass shade

@piece("deco", "decoLampBase")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (1.0, 0.0), (1.0, 0.25), (0.75, 0.25), (0.75, 0.5), (0.5, 0.5), (0.5, 0.75), (0, 0.75)], C, n=8)


@piece("deco", "decoLampBrass")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.75), (0.14, 0.75), (0.14, 5.5), (0.55, 5.6), (0, 5.6)], C, n=12)
    for z, r in ((6.0, 1.14), (6.42, 0.86), (6.84, 0.58)):
        p.lathe(2.0, 2.0, [(r - 0.1, z - 0.04), (r, z - 0.04), (r, z + 0.04), (r - 0.1, z + 0.04), (r - 0.1, z - 0.04)], C, n=24)
    ball(p, 2.0, 2.0, 7.35, 0.16)


@piece("deco", "decoLampShade")
def _(p):
    p.lathe(2.0, 2.0, [(0, 5.6), (1.1, 5.6), (1.1, 6.0), (0.82, 6.0), (0.82, 6.42), (0.54, 6.42), (0.54, 6.84), (0.26, 6.84), (0.26, 7.25), (0, 7.25)], C, n=24)


# ---- skyline bookcase: three tiers, each narrower

def case(p, x0, y0, z0, x1, y1, z1, t=0.2):
    p.box(x0, y0, z0, x1, y0 + t, z1, C, bevel=0.03)
    p.box(x0, y1 - t, z0, x1, y1, z1, C, bevel=0.03)
    p.box(x0, y0, z1 - t, x1, y1, z1, C, bevel=0.03)
    p.box(x0, y0, z0, x1, y1, z0 + t, C, bevel=0.03)


DECO_TIERS = ((0.4, 3.6, 0.3, 3.3), (0.9, 3.1, 3.3, 5.7), (1.4, 2.6, 5.7, 7.6))


@piece("deco", "decoShelfLacquer")
def _(p):
    p.box(0.5, 0.5, 0.0, 2.1, 3.5, 0.32, C, bevel=0.03)
    for y0, y1, z0, z1 in DECO_TIERS:
        case(p, 0.4, y0, z0, 2.2, y1, z1)


@piece("deco", "decoShelfWood")
def _(p):
    for y0, y1, z0, z1 in DECO_TIERS:
        p.box(0.4, y0 + 0.1, z0 + 0.1, 0.55, y1 - 0.1, z1 - 0.1, C, bevel=0.01)
    p.box(0.5, 0.55, 1.7, 2.1, 3.45, 1.85, C, bevel=0.02)


@piece("deco", "decoShelfBrass")
def _(p):
    for y0, y1, z0, z1 in DECO_TIERS:
        p.box(2.18, y0, z1 - 0.2, 2.26, y1, z1 - 0.06, C, bevel=0.02)
    p.lathe(1.3, 2.0, [(0, 7.6), (0.25, 7.6), (0.1, 7.8), (0.06, 8.7), (0, 8.8)], C, n=8)
    p.lathe(1.3, 2.0, [(0, 5.9), (0.3, 5.9), (0.12, 6.1), (0.4, 6.6), (0.3, 6.9), (0, 6.9)], C, n=14)
    ball(p, 1.3, 1.4, 3.85, 0.35)


@piece("deco", "decoShelfBooks")
def _(p):
    books(p, 0.7, 0.3, [1.0, 1.15, 0.95, 1.1, 1.0, 1.15])
    books(p, 1.6, 1.65, [1.1, 1.2, 1.0, 1.15])
    books(p, 1.9, 3.3, [1.5, 1.7, 1.4])


# ---- rug (two by two tiles): a gold sunburst on black

@piece("deco", "decoRugBase")
def _(p):
    p.box(0.3, 0.3, 0, 7.7, 7.7, 0.14, C, bevel=0.05)


@piece("deco", "decoRugCream")
def _(p):
    outline(p, 0.7, 0.7, 7.3, 7.3, 0.22, z=0.19)
    p.lathe(4.0, 4.0, [(0, 0.1), (0.75, 0.1), (0.75, 0.21), (0, 0.21)], C, n=24)


@piece("deco", "decoRugGold")
def _(p):
    for k in range(12):
        a0, a1 = math.radians(k * 30 - 8), math.radians(k * 30 + 8)
        plate(p, [(4 + 1.0 * cos(a0), 4 + 1.0 * sin(a0)), (4 + 2.7 * cos(a0), 4 + 2.7 * sin(a0)),
                  (4 + 2.7 * cos(a1), 4 + 2.7 * sin(a1)), (4 + 1.0 * cos(a1), 4 + 1.0 * sin(a1))], 0.1, 0.19)
    outline(p, 1.15, 1.15, 6.85, 6.85, 0.08, z=0.19)


# ---- palm in a stepped urn

@piece("deco", "decoPalmUrn")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.6, 0.0), (0.6, 0.3), (0.45, 0.3), (0.45, 0.55), (0.75, 0.95), (0.95, 1.6), (0.95, 1.9), (0.8, 1.9), (0.8, 1.75), (0, 1.75)], C, n=8)


@piece("deco", "decoPalmBrass")
def _(p):
    p.lathe(2.0, 2.0, [(0.9, 1.5), (1.0, 1.5), (1.0, 1.68), (0.9, 1.68), (0.9, 1.5)], C, n=8)
    p.lathe(2.0, 2.0, [(0.55, 0.1), (0.65, 0.1), (0.65, 0.22), (0.55, 0.22), (0.55, 0.1)], C, n=8)


@piece("deco", "decoPalmLeaf")
def _(p):
    p.tube([(2.0, 2.0, 1.7), (2.05, 2.0, 3.0), (2.0, 2.05, 4.2)], 0.12, C, n=6)
    for k in range(9):
        a = k * 2 * pi / 9 + 0.2
        p.leaf((2.0, 2.0, 4.1), a, 1.7, 0.62, 1.6 + 0.4 * (k % 2), 1.7, C)
    for k in range(4):
        a = k * pi / 2 + 0.7
        p.leaf((2.0, 2.0, 4.2), a, 0.8, 0.5, 2.0, 0.6, C)


# ---- sunrise cabinet (two tiles long)

@piece("deco", "decoCabinetLacquer")
def _(p):
    p.box(0.4, 0.3, 0.5, 2.4, 7.7, 3.7, C, bevel=0.14, seg=2)
    p.box(0.6, 0.5, 0.0, 2.2, 7.5, 0.52, C, bevel=0.03)
    # a stepped back panel behind the mirror
    p.box(0.4, 1.4, 3.7, 0.62, 6.6, 4.5, C, bevel=0.03)
    p.box(0.4, 2.2, 4.5, 0.62, 5.8, 5.2, C, bevel=0.03)
    p.box(0.4, 3.0, 5.2, 0.62, 5.0, 5.8, C, bevel=0.03)


@piece("deco", "decoCabinetWood")
def _(p):
    for deg in (20, 55, 90, 125, 160):
        ray(p, 2.36, 2.48, 4.0, 0.95, deg, 0.5, 2.55, 0.62)


@piece("deco", "decoCabinetBrass")
def _(p):
    for deg in (2, 37.5, 72.5, 107.5, 142.5, 178):
        ray(p, 2.38, 2.52, 4.0, 0.95, deg, 0.4, 2.65, 0.12)
    ball(p, 2.42, 4.0, 0.95, 0.5, nu=12, nv=8)
    p.box(0.54, 0.44, 0.28, 2.26, 7.56, 0.42, C, bevel=0.02)
    p.box(0.36, 0.26, 3.56, 2.44, 7.74, 3.66, C, bevel=0.02)


@piece("deco", "decoCabinetMirror")
def _(p):
    p.box(0.6, 1.6, 3.72, 0.68, 6.4, 4.4, C, bevel=0.01)
    p.box(0.6, 2.4, 4.4, 0.68, 5.6, 5.1, C, bevel=0.01)
    p.box(0.6, 3.2, 5.1, 0.68, 4.8, 5.7, C, bevel=0.01)


# ---- fan vanity console: D-shaped marble top and a fan mirror

def dee(x0, y0, y1, bulge, n=12):
    r = (y1 - y0) / 2
    return [(x0, y0)] + [(x0 + 0.5 + bulge * cos(-pi / 2 + pi * i / n), (y0 + y1) / 2 + r * sin(-pi / 2 + pi * i / n)) for i in range(n + 1)] + [(x0, y1)]


@piece("deco", "decoVanityLacquer")
def _(p):
    plate(p, dee(0.5, 0.75, 3.25, 1.3), 0.0, 0.5)
    plate(p, dee(0.4, 0.55, 3.45, 1.5), 0.5, 3.1)


@piece("deco", "decoVanityStone")
def _(p):
    plate(p, dee(0.35, 0.4, 3.6, 1.7), 3.1, 3.32)


@piece("deco", "decoVanityMirror")
def _(p):
    for deg in (12, 38, 64, 90, 116, 142, 168):
        ray(p, 0.42, 0.52, 2.0, 3.4, deg, 0.4, 1.85, 0.5)


@piece("deco", "decoVanityBrass")
def _(p):
    for deg in (0, 25, 51, 77, 103, 129, 155, 180):
        ray(p, 0.44, 0.58, 2.0, 3.4, deg, 0.3, 1.95, 0.1)
    ball(p, 0.5, 2.0, 3.45, 0.42, nu=12, nv=8)
    plate(p, dee(0.44, 0.69, 3.31, 1.36), 0.28, 0.42)
    for y in (1.3, 2.7):  # two round pulls on the front
        ball(p, 2.25, y, 2.2, 0.14)


# ============================================================== TRADITIONAL
# From the style sheet: dark polished wood, rolled arms, an arched camel
# back, curved and turned legs, cornices and raised panels, one patterned rug.

def wall(p, pts, x0, x1):
    """A flat shape drawn in (y, z), from x0 to x1 thick."""
    b = bmesh.new()
    front = [b.verts.new((x1, y, z)) for y, z in pts]
    back = [b.verts.new((x0, y, z)) for y, z in pts]
    b.faces.new(front)
    b.faces.new(back[::-1])
    for i in range(len(pts)):
        j = (i + 1) % len(pts)
        b.faces.new((front[i], front[j], back[j], back[i]))
    p._take(b, C)


def arch(y0, y1, z0, z1, peak, n=12):
    """An outline with a flat bottom and a top that rises in the middle."""
    return [(y0, z0)] + [(y0 + (y1 - y0) * i / n, z1 + peak * sin(pi * i / n)) for i in range(n + 1)] + [(y1, z0)]


def roll(p, x0, x1, y, z, r):
    """A fat roll lying along x, for scroll arms."""
    h = (x1 - x0) / 2
    p.lathe(0, 0, [(0, -h), (r * 0.8, -h), (r, -h + 0.12), (r, h - 0.12), (r * 0.8, h), (0, h)], C, n=14,
            matrix=Matrix.Translation(((x0 + x1) / 2, y, z)) @ Matrix.Rotation(math.radians(90), 4, "Y"))


def turned(p, x, y, z0, z1, r):
    """A turned leg: ring, vase, ring."""
    h = z1 - z0
    p.lathe(x, y, [(0, z0), (r * 0.7, z0), (r * 0.75, z0 + 0.08 * h), (r * 1.25, z0 + 0.16 * h), (r * 0.6, z0 + 0.3 * h),
                   (r, z0 + 0.62 * h), (r * 0.7, z0 + 0.78 * h), (r * 1.3, z0 + 0.86 * h), (r * 1.15, z1), (0, z1)], C, n=10)


def cabriole(p, x, y, dx, dy, z1, r=0.15):
    """A curved leg: out at the knee, in at the ankle, a pad foot."""
    pts = [(x, y, z1), (x + 0.2 * dx, y + 0.2 * dy, z1 * 0.74), (x + 0.02 * dx, y + 0.02 * dy, z1 * 0.3), (x + 0.14 * dx, y + 0.14 * dy, 0.1)]
    p.tube(pts, r, C, n=8)
    ball(p, x + 0.02 * dx, y + 0.02 * dy, z1 - 0.05, r * 1.5, nu=8, nv=6)
    ball(p, x + 0.2 * dx, y + 0.2 * dy, 0.12, r * 1.5, squash=0.6, nu=8, nv=6)


# ---- camelback sofa (two tiles long)

@piece("trad", "tradSofaFabric")
def _(p):
    p.box(0.5, 0.45, 0.3, 3.5, 7.55, 1.3, C, bevel=0.1, seg=2)
    wall(p, arch(0.85, 7.15, 1.0, 3.2, 1.0), 0.4, 1.15)
    for y in (0.72, 7.28):
        p.box(0.5, y - 0.38, 1.2, 3.4, y + 0.38, 2.5, C, bevel=0.12, seg=2)
        roll(p, 0.55, 3.5, y, 2.55, 0.5)
    for i in range(3):
        y0 = 1.2 + i * 1.87
        p.puff(1.1, y0, 1.2, 3.6, y0 + 1.84, 1.95, C, e=0.45, nu=18, nv=8)


@piece("trad", "tradSofaPillow")
def _(p):
    p.puff(1.15, 1.25, 1.9, 1.75, 2.55, 3.2, C, e=0.55, rot=("Y", -14), nu=14, nv=8)
    p.puff(1.15, 5.45, 1.9, 1.75, 6.75, 3.2, C, e=0.55, rot=("Y", -14), nu=14, nv=8)


@piece("trad", "tradSofaWood")
def _(p):
    for x, y in ((0.85, 0.8), (3.15, 0.8), (0.85, 7.2), (3.15, 7.2)):
        ball(p, x, y, 0.2, 0.3, squash=0.75, nu=10, nv=6)
    for y in (0.72, 7.28):  # scroll rosettes on the arm fronts
        p.lathe(0, 0, [(0, -0.05), (0.26, -0.05), (0.3, 0.0), (0.2, 0.08), (0, 0.1)], C, n=12,
                matrix=Matrix.Translation((3.5, y, 2.55)) @ Matrix.Rotation(math.radians(90), 4, "Y"))
    p.box(3.44, 0.5, 0.3, 3.56, 7.5, 0.48, C, bevel=0.03)


# ---- wingback chair

@piece("trad", "tradWingFabric")
def _(p):
    p.box(0.6, 0.5, 0.9, 3.4, 3.5, 1.75, C, bevel=0.1, seg=2)
    wall(p, arch(0.75, 3.25, 1.5, 4.7, 0.5), 0.45, 1.1)
    for y0, y1 in ((0.4, 0.85), (3.15, 3.6)):
        p.box(0.9, y0, 2.5, 2.05, y1, 4.8, C, bevel=0.2, seg=3)
    for y in (0.72, 3.28):
        p.box(0.7, y - 0.3, 1.6, 3.3, y + 0.3, 2.5, C, bevel=0.1, seg=2)
        roll(p, 0.9, 3.4, y, 2.58, 0.42)


@piece("trad", "tradWingCushion")
def _(p):
    p.puff(1.05, 1.05, 1.65, 3.5, 2.95, 2.3, C, e=0.45, nu=18, nv=8)
    p.puff(1.05, 1.3, 2.25, 1.5, 2.7, 3.4, C, e=0.55, rot=("Y", -10), nu=14, nv=8)


@piece("trad", "tradWingWood")
def _(p):
    cabriole(p, 3.1, 0.8, 1, -0.4, 0.95)
    cabriole(p, 3.1, 3.2, 1, 0.4, 0.95)
    for y in (0.8, 3.2):
        p.tube([(0.85, y, 0.95), (0.65, y, 0.0)], 0.13, C, n=6)


# ---- dining chair: arched rail, vase splat, curved front legs

@piece("trad", "tradChairWood")
def _(p):
    cabriole(p, 2.85, 1.2, 1, -0.5, 2.15, r=0.13)
    cabriole(p, 2.85, 2.8, 1, 0.5, 2.15, r=0.13)
    for y in (1.15, 2.85):
        p.tube([(1.15, y, 0.0), (1.1, y, 2.3), (0.9, y, 5.2)], 0.12, C, n=6)
    p.tube([(0.9, 1.15 + 1.7 * i / 8, 5.2 + 0.35 * sin(pi * i / 8)) for i in range(9)], 0.14, C, n=6)
    wall(p, [(1.75, 2.4), (2.25, 2.4), (2.42, 3.3), (2.15, 4.0), (2.45, 4.7), (2.3, 5.4), (1.7, 5.4), (1.55, 4.7), (1.85, 4.0), (1.58, 3.3)], 0.92, 1.04)
    p.box(1.0, 1.05, 2.1, 3.0, 2.95, 2.36, C, bevel=0.05)


@piece("trad", "tradChairFabric")
def _(p):
    p.puff(1.05, 1.1, 2.25, 3.02, 2.9, 2.78, C, e=0.4, nu=16, nv=8)


# ---- dining table (two tiles long) on turned legs

@piece("trad", "tradTableWood")
def _(p):
    plate(p, roundrect(0.4, 0.3, 3.6, 7.7, 0.5), 3.78, 4.0)
    plate(p, roundrect(0.48, 0.38, 3.52, 7.62, 0.46), 3.68, 3.78)
    p.box(0.8, 0.8, 3.25, 3.2, 7.2, 3.7, C, bevel=0.05)
    for x, y in ((0.95, 0.95), (3.05, 0.95), (0.95, 7.05), (3.05, 7.05)):
        turned(p, x, y, 0.0, 3.3, 0.2)


@piece("trad", "tradTableBrass")
def _(p):
    for y in (3.1, 4.9):
        p.lathe(2.0, y, [(0, 4.04), (0.3, 4.04), (0.32, 4.12), (0.1, 4.2), (0.14, 4.5), (0.07, 4.8), (0.2, 4.95), (0.2, 5.02), (0, 5.02)], C, n=12)


@piece("trad", "tradTableLinen")
def _(p):
    p.box(1.35, 1.0, 3.98, 2.65, 7.0, 4.05, C, bevel=0.02)
    for y in (3.1, 4.9):
        p.lathe(2.0, y, [(0, 5.0), (0.09, 5.0), (0.09, 5.75), (0, 5.8)], C, n=8)
    p.lathe(2.0, 4.0, [(0, 4.05), (0.35, 4.05), (0.6, 4.25), (0.65, 4.4), (0.55, 4.4), (0, 4.15)], C, n=16)


# ---- two-tier coffee table

@piece("trad", "tradCoffeeWood")
def _(p):
    plate(p, roundrect(0.55, 0.55, 3.45, 3.45, 0.35), 1.62, 1.82)
    plate(p, roundrect(0.65, 0.65, 3.35, 3.35, 0.3), 1.52, 1.62)
    p.box(0.95, 0.95, 0.55, 3.05, 3.05, 0.7, C, bevel=0.04)
    for x, y in ((0.95, 0.95), (3.05, 0.95), (0.95, 3.05), (3.05, 3.05)):
        turned(p, x, y, 0.0, 1.55, 0.16)


@piece("trad", "tradCoffeeBooks")
def _(p):
    p.box(1.3, 1.2, 0.7, 2.5, 2.1, 0.92, C, bevel=0.03)
    p.box(1.4, 1.3, 0.92, 2.4, 2.0, 1.1, C, bevel=0.03)
    p.box(1.2, 1.9, 1.82, 2.3, 2.9, 2.0, C, bevel=0.03, rot=("Z", 12))


@piece("trad", "tradCoffeeChina")
def _(p):
    p.lathe(2.6, 1.5, [(0, 1.82), (0.2, 1.82), (0.3, 2.05), (0.34, 2.2), (0.28, 2.2), (0, 1.9)], C, n=12)
    p.lathe(2.6, 1.5, [(0, 1.82), (0.45, 1.82), (0.5, 1.87), (0, 1.87)], C, n=14)


# ---- floor lamp: turned brass column, cream shade

@piece("trad", "tradLampWood")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.85, 0.0), (0.9, 0.14), (0.55, 0.3), (0.3, 0.42), (0, 0.42)], C, n=18)


@piece("trad", "tradLampBrass")
def _(p):
    turned(p, 2.0, 2.0, 0.4, 2.9, 0.2)
    turned(p, 2.0, 2.0, 2.9, 5.3, 0.16)
    ball(p, 2.0, 2.0, 6.85, 0.14)


@piece("trad", "tradLampShade")
def _(p):
    p.lathe(2.0, 2.0, [(0, 5.2), (1.25, 5.2), (1.25, 5.3), (0.6, 6.7), (0, 6.75)], C, n=20)


# ---- bookcase: cornice, open shelves, panelled doors, bun feet

@piece("trad", "tradCaseWood")
def _(p):
    for x, y in ((0.75, 0.75), (1.9, 0.75), (0.75, 3.25), (1.9, 3.25)):
        ball(p, x, y, 0.18, 0.3, squash=0.7, nu=10, nv=6)
    p.box(0.4, 0.4, 0.3, 2.2, 3.6, 3.0, C, bevel=0.05)
    p.box(0.34, 0.34, 2.95, 2.3, 3.66, 3.15, C, bevel=0.04)
    case(p, 0.5, 0.5, 3.15, 2.0, 3.5, 7.6)
    p.box(0.55, 0.6, 5.3, 1.95, 3.4, 5.45, C, bevel=0.02)
    p.box(0.4, 0.4, 7.6, 2.15, 3.6, 7.82, C, bevel=0.04)
    p.box(0.3, 0.3, 7.82, 2.32, 3.7, 8.05, C, bevel=0.05)


@piece("trad", "tradCasePanel")
def _(p):
    for y0, y1 in ((0.6, 1.92), (2.08, 3.4)):
        p.box(2.18, y0, 0.55, 2.26, y1, 2.75, C, bevel=0.03)
        p.box(2.24, y0 + 0.22, 0.8, 2.31, y1 - 0.22, 2.5, C, bevel=0.03)
    p.box(0.5, 0.6, 3.3, 0.62, 3.4, 7.5, C, bevel=0.01)


@piece("trad", "tradCaseBooks")
def _(p):
    books(p, 0.75, 3.15, [1.6, 1.75, 1.5, 1.7, 1.6, 1.75, 1.5])
    books(p, 1.3, 5.25, [1.7, 1.55, 1.8, 1.6])


@piece("trad", "tradCaseBrass")
def _(p):
    for y in (1.75, 2.25):
        ball(p, 2.34, y, 1.7, 0.1)
    p.lathe(1.25, 1.0, [(0, 5.45), (0.25, 5.45), (0.1, 5.6), (0.3, 6.1), (0.2, 6.5), (0, 6.5)], C, n=12)
    books(p, 2.75, 3.15, [1.3, 1.45])


# ---- rug (two by two tiles): red field, navy border, cream medallion

@piece("trad", "tradRugBase")
def _(p):
    p.box(0.3, 0.3, 0, 7.7, 7.7, 0.14, C, bevel=0.05)


@piece("trad", "tradRugNavy")
def _(p):
    outline(p, 0.6, 0.6, 7.4, 7.4, 0.55, z=0.18)
    diamond(p, 4.0, 4.0, 1.5, z=0.215)


@piece("trad", "tradRugCream")
def _(p):
    diamond(p, 4.0, 4.0, 2.7, z=0.185)
    outline(p, 0.78, 0.78, 7.22, 7.22, 0.1, z=0.205)
    for cx, cy in ((1.9, 1.9), (6.1, 1.9), (1.9, 6.1), (6.1, 6.1)):
        diamond(p, cx, cy, 0.6, z=0.19)


@piece("trad", "tradRugGold")
def _(p):
    diamond(p, 4.0, 4.0, 0.7, z=0.24)
    for cx, cy in ((4.0, 1.75), (4.0, 6.25), (1.6, 4.0), (6.4, 4.0)):
        diamond(p, cx, cy, 0.35, z=0.19)
    outline(p, 1.25, 1.25, 6.75, 6.75, 0.07, z=0.18)


# ---- fern in an urn on a stand

@piece("trad", "tradFernStand")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.75, 0.0), (0.78, 0.15), (0.3, 0.3), (0, 0.3)], C, n=16)
    turned(p, 2.0, 2.0, 0.28, 2.0, 0.2)
    p.lathe(2.0, 2.0, [(0, 2.0), (0.7, 2.0), (0.75, 2.1), (0.7, 2.2), (0, 2.2)], C, n=16)


@piece("trad", "tradFernUrn")
def _(p):
    p.lathe(2.0, 2.0, [(0, 2.2), (0.4, 2.2), (0.42, 2.35), (0.3, 2.45), (0.75, 2.9), (0.85, 3.3), (0.9, 3.45), (0.78, 3.45), (0, 3.3)], C, n=18)


@piece("trad", "tradFernBlue")
def _(p):
    p.lathe(2.0, 2.0, [(0.8, 3.12), (0.9, 3.15), (0.92, 3.32), (0.83, 3.34), (0.8, 3.12)], C, n=18)
    p.lathe(2.0, 2.0, [(0.38, 2.24), (0.46, 2.24), (0.46, 2.34), (0.38, 2.34), (0.38, 2.24)], C, n=18)


@piece("trad", "tradFernLeaf")
def _(p):
    for k in range(13):
        a = k * 2.4
        p.leaf((2.0 + 0.2 * cos(a), 2.0 + 0.2 * sin(a), 3.3), a, 1.55, 0.6, 1.5 + 0.4 * (k % 3), 2.3, C)
    for k in range(5):
        a = k * 1.26 + 0.4
        p.leaf((2.0, 2.0, 3.3), a, 0.6, 0.5, 2.0, 0.5, C)


# ---- sideboard (two tiles long) on turned legs with a marble top

@piece("trad", "tradBoardWood")
def _(p):
    p.box(0.5, 0.4, 1.0, 2.4, 7.6, 3.5, C, bevel=0.06)
    for x, y in ((0.72, 0.62), (2.18, 0.62), (0.72, 7.38), (2.18, 7.38)):
        turned(p, x, y, 0.0, 1.02, 0.17)


@piece("trad", "tradBoardPanel")
def _(p):
    for y0 in (0.6, 2.9, 5.2):
        p.box(2.38, y0, 2.78, 2.46, y0 + 2.2, 3.36, C, bevel=0.03)
    for y0, y1 in ((0.6, 3.95), (4.05, 7.4)):
        p.box(2.38, y0, 1.18, 2.46, y1, 2.66, C, bevel=0.03)
        p.box(2.44, y0 + 0.3, 1.42, 2.51, y1 - 0.3, 2.42, C, bevel=0.03)


@piece("trad", "tradBoardBrass")
def _(p):
    for y in (1.7, 4.0, 6.3):
        ball(p, 2.52, y, 3.07, 0.1)
    for y in (3.7, 4.3):
        ball(p, 2.55, y, 1.92, 0.1)
    p.lathe(1.45, 6.4, [(0, 3.72), (0.3, 3.72), (0.32, 3.8), (0.1, 3.9), (0.14, 4.3), (0.07, 4.7), (0.22, 4.9), (0.22, 4.97), (0, 4.97)], C, n=12)


@piece("trad", "tradBoardStone")
def _(p):
    p.box(0.4, 0.3, 3.5, 2.5, 7.7, 3.72, C, bevel=0.05)
    p.lathe(1.45, 2.0, [(0, 3.72), (0.3, 3.72), (0.34, 3.8), (0.22, 3.9), (0.55, 4.4), (0.5, 4.9), (0.3, 5.1), (0.36, 5.25), (0, 5.25)], C, n=16)
    p.lathe(1.45, 6.4, [(0, 4.95), (0.09, 4.95), (0.09, 5.7), (0, 5.75)], C, n=8)


# ---- tall case clock

@piece("trad", "tradClockWood")
def _(p):
    p.box(0.9, 1.1, 0.0, 2.5, 2.9, 0.35, C, bevel=0.04)
    p.box(1.0, 1.2, 0.3, 2.4, 2.8, 1.9, C, bevel=0.05)
    p.box(1.15, 1.4, 1.85, 2.25, 2.6, 5.7, C, bevel=0.04)
    p.box(1.0, 1.2, 5.6, 2.4, 2.8, 5.8, C, bevel=0.04)
    p.box(0.95, 1.15, 5.75, 2.45, 2.85, 7.6, C, bevel=0.05)
    wall(p, arch(1.1, 2.9, 7.55, 7.6, 0.75), 0.9, 2.5)


@piece("trad", "tradClockPanel")
def _(p):
    p.box(2.23, 1.6, 2.2, 2.3, 2.4, 5.3, C, bevel=0.02)
    p.box(2.38, 1.5, 0.6, 2.45, 2.5, 1.6, C, bevel=0.03)


@piece("trad", "tradClockFace")
def _(p):
    p.lathe(0, 0, [(0, -0.04), (0.62, -0.04), (0.62, 0.04), (0, 0.04)], C, n=24, matrix=Matrix.Translation((2.47, 2.0, 6.75)) @ Matrix.Rotation(math.radians(90), 4, "Y"))


@piece("trad", "tradClockBrass")
def _(p):
    p.lathe(0, 0, [(0.6, -0.06), (0.72, -0.06), (0.72, 0.06), (0.6, 0.06), (0.6, -0.06)], C, n=24, matrix=Matrix.Translation((2.47, 2.0, 6.75)) @ Matrix.Rotation(math.radians(90), 4, "Y"))
    ray(p, 2.5, 2.56, 2.0, 6.75, 90, 0.0, 0.5, 0.07)
    ray(p, 2.5, 2.56, 2.0, 6.75, 20, 0.0, 0.36, 0.08)
    ball(p, 2.53, 2.0, 6.75, 0.08)
    p.box(2.3, 1.97, 3.2, 2.35, 2.03, 5.1, C, bevel=0.01)  # the pendulum
    p.lathe(0, 0, [(0, -0.04), (0.28, -0.04), (0.28, 0.04), (0, 0.04)], C, n=16, matrix=Matrix.Translation((2.34, 2.0, 3.1)) @ Matrix.Rotation(math.radians(90), 4, "Y"))
    for y in (1.25, 2.75):
        p.lathe(1.7, y, [(0, 7.6), (0.1, 7.6), (0.14, 7.8), (0.04, 8.0), (0, 8.1)], C, n=8)


# ============================================================= CONTEMPORARY
# From the style sheet: soft rounded masses close to the floor, curved plans,
# one soft material next to one hard one (boucle with travertine, oak with
# brushed brass), big ribs, a single terracotta accent.

def bow(y):
    """How far the pebble sofa curves back at this point along its length."""
    return 0.75 * sin(pi * (y - 0.4) / 7.2)


def blob(cx, cy, r, a3=0.1, a2=0.07, ph=0.5, n=40):
    return [(cx + r * (1 + a3 * sin(3 * t + ph) + a2 * cos(2 * t)) * cos(t), cy + r * (1 + a3 * sin(3 * t + ph) + a2 * cos(2 * t)) * sin(t))
            for t in (2 * pi * i / n for i in range(n))]


def drum(p, x, y, r, z0, z1, e=0.1, n=28):
    p.lathe(x, y, [(0, z0), (r - e, z0), (r, z0 + e), (r, z1 - e), (r - e, z1), (0, z1)], C, n=n)


# ---- pebble curve sofa (two tiles long)

@piece("contemp", "contempSofaFabric")
def _(p):
    for i in range(6):
        y = 1.0 + i * 1.2
        b = bow(y)
        p.puff(1.35 - b, y - 0.85, 0.4, 3.75 - b, y + 0.85, 1.75, C, e=0.5, nu=18, nv=8)
    for i in range(7):
        y = 0.9 + i * 1.033
        b = bow(y)
        top = 3.3 - 0.55 * abs(i - 3) / 3
        p.puff(0.9 - b, y - 0.72, 1.0, 1.85 - b, y + 0.72, top, C, e=0.5, nu=16, nv=8)
    for y in (0.75, 7.25):  # the back flows round into low arms
        b = bow(y)
        p.puff(1.2 - b, y - 0.45, 1.0, 3.3 - b, y + 0.45, 2.5, C, e=0.5, nu=16, nv=8)


@piece("contemp", "contempSofaPlinth")
def _(p):
    ys = [0.9 + 6.2 * i / 8 for i in range(9)]
    for y0, y1 in zip(ys, ys[1:]):
        b0, b1 = bow(y0), bow(y1)
        plate(p, [(1.6 - b0, y0), (3.45 - b0, y0), (3.45 - b1, y1), (1.6 - b1, y1)], 0.0, 0.5)


@piece("contemp", "contempSofaPillow")
def _(p):
    p.puff(1.2, 2.0, 1.7, 1.8, 3.2, 2.9, C, e=0.55, rot=("Y", -14), nu=14, nv=8)
    ball(p, 1.75, 5.4, 2.15, 0.55, nu=12, nv=8)


# ---- ribbed tub chair on a metal ring

@piece("contemp", "contempTubFabric")
def _(p):
    p.lathe(2.1, 2.0, [(0, 0.2), (1.3, 0.2), (1.5, 0.5), (1.5, 1.3), (1.35, 1.6), (0, 1.6)], C, n=24)
    p.lathe(2.3, 2.0, [(0, 1.55), (0.95, 1.55), (1.08, 1.8), (0.95, 2.02), (0, 2.08)], C, n=22)


@piece("contemp", "contempTubRibs")
def _(p):
    for deg, top in ((75, 2.9), (110, 3.5), (145, 3.75), (180, 3.85), (215, 3.75), (250, 3.5), (285, 2.9)):
        a = math.radians(deg)
        flute(p, 2.1 + 1.12 * cos(a), 2.0 + 1.12 * sin(a), 1.3, top, r=0.43)


@piece("contemp", "contempTubMetal")
def _(p):
    p.lathe(2.1, 2.0, [(1.12, 0.0), (1.3, 0.0), (1.3, 0.22), (1.12, 0.22), (1.12, 0.0)], C, n=24)


# ---- shell chair on a sled base

@piece("contemp", "contempChairFabric")
def _(p):
    p.puff(1.0, 1.0, 2.1, 3.1, 3.0, 2.8, C, e=0.5, nu=18, nv=8)
    p.puff(0.75, 1.25, 2.5, 1.3, 2.75, 4.9, C, e=0.5, rot=("Y", -6), nu=16, nv=8)
    p.puff(0.85, 0.8, 2.5, 1.4, 1.65, 4.5, C, e=0.5, rot=("Z", -28), nu=14, nv=8)
    p.puff(0.85, 2.35, 2.5, 1.4, 3.2, 4.5, C, e=0.5, rot=("Z", 28), nu=14, nv=8)


@piece("contemp", "contempChairMetal")
def _(p):
    for y in (1.15, 2.85):
        bent(p, [(1.2, y, 2.25), (1.2, y, 0.1), (2.9, y, 0.1), (2.9, y, 2.25)], 0.08, rad=0.3)
    p.tube([(2.9, 1.15, 2.2), (2.9, 2.85, 2.2)], 0.07, C, n=6)
    p.tube([(1.2, 1.15, 2.2), (1.2, 2.85, 2.2)], 0.07, C, n=6)


# ---- oval stone dining table (two tiles long) on two wooden pedestals

@piece("contemp", "contempTableStone")
def _(p):
    plate(p, [(2 + 1.6 * cos(2 * pi * i / 36), 4 + 3.75 * sin(2 * pi * i / 36)) for i in range(36)], 3.75, 4.0)
    plate(p, [(2 + 1.5 * cos(2 * pi * i / 36), 4 + 3.65 * sin(2 * pi * i / 36)) for i in range(36)], 3.62, 3.75)


@piece("contemp", "contempTableWood")
def _(p):
    for y in (2.4, 5.6):
        p.lathe(2.0, y, [(0, 0.0), (0.95, 0.0), (0.95, 0.15), (0.4, 1.5), (0.4, 2.1), (0.85, 3.62), (0, 3.62)], C, n=22)


@piece("contemp", "contempTableAccent")
def _(p):
    p.lathe(2.0, 4.0, [(0, 4.0), (0.3, 4.0), (0.55, 4.35), (0.5, 4.8), (0.22, 5.1), (0.28, 5.25), (0, 5.25)], C, n=16)
    p.lathe(2.0, 5.3, [(0, 4.0), (0.4, 4.0), (0.6, 4.15), (0.62, 4.28), (0.54, 4.28), (0, 4.1)], C, n=16)


# ---- nesting round coffee tables

@piece("contemp", "contempCoffeeStone")
def _(p):
    drum(p, 1.7, 1.7, 1.25, 0.0, 1.3, e=0.14)
    drum(p, 2.95, 2.95, 0.8, 1.55, 1.85, e=0.07)


@piece("contemp", "contempCoffeeMetal")
def _(p):
    ball(p, 2.95, 2.95, 0.55, 0.55)
    p.lathe(2.95, 2.95, [(0, 1.0), (0.22, 1.0), (0.14, 1.55), (0, 1.55)], C, n=12)


# ---- slab and sphere side table

@piece("contemp", "contempSideStone")
def _(p):
    drum(p, 2.0, 2.0, 1.2, 1.95, 2.45, e=0.12)
    drum(p, 2.0, 2.0, 0.8, 0.0, 0.25, e=0.07)


@piece("contemp", "contempSideMetal")
def _(p):
    ball(p, 2.0, 2.0, 1.1, 0.88, nu=20, nv=12)


@piece("contemp", "contempSideAccent")
def _(p):
    p.lathe(2.3, 1.7, [(0, 2.45), (0.22, 2.45), (0.38, 2.7), (0.3, 3.0), (0.14, 3.15), (0.18, 3.25), (0, 3.25)], C, n=14)
    p.box(1.3, 1.9, 2.45, 2.0, 2.8, 2.6, C, bevel=0.03, rot=("Z", 14))


# ---- sculpture lamp: a stone foot, a brass disc and a glowing globe

@piece("contemp", "contempLampStone")
def _(p):
    drum(p, 2.0, 2.0, 0.9, 0.0, 0.55, e=0.12)


@piece("contemp", "contempLampMetal")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.55), (0.1, 0.55), (0.1, 5.1), (0.35, 5.2), (0, 5.2)], C, n=10)
    drum(p, 2.3, 2.0, 0.7, 2.2, 2.42, e=0.05)
    drum(p, 1.8, 2.1, 0.45, 3.5, 3.68, e=0.05)


@piece("contemp", "contempLampGlow")
def _(p):
    ball(p, 2.0, 2.0, 6.0, 0.9, nu=20, nv=12)


# ---- arch shelf: an arched top, open niches, fluted doors below

@piece("contemp", "contempShelfFrame")
def _(p):
    for y0, y1 in ((0.4, 0.7), (3.3, 3.6)):
        p.box(0.4, y0, 0.0, 2.2, y1, 6.9, C, bevel=0.1, seg=2)
    for z in (0.1, 2.7, 4.6):
        p.box(0.45, 0.5, z, 2.15, 3.5, z + 0.22, C, bevel=0.04)
    wall(p, arch(0.4, 3.6, 6.6, 6.95, 0.95), 0.4, 2.2)
    p.box(2.02, 0.7, 0.3, 2.14, 3.3, 2.7, C, bevel=0.02)


@piece("contemp", "contempShelfWood")
def _(p):
    p.box(0.4, 0.6, 0.2, 0.56, 3.4, 6.8, C, bevel=0.01)
    for i in range(9):
        y = 0.86 + i * 0.285
        p.lathe(2.14, y, [(0, 0.34), (0.13, 0.34), (0.13, 2.62), (0, 2.66)], C, n=6)


@piece("contemp", "contempShelfStone")
def _(p):
    p.lathe(1.25, 1.4, [(0, 2.92), (0.3, 2.92), (0.5, 3.3), (0.42, 3.8), (0.2, 4.05), (0.26, 4.15), (0, 4.15)], C, n=16)
    ball(p, 1.25, 2.6, 5.2, 0.38)
    ball(p, 1.25, 2.6, 5.75, 0.24)
    p.lathe(1.25, 2.5, [(0, 2.92), (0.45, 2.92), (0.6, 3.05), (0.62, 3.16), (0.54, 3.16), (0, 3.0)], C, n=16)


@piece("contemp", "contempShelfAccent")
def _(p):
    books(p, 0.85, 4.62, [1.2, 1.35, 1.1])
    p.lathe(1.3, 1.4, [(0, 0.0 + 4.82), (0.3, 4.82), (0.5, 5.2), (0.42, 5.75), (0.2, 6.0), (0.26, 6.1), (0, 6.1)], C, n=14)


# ---- blob rug (two by two tiles), two tones

@piece("contemp", "contempRugBase")
def _(p):
    plate(p, blob(4.0, 4.0, 3.2), 0.0, 0.14)


@piece("contemp", "contempRugTone")
def _(p):
    plate(p, blob(4.5, 3.6, 1.9, a3=0.08, a2=0.14, ph=1.0), 0.05, 0.19)


@piece("contemp", "contempRugAccent")
def _(p):
    plate(p, blob(2.3, 5.5, 0.75, a3=0.06, a2=0.1, ph=2.0, n=24), 0.05, 0.19)


# ---- paddle-leaf plant in a matte ball pot

@piece("contemp", "contempPlantPot")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.5, 0.0), (0.95, 0.45), (1.08, 1.0), (0.92, 1.55), (0.7, 1.78), (0.6, 1.78), (0.6, 1.6), (0, 1.6)], C, n=24)


@piece("contemp", "contempPlantLeaf")
def _(p):
    for k in range(7):
        a = k * 2.4 + 0.3
        p.leaf((2.0 + 0.15 * cos(a), 2.0 + 0.15 * sin(a), 1.6), a, 0.9 + 0.15 * (k % 2), 1.15, 3.0 + 0.55 * (k % 3), 0.55, C)


# ---- fluted sideboard (two tiles long) on a metal plinth

@piece("contemp", "contempBoardWood")
def _(p):
    p.box(0.45, 0.35, 0.5, 2.3, 7.65, 3.4, C, bevel=0.2, seg=3)
    for i in range(27):
        y = 0.72 + i * 0.252
        p.lathe(2.3, y, [(0, 0.7), (0.115, 0.7), (0.115, 3.18), (0, 3.22)], C, n=6)


@piece("contemp", "contempBoardMetal")
def _(p):
    p.box(0.75, 0.7, 0.0, 2.05, 7.3, 0.52, C, bevel=0.03)


@piece("contemp", "contempBoardStone")
def _(p):
    plate(p, roundrect(0.35, 0.25, 2.45, 7.75, 0.35), 3.4, 3.62)
    ball(p, 1.4, 6.3, 4.05, 0.43)
    ball(p, 1.4, 6.3, 4.68, 0.27)


@piece("contemp", "contempBoardAccent")
def _(p):
    p.lathe(1.4, 1.8, [(0, 3.62), (0.3, 3.62), (0.55, 4.0), (0.5, 4.6), (0.24, 4.95), (0.3, 5.1), (0, 5.1)], C, n=16)
    p.box(0.9, 3.2, 3.62, 1.9, 4.6, 3.8, C, bevel=0.03)


# =============================================================== MINIMALIST
# From the style sheet: pure blocks and thin slabs that hug the floor, crisp
# corners, hidden structure, a dark shadow gap under each piece, one colour.

CR = 0.04  # the small bevel that only catches light


# ---- sofa (two tiles long): one block, one seat cushion, arms as thick as the back

@piece("mini", "miniSofaBody")
def _(p):
    p.box(0.5, 0.35, 0.3, 3.5, 7.65, 1.25, C, bevel=CR)
    p.box(0.5, 0.35, 1.2, 1.1, 7.65, 3.1, C, bevel=CR)
    for y in (0.35, 7.05):
        p.box(0.5, y, 1.2, 3.5, y + 0.6, 3.1, C, bevel=CR)


@piece("mini", "miniSofaFabric")
def _(p):
    p.box(1.1, 0.97, 1.25, 3.55, 7.03, 1.85, C, bevel=0.1, seg=2)
    p.box(1.1, 0.97, 1.85, 1.6, 7.03, 3.0, C, bevel=0.1, seg=2)


@piece("mini", "miniSofaShadow")
def _(p):
    p.box(0.7, 0.55, 0.0, 3.3, 7.45, 0.32, C, bevel=0.01)


# ---- cube armchair: a cube with the seat cut in

@piece("mini", "miniCubeBody")
def _(p):
    p.box(0.5, 0.5, 0.3, 3.5, 3.5, 1.3, C, bevel=CR)
    p.box(0.5, 0.5, 1.25, 1.15, 3.5, 3.3, C, bevel=CR)
    for y in (0.5, 2.85):
        p.box(0.5, y, 1.25, 3.5, y + 0.65, 3.3, C, bevel=CR)


@piece("mini", "miniCubeFabric")
def _(p):
    p.box(1.15, 1.17, 1.3, 3.52, 2.83, 1.9, C, bevel=0.1, seg=2)


@piece("mini", "miniCubeShadow")
def _(p):
    p.box(0.7, 0.7, 0.0, 3.3, 3.3, 0.32, C, bevel=0.01)


# ---- slab chair: one colour, square legs flush with the corners

@piece("mini", "miniChairBody")
def _(p):
    for x, y in ((1.1, 1.1), (2.8, 1.1), (1.1, 2.8), (2.8, 2.8)):
        p.box(x - 0.1, y - 0.1, 0.0, x + 0.1, y + 0.1, 2.3 if x > 2 else 4.9, C, bevel=0.02)
    p.box(1.0, 1.0, 2.2, 2.9, 2.9, 2.42, C, bevel=0.03)
    p.box(1.0, 1.0, 3.5, 1.2, 2.9, 4.9, C, bevel=0.03)


# ---- dining table (two tiles long): a thick slab on two slab ends

@piece("mini", "miniTableBody")
def _(p):
    p.box(0.5, 0.3, 3.55, 3.5, 7.7, 3.95, C, bevel=CR)
    for y in (0.3, 7.3):
        p.box(0.5, y, 0.0, 3.5, y + 0.4, 3.57, C, bevel=CR)


@piece("mini", "miniTableStone")
def _(p):
    p.lathe(2.0, 4.0, [(0, 3.95), (0.55, 3.95), (0.8, 4.1), (0.85, 4.25), (0.76, 4.25), (0, 4.03)], C, n=20)


# ---- coffee table: one low block with a shadow slot

@piece("mini", "miniCoffeeBody")
def _(p):
    p.box(0.6, 0.6, 0.25, 3.4, 3.4, 0.62, C, bevel=CR)
    p.box(0.6, 0.6, 0.75, 3.4, 3.4, 1.3, C, bevel=CR)


@piece("mini", "miniCoffeeShadow")
def _(p):
    p.box(0.8, 0.8, 0.0, 3.2, 3.2, 0.27, C, bevel=0.01)
    p.box(0.75, 0.75, 0.6, 3.25, 3.25, 0.77, C, bevel=0.01)


# ---- light column

@piece("mini", "miniLampBody")
def _(p):
    p.box(1.45, 1.45, 0.0, 2.55, 2.55, 0.5, C, bevel=CR)
    p.box(1.45, 1.45, 5.9, 2.55, 2.55, 6.1, C, bevel=CR)


@piece("mini", "miniLampGlow")
def _(p):
    p.box(1.55, 1.55, 0.5, 2.45, 2.45, 5.9, C, bevel=0.03)


# ---- monolith bench (two tiles long): one block with a long shadow slot

@piece("mini", "miniBenchBody")
def _(p):
    p.box(1.0, 0.35, 0.0, 3.0, 7.65, 0.95, C, bevel=CR)
    p.box(1.0, 0.35, 1.15, 3.0, 7.65, 1.9, C, bevel=CR)


@piece("mini", "miniBenchShadow")
def _(p):
    p.box(1.12, 0.5, 0.9, 2.88, 7.5, 1.2, C, bevel=0.01)


# ---- folded plane console: one slab folded into an upside-down U

@piece("mini", "miniConsoleBody")
def _(p):
    p.box(0.5, 0.4, 3.1, 2.1, 3.6, 3.4, C, bevel=0.03)
    for y in (0.4, 3.3):
        p.box(0.5, y, 0.0, 2.1, y + 0.3, 3.12, C, bevel=0.03)


@piece("mini", "miniConsoleInner")
def _(p):
    p.box(0.52, 0.7, 0.0, 0.62, 3.3, 3.1, C, bevel=0.01)
    p.box(0.55, 0.7, 1.5, 2.0, 3.3, 1.62, C, bevel=0.02)


@piece("mini", "miniConsoleStone")
def _(p):
    p.box(0.9, 1.0, 3.4, 1.7, 1.8, 4.2, C, bevel=0.03)  # one concrete cube
    p.box(0.8, 2.2, 1.62, 1.8, 3.1, 1.8, C, bevel=0.03)


# ---- rug (two by two tiles): one tone, no border

@piece("mini", "miniRugBase")
def _(p):
    p.box(0.4, 0.4, 0, 7.6, 7.6, 0.12, C, bevel=0.03)


# ---- one branch in a concrete cube

@piece("mini", "miniPlantPot")
def _(p):
    p.box(1.2, 1.2, 0.0, 2.8, 2.8, 1.7, C, bevel=CR)


@piece("mini", "miniPlantShadow")
def _(p):
    p.box(1.4, 1.4, 1.66, 2.6, 2.6, 1.72, C, bevel=0.01)
    p.tube([(2.0, 2.0, 1.6), (2.05, 2.05, 3.2), (1.8, 2.3, 4.6), (2.0, 2.7, 5.9)], 0.06, C, n=6)
    p.tube([(2.05, 2.05, 3.2), (2.5, 1.7, 4.4), (2.7, 1.6, 5.2)], 0.045, C, n=5)
    p.tube([(1.8, 2.3, 4.6), (1.3, 2.2, 5.4)], 0.04, C, n=5)


@piece("mini", "miniPlantLeaf")
def _(p):
    for x, y, z, a in ((2.0, 2.7, 5.9, 1.2), (2.7, 1.6, 5.2, -0.6), (1.3, 2.2, 5.4, 3.0), (1.9, 2.2, 4.0, 2.2), (2.3, 1.9, 3.8, -1.0)):
        p.leaf((x, y, z), a, 0.55, 0.36, 0.5, 0.2, C)


# ---- sideboard (two tiles long): a handleless box with three reveal lines

@piece("mini", "miniBoardBody")
def _(p):
    p.box(0.45, 0.3, 0.3, 2.4, 7.7, 2.9, C, bevel=CR)


@piece("mini", "miniBoardShadow")
def _(p):
    p.box(0.65, 0.5, 0.0, 2.2, 7.5, 0.32, C, bevel=0.01)
    for y in (2.15, 4.0, 5.85):
        p.box(2.36, y - 0.035, 0.45, 2.415, y + 0.035, 2.75, C, bevel=0.005)


@piece("mini", "miniBoardAccent")
def _(p):
    p.box(0.9, 5.6, 2.9, 1.2, 7.1, 4.7, C, bevel=0.02)  # one plain canvas leaning
    p.lathe(1.4, 1.6, [(0, 2.9), (0.42, 2.9), (0.42, 4.0), (0.34, 4.0), (0.34, 3.0), (0, 3.0)], C, n=20)


# ================================================================ REMAKES
# The older pieces, which were built from plain blocks in Studio, remade here
# so that nothing in the catalogue is block-built. They keep their names,
# sizes and what they do. 1 old "art pixel" = 0.2 studs.

def pot(p, x, y, r, h, rim=0.12):
    """A plant pot that widens upward, with a rolled rim and soil level."""
    p.lathe(x, y, [(0, 0.0), (r * 0.72, 0.0), (r * 0.76, 0.08), (r, h - rim * 1.6), (r + rim, h - rim * 1.4), (r + rim, h), (r - 0.06, h), (r - 0.1, h - 0.18), (0, h - 0.18)], C, n=20)


# ---- greenhouse: happy cactus

@piece("green", "cactusPot")
def _(p):
    pot(p, 2.0, 2.0, 0.95, 1.8)


@piece("green", "cactusBody")
def _(p):
    p.puff(1.45, 1.45, 1.5, 2.55, 2.55, 6.6, C, e=0.75, nu=18, nv=12)
    for k in range(8):  # soft ribs down the trunk
        a = pi * k / 4
        p.tube([(2.0 + 0.5 * cos(a), 2.0 + 0.5 * sin(a), 2.0), (2.0 + 0.55 * cos(a), 2.0 + 0.55 * sin(a), 4.2), (2.0 + 0.42 * cos(a), 2.0 + 0.42 * sin(a), 6.0)], 0.07, C, n=5)
    for side, z, top in ((1, 3.2, 5.0), (-1, 3.9, 5.7)):  # two arms that bend up
        pts = [(2.0, 2.0 + side * 0.4, z), (2.0, 2.0 + side * 1.05, z), (2.0, 2.0 + side * 1.2, z + 0.25), (2.0, 2.0 + side * 1.22, top)]
        p.tube(pts, 0.27, C, n=8)
        ball(p, 2.0, 2.0 + side * 1.22, top, 0.28, nu=10, nv=6)


@piece("green", "cactusFlower")
def _(p):
    for k in range(5):
        a = 2 * pi * k / 5
        ball(p, 2.0 + 0.22 * cos(a), 2.0 + 0.22 * sin(a), 6.72, 0.2, squash=0.6, nu=8, nv=5)
    ball(p, 2.0, 3.22, 5.82, 0.16, nu=8, nv=5)


@piece("green", "cactusFace")
def _(p):
    for y in (1.75, 2.25):
        ball(p, 2.5, y, 4.9, 0.09, nu=8, nv=5)
    p.tube([(2.52, 1.82, 4.55), (2.56, 2.0, 4.45), (2.52, 2.18, 4.55)], 0.04, C, n=5)
    ball(p, 2.0, 2.0, 6.75, 0.14, nu=8, nv=5)


# ---- greenhouse: big leaf plant in a basket

@piece("green", "monsteraBasket")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.8, 0.0), (0.95, 0.3), (1.05, 1.2), (0.98, 2.1), (0.88, 2.3), (0.8, 2.3), (0.8, 2.1), (0, 2.1)], C, n=20)


@piece("green", "monsteraWeave")
def _(p):
    for z, r in ((0.45, 0.99), (0.95, 1.06), (1.45, 1.07), (1.95, 1.01)):
        p.lathe(2.0, 2.0, [(r - 0.04, z - 0.1), (r + 0.05, z), (r - 0.04, z + 0.1), (r - 0.04, z - 0.1)], C, n=20)
    p.lathe(2.0, 2.0, [(0.85, 2.22), (1.0, 2.3), (0.85, 2.4), (0.85, 2.22)], C, n=20)


MONSTERA = [(0.3, 5.6, 1.5), (1.5, 6.9, 1.2), (2.7, 5.2, 1.6), (3.9, 7.6, 1.0), (5.0, 6.0, 1.4), (5.7, 4.4, 1.5)]


@piece("green", "monsteraStem")
def _(p):
    for a, z, out in MONSTERA:
        p.tube([(2.0, 2.0, 2.1), (2.0 + 0.3 * out * cos(a), 2.0 + 0.3 * out * sin(a), z * 0.6), (2.0 + 0.75 * out * cos(a), 2.0 + 0.75 * out * sin(a), z)], 0.07, C, n=5)


@piece("green", "monsteraLeaf")
def _(p):
    for a, z, out in MONSTERA:
        bx, by = 2.0 + 0.7 * out * cos(a), 2.0 + 0.7 * out * sin(a)
        p.leaf((bx, by, z - 0.1), a, 1.5, 1.6, 0.5, 0.9, C)


# ---- greenhouse: fern on a stand

@piece("green", "fernstandWood")
def _(p):
    for x, y in ((1.3, 1.3), (2.7, 1.3), (1.3, 2.7), (2.7, 2.7)):
        dx, dy = (x - 2) * 0.25, (y - 2) * 0.25
        p.tube([(x, y, 3.9), (x + dx, y + dy, 0.0)], 0.13, C, n=6)
    p.lathe(2.0, 2.0, [(0, 3.9), (1.0, 3.9), (1.08, 4.05), (1.0, 4.25), (0, 4.25)], C, n=20)
    p.lathe(2.0, 2.0, [(0.55, 1.5), (0.65, 1.5), (0.65, 1.66), (0.55, 1.66), (0.55, 1.5)], C, n=4)


@piece("green", "fernstandPot")
def _(p):
    p.lathe(2.0, 2.0, [(0, 4.25), (0.5, 4.25), (0.55, 4.35), (0.72, 5.3), (0.8, 5.4), (0.8, 5.55), (0.66, 5.55), (0, 5.4)], C, n=18)


@piece("green", "fernstandLeaf")
def _(p):
    for k in range(14):
        a = k * 2.4
        p.leaf((2.0 + 0.2 * cos(a), 2.0 + 0.2 * sin(a), 5.4), a, 1.6, 0.6, 1.7 + 0.4 * (k % 3), 2.2, C)
    for k in range(6):
        a = k * 1.05 + 0.4
        p.leaf((2.0, 2.0, 5.4), a, 0.7, 0.5, 2.3, 0.6, C)


# ---- greenhouse: terrarium table

@piece("green", "terrariumFrame")
def _(p):
    lo, hi = 0.55, 3.45
    for x, y in ((lo, lo), (hi, lo), (lo, hi), (hi, hi)):
        p.tube([(x, y, 0.0), (x, y, 4.55)], 0.09, C, n=6)
    for z in (2.3, 4.55):
        p.tube([(lo, lo, z), (hi, lo, z), (hi, hi, z), (lo, hi, z), (lo, lo, z)], 0.08, C, n=6)
    p.box(lo, lo, 2.2, hi, hi, 2.45, C, bevel=0.04)


@piece("green", "terrariumGlass")
def _(p):
    lo, hi = 0.58, 3.42
    p.box(lo, lo, 2.45, hi, lo + 0.05, 4.5, C, bevel=0.0)
    p.box(lo, hi - 0.05, 2.45, hi, hi, 4.5, C, bevel=0.0)
    p.box(lo, lo, 2.45, lo + 0.05, hi, 4.5, C, bevel=0.0)
    p.box(hi - 0.05, lo, 2.45, hi, hi, 4.5, C, bevel=0.0)
    p.box(lo, lo, 4.5, hi, hi, 4.6, C, bevel=0.0)


@piece("green", "terrariumSoil")
def _(p):
    p.puff(0.75, 0.75, 2.35, 3.25, 3.25, 3.05, C, e=0.6, nu=16, nv=6)
    ball(p, 1.9, 2.6, 3.05, 0.26, squash=0.7, nu=8, nv=5)
    ball(p, 2.6, 1.3, 3.0, 0.2, squash=0.7, nu=8, nv=5)


@piece("green", "terrariumPlant")
def _(p):
    for k in range(7):
        a = k * 0.9
        p.leaf((1.5, 1.5, 2.95), a, 0.5, 0.3, 0.9, 0.5, C)
    ball(p, 2.6, 2.4, 3.3, 0.42, squash=0.8, nu=10, nv=6)
    ball(p, 2.3, 2.75, 3.2, 0.26, squash=0.8, nu=8, nv=5)
    p.tube([(1.1, 2.7, 2.95), (1.1, 2.7, 3.9)], 0.1, C, n=6)
    ball(p, 1.1, 2.7, 3.95, 0.14, nu=8, nv=5)


# ---- greenhouse: wicker armchair

@piece("green", "wickerBody")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (1.1, 0.0), (1.3, 0.4), (1.45, 1.6), (1.4, 2.2), (0, 2.2)], C, n=22)
    for k in range(9):  # a high round back, tallest in the middle
        deg = 100 + k * 20
        a = math.radians(deg)
        top = 6.4 - 2.2 * (abs(k - 4) / 4) ** 1.6
        p.tube([(2.0 + 1.3 * cos(a), 2.0 + 1.3 * sin(a), 2.0), (2.0 + 1.42 * cos(a), 2.0 + 1.42 * sin(a), top)], 0.17, C, n=6)
    for z in (3.0, 3.8):
        p.tube([(2.0 + 1.38 * cos(math.radians(d)), 2.0 + 1.38 * sin(math.radians(d)), z) for d in range(100, 261, 16)], 0.09, C, n=5)


@piece("green", "wickerTrim")
def _(p):
    for z, r in ((0.5, 1.33), (1.1, 1.41), (1.7, 1.46)):
        p.lathe(2.0, 2.0, [(r - 0.04, z - 0.1), (r + 0.05, z), (r - 0.04, z + 0.1), (r - 0.04, z - 0.1)], C, n=22)
    pts = []
    for k in range(9):
        a = math.radians(100 + k * 20)
        pts.append((2.0 + 1.44 * cos(a), 2.0 + 1.44 * sin(a), 6.4 - 2.2 * (abs(k - 4) / 4) ** 1.6))
    p.tube(pts, 0.16, C, n=6)
    p.lathe(2.0, 2.0, [(1.3, 2.1), (1.5, 2.2), (1.3, 2.32), (1.3, 2.1)], C, n=22)


@piece("green", "wickerCushion")
def _(p):
    p.lathe(2.1, 2.0, [(0, 2.15), (1.1, 2.15), (1.25, 2.4), (1.1, 2.68), (0, 2.75)], C, n=22)
    p.puff(0.85, 1.25, 2.6, 1.45, 2.75, 4.0, C, e=0.55, rot=("Y", -12), nu=14, nv=8)


# ---- greenhouse: planter bench (two tiles long)

@piece("green", "planterbenchWood")
def _(p):
    p.box(0.6, 0.2, 0.0, 3.4, 2.0, 2.4, C, bevel=0.08)
    p.box(0.5, 0.1, 2.2, 3.5, 2.1, 2.5, C, bevel=0.06)
    for x in (0.8, 3.2):
        p.box(x - 0.2, 2.0, 0.0, x + 0.2, 7.8, 1.8, C, bevel=0.06)
    p.box(0.75, 7.5, 0.0, 3.25, 7.8, 1.8, C, bevel=0.06)


@piece("green", "planterbenchSlats")
def _(p):
    planks(p, 0.5, 2.05, 3.5, 7.85, 1.8, 2.2, 4)


@piece("green", "planterbenchSoil")
def _(p):
    p.box(0.75, 0.35, 2.3, 3.25, 1.85, 2.62, C, bevel=0.05)


@piece("green", "planterbenchLeaf")
def _(p):
    for cx, cy, r, z in ((1.6, 1.0, 0.85, 3.4), (2.5, 1.2, 0.75, 3.9), (2.2, 0.75, 0.6, 3.1)):
        p.puff(cx - r, cy - r * 0.8, z - r, cx + r, cy + r * 0.8, z + r, C, e=0.85, nu=14, nv=8)
    for k in range(6):
        a = k * 1.05
        p.leaf((2.0, 1.05, 3.6), a, 0.9, 0.4, 1.0, 0.9, C)


@piece("green", "planterbenchFlower")
def _(p):
    for x, y, z in ((1.5, 0.9, 4.3), (2.6, 1.3, 4.7), (2.1, 0.6, 3.8), (2.9, 0.8, 4.0), (1.2, 1.4, 3.7)):
        for k in range(5):
            a = 2 * pi * k / 5
            ball(p, x + 0.14 * cos(a), y + 0.14 * sin(a), z, 0.12, squash=0.6, nu=6, nv=4)


# ---- greenhouse: bird bath

@piece("green", "birdbathStone")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.85, 0.0), (0.9, 0.2), (0.55, 0.45), (0.3, 0.8), (0.26, 2.4), (0.4, 2.9), (0.9, 3.25), (1.45, 3.4), (1.5, 3.85), (1.36, 3.85), (1.25, 3.6), (0, 3.5)], C, n=24)


@piece("green", "birdbathWater")
def _(p):
    p.lathe(2.0, 2.0, [(0, 3.6), (1.3, 3.6), (1.3, 3.74), (0, 3.74)], C, n=24)


@piece("green", "birdbathBird")
def _(p):
    p.puff(2.35, 0.95, 3.85, 3.1, 1.55, 4.4, C, e=0.9, nu=12, nv=8)
    ball(p, 3.0, 1.25, 4.5, 0.24, nu=10, nv=6)
    p.box(2.2, 1.12, 4.1, 2.5, 1.38, 4.22, C, bevel=0.04, rot=("Y", -25))  # the tail


@piece("green", "birdbathBeak")
def _(p):
    p.lathe(0, 0, [(0, 0.0), (0.07, 0.0), (0, 0.2)], C, n=6, matrix=Matrix.Translation((3.2, 1.25, 4.5)) @ Matrix.Rotation(math.radians(90), 4, "Y"))
    for y in (1.15, 1.35):
        p.tube([(2.8, y, 3.85), (2.8, y, 3.95)], 0.03, C, n=4)


# ---- flower vase

@piece("green", "flowersVase")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.35, 0.0), (0.5, 0.4), (0.42, 0.9), (0.28, 1.15), (0.34, 1.3), (0.26, 1.3), (0, 1.2)], C, n=18)


@piece("green", "flowersStem")
def _(p):
    for dx, dy, z in ((0.3, 0.1, 2.3), (-0.25, 0.25, 2.5), (0.0, -0.3, 2.1), (-0.1, 0.0, 2.75), (0.3, -0.25, 1.9)):
        p.tube([(2.0, 2.0, 1.1), (2.0 + dx * 0.5, 2.0 + dy * 0.5, 1.1 + (z - 1.1) * 0.6), (2.0 + dx, 2.0 + dy, z)], 0.035, C, n=4)
    for k in range(4):
        p.leaf((2.0, 2.0, 1.25), k * 1.6 + 0.4, 0.5, 0.26, 0.5, 0.4, C)


def bloom(p, x, y, z, r):
    for k in range(6):
        a = 2 * pi * k / 6
        ball(p, x + r * cos(a), y + r * sin(a), z, r * 0.75, squash=0.55, nu=6, nv=4)


@piece("green", "flowersPink")
def _(p):
    bloom(p, 2.3, 2.1, 2.3, 0.2)
    bloom(p, 2.3, 1.75, 1.9, 0.17)


@piece("green", "flowersYellow")
def _(p):
    bloom(p, 1.75, 2.25, 2.5, 0.2)
    for x, y, z in ((2.3, 2.1, 2.34), (2.3, 1.75, 1.94), (2.0, 1.7, 2.14), (1.9, 2.0, 2.79)):
        ball(p, x, y, z, 0.1, nu=6, nv=4)


@piece("green", "flowersRed")
def _(p):
    bloom(p, 2.0, 1.7, 2.1, 0.19)
    bloom(p, 1.9, 2.0, 2.75, 0.2)


# ---- neon night

def heart(s, zc, x=2.0, n=36):
    pts = []
    for i in range(n + 1):
        t = 2 * pi * i / n
        pts.append((x, 2.0 + s * 16 * sin(t) ** 3, zc + s * (13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t))))
    return pts


@piece("neonsnow", "neonheartStand")
def _(p):
    drum(p, 2.0, 2.0, 0.8, 0.0, 0.3, e=0.08, n=20)
    p.tube([(2.0, 2.0, 0.3), (2.0, 2.0, 3.35)], 0.09, C, n=8)
    p.box(1.9, 1.2, 4.55, 1.98, 2.8, 4.75, C, bevel=0.03)
    p.tube([(1.94, 2.0, 3.3), (1.94, 2.0, 4.6)], 0.05, C, n=6)


@piece("neonsnow", "neonheartTube")
def _(p):
    p.tube(heart(0.088, 4.75), 0.13, C, n=8)
    p.tube(heart(0.055, 4.7, x=2.02), 0.075, C, n=6)


@piece("neonsnow", "lavalampMetal")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.78, 0.0), (0.74, 0.14), (0.46, 1.5), (0, 1.5)], C, n=20)
    p.lathe(2.0, 2.0, [(0, 5.2), (0.44, 5.2), (0.33, 6.15), (0.14, 6.5), (0, 6.55)], C, n=20)


@piece("neonsnow", "lavalampGlass")
def _(p):
    p.lathe(2.0, 2.0, [(0, 1.5), (0.46, 1.5), (0.72, 2.6), (0.64, 4.2), (0.44, 5.2), (0, 5.2)], C, n=20)


@piece("neonsnow", "lavalampBlobs")
def _(p):
    ball(p, 2.05, 1.95, 2.35, 0.36, squash=1.15, nu=12, nv=8)
    ball(p, 1.9, 2.1, 3.45, 0.26, squash=1.3, nu=10, nv=6)
    ball(p, 2.1, 2.0, 4.35, 0.19, nu=10, nv=6)
    ball(p, 1.95, 1.9, 1.75, 0.3, squash=0.6, nu=10, nv=6)


@piece("neonsnow", "glowcubeBase")
def _(p):
    p.box(0.62, 0.62, 0.0, 3.38, 3.38, 0.22, C, bevel=0.06)
    for x, y in ((0.75, 0.75), (3.25, 0.75), (0.75, 3.25), (3.25, 3.25)):
        p.tube([(x, y, 0.2), (x, y, 2.5)], 0.07, C, n=6)


@piece("neonsnow", "glowcubeBody")
def _(p):
    p.box(0.74, 0.74, 0.2, 3.26, 3.26, 2.42, C, bevel=0.32, seg=3)


@piece("neonsnow", "glowcubeTop")
def _(p):
    p.puff(0.68, 0.68, 2.3, 3.32, 3.32, 2.68, C, e=0.3, nu=16, nv=6)


PALM = [(0.0, 1.9), (0.9, 1.7), (1.8, 1.95), (2.7, 1.7), (3.6, 1.9), (4.5, 1.7), (5.4, 1.9)]
PALMTOP = (2.35, 2.2, 6.3)


@piece("neonsnow", "neonpalmBase")
def _(p):
    drum(p, 2.0, 2.0, 0.85, 0.0, 0.35, e=0.08, n=20)


@piece("neonsnow", "neonpalmTrunk")
def _(p):
    p.tube([(2.0, 2.0, 0.3), (1.9, 1.95, 1.8), (1.92, 1.98, 3.3), (2.1, 2.08, 4.8), PALMTOP], 0.17, C, n=8)
    for x, y, z in ((1.93, 1.96, 1.3), (1.9, 1.96, 2.6), (2.0, 2.02, 3.9), (2.2, 2.13, 5.2)):
        p.lathe(x, y, [(0.16, z - 0.07), (0.26, z), (0.16, z + 0.07), (0.16, z - 0.07)], C, n=8)


@piece("neonsnow", "neonpalmLeaves")
def _(p):
    tx, ty, tz = PALMTOP
    for a, out in PALM:
        pts = []
        for k in range(7):
            u = k / 6
            pts.append((tx + out * u * cos(a), ty + out * u * sin(a), tz + 1.1 * sin(pi * u * 0.85) - 2.0 * u * u))
        p.tube(pts, 0.11, C, n=6)
    for a in (0.5, 2.6, 4.4):
        ball(p, tx + 0.22 * cos(a), ty + 0.22 * sin(a), tz - 0.15, 0.17, nu=8, nv=6)


@piece("neonsnow", "neonsignFrame")
def _(p):
    for y in (0.8, 7.2):
        p.box(1.3, y - 0.35, 0.0, 2.7, y + 0.35, 0.28, C, bevel=0.06)
        p.tube([(2.0, y, 0.25), (2.0, y, 6.3)], 0.08, C, n=8)
        ball(p, 2.0, y, 6.35, 0.13, nu=8, nv=6)
    p.box(1.86, 0.5, 3.45, 2.06, 7.5, 6.55, C, bevel=0.06)


def sign_pts(pts, x=2.2):
    # Seen from the front (+x), left to right runs towards -y.
    return [(x, 8.0 - y, z) for y, z in pts]


@piece("neonsnow", "neonsignBorder")
def _(p):
    loop = roundrect(0.68, 3.63, 7.32, 6.37, 0.3)
    p.tube(sign_pts(loop + loop[:1], x=2.14), 0.07, C, n=6)


@piece("neonsnow", "neonsignLetters")
def _(p):
    lo, mid, hi = 4.2, 5.02, 5.8
    a = 1.05
    o = roundrect(a, lo, a + 0.95, hi, 0.3)
    p.tube(sign_pts(o + o[:1]), 0.09, C, n=6)
    a = 2.65
    p.tube(sign_pts([(a, lo), (a, hi), (a + 0.65, hi), (a + 0.92, hi - 0.2), (a + 0.92, mid + 0.2), (a + 0.65, mid), (a, mid)]), 0.09, C, n=6)
    a = 4.2
    p.tube(sign_pts([(a + 0.9, hi), (a, hi), (a, lo), (a + 0.9, lo)]), 0.09, C, n=6)
    p.tube(sign_pts([(a, mid), (a + 0.68, mid)]), 0.09, C, n=6)
    a = 5.75
    p.tube(sign_pts([(a, lo), (a, hi), (a + 0.95, lo), (a + 0.95, hi)]), 0.09, C, n=6)


# ---- snow days

@piece("neonsnow", "snowmanBody")
def _(p):
    ball(p, 2.0, 2.0, 1.25, 1.3, squash=0.96, nu=18, nv=12)
    ball(p, 2.0, 2.0, 3.0, 1.0, nu=16, nv=10)
    ball(p, 2.0, 2.0, 4.4, 0.75, nu=16, nv=10)


@piece("neonsnow", "snowmanScarf")
def _(p):
    p.lathe(2.0, 2.0, [(0.55, 3.62), (0.84, 3.68), (0.86, 3.95), (0.55, 4.02), (0.55, 3.62)], C, n=18)
    p.box(2.5, 2.4, 2.75, 2.72, 2.78, 3.85, C, bevel=0.06, rot=("X", 8))
    p.lathe(2.0, 2.0, [(0.5, 5.1), (0.54, 5.1), (0.54, 5.4), (0.5, 5.4), (0.5, 5.1)], C, n=18)


@piece("neonsnow", "snowmanHat")
def _(p):
    p.lathe(2.0, 2.0, [(0, 4.98), (0.82, 4.98), (0.84, 5.05), (0.82, 5.12), (0.5, 5.12), (0.48, 6.05), (0.44, 6.12), (0, 6.12)], C, n=18)
    for y, z in ((1.72, 4.65), (2.28, 4.65)):
        ball(p, 2.68, y, z, 0.085, nu=8, nv=5)
    for k in range(5):
        y = 1.7 + 0.15 * k
        ball(p, 2.7 - 0.03 * abs(k - 2), y, 4.12 - 0.07 * (2 - abs(k - 2)), 0.05, nu=6, nv=4)
    for x, z in ((2.97, 3.3), (2.96, 2.75), (3.27, 1.6), (3.2, 1.0)):
        ball(p, x, 2.0, z, 0.1, nu=8, nv=5)


@piece("neonsnow", "snowmanNose")
def _(p):
    p.lathe(0, 0, [(0, 0.0), (0.13, 0.0), (0.1, 0.25), (0, 0.7)], C, n=8, matrix=Matrix.Translation((2.68, 2.0, 4.4)) @ Matrix.Rotation(math.radians(90), 4, "Y"))


@piece("neonsnow", "snowmanArms")
def _(p):
    for s in (-1, 1):
        p.tube([(2.0, 2.0 + s * 0.85, 3.2), (2.1, 2.0 + s * 1.5, 3.75), (2.15, 2.0 + s * 1.9, 4.3)], 0.06, C, n=5)
        p.tube([(2.1, 2.0 + s * 1.5, 3.75), (2.3, 2.0 + s * 1.85, 3.8)], 0.045, C, n=5)
        p.tube([(2.12, 2.0 + s * 1.7, 4.0), (1.95, 2.0 + s * 1.95, 4.2)], 0.045, C, n=5)


TIERS = [(1.75, 1.8, 4.0), (1.45, 3.4, 5.4), (1.15, 4.9, 6.8), (0.8, 6.3, 8.05)]


def tier(p, r, z0, z1):
    p.lathe(2.0, 2.0, [(0, z0 + 0.25), (r * 0.7, z0 + 0.12), (r, z0), (r * 0.96, z0 + 0.22), (r * 0.3, z1 - 0.25), (0, z1)], C, n=12)


@piece("neonsnow", "pinetreePot")
def _(p):
    pot(p, 2.0, 2.0, 0.7, 1.0, rim=0.1)
    p.tube([(2.0, 2.0, 0.8), (2.0, 2.0, 2.1)], 0.2, C, n=8)


@piece("neonsnow", "pinetreeDark")
def _(p):
    tier(p, *TIERS[0])
    tier(p, *TIERS[2])


@piece("neonsnow", "pinetreeLight")
def _(p):
    tier(p, *TIERS[1])
    tier(p, *TIERS[3])


@piece("neonsnow", "pinetreeStar")
def _(p):
    pts = []
    for k in range(10):
        a = pi / 2 + pi * k / 5
        r = 0.5 if k % 2 == 0 else 0.22
        pts.append((2.0 + r * cos(a), 8.4 + r * sin(a)))
    wall(p, pts, 1.9, 2.1)


def bulbs(p, odd):
    for i, (r, z0, z1) in enumerate(TIERS):
        for k in range(6):
            if (k + i) % 2 == odd:
                a = pi * k / 3 + i * 0.5
                ball(p, 2.0 + r * 0.97 * cos(a), 2.0 + r * 0.97 * sin(a), z0 + 0.02, 0.15, nu=8, nv=6)


@piece("neonsnow", "pinetreeBulbsWarm")
def _(p):
    bulbs(p, 0)


@piece("neonsnow", "pinetreeBulbsCool")
def _(p):
    bulbs(p, 1)


@piece("neonsnow", "giftpileRed")
def _(p):
    p.box(0.4, 0.5, 0.0, 2.4, 2.5, 1.8, C, bevel=0.07)


@piece("neonsnow", "giftpileTeal")
def _(p):
    p.box(2.5, 2.1, 0.0, 3.7, 3.5, 1.4, C, bevel=0.07)


@piece("neonsnow", "giftpilePurple")
def _(p):
    p.box(0.8, 1.0, 1.8, 2.0, 2.2, 3.0, C, bevel=0.07, rot=("Z", 20))


def ribbon_bow(p, x, y, z, r=0.3):
    for s in (-1, 1):
        p.puff(x - r * 0.45, y + s * r * 0.15 - r * 0.5 + s * r * 0.5, z - 0.02, x + r * 0.45, y + s * r * 0.15 + r * 0.5 + s * r * 0.5, z + r * 0.75, C, e=0.8, nu=10, nv=6)
    ball(p, x, y, z + r * 0.3, r * 0.36, nu=8, nv=6)


@piece("neonsnow", "giftpileRibbon")
def _(p):
    p.box(1.25, 0.47, 0.0, 1.55, 2.53, 1.84, C, bevel=0.04)
    p.box(0.37, 1.35, 0.0, 2.43, 1.65, 1.84, C, bevel=0.04)
    p.box(2.96, 2.07, 0.0, 3.24, 3.53, 1.44, C, bevel=0.04)
    p.box(2.47, 2.66, 0.0, 3.73, 2.94, 1.44, C, bevel=0.04)
    p.box(1.28, 0.97, 1.8, 1.52, 2.23, 3.04, C, bevel=0.04, rot=("Z", 20))
    p.box(0.77, 1.48, 1.8, 2.03, 1.72, 3.04, C, bevel=0.04, rot=("Z", 20))
    ribbon_bow(p, 1.4, 1.6, 3.02)
    ribbon_bow(p, 3.1, 2.8, 1.42, r=0.26)


@piece("neonsnow", "sledRunners")
def _(p):
    for x in (0.95, 3.05):
        p.tube([(x, 7.5, 0.1), (x, 1.3, 0.1), (x, 0.7, 0.22), (x, 0.38, 0.6), (x, 0.42, 1.05), (x, 0.8, 1.36), (x, 1.2, 1.42)], 0.085, C, n=8)
        for y in (2.2, 4.3, 6.4):
            p.tube([(x, y, 0.1), (x, y, 1.35)], 0.06, C, n=6)


@piece("neonsnow", "sledWood")
def _(p):
    p.box(0.65, 1.0, 1.3, 1.5, 7.2, 1.55, C, bevel=0.06)
    p.box(2.5, 1.0, 1.3, 3.35, 7.2, 1.55, C, bevel=0.06)
    for y in (2.2, 6.4):
        p.box(0.7, y - 0.15, 1.12, 3.3, y + 0.15, 1.3, C, bevel=0.04)
    p.box(0.65, 7.0, 1.55, 3.35, 7.22, 2.4, C, bevel=0.07)
    p.box(0.7, 0.95, 1.36, 3.3, 1.2, 1.56, C, bevel=0.05)


@piece("neonsnow", "sledRed")
def _(p):
    p.box(1.56, 1.0, 1.3, 2.44, 7.2, 1.56, C, bevel=0.06)


@piece("neonsnow", "sledRope")
def _(p):
    p.tube([(1.0, 1.08, 1.6), (1.3, 0.55, 1.25), (2.0, 0.3, 1.05), (2.7, 0.55, 1.25), (3.0, 1.08, 1.6)], 0.05, C, n=5)


@piece("neonsnow", "cocoaCart")
def _(p):
    p.box(0.6, 0.4, 0.7, 3.4, 7.6, 3.2, C, bevel=0.1)


@piece("neonsnow", "cocoaWood")
def _(p):
    p.box(0.7, 0.5, 0.42, 3.3, 7.5, 0.72, C, bevel=0.05)
    for x in (0.85, 3.15):
        for y in (0.6, 7.4):
            p.tube([(x, y, 3.45), (x, y, 7.25)], 0.09, C, n=6)
    for x in (0.48, 3.52):
        for y in (1.8, 6.2):
            wheel(p, x, y, 0.72, 0.72, axis="X")
    p.tube([(3.0, 7.6, 2.6), (3.0, 8.0, 2.9), (1.0, 8.0, 2.9), (1.0, 7.6, 2.6)], 0.07, C, n=6)


@piece("neonsnow", "cocoaTop")
def _(p):
    p.box(0.48, 0.28, 3.2, 3.52, 7.72, 3.5, C, bevel=0.08)
    p.box(3.38, 2.6, 1.3, 3.46, 5.4, 2.6, C, bevel=0.03)


def awning(p, odd):
    for k in range(4):
        if k % 2 == odd:
            y0, y1 = 2.0 * k, 2.0 * k + 2.0
            p.box(0.3, y0 + 0.02, 7.2, 3.7, y1 - 0.02, 7.5, C, bevel=0.05, rot=("Y", -6))
            p.puff(3.5, y0 + 0.08, 6.65, 3.82, y1 - 0.08, 7.25, C, e=0.7, nu=10, nv=6)


@piece("neonsnow", "cocoaAwningRed")
def _(p):
    awning(p, 0)


@piece("neonsnow", "cocoaAwningWhite")
def _(p):
    awning(p, 1)


MUGS = [(1.5, 4.3), (2.5, 5.3), (1.6, 6.4)]


@piece("neonsnow", "cocoaUrn")
def _(p):
    p.lathe(2.0, 1.8, [(0, 3.5), (0.5, 3.5), (0.6, 3.7), (0.62, 4.8), (0.46, 5.1), (0.16, 5.2), (0.12, 5.38), (0, 5.42)], C, n=18)
    ball(p, 2.0, 1.8, 5.48, 0.12, nu=8, nv=6)
    p.tube([(2.55, 1.8, 3.95), (2.95, 1.8, 3.95), (2.95, 1.8, 3.78)], 0.06, C, n=6)
    for s in (-1, 1):
        p.tube([(2.0, 1.8 + s * 0.58, 4.6), (2.0, 1.8 + s * 0.8, 4.45), (2.0, 1.8 + s * 0.58, 4.15)], 0.05, C, n=5)


@piece("neonsnow", "cocoaMugs")
def _(p):
    for x, y in MUGS:
        p.lathe(x, y, [(0, 3.5), (0.24, 3.5), (0.28, 3.56), (0.28, 4.12), (0.22, 4.12), (0.22, 4.0), (0, 4.0)], C, n=12)
        p.tube([(x + 0.26, y, 4.02), (x + 0.46, y, 3.95), (x + 0.46, y, 3.72), (x + 0.26, y, 3.64)], 0.04, C, n=5)
        for dx, dy in ((0.06, 0.05), (-0.07, 0.02), (0.0, -0.08)):
            ball(p, x + dx, y + dy, 4.1, 0.065, squash=0.8, nu=6, nv=4)


@piece("neonsnow", "cocoaDrink")
def _(p):
    for x, y in MUGS:
        p.lathe(x, y, [(0, 4.0), (0.23, 4.0), (0.23, 4.07), (0, 4.07)], C, n=12)


@piece("neonsnow", "icelanternIce")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (1.02, 0.0), (1.1, 0.25), (1.0, 1.9), (0.88, 2.05), (0, 2.05)], C, n=6)


@piece("neonsnow", "icelanternFlame")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.45), (0.3, 0.55), (0.42, 0.95), (0.25, 1.4), (0, 1.75)], C, n=10)


@piece("neonsnow", "icelanternSnow")
def _(p):
    p.puff(1.05, 1.05, 1.9, 2.95, 2.95, 2.45, C, e=0.7, nu=14, nv=6)
    p.lathe(2.0, 2.0, [(0.95, 0.0), (1.4, 0.0), (1.3, 0.14), (1.05, 0.26), (0.95, 0.0)], C, n=14)


# ---- cafe corner

def ring(p, x, y, z, R, r, n=14, m=8):
    """A doughnut lying flat."""
    prof = [(R + r * cos(2 * pi * k / m), z + r * sin(2 * pi * k / m)) for k in range(m)]
    p.lathe(x, y, prof + prof[:1], C, n=n)


@piece("cafegames", "espressoCounter")
def _(p):
    p.box(0.5, 0.4, 0.0, 3.5, 3.6, 3.2, C, bevel=0.08)
    for y in (0.75, 2.1):
        p.box(3.46, y, 0.5, 3.56, y + 1.15, 2.8, C, bevel=0.04)
    p.box(0.42, 0.32, 0.0, 3.58, 3.68, 0.3, C, bevel=0.05)


@piece("cafegames", "espressoTop")
def _(p):
    p.box(0.32, 0.24, 3.2, 3.68, 3.76, 3.5, C, bevel=0.09)


@piece("cafegames", "espressoMachine")
def _(p):
    p.box(0.85, 1.0, 3.5, 2.5, 3.0, 5.4, C, bevel=0.16, seg=2)
    for y in (1.6, 2.4):
        p.lathe(2.75, y, [(0, 4.42), (0.16, 4.42), (0.2, 4.6), (0.2, 4.72), (0, 4.72)], C, n=10)
    p.tube([(2.45, 2.85, 5.0), (2.8, 3.1, 4.9), (2.85, 3.1, 4.0)], 0.045, C, n=6)
    p.box(2.52, 1.25, 3.64, 3.18, 2.75, 3.7, C, bevel=0.02)


@piece("cafegames", "espressoRed")
def _(p):
    p.box(0.78, 0.92, 5.38, 2.58, 3.08, 5.68, C, bevel=0.1)
    p.box(2.48, 1.15, 3.9, 2.54, 2.85, 4.25, C, bevel=0.02)


@piece("cafegames", "espressoBlack")
def _(p):
    p.box(2.5, 1.3, 4.72, 2.95, 2.7, 5.2, C, bevel=0.06)
    p.box(2.5, 1.2, 3.5, 3.22, 2.8, 3.64, C, bevel=0.04)
    for y in (1.6, 2.4):
        p.tube([(2.9, y, 4.56), (3.35, y, 4.5)], 0.06, C, n=6)
    ball(p, 2.85, 3.1, 4.0, 0.07, nu=6, nv=4)


def cup(p, x, y, z, r=0.2, h=0.4, handle=True):
    p.lathe(x, y, [(0, z), (r * 0.7, z), (r, z + h), (r * 0.82, z + h), (r * 0.6, z + 0.08), (0, z + 0.08)], C, n=10)
    if handle:
        p.tube([(x, y + r * 0.9, z + h * 0.85), (x, y + r * 1.6, z + h * 0.7), (x, y + r * 1.6, z + h * 0.4), (x, y + r * 0.8, z + h * 0.25)], 0.03, C, n=4)


@piece("cafegames", "espressoCups")
def _(p):
    for y in (1.6, 2.4):
        cup(p, 2.75, y, 3.7)
    for x, y in ((1.2, 1.5), (1.85, 1.65), (1.4, 2.4)):
        cup(p, x, y, 5.68, handle=False)
    p.lathe(2.1, 2.5, [(0, 5.68), (0.3, 5.68), (0.34, 5.74), (0, 5.74)], C, n=10)


@piece("cafegames", "espressoLight")
def _(p):
    for z in (4.2, 4.5):
        ball(p, 0.95, 3.02, z, 0.07, nu=6, nv=4)
    ball(p, 2.5, 2.9, 5.15, 0.06, nu=6, nv=4)


@piece("cafegames", "pastryBase")
def _(p):
    p.box(0.6, 0.32, 0.0, 3.4, 7.68, 2.8, C, bevel=0.08)
    for y0 in (0.7, 2.95, 5.2):
        p.box(3.36, y0, 0.5, 3.46, y0 + 1.95, 2.4, C, bevel=0.04)


@piece("cafegames", "pastryTrim")
def _(p):
    p.box(0.48, 0.2, 2.8, 3.52, 7.8, 3.1, C, bevel=0.07)
    p.box(0.52, 0.24, 0.0, 3.48, 7.76, 0.3, C, bevel=0.05)


@piece("cafegames", "pastryTray")
def _(p):
    p.box(0.68, 0.4, 3.1, 3.32, 7.6, 3.19, C, bevel=0.03)
    for y in (1.4, 3.0, 4.6, 6.2):
        p.lathe(2.6, y, [(0, 3.19), (0.24, 3.19), (0.36, 3.6), (0, 3.6)], C, n=10)
    p.lathe(1.4, 4.05, [(0, 3.19), (0.75, 3.19), (0.78, 3.25), (0, 3.25)], C, n=16)


@piece("cafegames", "pastryBrass")
def _(p):
    for x in (0.62, 3.38):
        for y in (0.34, 7.66):
            p.tube([(x, y, 3.1), (x, y, 5.1)], 0.07, C, n=6)
            ball(p, x, y, 5.16, 0.11, nu=6, nv=4)
    p.tube([(0.62, 0.34, 5.05), (3.38, 0.34, 5.05), (3.38, 7.66, 5.05), (0.62, 7.66, 5.05), (0.62, 0.34, 5.05)], 0.055, C, n=6)


@piece("cafegames", "pastryGlass")
def _(p):
    p.box(3.33, 0.42, 3.12, 3.39, 7.58, 5.0, C, bevel=0.0)
    p.box(0.66, 0.38, 5.0, 3.34, 7.62, 5.06, C, bevel=0.0)


@piece("cafegames", "pastryPink")
def _(p):
    ring(p, 1.4, 1.25, 3.4, 0.3, 0.17)
    p.puff(2.3, 1.1, 3.52, 2.9, 1.7, 4.05, C, e=0.8, nu=10, nv=6)
    ball(p, 2.6, 1.4, 4.08, 0.1, nu=6, nv=4)


@piece("cafegames", "pastryBrown")
def _(p):
    ring(p, 1.4, 2.4, 3.4, 0.3, 0.17)
    p.lathe(1.4, 4.05, [(0, 3.25), (0.62, 3.25), (0.7, 3.5), (0.6, 3.5), (0, 3.46)], C, n=16)
    p.puff(0.95, 5.3, 3.17, 1.9, 7.05, 3.9, C, e=0.6, nu=14, nv=8)


@piece("cafegames", "pastryRed")
def _(p):
    p.lathe(1.4, 4.05, [(0, 3.46), (0.58, 3.46), (0.58, 3.56), (0, 3.6)], C, n=16)
    for y in (3.0, 6.2):
        ball(p, 2.6, y, 4.08, 0.1, nu=6, nv=4)
    for k in range(3):
        p.box(1.0, 5.6 + 0.45 * k, 3.84, 1.85, 5.7 + 0.45 * k, 3.92, C, bevel=0.02)


@piece("cafegames", "pastryFrost")
def _(p):
    for y in (3.0, 6.2):
        p.puff(2.3, y - 0.3, 3.52, 2.9, y + 0.3, 4.05, C, e=0.8, nu=10, nv=6)


@piece("cafegames", "pastryYellow")
def _(p):
    p.puff(2.3, 4.3, 3.52, 2.9, 4.9, 4.05, C, e=0.8, nu=10, nv=6)
    ball(p, 2.6, 4.6, 4.08, 0.1, nu=6, nv=4)
    for k in range(6):
        a = pi * k / 3
        ball(p, 1.4 + 0.3 * cos(a), 1.25 + 0.3 * sin(a), 3.57, 0.045, nu=5, nv=3)


@piece("cafegames", "bistrotableBase")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.85, 0.0), (0.8, 0.14), (0.22, 0.32), (0.13, 0.6), (0.13, 2.6), (0.2, 2.75), (0.5, 2.95), (0, 2.95)], C, n=18)
    p.lathe(2.0, 2.0, [(0.12, 1.5), (0.22, 1.6), (0.12, 1.7), (0.12, 1.5)], C, n=12)


@piece("cafegames", "bistrotableTop")
def _(p):
    p.lathe(2.0, 2.0, [(0, 3.0), (1.5, 3.0), (1.56, 3.1), (1.56, 3.24), (1.5, 3.3), (0, 3.3)], C, n=28)


@piece("cafegames", "bistrotableRim")
def _(p):
    p.lathe(2.0, 2.0, [(1.4, 2.9), (1.62, 2.93), (1.62, 3.08), (1.4, 3.02), (1.4, 2.9)], C, n=28)


@piece("cafegames", "bistrochairFrame")
def _(p):
    for sx, sy in ((1, 1), (1, -1), (-1, 1), (-1, -1)):
        p.tube([(2.0 + sx * 0.65, 2.0 + sy * 0.65, 1.95), (2.0 + sx * 0.9, 2.0 + sy * 0.9, 0.0)], 0.07, C, n=6)
    p.lathe(2.0, 2.0, [(0.95, 1.8), (1.1, 1.85), (1.1, 1.98), (0.95, 1.98), (0.95, 1.8)], C, n=20)
    p.lathe(2.0, 2.0, [(0.7, 0.85), (0.78, 0.9), (0.7, 0.95), (0.7, 0.85)], C, n=16)
    p.tube([(1.2, 1.2, 1.95), (0.95, 1.1, 4.2), (0.85, 1.4, 5.0), (0.8, 2.0, 5.3), (0.85, 2.6, 5.0), (0.95, 2.9, 4.2), (1.2, 2.8, 1.95)], 0.075, C, n=6)


@piece("cafegames", "bistrochairSeat")
def _(p):
    p.lathe(2.0, 2.0, [(0, 1.95), (1.0, 1.95), (1.08, 2.05), (1.0, 2.2), (0, 2.26)], C, n=20)


@piece("cafegames", "bistrochairCurl")
def _(p):
    p.tube([(1.08, 2.0, 2.1), (0.92, 1.62, 3.5), (0.84, 1.75, 4.35), (0.82, 2.0, 4.1), (0.84, 2.25, 4.35), (0.92, 2.38, 3.5), (1.08, 2.0, 2.1)], 0.05, C, n=5)
    ball(p, 0.8, 2.0, 5.3, 0.1, nu=6, nv=4)


@piece("cafegames", "menuboardFrame")
def _(p):
    for y in (0.6, 3.4):
        p.tube([(2.75, y, 0.0), (2.0, y, 6.3)], 0.09, C, n=6)
        p.tube([(1.25, y, 0.0), (2.0, y, 6.3)], 0.09, C, n=6)
        p.tube([(2.45, y, 2.5), (1.55, y, 2.5)], 0.05, C, n=5)
    p.tube([(2.0, 0.5, 6.3), (2.0, 3.5, 6.3)], 0.11, C, n=6)
    p.tube([(2.63, 0.6, 1.0), (2.63, 3.4, 1.0)], 0.08, C, n=6)


@piece("cafegames", "menuboardSlate")
def _(p):
    p.box(2.26, 0.68, 1.05, 2.36, 3.32, 6.15, C, bevel=0.02, rot=("Y", -6.8))


def chalk(p, y0, y1, z0, z1):
    x = 2.63 - (z0 + z1) / 2 * 0.119 + 0.02
    p.box(x, y0, z0, x + 0.05, y1, z1, C, bevel=0.015, rot=("Y", -6.8))


@piece("cafegames", "menuboardChalk")
def _(p):
    chalk(p, 1.3, 2.7, 5.2, 5.6)
    chalk(p, 1.0, 2.5, 4.35, 4.52)
    chalk(p, 1.0, 2.9, 3.75, 3.92)
    chalk(p, 1.0, 2.3, 3.15, 3.32)
    chalk(p, 2.75, 3.0, 4.35, 4.52)
    chalk(p, 2.6, 3.0, 3.15, 3.32)


@piece("cafegames", "menuboardCup")
def _(p):
    chalk(p, 1.7, 2.35, 1.6, 2.4)
    chalk(p, 2.35, 2.55, 1.85, 2.2)
    chalk(p, 1.55, 2.5, 1.4, 1.5)


@piece("cafegames", "teatrolleyWheels")
def _(p):
    for x in (1.0, 3.0):
        for y in (0.85, 3.15):
            wheel(p, x, y, 0.32, 0.32, axis="Y")


@piece("cafegames", "teatrolleyFrame")
def _(p):
    for x in (1.0, 3.0):
        for y in (0.95, 3.05):
            p.tube([(x, y, 0.32), (x, y, 4.3)], 0.06, C, n=6)
    p.tube([(1.0, 0.95, 4.3), (0.6, 0.95, 4.55), (0.6, 3.05, 4.55), (1.0, 3.05, 4.3)], 0.06, C, n=6)
    p.tube([(1.0, 0.95, 4.0), (3.0, 0.95, 4.0), (3.0, 3.05, 4.0), (1.0, 3.05, 4.0), (1.0, 0.95, 4.0)], 0.04, C, n=5)
    ball(p, 1.85, 1.7, 4.92, 0.09, nu=6, nv=4)


@piece("cafegames", "teatrolleyShelves")
def _(p):
    p.box(0.85, 0.78, 1.2, 3.15, 3.22, 1.45, C, bevel=0.06)
    p.box(0.85, 0.78, 3.4, 3.15, 3.22, 3.65, C, bevel=0.06)


@piece("cafegames", "teatrolleyPot")
def _(p):
    p.lathe(1.85, 1.7, [(0, 3.65), (0.3, 3.65), (0.5, 3.95), (0.5, 4.35), (0.3, 4.7), (0.18, 4.75), (0.2, 4.8), (0, 4.86)], C, n=14)
    p.tube([(2.25, 1.7, 4.0), (2.6, 1.7, 4.2), (2.75, 1.7, 4.55)], 0.07, C, n=6)
    p.tube([(1.45, 1.7, 4.5), (1.15, 1.7, 4.5), (1.15, 1.7, 4.0), (1.42, 1.7, 3.95)], 0.045, C, n=5)


@piece("cafegames", "teatrolleyChina")
def _(p):
    cup(p, 2.6, 2.6, 3.65, r=0.2, h=0.36)
    cup(p, 1.7, 2.75, 3.65, r=0.2, h=0.36)
    p.lathe(2.0, 2.0, [(0, 1.45), (0.6, 1.45), (0.7, 1.55), (0, 1.52)], C, n=14)
    p.lathe(2.6, 2.6, [(0, 3.65), (0.3, 3.65), (0.33, 3.69), (0, 3.69)], C, n=10)


@piece("cafegames", "teatrolleyBiscuits")
def _(p):
    for k, (x, y) in enumerate(((1.8, 1.85), (2.2, 2.1), (2.0, 2.25), (1.95, 1.95))):
        p.lathe(x, y, [(0, 1.53 + 0.07 * k), (0.22, 1.53 + 0.07 * k), (0.22, 1.6 + 0.07 * k), (0, 1.6 + 0.07 * k)], C, n=10)


# ---- game night

@piece("cafegames", "foosballLegs")
def _(p):
    for x in (0.88, 3.12):
        for y in (0.64, 7.36):
            p.box(x - 0.2, y - 0.2, 0.0, x + 0.2, y + 0.2, 2.7, C, bevel=0.06)
    p.box(0.56, 0.32, 3.8, 0.8, 7.68, 4.3, C, bevel=0.05)
    p.box(3.2, 0.32, 3.8, 3.44, 7.68, 4.3, C, bevel=0.05)
    p.box(0.56, 0.32, 3.8, 3.44, 0.56, 4.3, C, bevel=0.05)
    p.box(0.56, 7.44, 3.8, 3.44, 7.68, 4.3, C, bevel=0.05)
    p.tube([(0.88, 0.64, 1.0), (0.88, 7.36, 1.0)], 0.07, C, n=5)
    p.tube([(3.12, 0.64, 1.0), (3.12, 7.36, 1.0)], 0.07, C, n=5)


@piece("cafegames", "foosballBody")
def _(p):
    p.box(0.56, 0.32, 2.6, 3.44, 7.68, 3.82, C, bevel=0.1)


@piece("cafegames", "foosballFelt")
def _(p):
    p.box(0.8, 0.56, 3.8, 3.2, 7.44, 3.9, C, bevel=0.0)


RODS = (1.44, 3.12, 4.88, 6.56)


@piece("cafegames", "foosballRods")
def _(p):
    for y in RODS:
        p.tube([(0.2, y, 4.45), (3.8, y, 4.45)], 0.045, C, n=6)


@piece("cafegames", "foosballGrips")
def _(p):
    for i, y in enumerate(RODS):
        x0, x1 = (3.75, 4.0) if i % 2 == 0 else (0.0, 0.25)
        p.tube([(x0, y, 4.45), (x1, y, 4.45)], 0.12, C, n=8)
        e = 0.12 if i % 2 == 0 else 3.88
        ball(p, e, y, 4.45, 0.08, nu=6, nv=4)


def players(p, rods):
    for y in rods:
        for x in (1.3, 2.0, 2.7):
            p.puff(x - 0.14, y - 0.11, 3.98, x + 0.14, y + 0.11, 4.6, C, e=0.6, nu=8, nv=6)
            ball(p, x, y, 4.7, 0.12, nu=8, nv=5)


@piece("cafegames", "foosballRed")
def _(p):
    players(p, (RODS[0], RODS[2]))


@piece("cafegames", "foosballBlue")
def _(p):
    players(p, (RODS[1], RODS[3]))


@piece("cafegames", "foosballBall")
def _(p):
    ball(p, 2.2, 4.0, 4.0, 0.11, nu=8, nv=6)
    p.lathe(2.0, 4.0, [(0.5, 3.9), (0.56, 3.9), (0.56, 3.915), (0.5, 3.915), (0.5, 3.9)], C, n=20)
    p.box(0.8, 3.98, 3.9, 3.2, 4.02, 3.915, C, bevel=0.0)


@piece("cafegames", "popcornCart")
def _(p):
    p.box(0.64, 0.56, 0.8, 3.36, 3.44, 3.2, C, bevel=0.1)
    p.box(0.48, 0.4, 6.2, 3.52, 3.6, 6.6, C, bevel=0.1)
    p.puff(1.1, 1.0, 6.85, 2.9, 3.0, 7.3, C, e=0.5, nu=12, nv=6)


@piece("cafegames", "popcornTrim")
def _(p):
    p.box(0.56, 0.48, 3.2, 3.44, 3.52, 3.5, C, bevel=0.07)
    for x in (0.72, 3.28):
        for y in (0.64, 3.36):
            p.tube([(x, y, 3.5), (x, y, 6.2)], 0.07, C, n=6)
    ball(p, 2.0, 2.0, 7.35, 0.14, nu=8, nv=6)


@piece("cafegames", "popcornWheels")
def _(p):
    wheel(p, 1.2, 0.45, 0.8, 0.8, axis="Y")
    wheel(p, 1.2, 3.55, 0.8, 0.8, axis="Y")
    p.box(2.65, 1.75, 0.0, 2.9, 2.25, 0.85, C, bevel=0.05)
    p.tube([(0.64, 0.9, 2.8), (0.2, 0.9, 3.0), (0.2, 3.1, 3.0), (0.64, 3.1, 2.8)], 0.06, C, n=6)


@piece("cafegames", "popcornGlass")
def _(p):
    p.box(0.74, 0.66, 3.5, 3.26, 3.34, 6.2, C, bevel=0.0)


@piece("cafegames", "popcornCorn")
def _(p):
    p.puff(0.85, 0.78, 3.45, 3.15, 3.22, 4.5, C, e=0.6, nu=14, nv=6)
    import random
    rnd = random.Random(7)
    for _ in range(26):
        a, r = rnd.uniform(0, 2 * pi), rnd.uniform(0, 0.95)
        ball(p, 2.0 + r * cos(a), 2.0 + r * sin(a), 4.35 + 0.35 * (1 - r) + rnd.uniform(0, 0.15), rnd.uniform(0.12, 0.19), nu=6, nv=4)


@piece("cafegames", "popcornWhite")
def _(p):
    p.box(0.72, 0.62, 6.6, 3.28, 3.38, 6.88, C, bevel=0.08)
    for y in (0.95, 1.75, 2.55):
        p.box(3.33, y, 1.05, 3.4, y + 0.42, 2.95, C, bevel=0.02)
    p.lathe(2.0, 2.0, [(0, 5.4), (0.35, 5.4), (0.42, 5.9), (0.1, 6.0), (0.08, 6.2), (0, 6.2)], C, n=12)


@piece("cafegames", "popcornBulb")
def _(p):
    ball(p, 2.0, 2.0, 5.25, 0.2, nu=8, nv=6)


SLOPE = (4.1 - 3.3) / (6.5 - 0.24)


def field(y):
    return 3.3 + (y - 0.24) * SLOPE


@piece("cafegames", "pinballLegs")
def _(p):
    for x in (0.85, 3.15):
        p.tube([(x, 0.55, 0.0), (x, 0.6, 2.5)], 0.09, C, n=6)
        p.tube([(x, 7.3, 0.0), (x, 7.25, 2.5)], 0.09, C, n=6)
    ball(p, 2.0, 1.95, field(1.95) + 0.2, 0.11, nu=8, nv=6)
    p.tube([(3.0, 0.24, 3.0), (3.0, -0.1, 2.95)], 0.05, C, n=6)
    ball(p, 3.0, -0.12, 2.95, 0.1, nu=6, nv=4)
    for x in (0.62, 3.38):
        p.tube([(x, 0.3, field(0.3) + 0.42), (x, 6.45, field(6.45) + 0.42)], 0.05, C, n=5)


@piece("cafegames", "pinballCabinet")
def _(p):
    wall(p, [(0.24, 2.3), (6.5, 2.3), (6.5, 4.1), (0.24, 3.3)], 0.56, 3.44)
    for x0, x1 in ((0.56, 0.74), (3.26, 3.44)):
        wall(p, [(0.24, 3.3), (6.5, 4.1), (6.5, 4.5), (0.24, 3.7)], x0, x1)
    p.box(0.56, 0.24, 3.25, 3.44, 0.42, 3.7, C, bevel=0.03)


@piece("cafegames", "pinballField")
def _(p):
    wall(p, [(0.42, field(0.42)), (6.45, field(6.45)), (6.45, field(6.45) + 0.08), (0.42, field(0.42) + 0.08)], 0.74, 3.26)


@piece("cafegames", "pinballBack")
def _(p):
    p.box(0.48, 6.48, 2.3, 3.52, 7.68, 7.6, C, bevel=0.1)


@piece("cafegames", "pinballScreen")
def _(p):
    p.box(0.74, 6.4, 4.7, 3.26, 6.5, 7.25, C, bevel=0.03)


@piece("cafegames", "pinballTrim")
def _(p):
    p.box(0.4, 6.4, 7.6, 3.6, 7.76, 7.9, C, bevel=0.07)
    p.box(0.66, 6.36, 4.6, 3.34, 6.46, 4.7, C, bevel=0.02)
    p.box(0.5, 0.2, 2.3, 3.5, 0.3, 2.9, C, bevel=0.03)


def bumper(p, x, y):
    z = field(y) + 0.08
    p.lathe(x, y, [(0, z), (0.2, z), (0.2, z + 0.22), (0.34, z + 0.26), (0.34, z + 0.38), (0.2, z + 0.46), (0, z + 0.48)], C, n=12)


@piece("cafegames", "pinballBumperPink")
def _(p):
    bumper(p, 1.45, 3.6)
    bumper(p, 2.0, 5.35)
    for y in (2.6, 2.9, 3.2):
        ball(p, 3.0, y, field(y) + 0.1, 0.07, nu=6, nv=4)


@piece("cafegames", "pinballBumperCyan")
def _(p):
    bumper(p, 2.55, 3.85)
    bumper(p, 1.2, 4.9)
    for y in (2.6, 2.9, 3.2):
        ball(p, 1.0, y, field(y) + 0.1, 0.07, nu=6, nv=4)


@piece("cafegames", "pinballFlippers")
def _(p):
    z = field(1.1) + 0.08
    p.box(1.1, 1.0, z, 1.85, 1.2, z + 0.16, C, bevel=0.05, rot=("Z", -22))
    p.box(2.15, 1.0, z, 2.9, 1.2, z + 0.16, C, bevel=0.05, rot=("Z", 22))
    wall(p, [(1.6, field(1.6) + 0.08), (2.5, field(2.5) + 0.08), (2.5, field(2.5) + 0.3), (1.6, field(1.6) + 0.3)], 0.8, 0.9)
    wall(p, [(1.6, field(1.6) + 0.08), (2.5, field(2.5) + 0.08), (2.5, field(2.5) + 0.3), (1.6, field(1.6) + 0.3)], 3.1, 3.2)


@piece("cafegames", "gameshelfWood")
def _(p):
    p.box(0.4, 0.48, 0.0, 2.0, 0.68, 7.2, C, bevel=0.05)
    p.box(0.4, 3.32, 0.0, 2.0, 3.52, 7.2, C, bevel=0.05)
    p.box(0.4, 0.48, 0.0, 0.56, 3.52, 7.2, C, bevel=0.04)
    for z in (0.0, 2.4, 4.8):
        p.box(0.48, 0.6, z, 2.0, 3.4, z + 0.3, C, bevel=0.04)
    p.box(0.36, 0.42, 7.2, 2.08, 3.58, 7.5, C, bevel=0.07)


GAMES = [  # shelf, stack height order: (colour, height, inset)
    [(0, 0.5, 0.0), (1, 0.4, 0.12), (2, 0.55, 0.05)],
    [(2, 0.4, 0.1), (0, 0.6, 0.0), (1, 0.45, 0.14)],
    [(1, 0.55, 0.04), (2, 0.4, 0.0), (0, 0.45, 0.1)],
]


def games(p, colour):
    for s, stack in enumerate(GAMES):
        z = s * 2.4 + 0.3
        for c, h, inset in stack:
            if c == colour:
                p.box(0.66, 0.8 + inset, z, 1.92 - inset * 0.5, 3.2 - inset, z + h - 0.03, C, bevel=0.04)
            z += h


@piece("cafegames", "gameshelfRed")
def _(p):
    games(p, 0)


@piece("cafegames", "gameshelfBlue")
def _(p):
    games(p, 1)


@piece("cafegames", "gameshelfYellow")
def _(p):
    games(p, 2)


@piece("cafegames", "gameshelfGold")
def _(p):
    p.lathe(1.2, 1.3, [(0, 7.5), (0.26, 7.5), (0.26, 7.58), (0.08, 7.64), (0.07, 7.85), (0.3, 8.05), (0.32, 8.4), (0.26, 8.4), (0.22, 8.1), (0, 8.0)], C, n=12)
    for s in (-1, 1):
        p.tube([(1.2, 1.3 + s * 0.3, 8.32), (1.2, 1.3 + s * 0.48, 8.25), (1.2, 1.3 + s * 0.45, 8.05), (1.2, 1.3 + s * 0.24, 7.98)], 0.03, C, n=4)


@piece("cafegames", "gameshelfDie")
def _(p):
    p.box(1.0, 2.3, 7.5, 1.55, 2.85, 8.05, C, bevel=0.1, seg=2, rot=("Z", 18))


@piece("cafegames", "snacktableWood")
def _(p):
    for x in (0.8, 3.2):
        for y in (0.65, 7.35):
            p.tube([(x, y, 2.6), (x + (x - 2) * 0.08, y + (y - 4) * 0.03, 0.0)], 0.13, C, n=6)
    p.box(0.4, 0.24, 2.6, 3.6, 7.76, 2.9, C, bevel=0.07)


@piece("cafegames", "snacktableCloth")
def _(p):
    p.box(0.36, 0.2, 2.86, 3.64, 7.8, 2.99, C, bevel=0.04)
    p.box(0.3, 0.2, 2.2, 0.38, 7.8, 2.95, C, bevel=0.03)
    p.box(3.62, 0.2, 2.2, 3.7, 7.8, 2.95, C, bevel=0.03)
    for x, y in ((1.2, 6.5), (1.92, 6.72)):
        p.lathe(x, y, [(0, 2.99), (0.18, 2.99), (0.25, 3.68), (0.2, 3.68), (0.15, 3.1), (0, 3.1)], C, n=10)
    for x, y in ((1.65, 3.65), (2.35, 4.2), (1.8, 4.5), (2.3, 3.45)):
        p.lathe(x, y, [(0, 3.2), (0.19, 3.2), (0.19, 3.25), (0, 3.25)], C, n=8)


@piece("cafegames", "snacktableWhite")
def _(p):
    for y in (2.0, 5.36):
        p.box(0.34, y, 2.87, 3.66, y + 0.64, 3.0, C, bevel=0.02)
        p.box(0.28, y, 2.2, 0.36, y + 0.64, 2.96, C, bevel=0.02)
        p.box(3.64, y, 2.2, 3.72, y + 0.64, 2.96, C, bevel=0.02)


@piece("cafegames", "snacktableBowl")
def _(p):
    p.lathe(2.0, 1.2, [(0, 2.99), (0.4, 2.99), (0.75, 3.4), (0.8, 3.48), (0.68, 3.48), (0.38, 3.12), (0, 3.12)], C, n=16)


@piece("cafegames", "snacktableCrisps")
def _(p):
    import random
    rnd = random.Random(3)
    for _ in range(12):
        a, r = rnd.uniform(0, 2 * pi), rnd.uniform(0, 0.5)
        ball(p, 2.0 + r * cos(a), 1.2 + r * sin(a), 3.45 + 0.2 * (0.5 - r), 0.17, squash=0.45, nu=6, nv=4)
    p.lathe(2.0, 4.0, [(0, 3.12), (0.95, 3.12), (0.95, 3.2), (0, 3.2)], C, n=18)


@piece("cafegames", "snacktableCrust")
def _(p):
    p.lathe(2.0, 4.0, [(0, 2.99), (1.1, 2.99), (1.16, 3.08), (1.1, 3.17), (0.95, 3.12), (0, 3.12)], C, n=18)


@piece("cafegames", "snacktableSweets")
def _(p):
    p.lathe(2.9, 6.6, [(0, 2.99), (0.25, 2.99), (0.48, 3.25), (0.5, 3.3), (0.42, 3.3), (0.24, 3.08), (0, 3.08)], C, n=14)


@piece("cafegames", "snacktableCandy")
def _(p):
    for dx, dy, dz in ((0, 0, 0.16), (0.18, 0.1, 0.08), (-0.17, 0.08, 0.08), (0.02, -0.2, 0.08), (-0.1, -0.1, 0.22), (0.12, -0.05, 0.24)):
        ball(p, 2.9 + dx, 6.6 + dy, 3.24 + dz, 0.11, nu=6, nv=4)


def jig(p, x0, y0, x1, y1, knobs):
    plate(p, roundrect(x0, y0, x1, y1, 0.25, n=3), 0.0, 0.16)
    for x, y in knobs:
        drum(p, x, y, 0.46, 0.0, 0.18, e=0.03, n=16)


@piece("cafegames", "puzzlerugRed")
def _(p):
    jig(p, 0.3, 0.3, 4.0, 4.0, [(4.04, 2.2), (2.2, 3.96)])


@piece("cafegames", "puzzlerugBlue")
def _(p):
    jig(p, 4.0, 0.3, 7.7, 4.0, [])


@piece("cafegames", "puzzlerugYellow")
def _(p):
    jig(p, 0.3, 4.0, 4.0, 7.7, [])


@piece("cafegames", "puzzlerugGreen")
def _(p):
    jig(p, 4.0, 4.0, 7.7, 7.7, [(5.88, 4.04), (3.96, 5.88)])


# ---- library nook

@piece("libmusic", "readingchairLegs")
def _(p):
    for x in (0.95, 3.05):
        for y in (0.9, 3.1):
            p.lathe(x, y, [(0, 0.0), (0.1, 0.0), (0.17, 0.5), (0.2, 0.85), (0, 0.85)], C, n=8)


@piece("libmusic", "readingchairBody")
def _(p):
    p.puff(0.56, 0.48, 0.8, 3.44, 3.52, 2.15, C, e=0.3, nu=18, nv=8)
    p.puff(0.42, 0.5, 1.9, 1.35, 3.5, 6.9, C, e=0.4, rot=("Y", -6), nu=16, nv=10)
    for y0, y1 in ((0.36, 1.0), (3.0, 3.64)):
        p.puff(1.0, y0, 1.9, 3.35, y1, 3.9, C, e=0.5, nu=14, nv=8)
        p.puff(0.75, y0 + 0.02, 3.9, 1.85, y1 - 0.1, 6.75, C, e=0.5, nu=12, nv=8)


@piece("libmusic", "readingchairCushion")
def _(p):
    p.puff(1.2, 0.98, 1.95, 3.42, 3.02, 2.56, C, e=0.4, nu=16, nv=8)


@piece("libmusic", "readingchairStuds")
def _(p):
    for z in (3.7, 5.3):
        for y in (1.5, 2.5):
            ball(p, 1.33 - (z - 4.4) * 0.1, y, z, 0.08, nu=6, nv=4)
    for y in (0.68, 3.32):
        for x in (1.5, 2.2, 2.9):
            ball(p, x, y + (0.33 if y > 2 else -0.33), 3.0, 0.06, nu=6, nv=4)


@piece("libmusic", "globeStand")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.85, 0.0), (0.88, 0.12), (0.6, 0.3), (0.2, 0.42), (0.13, 0.8), (0.2, 1.4), (0.12, 2.0), (0.16, 2.6), (0.3, 2.8), (0, 2.8)], C, n=16)


@piece("libmusic", "globeBrass")
def _(p):
    tilt = math.radians(20)
    pts = []
    for k in range(13):
        a = -pi / 2 + pi * k / 12
        y, z = 1.62 * cos(a), 1.62 * sin(a)
        pts.append((2.0, 2.0 + y * cos(tilt) - z * sin(tilt), 4.55 + y * sin(tilt) + z * cos(tilt)))
    p.tube(pts, 0.06, C, n=6)
    for q in (pts[0], pts[-1]):
        ball(p, q[0], q[1], q[2], 0.1, nu=6, nv=4)
    p.lathe(2.0, 2.0, [(0.16, 2.75), (0.4, 2.8), (0.4, 2.95), (0.16, 2.95), (0.16, 2.75)], C, n=12)
    p.tube([(2.0, 2.0, 2.9), pts[0]], 0.06, C, n=6)


@piece("libmusic", "globeSea")
def _(p):
    ball(p, 2.0, 2.0, 4.55, 1.5, nu=20, nv=14)


@piece("libmusic", "globeLand")
def _(p):
    for la, lo, r in ((0.5, 0.2, 0.62), (0.2, 0.6, 0.5), (-0.3, 0.9, 0.45), (0.6, 2.2, 0.7), (0.1, 2.6, 0.5), (-0.4, 3.9, 0.6), (0.4, 4.6, 0.55), (0.9, 5.4, 0.4), (-0.7, 2.0, 0.4)):
        x, y, z = 1.36 * cos(la) * cos(lo), 1.36 * cos(la) * sin(lo), 1.36 * sin(la)
        ball(p, 2.0 + x, 2.0 + y, 4.55 + z, r * 0.5, nu=8, nv=6)


@piece("libmusic", "bankerlampBrass")
def _(p):
    p.box(1.3, 1.1, 0.0, 2.7, 2.9, 0.26, C, bevel=0.09)
    p.tube([(1.75, 2.0, 0.2), (1.7, 2.0, 1.2), (1.8, 2.0, 1.9), (2.0, 2.0, 2.2)], 0.08, C, n=6)
    for y in (0.95, 3.05):
        ball(p, 2.0, y, 2.2, 0.12, nu=6, nv=4)
    p.tube([(2.35, 2.6, 1.85), (2.35, 2.6, 1.2)], 0.02, C, n=4)
    ball(p, 2.35, 2.6, 1.15, 0.06, nu=6, nv=4)


@piece("libmusic", "bankerlampShade")
def _(p):
    p.box(1.45, 0.95, 1.85, 2.55, 3.05, 2.6, C, bevel=0.34, seg=3)


@piece("libmusic", "bankerlampGlow")
def _(p):
    p.box(1.62, 1.15, 1.76, 2.38, 2.85, 1.9, C, bevel=0.05)


@piece("libmusic", "writingdeskDark")
def _(p):
    for x in (0.8, 3.2):
        for y in (0.65, 7.35):
            p.lathe(x, y, [(0, 0.0), (0.08, 0.0), (0.1, 0.3), (0.17, 1.9), (0.2, 2.25), (0, 2.25)], C, n=8)
    p.box(0.48, 0.32, 2.2, 3.52, 7.68, 2.82, C, bevel=0.06)


@piece("libmusic", "writingdeskTop")
def _(p):
    p.box(0.4, 0.24, 2.8, 3.6, 7.76, 3.1, C, bevel=0.08)
    for y in (0.8, 4.4):
        p.box(3.48, y, 2.3, 3.56, y + 2.8, 2.72, C, bevel=0.03)


@piece("libmusic", "writingdeskBlotter")
def _(p):
    p.box(1.0, 1.4, 3.08, 3.2, 6.6, 3.16, C, bevel=0.02)


@piece("libmusic", "writingdeskBrass")
def _(p):
    for y in (2.2, 5.8):
        ball(p, 3.6, y, 2.5, 0.09, nu=6, nv=4)
    p.lathe(1.4, 6.0, [(0.12, 3.5), (0.17, 3.52), (0.17, 3.58), (0.12, 3.6), (0.12, 3.5)], C, n=8)
    for x, y in ((1.02, 1.42), (3.18, 1.42), (1.02, 6.58), (3.18, 6.58)):
        ball(p, x, y, 3.16, 0.045, nu=5, nv=3)


@piece("libmusic", "writingdeskPaper")
def _(p):
    p.box(1.6, 3.0, 3.16, 2.9, 4.7, 3.19, C, bevel=0.0, rot=("Z", 8))
    p.box(1.3, 4.3, 3.16, 2.3, 5.4, 3.18, C, bevel=0.0, rot=("Z", -14))
    p.tube([(1.4, 6.0, 3.5), (1.25, 6.15, 4.6)], 0.02, C, n=4)
    p.leaf((1.36, 6.04, 3.75), 2.36, 0.95, 0.3, 0.9, 0.05, C)


@piece("libmusic", "writingdeskInk")
def _(p):
    p.lathe(1.4, 6.0, [(0, 3.16), (0.22, 3.16), (0.25, 3.22), (0.25, 3.42), (0.14, 3.5), (0, 3.5)], C, n=10)
    for k in range(3):
        p.box(1.75, 3.35 + 0.3 * k, 3.19, 2.7, 3.39 + 0.3 * k, 3.2, C, bevel=0.0, rot=("Z", 8))


STACK = [(0.96, 0.8, 0.0, 3.04, 3.2, 0.6, 0), (1.12, 1.04, 0.6, 2.96, 3.04, 0.52, 1), (0.88, 1.2, 1.12, 2.8, 3.36, 0.56, 2), (1.28, 1.36, 1.68, 2.72, 2.96, 0.44, 3)]


def stack(p, colour):
    for x0, y0, z0, x1, y1, h, c in STACK:
        if c == colour:
            p.box(x0, y0, z0, x1, y1, z0 + 0.08, C, bevel=0.02)
            p.box(x0, y0, z0 + h - 0.08, x1, y1, z0 + h, C, bevel=0.02)
            p.box(x0, y0, z0, x0 + 0.1, y1, z0 + h, C, bevel=0.03)
        elif colour == 9:
            p.box(x0 + 0.1, y0 + 0.06, z0 + 0.08, x1 - 0.06, y1 - 0.06, z0 + h - 0.08, C, bevel=0.0)


for _i, _n in enumerate(("Red", "Navy", "Green", "Yellow")):
    piece("libmusic", "bookstack" + _n)(lambda p, _i=_i: stack(p, _i))
piece("libmusic", "bookstackPages")(lambda p: stack(p, 9))


@piece("libmusic", "bookstackCup")
def _(p):
    p.lathe(2.0, 2.15, [(0, 2.12), (0.42, 2.12), (0.46, 2.17), (0, 2.17)], C, n=12)
    cup(p, 2.0, 2.15, 2.17, r=0.3, h=0.46)


@piece("libmusic", "bookstackTea")
def _(p):
    p.lathe(2.0, 2.15, [(0, 2.54), (0.25, 2.54), (0.25, 2.58), (0, 2.58)], C, n=10)
    p.box(2.3, 1.2, 0.3, 3.1, 1.32, 0.34, C, bevel=0.0)


LADDER = [(0.4, 2.45), (2.4, 2.05), (4.4, 1.65), (6.4, 1.25)]


@piece("libmusic", "ladderFrame")
def _(p):
    for y in (0.6, 3.4):
        p.tube([(0.5, y, 0.0), (0.5, y, 8.0)], 0.1, C, n=6)
        p.tube([(2.55, y, 0.0), (0.55, y, 7.9)], 0.1, C, n=6)
    p.tube([(0.5, 0.6, 7.9), (0.5, 3.4, 7.9)], 0.08, C, n=6)


@piece("libmusic", "ladderShelves")
def _(p):
    for z, x1 in LADDER:
        p.box(0.4, 0.55, z, x1, 3.45, z + 0.24, C, bevel=0.05)
        p.box(0.4, 0.55, z + 0.24, 0.5, 3.45, z + 0.6, C, bevel=0.03)


def ladder_books(p, colour):
    for i, (z, x1) in enumerate(LADDER):
        y = 0.8
        for b in range(4 - i):
            h = 1.0 + ((i * 3 + b * 5) % 3) * 0.18
            if (i * 2 + b) % 3 == colour:
                p.box(0.6, y, z + 0.24, min(x1 - 0.15, 1.9), y + 0.36, z + 0.24 + h, C, bevel=0.04)
            y += 0.42


for _i, _n in enumerate(("Red", "Navy", "Green")):
    piece("libmusic", "ladderBooks" + _n)(lambda p, _i=_i: ladder_books(p, _i))


@piece("libmusic", "ladderPot")
def _(p):
    p.lathe(0.9, 2.9, [(0, 6.64), (0.2, 6.64), (0.3, 7.3), (0.34, 7.36), (0.24, 7.36), (0, 7.3)], C, n=10)
    p.lathe(1.2, 2.7, [(0, 2.64), (0.32, 2.64), (0.4, 3.1), (0.3, 3.3), (0.14, 3.45), (0.16, 3.6), (0, 3.6)], C, n=10)


@piece("libmusic", "ladderLeaf")
def _(p):
    for k in range(7):
        p.leaf((0.9, 2.9, 7.3), k * 0.9, 0.55, 0.3, 0.6, 0.5, C)


# ---- music room

@piece("libmusic", "pianoBody")
def _(p):
    p.box(0.48, 0.24, 0.0, 2.0, 7.76, 6.0, C, bevel=0.1)
    p.box(0.4, 0.16, 6.0, 2.08, 7.84, 6.3, C, bevel=0.1)
    p.box(2.0, 0.24, 2.4, 3.2, 7.76, 3.0, C, bevel=0.08)
    for y in (0.24, 7.36):
        p.box(2.0, y, 3.0, 3.2, y + 0.4, 3.4, C, bevel=0.08)
        p.lathe(2.95, y + 0.2, [(0, 0.0), (0.14, 0.0), (0.12, 0.3), (0.2, 1.4), (0.14, 2.2), (0.2, 2.4), (0, 2.4)], C, n=8)
    p.box(1.98, 2.3, 3.95, 2.1, 5.7, 5.3, C, bevel=0.03, rot=("Y", -8))
    p.box(2.0, 2.2, 3.8, 2.3, 5.8, 3.9, C, bevel=0.03)
    p.box(0.44, 0.2, 0.0, 2.04, 7.8, 0.35, C, bevel=0.05)


@piece("libmusic", "pianoWhite")
def _(p):
    w = 6.88 / 24
    for k in range(24):
        p.box(2.08, 0.56 + k * w + 0.012, 3.0, 3.16, 0.56 + (k + 1) * w - 0.012, 3.16, C, bevel=0.02)


@piece("libmusic", "pianoBlack")
def _(p):
    w = 6.88 / 24
    for k in range(23):
        if k % 7 not in (2, 6):
            y = 0.56 + (k + 1) * w
            p.box(2.08, y - 0.09, 3.16, 2.75, y + 0.09, 3.3, C, bevel=0.03)


@piece("libmusic", "pianoSheet")
def _(p):
    p.box(2.1, 2.7, 4.0, 2.14, 3.95, 5.2, C, bevel=0.0, rot=("Y", -8))
    p.box(2.1, 4.05, 4.0, 2.14, 5.3, 5.2, C, bevel=0.0, rot=("Y", -8))


@piece("libmusic", "pianoBrass")
def _(p):
    for y in (3.5, 4.0, 4.5):
        p.box(2.0, y - 0.11, 0.1, 2.55, y + 0.11, 0.2, C, bevel=0.04)
    p.box(1.98, 3.3, 5.55, 2.03, 4.7, 5.72, C, bevel=0.02)
    for y in (1.2, 6.8):
        p.tube([(2.0, y, 5.2), (2.2, y, 5.1), (2.25, y, 5.3)], 0.04, C, n=5)


@piece("libmusic", "pianostoolFrame")
def _(p):
    for x in (1.15, 2.85):
        for y in (1.0, 3.0):
            p.lathe(x, y, [(0, 0.0), (0.09, 0.0), (0.08, 0.3), (0.15, 1.2), (0.1, 1.6), (0.15, 1.85), (0, 1.85)], C, n=8)
    p.box(0.9, 0.75, 1.8, 3.1, 3.25, 2.12, C, bevel=0.06)


@piece("libmusic", "pianostoolCushion")
def _(p):
    p.puff(0.92, 0.77, 2.05, 3.08, 3.23, 2.55, C, e=0.35, nu=16, nv=6)
    for x, y in ((1.5, 1.4), (2.5, 1.4), (1.5, 2.6), (2.5, 2.6), (2.0, 2.0)):
        ball(p, x, y, 2.5, 0.06, nu=5, nv=3)


def side_drum(p, x, y, z, r, half, prof=None):
    m = Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(90), 4, "Y")
    p.lathe(0, 0, prof or [(0, -half), (r, -half), (r, half), (0, half)], C, n=22, matrix=m)


TOMS = [(2.6, 1.6, 0.85, 2.2, 2.9), (2.6, 6.3, 1.05, 0.5, 2.4), (4.6, 3.05, 0.72, 3.25, 4.1), (4.6, 4.95, 0.72, 3.25, 4.1)]
CYMS = [(5.5, 1.0, 4.8, 0.95), (5.5, 7.0, 5.3, 1.0), (1.4, 1.2, 3.4, 0.65)]


@piece("libmusic", "drumkitRug")
def _(p):
    drum(p, 4.0, 4.0, 3.3, 0.0, 0.1, e=0.04, n=32)


@piece("libmusic", "drumkitShells")
def _(p):
    side_drum(p, 4.5, 4.0, 1.6, 1.45, 0.9)
    for x, y, r, z0, z1 in TOMS:
        p.lathe(x, y, [(0, z0), (r, z0), (r, z1), (0, z1)], C, n=18)


@piece("libmusic", "drumkitHeads")
def _(p):
    side_drum(p, 4.5, 4.0, 1.6, 1.3, 0.93)
    for x, y, r, z0, z1 in TOMS:
        p.lathe(x, y, [(0, z1 - 0.02), (r * 0.93, z1 - 0.02), (r * 0.93, z1 + 0.04), (0, z1 + 0.04)], C, n=18)
    p.tube([(2.3, 1.3, 2.98), (3.2, 1.75, 2.98)], 0.035, C, n=4)
    p.tube([(2.25, 1.75, 2.98), (3.15, 1.4, 3.0)], 0.035, C, n=4)


@piece("libmusic", "drumkitMetal")
def _(p):
    for h in (-0.9, 0.9):
        side_drum(p, 4.5 + h, 4.0, 1.6, 0, 0, prof=[(1.4, -0.07), (1.52, -0.07), (1.52, 0.07), (1.4, 0.07), (1.4, -0.07)])
    for x, y, r, z0, z1 in TOMS:
        for z in (z0, z1):
            p.lathe(x, y, [(r - 0.03, z - 0.06), (r + 0.06, z - 0.06), (r + 0.06, z + 0.06), (r - 0.03, z + 0.06), (r - 0.03, z - 0.06)], C, n=18)
    p.tube([(2.6, 1.6, 2.2), (2.6, 1.6, 0.9)], 0.06, C, n=6)
    for k in range(3):
        a = 2 * pi * k / 3 + 0.5
        p.tube([(2.6, 1.6, 0.9), (2.6 + 0.8 * cos(a), 1.6 + 0.8 * sin(a), 0.1)], 0.045, C, n=5)
        p.tube([(2.6 + 1.08 * cos(a), 6.3 + 1.08 * sin(a), 1.6), (2.6 + 1.2 * cos(a), 6.3 + 1.2 * sin(a), 0.1)], 0.045, C, n=5)
    for y in (3.05, 4.95):
        p.tube([(4.6, y, 3.25), (4.55, 4.0 + (y - 4.0) * 0.4, 2.9)], 0.05, C, n=5)
    for x, y, h, r in CYMS:
        p.tube([(x, y, 0.1), (x, y, h + 0.12)], 0.05, C, n=6)
        for k in range(3):
            a = 2 * pi * k / 3 + 0.2
            p.tube([(x, y, 1.0), (x + 0.7 * cos(a), y + 0.7 * sin(a), 0.1)], 0.04, C, n=5)
    p.tube([(1.3, 4.0, 0.1), (1.3, 4.0, 1.9)], 0.07, C, n=6)
    for k in range(3):
        a = 2 * pi * k / 3
        p.tube([(1.3, 4.0, 0.9), (1.3 + 0.65 * cos(a), 4.0 + 0.65 * sin(a), 0.1)], 0.045, C, n=5)


@piece("libmusic", "drumkitCymbals")
def _(p):
    for x, y, h, r in CYMS:
        p.lathe(x, y, [(0, h + 0.1), (0.15, h + 0.08), (0.22, h), (r, h - 0.1), (r, h - 0.07), (0.22, h + 0.04), (0, h + 0.14)], C, n=20)
    x, y, h, r = CYMS[2]
    p.lathe(x, y, [(0, h - 0.2), (r, h - 0.14), (r, h - 0.11), (0, h - 0.16)], C, n=20)


@piece("libmusic", "drumkitStool")
def _(p):
    p.lathe(1.3, 4.0, [(0, 1.85), (0.65, 1.85), (0.74, 1.95), (0.74, 2.15), (0.6, 2.28), (0, 2.3)], C, n=16)


def guitar_outline(n=40):
    pts = []
    for k in range(n):
        a = 2 * pi * k / n
        dy, dz = cos(a), sin(a)
        best = 0.0
        for cy, cz, r in ((2.0, 1.7, 1.05), (2.0, 3.05, 0.8), (2.0, 2.4, 0.72)):
            oy, oz = 2.0 - cy, 2.35 - cz
            b = oy * dy + oz * dz
            disc = b * b - (oy * oy + oz * oz - r * r)
            if disc >= 0:
                best = max(best, -b + math.sqrt(disc))
        pts.append((2.0 + best * dy, 2.35 + best * dz))
    return pts


@piece("libmusic", "guitarstandFrame")
def _(p):
    p.tube([(1.2, 2.0, 0.0), (1.45, 2.0, 3.3)], 0.07, C, n=6)
    for y in (1.2, 2.8):
        p.tube([(2.9, y, 0.0), (1.75, y * 0.4 + 1.2, 0.55), (1.45, 2.0, 2.0)], 0.07, C, n=6)
        p.tube([(1.9, y * 0.5 + 1.0, 0.5), (2.35, y * 0.5 + 1.0, 0.5), (2.35, y * 0.5 + 1.0, 0.8)], 0.06, C, n=5)
    p.tube([(1.45, 1.7, 3.3), (1.45, 2.3, 3.3)], 0.06, C, n=5)
    m = Matrix.Translation((2.06, 2.0, 2.75)) @ Matrix.Rotation(math.radians(90), 4, "Y")
    p.lathe(0, 0, [(0, 0.0), (0.34, 0.0), (0.34, 0.02), (0, 0.02)], C, n=14, matrix=m)


@piece("libmusic", "guitarstandBody")
def _(p):
    wall(p, guitar_outline(), 1.62, 2.06)


@piece("libmusic", "guitarstandNeck")
def _(p):
    p.box(1.82, 1.83, 3.6, 2.02, 2.17, 6.55, C, bevel=0.05)
    p.box(1.78, 1.74, 6.5, 2.0, 2.26, 7.35, C, bevel=0.07)
    p.box(2.05, 1.6, 1.25, 2.14, 2.4, 1.45, C, bevel=0.03)
    for z in (4.2, 4.8, 5.4, 6.0):
        p.box(2.02, 1.84, z, 2.04, 2.16, z + 0.04, C, bevel=0.0)


@piece("libmusic", "guitarstandStrings")
def _(p):
    for y in (1.9, 1.95, 2.0, 2.05, 2.1):
        p.box(2.085, y - 0.008, 1.35, 2.1, y + 0.008, 6.6, C, bevel=0.0)
    for z in (6.7, 6.95, 7.2):
        for y in (1.7, 2.3):
            ball(p, 1.89, y, z, 0.06, nu=5, nv=3)


@piece("libmusic", "recordplayerLegs")
def _(p):
    for x in (1.0, 3.0):
        for y in (1.0, 3.0):
            p.tube([(x, y, 2.05), (x + (x - 2) * 0.25, y + (y - 2) * 0.25, 0.0)], 0.09, C, n=6)
    p.box(1.0, 1.0, 0.9, 3.0, 3.0, 1.0, C, bevel=0.03)


@piece("libmusic", "recordplayerCase")
def _(p):
    p.box(0.64, 0.64, 2.0, 3.36, 3.36, 3.0, C, bevel=0.14, seg=2)


@piece("libmusic", "recordplayerCloth")
def _(p):
    p.box(3.32, 0.95, 2.2, 3.42, 3.05, 2.8, C, bevel=0.04)


@piece("libmusic", "recordplayerDisc")
def _(p):
    p.lathe(1.85, 1.85, [(0, 3.0), (0.98, 3.0), (0.98, 3.1), (0, 3.1)], C, n=22)
    for r in (0.5, 0.7, 0.86):
        p.lathe(1.85, 1.85, [(r, 3.1), (r + 0.04, 3.112), (r + 0.08, 3.1), (r, 3.1)], C, n=22)


@piece("libmusic", "recordplayerLabel")
def _(p):
    p.lathe(1.85, 1.85, [(0.04, 3.1), (0.34, 3.1), (0.34, 3.125), (0.04, 3.125), (0.04, 3.1)], C, n=14)


@piece("libmusic", "recordplayerArm")
def _(p):
    p.lathe(3.0, 2.85, [(0, 3.0), (0.16, 3.0), (0.16, 3.38), (0, 3.38)], C, n=10)
    p.tube([(3.0, 2.85, 3.32), (2.75, 2.2, 3.3), (2.45, 1.95, 3.22)], 0.04, C, n=5)
    p.box(2.3, 1.82, 3.12, 2.55, 2.02, 3.26, C, bevel=0.03, rot=("Z", 35))
    p.lathe(1.85, 1.85, [(0, 3.1), (0.04, 3.1), (0.04, 3.2), (0, 3.22)], C, n=6)
    for y in (0.95, 1.3):
        p.lathe(3.0, y, [(0, 3.0), (0.1, 3.0), (0.1, 3.1), (0, 3.1)], C, n=8)


@piece("libmusic", "recordplayerLight")
def _(p):
    ball(p, 3.0, 1.7, 3.03, 0.08, nu=6, nv=4)


def sleeves(p, odd):
    for k in range(5):
        if k % 2 == odd:
            p.box(1.25 + 0.3 * k, 1.1, 1.0, 1.33 + 0.3 * k, 2.9, 2.0, C, bevel=0.01, rot=("Y", 6))


piece("libmusic", "recordplayerSleevesA")(lambda p: sleeves(p, 0))
piece("libmusic", "recordplayerSleevesB")(lambda p: sleeves(p, 1))


def stand_x(z, deg=-12, zc=5.1, x=2.12):
    return x + (z - zc) * math.tan(math.radians(deg))


@piece("libmusic", "musicstandFrame")
def _(p):
    for k in range(3):
        a = 2 * pi * k / 3 + pi
        p.tube([(2.0, 2.0, 1.2), (2.0 + 1.1 * cos(a), 2.0 + 1.1 * sin(a), 0.0)], 0.05, C, n=5)
    p.tube([(2.0, 2.0, 0.6), (2.0, 2.0, 4.7)], 0.06, C, n=6)
    p.lathe(2.0, 2.0, [(0.05, 2.6), (0.12, 2.65), (0.12, 2.85), (0.05, 2.9), (0.05, 2.6)], C, n=8)
    p.box(2.0, 0.75, 4.2, 2.08, 3.25, 6.0, C, bevel=0.03, rot=("Y", -12))
    p.box(2.2, 0.75, 4.18, 2.55, 3.25, 4.26, C, bevel=0.03)
    for y0 in (0.98, 2.16):
        for z in (4.9, 5.2, 5.5):
            x = stand_x(z, x=2.16)
            p.box(x, y0 + 0.12, z, x + 0.02, y0 + 0.74, z + 0.035, C, bevel=0.0, rot=("Y", -12))


@piece("libmusic", "musicstandSheets")
def _(p):
    for y0 in (0.98, 2.16):
        p.box(2.11, y0, 4.4, 2.14, y0 + 0.86, 5.8, C, bevel=0.0, rot=("Y", -12))


# ---- party pieces and the basics

def side(p, pts, y0, y1):
    """A flat shape drawn in (x, z), from y0 to y1 thick."""
    b = bmesh.new()
    front = [b.verts.new((x, y1, z)) for x, z in pts]
    back = [b.verts.new((x, y0, z)) for x, z in pts]
    b.faces.new(front)
    b.faces.new(back[::-1])
    for i in range(len(pts)):
        j = (i + 1) % len(pts)
        b.faces.new((front[i], front[j], back[j], back[i]))
    p._take(b, C)


def arch_pts(y0, y1, z0, zs, n=10):
    r, cy = (y1 - y0) / 2, (y0 + y1) / 2
    return [(y0, z0), (y1, z0)] + [(cy + r * cos(pi * k / n), zs + r * sin(pi * k / n)) for k in range(n + 1)]


def face_disc(p, x, y, z, prof, n=16):
    """A lathe whose axis points to the front (+x)."""
    p.lathe(0, 0, prof, C, n=n, matrix=Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(90), 4, "Y"))


ARCADE = [(0.56, 0.0), (3.44, 0.0), (3.44, 4.4), (3.84, 4.6), (3.84, 5.0), (2.9, 5.3), (2.7, 8.2), (3.3, 8.5), (3.3, 10.0), (0.56, 10.0)]


@piece("partybase", "arcadeBody")
def _(p):
    side(p, ARCADE, 0.62, 3.38)


@piece("partybase", "arcadeTrim")
def _(p):
    grown = [(x + (0.06 if x > 2 else -0.06), z + (0.06 if z > 5 else 0.0)) for x, z in ARCADE]
    side(p, grown, 0.48, 0.62)
    side(p, grown, 3.38, 3.52)


@piece("partybase", "arcadeScreen")
def _(p):
    side(p, [(2.93, 5.55), (2.98, 5.55), (2.8, 8.0), (2.75, 8.0)], 0.95, 3.05)


@piece("partybase", "arcadeMarquee")
def _(p):
    side(p, [(3.28, 8.7), (3.36, 8.7), (3.36, 9.8), (3.28, 9.8)], 0.85, 3.15)


@piece("partybase", "arcadeStick")
def _(p):
    ball(p, 3.4, 1.3, 5.65, 0.17, nu=8, nv=6)
    p.lathe(3.45, 2.2, [(0, 5.0), (0.14, 5.0), (0.14, 5.16), (0, 5.2)], C, n=10)


@piece("partybase", "arcadeButtons")
def _(p):
    for y in (2.65, 3.05):
        p.lathe(3.45, y, [(0, 5.0), (0.13, 5.0), (0.13, 5.14), (0, 5.18)], C, n=10)
    for y in (1.3, 2.7):
        p.box(3.44, y - 0.22, 2.3, 3.5, y + 0.22, 2.75, C, bevel=0.03)


@piece("partybase", "arcadeDark")
def _(p):
    p.tube([(3.4, 1.3, 5.05), (3.4, 1.3, 5.6)], 0.045, C, n=6)
    p.box(3.4, 1.0, 1.0, 3.5, 3.0, 3.2, C, bevel=0.04)
    side(p, [(2.88, 5.34), (2.96, 5.4), (2.76, 8.12), (2.7, 8.16)], 0.8, 3.2)
    p.box(0.5, 0.56, 0.0, 3.5, 3.44, 0.25, C, bevel=0.04)


BALLOONS = [("Red", 1.8, 1.75, 6.1), ("Yellow", 2.65, 1.65, 7.3), ("Blue", 1.45, 2.55, 7.7)]


@piece("partybase", "balloonsWeight")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.4, 0.0), (0.45, 0.1), (0.3, 0.42), (0.12, 0.5), (0, 0.5)], C, n=12)
    p.lathe(2.0, 2.0, [(0.06, 0.5), (0.12, 0.56), (0.06, 0.62), (0.06, 0.5)], C, n=8)


@piece("partybase", "balloonsStrings")
def _(p):
    for _, x, y, z in BALLOONS:
        p.tube([(2.0, 2.0, 0.55), ((2.0 + x) / 2 + 0.1, (2.0 + y) / 2, z * 0.5), (x, y, z - 1.0)], 0.018, C, n=4)


def balloon(p, x, y, z):
    ball(p, x, y, z, 0.82, squash=1.18, nu=16, nv=12)
    p.lathe(x, y, [(0, z - 1.08), (0.1, z - 1.08), (0.03, z - 0.93), (0, z - 0.93)], C, n=6)


for _n, _x, _y, _z in BALLOONS:
    piece("partybase", "balloons" + _n)(lambda p, _x=_x, _y=_y, _z=_z: balloon(p, _x, _y, _z))


@piece("partybase", "barBody")
def _(p):
    p.box(0.8, 0.08, 0.0, 3.2, 7.92, 3.82, C, bevel=0.08)


@piece("partybase", "barSlats")
def _(p):
    for k in range(6):
        y = 0.42 + 1.22 * k
        p.box(3.16, y, 0.75, 3.3, y + 1.0, 3.5, C, bevel=0.05)
    p.box(0.72, 0.02, 0.0, 3.28, 7.98, 0.3, C, bevel=0.04)


@piece("partybase", "barNeon")
def _(p):
    p.tube([(3.34, 0.35, 0.52), (3.34, 7.65, 0.52)], 0.09, C, n=6)
    p.tube([(3.34, 0.35, 3.66), (3.34, 7.65, 3.66)], 0.05, C, n=6)


@piece("partybase", "barTop")
def _(p):
    planks(p, 0.48, 0.0, 3.6, 8.0, 3.82, 4.2, 3)


@piece("partybase", "barRail")
def _(p):
    p.tube([(3.7, 0.4, 1.0), (3.7, 7.6, 1.0)], 0.07, C, n=6)
    for y in (0.9, 4.0, 7.1):
        p.tube([(3.3, y, 1.0), (3.7, y, 1.0)], 0.05, C, n=5)


@piece("partybase", "beanbagBody")
def _(p):
    p.puff(0.45, 0.45, 0.0, 3.55, 3.55, 1.6, C, e=0.75, nu=20, nv=10)
    ball(p, 2.3, 2.0, 1.52, 0.09, nu=6, nv=4)


@piece("partybase", "beanbagBack")
def _(p):
    p.puff(0.4, 0.62, 0.7, 2.1, 3.38, 3.1, C, e=0.8, rot=("Y", -10), nu=18, nv=10)


@piece("partybase", "dancefloorFrame")
def _(p):
    p.box(0.0, 0.0, 0.0, 8.0, 8.0, 0.15, C, bevel=0.04)
    p.box(3.88, 0.1, 0.15, 4.12, 7.9, 0.24, C, bevel=0.02)
    p.box(0.1, 3.88, 0.15, 7.9, 4.12, 0.24, C, bevel=0.02)


for _n, _x, _y in (("A", 0.2, 0.2), ("B", 4.12, 0.2), ("C", 0.2, 4.12), ("D", 4.12, 4.12)):
    piece("partybase", "dancefloor" + _n)(lambda p, _x=_x, _y=_y: p.box(_x, _y, 0.14, _x + 3.68, _y + 3.68, 0.3, C, bevel=0.06))


@piece("partybase", "dicePedestal")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (1.0, 0.0), (1.05, 0.15), (0.8, 0.35), (0.6, 0.9), (0.62, 1.5), (0.9, 1.8), (0.95, 2.0), (0, 2.0)], C, n=18)


@piece("partybase", "diceCube")
def _(p):
    p.box(1.4, 1.4, 2.0, 2.6, 2.6, 3.2, C, bevel=0.17, seg=3)


@piece("partybase", "diceDots")
def _(p):
    for dy, dz in ((-0.28, 0.28), (0, 0), (0.28, -0.28)):
        face_disc(p, 2.6, 2.0 + dy, 2.6 + dz, [(0, 0.0), (0.09, 0.0), (0.09, 0.015), (0, 0.015)], n=8)
    for dx, dz in ((-0.28, 0.28), (0.28, -0.28), (-0.28, -0.28), (0.28, 0.28)):
        p.box(2.0 + dx - 0.08, 1.385, 2.6 + dz - 0.08, 2.0 + dx + 0.08, 1.4, 2.6 + dz + 0.08, C, bevel=0.0)
        p.box(2.0 + dx - 0.08, 2.6, 2.6 + dz - 0.08, 2.0 + dx + 0.08, 2.615, 2.6 + dz + 0.08, C, bevel=0.0)


PIPS = {1: [(2, 2)], 2: [(1, 1), (3, 3)], 3: [(1, 1), (2, 2), (3, 3)], 4: [(1, 1), (1, 3), (3, 1), (3, 3)],
        5: [(1, 1), (1, 3), (2, 2), (3, 1), (3, 3)], 6: [(1, 1), (1, 2), (1, 3), (3, 1), (3, 2), (3, 3)]}


def pips(p, n):
    for i, j in PIPS[n]:
        p.lathe(1.4 + i * 0.3, 1.4 + j * 0.3, [(0, 3.2), (0.1 if n > 1 else 0.15, 3.2), (0.1 if n > 1 else 0.15, 3.225), (0, 3.225)], C, n=10)


for _k in range(1, 7):
    piece("partybase", "dicePips%d" % _k)(lambda p, _k=_k: pips(p, _k))


@piece("partybase", "djdeckBody")
def _(p):
    p.box(0.8, 0.16, 0.0, 3.26, 7.84, 3.42, C, bevel=0.08)


@piece("partybase", "djdeckEq")
def _(p):
    for k, h in enumerate((1.2, 1.9, 2.4, 1.6, 2.2, 1.3, 2.0, 2.5, 1.5, 1.0, 1.8)):
        y = 0.55 + 0.64 * k
        p.box(3.24, y, 0.5, 3.36, y + 0.46, 0.5 + h, C, bevel=0.04)


@piece("partybase", "djdeckTop")
def _(p):
    p.box(0.56, 0.0, 3.4, 3.52, 8.0, 3.8, C, bevel=0.08)
    for y in (1.5, 6.5):
        p.tube([(2.95, y + 0.75, 3.8), (2.95, y + 0.75, 3.98)], 0.07, C, n=6)
        p.tube([(2.95, y + 0.75, 3.98), (2.35, y + 0.3, 3.95)], 0.03, C, n=5)


@piece("partybase", "djdeckPlatters")
def _(p):
    for y in (1.5, 6.5):
        p.lathe(2.0, y, [(0, 3.8), (0.98, 3.8), (0.98, 3.95), (0, 3.95)], C, n=22)
        for r in (0.5, 0.75):
            p.lathe(2.0, y, [(r, 3.95), (r + 0.04, 3.962), (r + 0.08, 3.95), (r, 3.95)], C, n=22)


@piece("partybase", "djdeckCyan")
def _(p):
    p.lathe(2.0, 1.5, [(0, 3.95), (0.26, 3.95), (0.26, 4.02), (0, 4.04)], C, n=12)
    for k in range(3):
        p.box(1.6 + 0.3 * k, 3.3, 4.08, 1.78 + 0.3 * k, 3.42, 4.12, C, bevel=0.0)


@piece("partybase", "djdeckPink")
def _(p):
    p.lathe(2.0, 6.5, [(0, 3.95), (0.26, 3.95), (0.26, 4.02), (0, 4.04)], C, n=12)
    for k in range(3):
        p.box(1.6 + 0.3 * k, 4.58, 4.08, 1.78 + 0.3 * k, 4.7, 4.12, C, bevel=0.0)


@piece("partybase", "djdeckMixer")
def _(p):
    p.box(1.4, 3.15, 3.8, 2.85, 4.85, 4.08, C, bevel=0.05)
    for x in (1.7, 2.1, 2.5):
        p.lathe(x, 3.65, [(0, 4.08), (0.09, 4.08), (0.07, 4.25), (0, 4.25)], C, n=8)
        p.box(x - 0.05, 4.0, 4.08, x + 0.05, 4.4, 4.16, C, bevel=0.02)
    p.tube([(3.1, 3.6, 4.0), (3.15, 3.7, 4.45), (3.15, 4.0, 4.6), (3.15, 4.3, 4.45), (3.1, 4.4, 4.0)], 0.05, C, n=6)
    for y in (3.58, 4.42):
        ball(p, 3.1, y, 3.98, 0.2, squash=0.9, nu=8, nv=6)


@piece("partybase", "fountainStone")
def _(p):
    p.lathe(4.0, 4.0, [(0, 0.0), (3.6, 0.0), (3.72, 0.18), (3.6, 0.9), (3.78, 1.0), (3.78, 1.18), (3.3, 1.18), (3.2, 0.5), (0, 0.5)], C, n=32)
    p.lathe(4.0, 4.0, [(0, 0.5), (0.85, 0.5), (0.6, 0.9), (0.4, 1.6), (0.52, 2.5), (0.4, 2.95), (1.2, 3.25), (1.85, 3.7), (1.88, 3.88), (1.55, 3.88), (1.3, 3.55), (0, 3.45)], C, n=24)
    p.lathe(4.0, 4.0, [(0, 3.45), (0.36, 3.45), (0.26, 4.5), (0.42, 5.1), (0.3, 5.3), (0, 5.3)], C, n=14)


@piece("partybase", "fountainWater")
def _(p):
    p.lathe(4.0, 4.0, [(0.5, 1.0), (3.26, 1.0), (3.26, 1.06), (0.5, 1.06), (0.5, 1.0)], C, n=32)
    p.lathe(4.0, 4.0, [(0.3, 3.74), (1.52, 3.74), (1.52, 3.8), (0.3, 3.8), (0.3, 3.74)], C, n=24)
    for k in range(8):
        a = pi * k / 4
        p.tube([(4.0 + 1.5 * cos(a), 4.0 + 1.5 * sin(a), 3.8), (4.0 + 2.0 * cos(a), 4.0 + 2.0 * sin(a), 3.5), (4.0 + 2.35 * cos(a), 4.0 + 2.35 * sin(a), 2.4), (4.0 + 2.45 * cos(a), 4.0 + 2.45 * sin(a), 1.05)], 0.06, C, n=5)


@piece("partybase", "fountainGold")
def _(p):
    ball(p, 4.0, 4.0, 5.75, 0.46, nu=12, nv=8)
    p.lathe(4.0, 4.0, [(0.28, 5.25), (0.4, 5.3), (0.28, 5.38), (0.28, 5.25)], C, n=12)
    p.lathe(4.0, 4.0, [(3.7, 1.02), (3.84, 1.1), (3.7, 1.2), (3.7, 1.02)], C, n=32)


@piece("partybase", "gametableBase")
def _(p):
    p.lathe(4.0, 4.0, [(0, 0.0), (1.3, 0.0), (1.3, 0.22), (0.55, 0.45), (0.42, 1.2), (0.5, 2.1), (0.9, 2.4), (0, 2.4)], C, n=18)


@piece("partybase", "gametableTop")
def _(p):
    p.box(0.8, 0.8, 2.4, 7.2, 7.2, 3.0, C, bevel=0.14, seg=2)


@piece("partybase", "gametableBoard")
def _(p):
    p.box(1.28, 1.28, 3.0, 6.72, 6.72, 3.12, C, bevel=0.03)


@piece("partybase", "gametableLines")
def _(p):
    for q in (3.12, 4.88):
        p.box(q - 0.07, 1.4, 3.12, q + 0.07, 6.6, 3.17, C, bevel=0.02)
        p.box(1.4, q - 0.07, 3.12, 6.6, q + 0.07, 3.17, C, bevel=0.02)


@piece("partybase", "gametableCross")
def _(p):
    for deg in (45, -45):
        p.box(1.56, 2.06, 3.12, 2.92, 2.42, 3.5, C, bevel=0.1, rot=("Z", deg))


@piece("partybase", "gametableRing")
def _(p):
    ring(p, 2.24, 2.24, 3.32, 0.45, 0.19, n=16, m=8)


@piece("partybase", "giftboxBox")
def _(p):
    p.box(0.72, 0.72, 0.0, 3.28, 3.28, 1.85, C, bevel=0.08)


@piece("partybase", "giftboxLid")
def _(p):
    p.box(0.56, 0.56, 1.8, 3.44, 3.44, 2.4, C, bevel=0.1)


@piece("partybase", "giftboxRibbon")
def _(p):
    p.box(1.72, 0.52, 0.0, 2.28, 3.48, 2.45, C, bevel=0.04)
    p.box(0.52, 1.72, 0.0, 3.48, 2.28, 2.45, C, bevel=0.04)
    ribbon_bow(p, 2.0, 2.0, 2.44, r=0.62)


@piece("partybase", "giftboxGlow")
def _(p):
    for a in (0.4, 2.0, 3.6, 5.2):
        ball(p, 2.0 + 0.95 * cos(a), 2.0 + 0.95 * sin(a), 2.46, 0.1, nu=6, nv=4)


@piece("partybase", "glowtubeBase")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.8, 0.0), (0.82, 0.14), (0.5, 0.36), (0.42, 0.5), (0, 0.5)], C, n=16)
    p.lathe(2.0, 2.0, [(0, 7.95), (0.42, 7.95), (0.46, 8.1), (0.36, 8.36), (0, 8.4)], C, n=16)


@piece("partybase", "glowtubeTube")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.5), (0.33, 0.5), (0.33, 7.95), (0, 7.95)], C, n=16)
    for z in (2.4, 4.2, 6.0):
        p.lathe(2.0, 2.0, [(0.32, z - 0.06), (0.37, z), (0.32, z + 0.06), (0.32, z - 0.06)], C, n=16)


@piece("partybase", "hotelsignFrame")
def _(p):
    p.box(1.2, 0.8, 0.0, 2.8, 7.2, 0.4, C, bevel=0.08)
    p.box(1.6, 0.4, 3.2, 2.4, 7.6, 7.2, C, bevel=0.1)


@piece("partybase", "hotelsignPosts")
def _(p):
    for y in (1.45, 6.55):
        p.tube([(2.0, y, 0.35), (2.0, y, 3.3)], 0.14, C, n=8)
    for y in (0.75, 7.25):
        for z in (3.55, 6.85):
            ball(p, 2.42, y, z, 0.07, nu=6, nv=4)


@piece("partybase", "hotelsignLetters")
def _(p):
    lo, mid, hi, X = 4.3, 5.25, 6.2, 2.48
    a = 0.9
    for seg in ([(a, lo), (a, hi)], [(a + 0.85, lo), (a + 0.85, hi)], [(a, mid), (a + 0.85, mid)]):
        p.tube(sign_pts(seg, x=X), 0.1, C, n=6)
    a = 3.5
    p.tube(sign_pts([(a, hi), (a + 0.9, hi)], x=X), 0.1, C, n=6)
    p.tube(sign_pts([(a + 0.45, hi), (a + 0.45, lo)], x=X), 0.1, C, n=6)
    a = 4.8
    p.tube(sign_pts([(a + 0.8, hi), (a, hi), (a, lo), (a + 0.8, lo)], x=X), 0.1, C, n=6)
    p.tube(sign_pts([(a, mid), (a + 0.6, mid)], x=X), 0.1, C, n=6)
    a = 6.1
    p.tube(sign_pts([(a, hi), (a, lo), (a + 0.8, lo)], x=X), 0.1, C, n=6)


@piece("partybase", "hotelsignO")
def _(p):
    o = roundrect(2.2, 4.3, 3.1, 6.2, 0.4)
    p.tube(sign_pts(o + o[:1], x=2.48), 0.1, C, n=6)


@piece("partybase", "hotelsignBorder")
def _(p):
    loop = roundrect(0.6, 3.42, 7.4, 6.98, 0.3)
    p.tube(sign_pts(loop + loop[:1], x=2.42), 0.06, C, n=6)


JUKE = arch_pts(0.6, 3.4, 0.0, 5.8)


@piece("partybase", "jukeboxBody")
def _(p):
    wall(p, JUKE, 0.6, 3.26)
    p.box(0.52, 0.5, 0.0, 3.34, 3.5, 0.3, C, bevel=0.05)


@piece("partybase", "jukeboxGold")
def _(p):
    pts = [(3.28, y, z) for y, z in arch_pts(0.72, 3.28, 0.3, 5.8)[1:]]
    p.tube([(3.28, 0.72, 0.3)] + pts[::-1], 0.11, C, n=6)
    for z in (1.0, 1.45, 1.9):
        p.tube([(3.3, 1.0, z), (3.3, 3.0, z)], 0.06, C, n=5)
    p.box(3.24, 0.9, 2.55, 3.36, 3.1, 2.8, C, bevel=0.04)
    for y in (1.3, 1.65, 2.0, 2.35, 2.7):
        p.lathe(3.34, y, [(0, 2.8), (0.09, 2.8), (0.09, 2.9), (0, 2.92)], C, n=8)


@piece("partybase", "jukeboxGlow")
def _(p):
    wall(p, arch_pts(1.2, 2.8, 3.2, 5.6), 3.26, 3.32)


@piece("partybase", "jukeboxStrip")
def _(p):
    pts = [(3.3, y, z) for y, z in arch_pts(0.98, 3.02, 3.0, 5.75)[1:]]
    p.tube([(3.3, 0.98, 3.0)] + pts[::-1], 0.07, C, n=6)


@piece("partybase", "jukeboxGrille")
def _(p):
    p.box(3.24, 0.9, 0.6, 3.3, 3.1, 2.3, C, bevel=0.03)
    face_disc(p, 3.33, 2.0, 4.6, [(0, 0.0), (0.55, 0.0), (0.55, 0.02), (0, 0.02)], n=18)


@piece("partybase", "luggageDeck")
def _(p):
    p.box(0.48, 0.56, 0.42, 3.52, 3.44, 0.82, C, bevel=0.08)


@piece("partybase", "luggageWheels")
def _(p):
    for x in (0.9, 3.1):
        for y in (0.75, 3.25):
            wheel(p, x, y, 0.3, 0.3, axis="Y")


@piece("partybase", "luggageBrass")
def _(p):
    for x, y in ((0.62, 0.7), (0.62, 3.3), (3.38, 0.7), (3.38, 3.3)):
        p.tube([(x, y, 0.8), (x, y, 6.4), (x + (2 - x) * 0.25, y + (2 - y) * 0.25, 7.5), (x + (2 - x) * 0.7, y + (2 - y) * 0.7, 8.1), (2.0, 2.0, 8.2)], 0.075, C, n=6)
    ball(p, 2.0, 2.0, 8.38, 0.2, nu=8, nv=6)
    p.tube([(0.62, 0.7, 6.4), (0.62, 3.3, 6.4), (3.38, 3.3, 6.4), (3.38, 0.7, 6.4), (0.62, 0.7, 6.4)], 0.05, C, n=5)
    p.tube([(1.0, 0.7, 6.25), (3.0, 0.7, 6.25)], 0.03, C, n=4)


@piece("partybase", "luggageBrown")
def _(p):
    p.box(0.85, 0.85, 0.82, 3.15, 2.25, 2.8, C, bevel=0.14, seg=2)


@piece("partybase", "luggageTeal")
def _(p):
    p.box(1.05, 2.4, 0.82, 3.0, 3.2, 2.4, C, bevel=0.12, seg=2)


@piece("partybase", "luggagePurple")
def _(p):
    p.puff(1.1, 0.95, 2.8, 2.9, 2.1, 4.1, C, e=0.5, nu=14, nv=8)


@piece("partybase", "luggageStraps")
def _(p):
    for x in (1.4, 2.6):
        p.box(x - 0.1, 0.82, 0.82, x + 0.1, 2.28, 2.83, C, bevel=0.02)
    p.tube([(1.6, 1.55, 2.8), (1.6, 1.55, 3.0), (2.4, 1.55, 3.0), (2.4, 1.55, 2.8)], 0.04, C, n=5)
    p.tube([(1.7, 1.5, 4.05), (1.75, 1.5, 4.4), (2.25, 1.5, 4.4), (2.3, 1.5, 4.05)], 0.05, C, n=5)
    p.tube([(1.7, 3.22, 1.5), (1.7, 3.35, 1.7), (2.3, 3.35, 1.7), (2.3, 3.22, 1.5)], 0.04, C, n=5)
    p.box(1.1, 0.93, 3.35, 2.9, 2.12, 3.5, C, bevel=0.02)


@piece("partybase", "punchBowl")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.5, 0.0), (0.45, 0.1), (0.16, 0.25), (0.16, 0.5), (0.7, 0.75), (1.15, 1.4), (1.2, 1.75), (1.1, 1.75), (1.05, 1.42), (0.6, 0.85), (0, 0.7)], C, n=22)


@piece("partybase", "punchDrink")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.85), (0.6, 0.85), (1.03, 1.42), (1.05, 1.52), (0, 1.52)], C, n=22)


@piece("partybase", "punchFruit")
def _(p):
    for a, r in ((0.4, 0.55), (2.3, 0.6), (4.2, 0.45)):
        p.lathe(2.0 + r * cos(a), 2.0 + r * sin(a), [(0, 1.52), (0.24, 1.52), (0.24, 1.56), (0, 1.56)], C, n=10)
    ball(p, 2.0, 2.0, 1.55, 0.12, nu=6, nv=4)


@piece("partybase", "punchCups")
def _(p):
    for x, y in ((3.1, 2.7), (2.9, 1.0), (3.4, 1.85)):
        p.lathe(x, y, [(0, 0.0), (0.2, 0.0), (0.27, 0.72), (0.22, 0.72), (0.16, 0.1), (0, 0.1)], C, n=10)


@piece("partybase", "punchLadle")
def _(p):
    p.tube([(2.3, 2.4, 1.5), (1.5, 3.1, 2.3), (1.35, 3.25, 2.5)], 0.04, C, n=5)
    ball(p, 2.35, 2.35, 1.5, 0.17, nu=8, nv=5)


@piece("partybase", "sidetableBase")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.85, 0.0), (0.88, 0.12), (0.5, 0.3), (0.2, 0.42), (0.13, 0.9), (0.24, 1.3), (0.13, 1.7), (0.2, 2.0), (0.6, 2.12), (0, 2.12)], C, n=16)


@piece("partybase", "sidetableTop")
def _(p):
    p.lathe(2.0, 2.0, [(0, 2.1), (1.15, 2.1), (1.25, 2.2), (1.25, 2.32), (1.18, 2.4), (0, 2.4)], C, n=24)


@piece("partybase", "speakerBox")
def _(p):
    p.box(0.56, 0.56, 0.0, 3.36, 3.44, 5.2, C, bevel=0.14, seg=2)


@piece("partybase", "speakerCones")
def _(p):
    face_disc(p, 3.36, 2.0, 1.65, [(0.3, 0.0), (0.95, 0.16), (1.05, 0.16), (1.05, 0.0), (0.3, 0.0)], n=20)
    face_disc(p, 3.36, 2.0, 3.85, [(0.15, 0.0), (0.55, 0.12), (0.65, 0.12), (0.65, 0.0), (0.15, 0.0)], n=16)
    p.box(3.34, 1.5, 4.72, 3.42, 2.5, 4.9, C, bevel=0.03)


@piece("partybase", "speakerCaps")
def _(p):
    face_disc(p, 3.36, 2.0, 1.65, [(0, 0.0), (0.3, 0.0), (0.22, 0.14), (0, 0.18)], n=12)
    face_disc(p, 3.36, 2.0, 3.85, [(0, 0.0), (0.15, 0.0), (0.1, 0.1), (0, 0.12)], n=10)
    for y in (0.85, 3.15):
        for z in (0.3, 4.9):
            ball(p, 3.36, y, z, 0.06, nu=5, nv=3)


@piece("partybase", "stoolMetal")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (0.8, 0.0), (0.82, 0.1), (0.3, 0.3), (0.12, 0.45), (0.12, 2.3), (0.5, 2.42), (0, 2.42)], C, n=16)
    ring(p, 2.0, 2.0, 1.0, 0.62, 0.05, n=16, m=6)
    for k in range(3):
        a = 2 * pi * k / 3
        p.tube([(2.0 + 0.1 * cos(a), 2.0 + 0.1 * sin(a), 1.0), (2.0 + 0.62 * cos(a), 2.0 + 0.62 * sin(a), 1.0)], 0.035, C, n=4)


@piece("partybase", "stoolSeat")
def _(p):
    p.lathe(2.0, 2.0, [(0, 2.4), (0.9, 2.4), (0.98, 2.55), (0.96, 2.85), (0.8, 3.0), (0, 3.04)], C, n=20)


@piece("partybase", "teleporterFrame")
def _(p):
    p.box(0.24, 0.24, 0.0, 3.76, 3.76, 0.3, C, bevel=0.08)
    p.box(0.24, 0.24, 8.4, 3.76, 3.76, 9.0, C, bevel=0.12)
    for x in (0.5, 3.5):
        for y in (0.5, 3.5):
            p.tube([(x, y, 0.25), (x, y, 8.45)], 0.19, C, n=8)
            for z in (1.2, 7.5):
                p.lathe(x, y, [(0.18, z - 0.1), (0.27, z), (0.18, z + 0.1), (0.18, z - 0.1)], C, n=8)


@piece("partybase", "teleporterPad")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.3), (1.3, 0.3), (1.3, 0.4), (0, 0.4)], C, n=24)
    p.lathe(2.0, 2.0, [(0, 8.4), (1.3, 8.4), (1.2, 8.1), (0, 8.1)], C, n=24)
    for x in (0.5, 3.5):
        for y in (0.5, 3.5):
            p.lathe(x, y, [(0.2, 4.2), (0.25, 4.3), (0.2, 4.4), (0.2, 4.2)], C, n=8)


@piece("partybase", "teleporterBeam")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.4), (1.2, 0.4), (1.2, 8.1), (0, 8.1)], C, n=20)


@piece("partybase", "throneGold")
def _(p):
    p.box(0.4, 0.4, 0.0, 3.6, 3.6, 0.6, C, bevel=0.1)
    p.box(0.52, 0.56, 0.6, 1.15, 3.44, 8.8, C, bevel=0.12)
    for y, top in ((0.82, 10.4), (2.0, 11.2), (3.18, 10.4)):
        p.lathe(0.84, y, [(0, 8.7), (0.28, 8.7), (0.3, 9.0), (0.12, top - 0.5), (0.18, top - 0.3), (0, top)], C, n=8)
    for y0, y1 in ((0.4, 0.82), (3.18, 3.6)):
        p.box(1.1, y0, 0.6, 3.25, y1, 4.4, C, bevel=0.12)
        ball(p, 3.1, (y0 + y1) / 2, 4.4, 0.24, nu=8, nv=6)
    for x in (0.75, 3.25):
        for y in (0.75, 3.25):
            ball(p, x, y, 0.1, 0.3, squash=0.6, nu=8, nv=5)


@piece("partybase", "throneSeat")
def _(p):
    p.box(0.64, 0.8, 0.6, 3.36, 3.2, 2.25, C, bevel=0.1)
    p.puff(1.1, 0.95, 3.1, 1.42, 3.05, 8.2, C, e=0.5, nu=12, nv=10)


@piece("partybase", "throneCushion")
def _(p):
    p.puff(1.1, 0.84, 2.15, 3.4, 3.16, 2.95, C, e=0.4, nu=16, nv=8)


@piece("partybase", "throneOrbs")
def _(p):
    for y in (0.61, 3.39):
        ball(p, 3.1, y, 4.75, 0.3, nu=10, nv=8)


@piece("partybase", "throneGem")
def _(p):
    p.lathe(0.84, 2.0, [(0, 11.15), (0.3, 11.5), (0, 11.95)], C, n=6)
    for z in (4.2, 5.6, 7.0):
        ball(p, 1.44, 2.0, z, 0.09, nu=6, nv=4)


@piece("partybase", "trophyBase")
def _(p):
    p.box(0.96, 0.96, 0.0, 3.04, 3.04, 0.8, C, bevel=0.12)


@piece("partybase", "trophyPlinth")
def _(p):
    p.box(1.2, 1.2, 0.8, 2.8, 2.8, 1.2, C, bevel=0.06)


@piece("partybase", "trophyCup")
def _(p):
    p.lathe(2.0, 2.0, [(0, 1.2), (0.55, 1.2), (0.5, 1.32), (0.2, 1.5), (0.14, 2.3), (0.24, 2.5), (0.3, 2.7), (0.75, 3.0), (0.98, 3.8), (1.0, 5.2), (1.06, 5.3), (0.92, 5.3), (0.88, 3.9), (0.6, 3.2), (0, 3.1)], C, n=20)
    for s in (-1, 1):
        p.tube([(2.0, 2.0 + s * 0.98, 4.9), (2.0, 2.0 + s * 1.5, 4.8), (2.0, 2.0 + s * 1.55, 4.2), (2.0, 2.0 + s * 1.2, 3.6), (2.0, 2.0 + s * 0.85, 3.4)], 0.08, C, n=6)
    p.box(2.78, 1.5, 0.25, 2.84, 2.5, 0.6, C, bevel=0.01)
    wallpts = []
    for k in range(10):
        a = pi / 2 + pi * k / 5
        r = 0.3 if k % 2 == 0 else 0.13
        wallpts.append((2.0 + r * cos(a), 4.4 + r * sin(a)))
    wall(p, wallpts, 2.97, 3.03)


@piece("partybase", "trophyGem")
def _(p):
    p.lathe(2.0, 2.0, [(0, 5.2), (0.42, 5.75), (0.3, 5.95), (0, 5.95)], C, n=6)


@piece("partybase", "tvStand")
def _(p):
    p.box(0.8, 0.8, 0.3, 3.0, 7.2, 1.6, C, bevel=0.08)
    for x in (1.0, 2.8):
        for y in (1.0, 7.0):
            p.tube([(x, y, 0.35), (x + (x - 1.9) * 0.15, y + (y - 4) * 0.04, 0.0)], 0.09, C, n=6)
    for y0 in (1.0, 4.1):
        p.box(2.96, y0, 0.5, 3.06, y0 + 2.9, 1.4, C, bevel=0.04)


@piece("partybase", "tvPanel")
def _(p):
    p.box(1.52, 0.48, 2.0, 2.0, 7.52, 6.0, C, bevel=0.1)
    p.box(1.55, 3.4, 1.6, 1.95, 4.6, 2.05, C, bevel=0.04)
    p.box(1.3, 2.9, 1.6, 2.3, 5.1, 1.68, C, bevel=0.03)


@piece("partybase", "tvScreen")
def _(p):
    p.box(1.98, 0.72, 2.28, 2.06, 7.28, 5.72, C, bevel=0.02)


@piece("partybase", "tvKnobs")
def _(p):
    for y in (2.3, 5.4):
        p.tube([(3.08, y, 0.8), (3.16, y, 0.8), (3.16, y + 0.3, 0.8), (3.08, y + 0.3, 0.8)], 0.035, C, n=5)
    ball(p, 2.02, 7.38, 2.14, 0.045, nu=5, nv=3)


@piece("partybase", "vendingBody")
def _(p):
    p.box(0.48, 0.4, 0.0, 3.44, 3.6, 9.2, C, bevel=0.14, seg=2)


@piece("partybase", "vendingDark")
def _(p):
    p.box(3.4, 0.75, 3.15, 3.48, 2.75, 8.05, C, bevel=0.02)
    p.box(3.4, 0.9, 0.7, 3.52, 2.6, 2.1, C, bevel=0.04)
    for z in (4.3, 5.5, 6.7):
        p.box(3.44, 0.8, z, 3.74, 2.7, z + 0.08, C, bevel=0.01)
    p.box(0.44, 0.36, 0.0, 3.48, 3.64, 0.25, C, bevel=0.04)


def cans(p, odd):
    for row, z in enumerate((3.3, 4.38, 5.58, 6.78)):
        for k in range(5):
            if (k + row) % 2 == odd:
                p.lathe(3.6, 1.0 + 0.38 * k, [(0, z), (0.13, z), (0.15, z + 0.06), (0.15, z + 0.64), (0.1, z + 0.72), (0, z + 0.72)], C, n=8)


piece("partybase", "vendingCansA")(lambda p: cans(p, 0))
piece("partybase", "vendingCansB")(lambda p: cans(p, 1))


@piece("partybase", "vendingGlass")
def _(p):
    p.box(3.76, 0.75, 3.15, 3.8, 2.75, 8.05, C, bevel=0.0)


@piece("partybase", "vendingLight")
def _(p):
    p.box(3.42, 0.7, 8.3, 3.52, 3.3, 8.95, C, bevel=0.05)


@piece("partybase", "vendingPanel")
def _(p):
    p.box(3.42, 2.95, 4.2, 3.52, 3.4, 7.2, C, bevel=0.03)
    for z in (4.6, 5.2, 5.8, 6.4):
        face_disc(p, 3.52, 3.17, z, [(0, 0.0), (0.11, 0.0), (0.09, 0.06), (0, 0.07)], n=8)
    p.box(3.5, 3.1, 6.8, 3.56, 3.24, 7.05, C, bevel=0.01)
    for y in (0.75, 2.75):
        p.tube([(3.78, y, 3.15), (3.78, y, 8.05)], 0.04, C, n=4)
    for z in (3.15, 8.05):
        p.tube([(3.78, 0.75, z), (3.78, 2.75, z)], 0.04, C, n=4)


@piece("partybase", "welcomematBorder")
def _(p):
    plate(p, roundrect(0.32, 0.64, 3.68, 3.36, 0.22, n=3), 0.0, 0.1)
    for k in range(9):
        y = 0.75 + 0.31 * k
        p.box(0.18, y, 0.0, 0.34, y + 0.1, 0.06, C, bevel=0.0)
        p.box(3.66, y, 0.0, 3.82, y + 0.1, 0.06, C, bevel=0.0)


@piece("partybase", "welcomematField")
def _(p):
    plate(p, roundrect(0.56, 0.88, 3.44, 3.12, 0.16, n=3), 0.1, 0.16)


@piece("partybase", "welcomematEmblem")
def _(p):
    plate(p, [(2.0, 1.35), (2.75, 2.0), (2.0, 2.65), (1.25, 2.0)], 0.16, 0.185)
    for x, y in ((0.85, 1.15), (3.15, 1.15), (0.85, 2.85), (3.15, 2.85)):
        plate(p, [(x, y - 0.12), (x + 0.12, y), (x, y + 0.12), (x - 0.12, y)], 0.16, 0.185)


# ---- the hotel's own fixtures in the lobby

@piece("hotelfix", "hdeskBody")
def _(p):
    p.box(1.0, 0.0, 0.0, 3.2, 16.0, 3.85, C, bevel=0.08)
    p.box(0.8, 0.0, 0.0, 3.4, 16.0, 0.4, C, bevel=0.06)


@piece("hotelfix", "hdeskPanels")
def _(p):
    for i in range(4):
        y = 4.0 * i
        p.box(3.18, y + 0.5, 0.9, 3.32, y + 3.5, 3.2, C, bevel=0.07)
        p.box(3.3, y + 0.85, 1.25, 3.38, y + 3.15, 2.85, C, bevel=0.05)


@piece("hotelfix", "hdeskTop")
def _(p):
    p.box(0.4, -0.05, 3.8, 3.8, 16.05, 4.2, C, bevel=0.1, seg=2)


@piece("hotelfix", "hdeskBrass")
def _(p):
    p.tube([(3.42, 0.3, 0.55), (3.42, 15.7, 0.55)], 0.07, C, n=6)
    p.tube([(3.36, 0.3, 3.55), (3.36, 15.7, 3.55)], 0.06, C, n=6)
    for i in range(4):
        ball(p, 3.4, 4.0 * i + 2.0, 2.05, 0.12, nu=8, nv=6)
    # the bell
    p.lathe(2.6, 8.0, [(0, 4.2), (0.42, 4.2), (0.42, 4.27), (0.34, 4.3), (0.3, 4.5), (0.16, 4.66), (0, 4.7)], C, n=16)
    p.lathe(2.6, 8.0, [(0, 4.7), (0.05, 4.7), (0.06, 4.8), (0, 4.82)], C, n=8)
    # the lamp's foot and neck
    p.lathe(2.0, 2.4, [(0, 4.2), (0.42, 4.2), (0.4, 4.3), (0.1, 4.4), (0.07, 5.3), (0, 5.3)], C, n=12)
    p.tube([(2.0, 2.4, 5.3), (2.15, 2.4, 5.55), (2.35, 2.4, 5.6)], 0.05, C, n=6)


@piece("hotelfix", "hdeskShade")
def _(p):
    p.box(2.0, 1.55, 5.45, 2.75, 3.25, 5.8, C, bevel=0.16, seg=3)


@piece("hotelfix", "hdeskBook")
def _(p):
    p.box(1.7, 10.9, 4.2, 3.0, 13.1, 4.32, C, bevel=0.03)
    p.tube([(1.7, 12.0, 4.26), (3.0, 12.0, 4.26)], 0.07, C, n=6)


@piece("hotelfix", "hdeskPages")
def _(p):
    p.box(1.78, 10.98, 4.3, 2.92, 11.94, 4.38, C, bevel=0.02)
    p.box(1.78, 12.06, 4.3, 2.92, 13.02, 4.38, C, bevel=0.02)
    p.tube([(2.2, 13.4, 4.24), (3.1, 13.6, 4.24)], 0.035, C, n=5)


@piece("hotelfix", "hboardFrame")
def _(p):
    for y in (0.75, 7.25):
        p.box(0.7, y - 0.22, 0.0, 1.3, y + 0.22, 7.5, C, bevel=0.06)
        p.box(0.45, y - 0.3, 0.0, 1.9, y + 0.3, 0.3, C, bevel=0.05)
    p.box(0.55, 0.3, 2.3, 1.2, 7.7, 7.45, C, bevel=0.06)
    wall(p, [(0.05, 7.4), (7.95, 7.4), (7.95, 7.6), (4.0, 8.4), (0.05, 7.6)], 0.3, 1.6)


@piece("hotelfix", "hboardCork")
def _(p):
    p.box(1.18, 0.7, 2.65, 1.28, 7.3, 7.05, C, bevel=0.02)


def notes(p, which):
    spots = [(1.2, 4.7, 1.7, 1.9, 4), (3.6, 5.0, 1.8, 1.8, -5), (5.7, 4.5, 1.2, 1.6, 6), (3.3, 2.95, 1.5, 1.5, 3), (1.3, 2.9, 1.4, 1.3, -4), (5.4, 2.9, 1.5, 1.1, 2)]
    y, z, w, h, tilt = spots[which]
    p.box(1.28, y, z, 1.31, y + w, z + h, C, bevel=0.0, rot=("X", tilt))


for _k, _n in enumerate(("Cream", "Yellow", "Teal", "Pink", "White", "Blue")):
    piece("hotelfix", "hboardNote" + _n)(lambda p, _k=_k: notes(p, _k))


@piece("hotelfix", "hboardPins")
def _(p):
    for y, z in ((2.05, 6.4), (4.5, 6.6), (6.3, 5.9), (4.05, 4.3), (2.0, 4.05), (6.15, 3.85)):
        ball(p, 1.34, y, z, 0.09, nu=6, nv=4)


@piece("hotelfix", "hcoffeeLegs")
def _(p):
    for x in (0.85, 3.15):
        for y in (0.7, 7.3):
            p.lathe(x, y, [(0, 0.0), (0.16, 0.0), (0.2, 0.2), (0.13, 0.5), (0.22, 1.0), (0.24, 1.6), (0, 1.6)], C, n=10)
    p.box(0.95, 0.9, 0.5, 3.05, 7.1, 0.68, C, bevel=0.05)


@piece("hotelfix", "hcoffeeTop")
def _(p):
    p.box(0.4, 0.25, 1.6, 3.6, 7.75, 2.0, C, bevel=0.12, seg=2)


@piece("hotelfix", "hcoffeeBookA")
def _(p):
    p.box(1.2, 0.9, 2.0, 2.8, 2.3, 2.13, C, bevel=0.02, rot=("Z", 8))


@piece("hotelfix", "hcoffeeBookB")
def _(p):
    p.box(1.4, 1.05, 2.13, 2.85, 2.3, 2.25, C, bevel=0.02, rot=("Z", -6))


@piece("hotelfix", "hcoffeeVase")
def _(p):
    p.lathe(2.0, 3.9, [(0, 2.0), (0.26, 2.0), (0.36, 2.3), (0.3, 2.7), (0.14, 2.95), (0.2, 3.1), (0.14, 3.1), (0, 2.95)], C, n=14)


@piece("hotelfix", "hcoffeeStems")
def _(p):
    for dx, dy, top in ((-0.25, -0.2, 3.9), (0.3, 0.1, 4.1), (-0.05, 0.35, 3.75)):
        p.tube([(2.0, 3.9, 3.0), (2.0 + dx * 0.6, 3.9 + dy * 0.6, 3.5), (2.0 + dx, 3.9 + dy, top)], 0.03, C, n=4)


@piece("hotelfix", "hcoffeeBlossom")
def _(p):
    for dx, dy, top in ((-0.25, -0.2, 3.9), (0.3, 0.1, 4.1), (-0.05, 0.35, 3.75)):
        for k in range(5):
            a = 2 * pi * k / 5
            ball(p, 2.0 + dx + 0.13 * cos(a), 3.9 + dy + 0.13 * sin(a), top, 0.11, squash=0.7, nu=6, nv=4)


@piece("hotelfix", "hcoffeeCentres")
def _(p):
    for dx, dy, top in ((-0.25, -0.2, 3.9), (0.3, 0.1, 4.1), (-0.05, 0.35, 3.75)):
        ball(p, 2.0 + dx, 3.9 + dy, top + 0.03, 0.08, nu=6, nv=4)


@piece("hotelfix", "hcoffeeCups")
def _(p):
    for x, y in ((1.3, 5.9), (2.7, 6.5)):
        p.lathe(x, y, [(0, 2.0), (0.3, 2.0), (0.32, 2.04), (0.14, 2.06), (0.16, 2.1), (0.24, 2.4), (0.2, 2.4), (0.13, 2.14), (0, 2.12)], C, n=12)
        p.tube([(x, y + 0.22, 2.34), (x, y + 0.36, 2.3), (x, y + 0.34, 2.18), (x, y + 0.2, 2.16)], 0.025, C, n=4)


# ---- three more top pieces: Starlight Clock, Pocket Rain Cloud, Ember Egg

@piece("tops2", "sclockCase")
def _(p):
    p.box(0.85, 0.95, 0.0, 3.15, 3.05, 0.55, C, bevel=0.08)
    p.box(1.15, 1.2, 0.55, 1.5, 2.8, 5.5, C, bevel=0.03)
    p.box(1.15, 1.2, 0.55, 2.85, 1.48, 5.5, C, bevel=0.05)
    p.box(1.15, 2.52, 0.55, 2.85, 2.8, 5.5, C, bevel=0.05)
    p.box(1.15, 1.2, 0.55, 2.85, 2.8, 1.25, C, bevel=0.05)
    p.box(1.15, 1.2, 4.95, 2.85, 2.8, 5.5, C, bevel=0.05)
    p.box(0.9, 0.95, 5.5, 3.1, 3.05, 8.0, C, bevel=0.08)
    p.puff(1.0, 1.05, 7.55, 3.0, 2.95, 8.8, C, e=0.9, nu=16, nv=8)


@piece("tops2", "sclockGold")
def _(p):
    p.box(0.8, 0.9, 0.5, 3.2, 3.1, 0.66, C, bevel=0.04)
    p.box(0.84, 0.9, 5.4, 3.16, 3.1, 5.58, C, bevel=0.04)
    p.lathe(2.0, 2.0, [(0, 8.7), (0.2, 8.7), (0.08, 8.9), (0.08, 9.0), (0, 9.0)], C, n=10)
    ball(p, 2.0, 2.0, 9.15, 0.2, nu=10, nv=6)
    R, r = 0.86, 0.075
    prof = [(R + r * cos(2 * pi * k / 8), r * sin(2 * pi * k / 8)) for k in range(8)]
    face_disc(p, 3.12, 2.0, 6.75, prof + prof[:1], n=24)
    for z in (1.25, 4.95):
        p.box(2.82, 1.46, z - 0.04, 2.9, 2.54, z + 0.04, C, bevel=0.02)


@piece("tops2", "sclockFace")
def _(p):
    face_disc(p, 3.1, 2.0, 6.75, [(0, 0.0), (0.82, 0.0), (0.82, 0.05), (0, 0.05)], n=24)


@piece("tops2", "sclockHands")
def _(p):
    p.box(3.16, 1.955, 6.72, 3.2, 2.045, 7.22, C, bevel=0.015)
    p.box(3.16, 1.97, 6.7, 3.2, 2.58, 6.79, C, bevel=0.015)
    ball(p, 3.19, 2.0, 6.75, 0.07, nu=8, nv=5)
    for k in range(12):
        a = 2 * pi * k / 12
        y, z = 2.0 + 0.68 * sin(a), 6.75 + 0.68 * cos(a)
        s_ = 0.05 if k % 3 else 0.075
        p.box(3.15, y - s_, z - s_, 3.18, y + s_, z + s_, C, bevel=0.01)


@piece("tops2", "sclockGlass")
def _(p):
    p.box(2.8, 1.48, 1.25, 2.84, 2.52, 4.95, C, bevel=0.01)


@piece("tops2", "sclockPendulum")
def _(p):
    p.tube([(2.2, 2.0, 4.9), (2.2, 2.0, 2.45)], 0.04, C, n=6)
    face_disc(p, 2.14, 2.0, 2.15, [(0, 0.0), (0.34, 0.0), (0.38, 0.06), (0.34, 0.12), (0, 0.12)], n=18)


@piece("tops2", "sclockStars")
def _(p):
    ball(p, 3.12, 2.0, 7.78, 0.12, nu=10, nv=6)
    for y, z in ((1.2, 7.75), (2.8, 7.75), (1.2, 5.82), (2.8, 5.82)):
        ball(p, 3.1, y, z, 0.07, nu=8, nv=5)
    for y, z in ((1.33, 3.1), (2.67, 3.9), (1.33, 4.5), (2.67, 2.2)):
        ball(p, 2.86, y, z, 0.05, nu=6, nv=4)


@piece("tops2", "rcloudPot")
def _(p):
    p.lathe(2.0, 2.0, [(0, 0.0), (1.3, 0.0), (1.52, 0.16), (1.58, 0.82), (1.44, 0.98), (1.28, 0.98), (1.22, 0.72), (0, 0.72)], C, n=24)


@piece("tops2", "rcloudGrass")
def _(p):
    p.puff(0.86, 0.86, 0.5, 3.14, 3.14, 1.08, C, e=0.9, nu=18, nv=8)
    for k in range(11):
        a = 2 * pi * k / 11
        rr = 0.95 if k % 2 else 0.5
        x, y = 2.0 + rr * cos(a), 2.0 + rr * sin(a)
        p.lathe(x, y, [(0, 0.9), (0.1, 0.9), (0.06, 1.3), (0, 1.62 if k % 3 else 1.45)], C, n=5)


@piece("tops2", "rcloudFlowers")
def _(p):
    for k in range(5):
        a = 2 * pi * k / 5 + 0.4
        x, y = 2.0 + 0.72 * cos(a), 2.0 + 0.72 * sin(a)
        for j in range(5):
            b = 2 * pi * j / 5
            ball(p, x + 0.1 * cos(b), y + 0.1 * sin(b), 1.2, 0.075, squash=0.6, nu=6, nv=4)


@piece("tops2", "rcloudCentres")
def _(p):
    for k in range(5):
        a = 2 * pi * k / 5 + 0.4
        ball(p, 2.0 + 0.72 * cos(a), 2.0 + 0.72 * sin(a), 1.23, 0.06, nu=6, nv=4)


def _arc(p, R, r):
    pts = [(2.0, 2.0 - R * cos(pi * k / 14), 0.95 + R * sin(pi * k / 14)) for k in range(15)]
    p.tube(pts, r, C, n=6)


piece("tops2", "rcloudBowA")(lambda p: _arc(p, 1.5, 0.085))
piece("tops2", "rcloudBowB")(lambda p: _arc(p, 1.33, 0.085))
piece("tops2", "rcloudBowC")(lambda p: _arc(p, 1.16, 0.085))


@piece("tops2", "rcloudCloud")
def _(p):
    ball(p, 2.0, 2.0, 5.55, 0.98, squash=0.85, nu=16, nv=10)
    ball(p, 2.05, 1.15, 5.3, 0.72, squash=0.85, nu=14, nv=8)
    ball(p, 1.95, 2.9, 5.3, 0.76, squash=0.85, nu=14, nv=8)
    ball(p, 1.3, 2.1, 5.25, 0.62, squash=0.85, nu=12, nv=8)
    ball(p, 2.75, 1.9, 5.25, 0.66, squash=0.85, nu=12, nv=8)
    ball(p, 2.1, 1.55, 5.95, 0.58, nu=12, nv=8)
    ball(p, 1.9, 2.5, 5.9, 0.55, nu=12, nv=8)
    p.puff(1.0, 0.7, 4.7, 3.0, 3.35, 5.25, C, e=0.8, nu=18, nv=8)


def _egg_r(t):
    return 1.22 * (sin(pi * t) ** 0.75) * (1.0 - 0.22 * t)


def _egg_z(t):
    return 0.7 + 3.4 * t


@piece("tops2", "deggNest")
def _(p):
    ring(p, 2.0, 2.0, 0.36, 1.3, 0.36, n=18, m=8)
    for k in range(9):
        a = 2 * pi * k / 9
        rr = 0.3 if k % 2 else 0.24
        ball(p, 2.0 + 1.52 * cos(a), 2.0 + 1.52 * sin(a), 0.22, rr, squash=0.75, nu=8, nv=5)


@piece("tops2", "deggCoals")
def _(p):
    p.puff(1.1, 1.1, 0.18, 2.9, 2.9, 0.82, C, e=0.9, nu=16, nv=6)
    for k in range(6):
        a = 2 * pi * k / 6 + 0.3
        ball(p, 2.0 + 0.78 * cos(a), 2.0 + 0.78 * sin(a), 0.7, 0.17, squash=0.8, nu=6, nv=4)


@piece("tops2", "deggShell")
def _(p):
    prof = [(0, _egg_z(0))] + [(_egg_r(k / 16), _egg_z(k / 16)) for k in range(1, 16)] + [(0, _egg_z(1))]
    p.lathe(2.0, 2.0, prof, C, n=24)


@piece("tops2", "deggScales")
def _(p):
    for row, t in enumerate((0.2, 0.36, 0.52, 0.68, 0.82)):
        n = (9, 9, 8, 7, 5)[row]
        for k in range(n):
            a = 2 * pi * (k + 0.5 * (row % 2)) / n
            rr = _egg_r(t) * 0.86
            ball(p, 2.0 + rr * cos(a), 2.0 + rr * sin(a), _egg_z(t) - 0.05, 0.3 - 0.025 * row, squash=1.15, nu=8, nv=6)


@piece("tops2", "deggCracks")
def _(p):
    for a0 in (0.0, 2.2, 4.3):
        pts = []
        for k, (da, t) in enumerate(((0.0, 0.28), (0.22, 0.38), (-0.1, 0.47), (0.2, 0.56), (0.0, 0.66), (0.26, 0.74))):
            rr = _egg_r(t) * 1.03
            pts.append((2.0 + rr * cos(a0 + da), 2.0 + rr * sin(a0 + da), _egg_z(t)))
        p.tube(pts, 0.045, C, n=5)
        rr = _egg_r(0.47) * 1.03
        rr2 = _egg_r(0.5) * 1.03
        p.tube([(2.0 + rr * cos(a0 - 0.1), 2.0 + rr * sin(a0 - 0.1), _egg_z(0.47)), (2.0 + rr2 * cos(a0 - 0.42), 2.0 + rr2 * sin(a0 - 0.42), _egg_z(0.5))], 0.04, C, n=5)


# ------------------------------------------------------------------- build

def build(style):
    scene = bpy.data.scenes.get(SCENE) or bpy.data.scenes.new(SCENE)
    for ob in list(scene.collection.objects):
        if ob.type == "MESH":
            me = ob.data
            bpy.data.objects.remove(ob)
            if me.users == 0:
                bpy.data.meshes.remove(me)
    obs = []
    for st, name, fn in PIECES:
        if st != style:
            continue
        p = Piece(name, 64, plain_color=WHITE)
        fn(p)
        obs.append(p.finish(scene, (0, 0, 0)))
    return scene, obs


def run(style):
    os.makedirs(OUT, exist_ok=True)
    scene, obs = build(style)
    old = bpy.context.window.scene
    bpy.context.window.scene = scene
    COSY["shade_and_unwrap"](scene, obs)
    for ob in obs:
        COSY["final_material"](ob)
    COSY["OUT"] = OUT
    COSY["export"](scene, obs, "hablox_style_%s.fbx" % style)
    bpy.context.window.scene = old
    with open(os.path.join(OUT, "style_%s.json" % style), "w") as f:
        json.dump(SET1["data"](obs), f)
    return obs


if __name__ == "__main__":
    run("modern")
    run("scandi")
    run("mcm")
    run("japandi")
    run("indus")
    run("bau")
    run("deco")
    run("trad")
    run("contemp")
    run("mini")
    run("green")
    run("neonsnow")
    run("cafegames")
    run("libmusic")
    run("partybase")
    run("hotelfix")
    run("tops2")
