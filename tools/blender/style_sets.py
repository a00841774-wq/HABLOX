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
            p.bigleaf_like = None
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
