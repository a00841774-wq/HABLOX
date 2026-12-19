# HABLOX city pieces, set 2: what stands on the pavement. Street lamps,
# hydrants, a food cart, benches, mailboxes and bins.
#
# How to use: in Blender's Scripting tab, open this file and press Run.
# It makes its own scene called "HABLOX_City2" and never touches others.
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

SCENE = "HABLOX_City2"
OUT = SET1["OUT"]
COSY, C, WHITE, Piece, wheels = SET1["COSY"], SET1["C"], SET1["WHITE"], SET1["Piece"], SET1["wheels"]

PIECES = []


def piece(name):
    def wrap(fn):
        PIECES.append((name, fn))
        return fn
    return wrap


# ------------------------------------------------------------- street lamp
# The arm reaches 3 studs towards +X; the lantern hangs under its end.

@piece("lampPost")
def _(p):
    p.lathe(0, 0, [(0, 0), (0.85, 0), (0.85, 0.35), (0.6, 0.6), (0.5, 1.6), (0.36, 1.9), (0.3, 2.4),
                   (0.26, 11.2), (0.34, 11.4), (0.34, 11.7), (0.2, 11.9), (0, 12.0)], C, n=12)
    p.lathe(0, 0, [(0.3, 2.9), (0.42, 3.0), (0.42, 3.2), (0.3, 3.3)], C, n=12)
    p.tube([(0, 0, 11.5), (0.6, 0, 12.6), (1.6, 0, 13.1), (2.6, 0, 12.9), (3.0, 0, 12.3)], 0.16, C, n=8)
    p.tube([(0, 0, 10.2), (1.0, 0, 11.6), (1.7, 0, 12.9)], 0.09, C, n=6)  # a curl under the arm
    p.lathe(3.0, 0, [(0, 12.35), (0.5, 12.3), (1.0, 11.95), (1.05, 11.8), (0.2, 11.8), (0.2, 11.75), (0, 11.75)], C, n=12)  # hood


@piece("lampLight")
def _(p):
    p.lathe(3.0, 0, [(0, 10.5), (0.3, 10.55), (0.62, 10.9), (0.8, 11.5), (0.8, 11.8), (0, 11.8)], C, n=12)


# ----------------------------------------------------------------- hydrant

@piece("hydrantBody")
def _(p):
    p.lathe(0, 0, [(0, 0), (0.75, 0), (0.75, 0.25), (0.5, 0.35), (0.48, 1.7), (0.62, 1.78), (0.62, 1.95),
                   (0.5, 2.05), (0.4, 2.5), (0.2, 2.75), (0, 2.8)], C, n=14)
    p.box(-0.2, -0.82, 1.1, 0.2, 0.82, 1.5, C, bevel=0.12)  # the two side outlets
    p.box(0.3, -0.24, 0.9, 0.8, 0.24, 1.38, C, bevel=0.14)  # the big one in front


@piece("hydrantCap")
def _(p):
    p.lathe(0, 0, [(0, 2.78), (0.16, 2.78), (0.16, 3.0), (0, 3.02)], C, n=8)
    p.box(-0.16, -0.95, 1.14, 0.16, -0.8, 1.46, C, bevel=0.04)
    p.box(-0.16, 0.8, 1.14, 0.16, 0.95, 1.46, C, bevel=0.04)
    p.box(0.78, -0.2, 0.94, 0.92, 0.2, 1.34, C, bevel=0.04)


# --------------------------------------------------------------- food cart
# 6 long (along X), the seller stands behind it at -Y.

@piece("cartBody")
def _(p):
    p.box(-3.0, -1.6, 1.5, 3.0, 1.6, 4.0, C, bevel=0.3, seg=3)
    p.box(-3.2, -1.8, 3.95, 3.2, 1.8, 4.25, C, bevel=0.1)  # the counter
    p.box(-2.2, 1.55, 2.0, 2.2, 1.7, 3.5, C, bevel=0.05)  # a menu board on the front
    p.box(1.4, -1.1, 4.25, 2.6, 1.1, 5.0, C, bevel=0.25, seg=3)  # the warming box
    p.lathe(-1.6, 0.3, [(0, 4.25), (0.5, 4.25), (0.55, 5.1), (0.3, 5.3), (0, 5.3)], C, n=12)  # a pot
    p.lathe(-0.3, -0.5, [(0, 4.25), (0.28, 4.25), (0.28, 5.0), (0.16, 5.25), (0, 5.3)], C, n=10)  # a sauce bottle
    p.lathe(0.4, -0.5, [(0, 4.25), (0.28, 4.25), (0.28, 5.0), (0.16, 5.25), (0, 5.3)], C, n=10)


