# HABLOX city pieces, set 3: roofs and walls. Water tanks, fire escapes,
# roof machines, a rooftop billboard, a bus shelter and a news kiosk.
#
# How to use: in Blender's Scripting tab, open this file and press Run.
# It makes its own scene called "HABLOX_City3" and never touches others.
#
# Same rules as set 1 (city_assets.py): 1 unit = 1 stud, every piece is one
# plain colour so the game paints it, stands on z = 0 round (0, 0), and its
# front is +X.

import json
import math
import os

import bmesh
import bpy
from mathutils import Matrix

HERE = globals().get("HERE") or os.path.dirname(os.path.abspath(__file__))
SET1 = {"__name__": "city_assets", "HERE": HERE}
with open(os.path.join(HERE, "city_assets.py")) as _f:
    exec(compile(_f.read(), "city_assets.py", "exec"), SET1)

SCENE = "HABLOX_City3"
OUT = SET1["OUT"]
COSY, C, WHITE, Piece, wheels = SET1["COSY"], SET1["C"], SET1["WHITE"], SET1["Piece"], SET1["wheels"]

PIECES = []


def piece(name):
    def wrap(fn):
        PIECES.append((name, fn))
        return fn
    return wrap



def bar(p, a, b, t=0.12):
    """A square iron bar between two points that differ on one axis only."""
    lo = [min(a[i], b[i]) - t / 2 for i in range(3)]
    hi = [max(a[i], b[i]) + t / 2 for i in range(3)]
    p.box(lo[0], lo[1], lo[2], hi[0], hi[1], hi[2], C, bevel=0)


# -------------------------------------------------------------- water tank
# Stands on a roof: iron legs to z = 4.5, a wooden barrel, a pointed hat.

@piece("tankWood")
def _(p):
    p.lathe(0, 0, [(0, 4.5), (3.2, 4.5), (3.4, 5.0), (3.5, 8.0), (3.4, 11.0), (3.2, 11.4), (0, 11.4)], C, n=18)
    for k in range(18):  # the staves stand a little proud
        a = 2 * math.pi * (k + 0.5) / 18
        x, y = 3.46 * math.cos(a), 3.46 * math.sin(a)
        p.tube([(x, y, 4.8), (x * 1.012, y * 1.012, 8.0), (x, y, 11.1)], 0.2, C, n=4)


@piece("tankIron")
def _(p):
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.tube([(sx * 2.9, sy * 2.9, 0), (sx * 2.5, sy * 2.5, 4.5)], 0.2, C, n=6)
    for s in (-1, 1):  # braces, crossed
        p.tube([(s * 2.9, -2.9, 0.3), (s * 2.5, 2.5, 4.2)], 0.1, C, n=4)
        p.tube([(s * 2.9, 2.9, 0.3), (s * 2.5, -2.5, 4.2)], 0.1, C, n=4)
        p.tube([(-2.9, s * 2.9, 0.3), (2.5, s * 2.5, 4.2)], 0.1, C, n=4)
        p.tube([(2.9, s * 2.9, 0.3), (-2.5, s * 2.5, 4.2)], 0.1, C, n=4)
    p.box(-3.0, -3.0, 4.2, 3.0, 3.0, 4.55, C, bevel=0.05)  # the deck
    for z in (5.6, 8.0, 10.4):  # hoops
        p.lathe(0, 0, [(3.5, z - 0.12), (3.62, z - 0.12), (3.62, z + 0.12), (3.5, z + 0.12), (3.5, z - 0.12)], C, n=18)
    for y in (-0.5, 0.5):  # a ladder up the front
        p.tube([(3.1, y, 0), (3.75, y, 4.5), (3.75, y, 11.6)], 0.07, C, n=4)
    for i in range(12):
        z = 0.9 + i * 0.9
        x = 3.1 + 0.65 * min(z / 4.5, 1)
        bar(p, (x, -0.5, z), (x, 0.5, z), 0.1)


@piece("tankRoof")
def _(p):
    p.lathe(0, 0, [(0, 11.3), (3.9, 11.3), (3.9, 11.5), (0.25, 14.2), (0.25, 14.7), (0, 14.9)], C, n=18)


# ------------------------------------------------------------- fire escape
# One floor of it, 8 studs. The wall is at x = 0 and it hangs out to +X.
# The landing is at z = 0; the stair climbs to the next landing at z = 8.