@piece("cartDark")
def _(p):
    wheels(p, (-1.9, 1.9), 1.95, r=1.15, w=0.5)
    p.box(-2.6, -1.4, 0.9, 2.6, 1.4, 1.55, C, bevel=0.1)
    p.tube([(0, 0, 4.2), (0, 0, 9.3)], 0.14, C, n=8)  # the umbrella's pole
    p.tube([(-3.0, -1.0, 3.4), (-3.9, -1.0, 3.6), (-3.9, 1.0, 3.6), (-3.0, 1.0, 3.4)], 0.1, C, n=6)  # push bar


@piece("cartShade")
def _(p):
    # Eight panels, like a real market umbrella.
    p.lathe(0, 0, [(0, 10.3), (0.25, 10.25), (4.7, 8.7), (4.7, 8.45), (4.4, 8.6), (0, 9.9)], C, n=8)
    p.lathe(0, 0, [(0, 10.25), (0.2, 10.25), (0.2, 10.7), (0, 10.8)], C, n=8)


@piece("cartStripes")
def _(p):
    # Every other panel gets a second colour: thin wedges lying on the shade.
    for k in range(0, 8, 2):
        a0, a1 = math.radians(k * 45 + 3), math.radians(k * 45 + 42)
        pts = []
        for r, z in ((0.5, 10.2), (4.72, 8.74)):
            pts.append([(r * math.cos(a), r * math.sin(a), z + 0.03) for a in (a0, a1)])
        (i0, i1), (o0, o1) = pts
        b = bmesh.new()
        vs = [b.verts.new(q) for q in (i0, o0, o1, i1)]
        b.faces.new(vs)
        b.faces.new([b.verts.new((q[0], q[1], q[2] + 0.04)) for q in (i1, o1, o0, i0)])
        p._take(b, C)


# ------------------------------------------------------------------- bench
# 7 wide along Y, you sit facing +X.

@piece("benchWood")
def _(p):
    for i in range(4):  # the seat
        x = -0.75 + i * 0.52
        p.box(x, -3.4, 1.55, x + 0.42, 3.4, 1.75, C, bevel=0.06)
    for i in range(3):  # the back, leaning
        z = 2.2 + i * 0.6
        p.box(-1.12 - i * 0.12, -3.4, z, -0.94 - i * 0.12, 3.4, z + 0.46, C, bevel=0.06)


@piece("benchIron")
def _(p):
    for y in (-2.9, 2.9):
        p.tube([(1.2, y, 0), (1.25, y, 1.2), (1.0, y, 1.55), (-0.9, y, 1.55), (-1.5, y, 3.9)], 0.13, C, n=8)
        p.tube([(-1.3, y, 0), (-1.1, y, 1.5)], 0.13, C, n=8)
        p.tube([(1.25, y, 1.4), (1.3, y, 2.5), (0.7, y, 2.65), (-1.2, y, 2.6)], 0.11, C, n=8)  # the arm rest
        p.box(1.0, y - 0.22, 0, 1.45, y + 0.22, 0.12, C, bevel=0.04)
        p.box(-1.5, y - 0.22, 0, -1.05, y + 0.22, 0.12, C, bevel=0.04)


# ----------------------------------------------------------------- mailbox

@piece("mailBody")
def _(p):
    p.box(-0.9, -1.0, 0.9, 0.9, 1.0, 3.6, C, bevel=0.12)
    p.lathe(0, 0, [(0, -1.0), (0.9, -1.0), (0.9, 1.0), (0, 1.0)], C, n=16,
            matrix=Matrix.Translation((0, 0, 3.6)) @ Matrix.Rotation(math.radians(90), 4, "X"))
    for x in (-0.7, 0.7):
        for y in (-0.8, 0.8):
            p.box(x - 0.14, y - 0.14, 0, x + 0.14, y + 0.14, 1.0, C, bevel=0.04)


@piece("mailTrim")
def _(p):
    p.box(0.88, -0.7, 3.55, 0.98, 0.7, 4.0, C, bevel=0.04)  # the slot's flap
    p.box(0.88, -0.6, 1.6, 0.96, 0.6, 2.6, C, bevel=0.03)  # the notice
    p.box(-1.0, -1.05, 0.85, 1.0, 1.05, 1.02, C, bevel=0.04)  # a band at the foot


# --------------------------------------------------------------------- bin

@piece("binBody")
def _(p):
    p.lathe(0, 0, [(0, 0.1), (0.85, 0.1), (0.85, 0), (0.95, 0), (1.1, 2.9), (1.22, 2.95), (1.22, 3.15),
                   (1.0, 3.15), (0.92, 0.3), (0, 0.3)], C, n=14)
    for k in range(14):  # slats
        a = 2 * math.pi * k / 14
        p.tube([(1.0 * math.cos(a), 1.0 * math.sin(a), 0.3), (1.12 * math.cos(a), 1.12 * math.sin(a), 2.9)], 0.05, C, n=4)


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
    COSY["export"](scene, obs, "hablox_city_set2.fbx")
    bpy.context.window.scene = old
    with open(os.path.join(OUT, "city_set2.json"), "w") as f:
        json.dump(SET1["data"](obs), f)
    return obs


if __name__ == "__main__":
    run()