@piece("escape")
def _(p):
    X, Y, R = 2.7, 4.6, 3.0
    for i in range(7):  # the landing: slats with gaps
        x = 0.1 + i * 0.4
        p.box(x, -Y, -0.12, x + 0.24, Y, 0, C, bevel=0)
    for y in (-Y, 0, Y):
        bar(p, (0, y, -0.18), (X, y, -0.18), 0.16)
        # a bracket back to the wall
        p.tube([(X - 0.2, y, -0.2), (0.05, y, -1.8)], 0.07, C, n=4)
    for y in (-Y, -Y / 2, 0, Y / 2, Y):  # posts on the street side
        bar(p, (X, y, 0), (X, y, R), 0.12)
    for z in (R, R * 0.5):
        bar(p, (X, -Y, z), (X, Y, z), 0.12)
        for y in (-Y, Y):
            bar(p, (0, y, z), (X, y, z), 0.12)
    k = 0
    y = -Y + 0.3
    while y < Y:  # thin uprights
        bar(p, (X, y, 0), (X, y, R * 0.5), 0.06)
        y += 0.46
    # the stair: along the wall, from this landing up to the next
    for x in (0.25, 1.35):
        p.tube([(x, 3.6, 0), (x, -3.2, 8)], 0.09, C, n=4)
        p.tube([(x, 3.6, 2.6), (x, -3.2, 10.6)], 0.06, C, n=4)  # hand rail
    for i in range(1, 12):
        t = i / 12
        yy, zz = 3.6 - 6.8 * t, 8 * t
        p.box(0.2, yy - 0.3, zz - 0.06, 1.4, yy + 0.3, zz, C, bevel=0)


# The ladder that hangs under the lowest landing.
@piece("escapeLadder")
def _(p):
    for y in (3.2, 4.2):
        bar(p, (2.2, y, -6.4), (2.2, y, 0.4), 0.1)
    for i in range(8):
        z = -6.0 + i * 0.8
        bar(p, (2.2, 3.2, z), (2.2, 4.2, z), 0.08)


# ----------------------------------------------------------- roof machines

@piece("acBody")
def _(p):
    p.box(-2.4, -1.6, 0.5, 2.4, 1.6, 3.0, C, bevel=0.12)
    p.lathe(0, 0, [(1.25, 3.0), (1.35, 3.0), (1.35, 3.5), (1.25, 3.5), (1.25, 3.0)], C, n=14)
    p.box(-2.44, -1.2, 1.0, -2.36, 1.2, 2.6, C, bevel=0.02)


@piece("acDark")
def _(p):
    for x in (-2.0, 2.0):
        p.box(x - 0.2, -1.5, 0, x + 0.2, 1.5, 0.5, C, bevel=0.03)
    p.lathe(0, 0, [(0, 3.2), (1.22, 3.2), (1.22, 3.28), (0, 3.28)], C, n=14)
    for i in range(6):  # the grille on the side
        z = 1.0 + i * 0.28
        p.box(2.38, -1.3, z, 2.46, 1.3, z + 0.14, C, bevel=0)
    for k in range(4):  # fan blades
        p.box(-1.1, -0.14, 3.3, 1.1, 0.14, 3.38, C, bevel=0, rot=("Z", k * 45))


@piece("roofVent")
def _(p):
    p.lathe(0, 0, [(0, 0), (0.7, 0), (0.6, 0.3), (0.5, 1.9), (0, 1.9)], C, n=10)
    p.lathe(0, 0, [(0, 1.9), (0.55, 1.9), (1.0, 2.3), (1.05, 2.9), (0.7, 3.4), (0, 3.55)], C, n=12)
    for k in range(12):
        a = 2 * math.pi * k / 12
        p.tube([(0.58 * math.cos(a), 0.58 * math.sin(a), 1.95), (1.08 * math.cos(a + 0.3), 1.08 * math.sin(a + 0.3), 2.6),
                (0.72 * math.cos(a + 0.6), 0.72 * math.sin(a + 0.6), 3.4)], 0.05, C, n=4)


@piece("chimney")
def _(p):
    p.box(-1.2, -1.2, 0, 1.2, 1.2, 5.0, C, bevel=0.06)
    p.box(-1.45, -1.45, 5.0, 1.45, 1.45, 5.5, C, bevel=0.08)
    for x in (-0.55, 0.55):
        p.lathe(x, 0, [(0.36, 5.5), (0.42, 5.5), (0.38, 6.6), (0.3, 6.6), (0.36, 5.5)], C, n=10)


# ---------------------------------------------------------------- billboard
# On a roof, 20 wide along Y, its face looks to +X.

@piece("boardFrame")
def _(p):
    for y in (-8, 0, 8):
        bar(p, (-0.6, y, 0), (-0.6, y, 12.6), 0.3)
        p.tube([(-4.2, y, 0), (-0.6, y, 8.5)], 0.12, C, n=4)  # a strut behind
        p.box(-4.6, y - 0.5, 0, 0.2, y + 0.5, 0.25, C, bevel=0.04)
    for z in (4.0, 12.6):
        bar(p, (-0.6, -10.2, z), (-0.6, 10.2, z), 0.3)
    for y in (-10.2, 10.2):
        bar(p, (-0.6, y, 4.0), (-0.6, y, 12.6), 0.3)
    p.box(0.1, -10.0, 3.2, 1.7, 10.0, 3.4, C, bevel=0)  # the walkway
    for y in (-9, -4.5, 0, 4.5, 9):
        bar(p, (1.6, y, 3.4), (1.6, y, 5.0), 0.08)
    bar(p, (1.6, -9, 5.0), (1.6, 9, 5.0), 0.08)


@piece("boardFace")
def _(p):
    p.box(-0.45, -10.0, 4.2, -0.2, 10.0, 12.4, C, bevel=0.03)


@piece("boardLamps")
def _(p):
    for y in (-7.5, -2.5, 2.5, 7.5):
        p.tube([(-0.5, y, 12.7), (0.6, y, 13.5), (1.6, y, 13.3)], 0.07, C, n=4)
        p.box(1.3, y - 0.7, 13.0, 2.0, y + 0.7, 13.3, C, bevel=0.06)


# -------------------------------------------------------------- bus shelter
# 12 wide along Y, open towards the road at +X.

@piece("shelterFrame")
def _(p):
    for y in (-5.8, 5.8):
        bar(p, (-1.8, y, 0), (-1.8, y, 8.4), 0.28)
        bar(p, (1.2, y, 0), (1.2, y, 8.2), 0.2)
    p.box(-2.3, -6.3, 8.2, 2.6, 6.3, 8.6, C, bevel=0.14, seg=2)  # the roof
    bar(p, (-1.8, -5.8, 0.5), (-1.8, 5.8, 0.5), 0.18)
    bar(p, (-1.8, -5.8, 4.6), (-1.8, 5.8, 4.6), 0.14)
    for y in (-3.4, 3.4):  # the bench's legs
        bar(p, (-0.9, y, 0), (-0.9, y, 1.7), 0.2)


@piece("shelterGlass")
def _(p):
    p.box(-1.86, -5.7, 0.6, -1.74, 5.7, 8.2, C, bevel=0)
    p.box(-1.7, -5.86, 0.6, 1.2, -5.74, 8.2, C, bevel=0)


@piece("shelterSeat")
def _(p):
    for i in range(3):
        x = -1.5 + i * 0.5
        p.box(x, -4.6, 1.7, x + 0.4, 4.6, 1.9, C, bevel=0.05)


@piece("shelterSign")
def _(p):
    p.box(-1.6, 5.9, 1.2, 1.1, 6.1, 7.6, C, bevel=0.03)  # a lit poster on the far side


# -------------------------------------------------------------- news kiosk
# 8 wide along Y, 5 deep, its counter opens to +X.

@piece("kioskBody")
def _(p):
    p.box(-2.5, -4.0, 0, -2.1, 4.0, 8.0, C, bevel=0.05)  # back
    for y in (-4.0, 3.6):
        p.box(-2.5, y, 0, 2.2, y + 0.4, 8.0, C, bevel=0.05)
    p.box(1.8, -4.0, 0, 2.2, 4.0, 3.4, C, bevel=0.05)  # the counter's front
    p.box(1.5, -4.0, 3.3, 2.9, 4.0, 3.6, C, bevel=0.06)  # the counter
    p.box(1.8, -4.0, 7.0, 2.2, 4.0, 8.0, C, bevel=0.05)
    p.box(-2.1, -3.6, 0, 1.8, 3.6, 0.2, C, bevel=0)


@piece("kioskRoof")
def _(p):
    p.box(-2.9, -4.5, 8.0, 3.2, 4.5, 8.5, C, bevel=0.12)
    # the awning, sloping down over the counter
    b = bmesh.new()
    q = [(2.2, -4.3, 8.0), (4.6, -4.3, 6.9), (4.6, 4.3, 6.9), (2.2, 4.3, 8.0)]
    top = [b.verts.new(v) for v in q]
    bot = [b.verts.new((v[0], v[1], v[2] - 0.16)) for v in q]
    b.faces.new(top)
    b.faces.new(bot[::-1])
    for i in range(4):
        j = (i + 1) % 4
        b.faces.new((top[j], top[i], bot[i], bot[j]))
    p._take(b, C)
    for k in range(9):  # scallops along its edge
        y = -4.3 + (k + 0.5) * 8.6 / 9
        p.box(4.5, y - 0.44, 6.35, 4.62, y + 0.44, 6.85, C, bevel=0.05)


@piece("kioskPapers")
def _(p):
    for i in range(6):  # stacks on the counter
        y = -3.3 + i * 1.3
        p.box(1.7, y - 0.45, 3.6, 2.7, y + 0.45, 3.75 + (i % 3) * 0.12, C, bevel=0.02)
    for row in range(3):  # magazines on the back wall
        for i in range(7):
            y = -3.1 + i * 1.03
            z = 4.0 + row * 1.2
            p.box(-2.08, y - 0.38, z, -1.98, y + 0.38, z + 0.95, C, bevel=0.02)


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
    for i, (name, fn) in enumerate(PIECES):
        p = Piece(name, 64, plain_color=WHITE)
        fn(p)
        obs.append(p.finish(scene, ((i % 5) * 14, (i // 5) * 14, 0)))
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
    COSY["export"](scene, obs, "hablox_city_set3.fbx")
    bpy.context.window.scene = old
    with open(os.path.join(OUT, "city_set3.json"), "w") as f:
        json.dump(SET1["data"](obs), f)
    return obs


if __name__ == "__main__":
    run()
