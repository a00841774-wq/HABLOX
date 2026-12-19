# HABLOX city pieces: cars, a bus, a van, walking people and trees, built
# from code inside Blender. Every piece is one plain colour, so the game can
# paint each car and each person differently.
#
# How to use: in Blender's Scripting tab, open this file and press Run.
# It makes its own scene called "HABLOX_City" and never touches other scenes.
#
# 1 Blender unit = 1 stud. Everything faces +X and stands on z = 0, with its
# middle at (0, 0). A person's arm and leg are built hanging from (0, 0, 0),
# so the game can swing them from the shoulder and the hip.

import json
import math
import os

import bpy
from mathutils import Matrix

HERE = globals().get("HERE") or os.path.dirname(os.path.abspath(__file__))
COSY = {"__name__": "cosy_assets"}
with open(os.path.join(HERE, "cosy_assets.py")) as _f:
    exec(compile(_f.read(), "cosy_assets.py", "exec"), COSY)

SCENE = "HABLOX_City"
OUT = os.path.expanduser("~/Desktop/HABLOX-assets/city")
WHITE = 0xFFFFFF
Piece, plain = COSY["Piece"], COSY["plain"]
C = plain(WHITE)

PIECES = []


def piece(name):
    def wrap(fn):
        PIECES.append((name, fn))
        return fn
    return wrap


def wheels(p, xs, half, r=1.05, w=0.9):
    """Two wheels on each axle, lying across the car."""
    for x in xs:
        for side in (-1, 1):
            a, b = side * half, side * (half - w)
            lo, hi = min(a, b), max(a, b)
            prof = [(0, lo), (r * 0.82, lo), (r, lo + 0.14), (r, hi - 0.14), (r * 0.82, hi), (0, hi)]
            p.lathe(x, 0, prof, C, n=16, matrix=Matrix.Translation((0, 0, r)) @ Matrix.Rotation(math.radians(90), 4, "X"))


# ------------------------------------------------------------------- sedan

@piece("carBody")
def _(p):
    p.box(-6.5, -3.0, 0.9, 6.5, 3.0, 3.1, C, bevel=0.55, seg=3)
    p.box(-6.1, -2.8, 2.6, -2.6, 2.8, 3.35, C, bevel=0.35, seg=3)  # boot
    p.box(2.4, -2.8, 2.6, 6.2, 2.8, 3.3, C, bevel=0.35, seg=3)  # bonnet
    p.box(-3.5, -2.62, 3.0, 2.9, 2.62, 5.3, C, bevel=0.85, seg=3)  # cabin
    for x in (-4.0, 4.0):  # wheel arches
        for y0, y1 in ((-3.12, -2.7), (2.7, 3.12)):
            p.box(x - 1.45, y0, 1.5, x + 1.45, y1, 2.55, C, bevel=0.3, seg=2)


@piece("carGlass")
def _(p):
    p.box(-3.05, -2.7, 3.45, -0.35, 2.7, 4.75, C, bevel=0.25)
    p.box(0.0, -2.7, 3.45, 2.3, 2.7, 4.75, C, bevel=0.25)
    p.box(-3.62, -2.25, 3.5, 3.02, 2.25, 4.8, C, bevel=0.3)


@piece("carDark")
def _(p):
    wheels(p, (-4.0, 4.0), 3.05)
    p.box(6.2, -2.9, 0.95, 6.75, 2.9, 1.75, C, bevel=0.2)
    p.box(-6.75, -2.9, 0.95, -6.2, 2.9, 1.75, C, bevel=0.2)
    p.box(6.35, -1.5, 1.9, 6.6, 1.5, 2.6, C, bevel=0.08)  # grille
    p.box(-6.3, -2.6, 0.5, 6.3, 2.6, 1.0, C, bevel=0.1)  # underside


# --------------------------------------------------------------------- van

@piece("vanBody")
def _(p):
    p.box(-7.4, -3.2, 0.9, 4.6, 3.2, 6.3, C, bevel=0.7, seg=3)
    p.box(3.6, -3.1, 0.9, 7.5, 3.1, 3.6, C, bevel=0.6, seg=3)
    p.box(3.2, -3.0, 3.0, 6.3, 3.0, 5.9, C, bevel=1.1, seg=3, rot=("Y", 12))
    for y0, y1 in ((-3.3, -3.15), (3.15, 3.3)):  # a rail down each side
        p.box(-6.6, y0, 3.0, 2.6, y1, 3.3, C, bevel=0.06)


@piece("vanGlass")
def _(p):
    p.box(4.2, -2.6, 3.7, 6.75, 2.6, 5.5, C, bevel=0.3, rot=("Y", 12))
    p.box(2.9, -3.24, 3.9, 4.9, 3.24, 5.5, C, bevel=0.25)
    p.box(-7.46, -2.2, 3.9, -7.0, 2.2, 5.5, C, bevel=0.15)


@piece("vanDark")
def _(p):
    wheels(p, (-4.6, 4.9), 3.25, r=1.1)
    p.box(7.1, -3.0, 0.95, 7.75, 3.0, 1.8, C, bevel=0.2)
    p.box(-7.65, -3.0, 0.95, -7.1, 3.0, 1.8, C, bevel=0.2)
    p.box(7.3, -1.6, 2.0, 7.56, 1.6, 2.8, C, bevel=0.08)
    p.box(-7.0, -2.8, 0.5, 7.0, 2.8, 1.0, C, bevel=0.1)


# --------------------------------------------------------------------- bus

@piece("busBody")
def _(p):
    p.box(-13, -3.5, 1.0, 13, 3.5, 7.9, C, bevel=0.8, seg=3)
    p.box(-12.2, -3.0, 7.6, 12.2, 3.0, 8.3, C, bevel=0.3)  # roof box
    for y0, y1 in ((-3.62, -3.45), (3.45, 3.62)):
        p.box(-12.4, y0, 2.6, 12.4, y1, 3.0, C, bevel=0.06)


@piece("busGlass")
def _(p):
    for i in range(6):
        x = -11.6 + i * 3.6
        p.box(x, -3.56, 4.1, x + 3.1, 3.56, 6.6, C, bevel=0.25)
    p.box(11.0, -3.56, 4.1, 12.3, 3.56, 6.6, C, bevel=0.25)
    p.box(12.6, -3.0, 3.6, 13.08, 3.0, 6.8, C, bevel=0.2)
    p.box(-13.08, -2.6, 4.4, -12.6, 2.6, 6.6, C, bevel=0.2)


@piece("busDark")
def _(p):
    wheels(p, (-8.5, 8.5), 3.55, r=1.25, w=1.0)
    p.box(12.7, -3.3, 1.0, 13.3, 3.3, 1.9, C, bevel=0.2)
    p.box(-13.3, -3.3, 1.0, -12.7, 3.3, 1.9, C, bevel=0.2)
    p.box(-12.5, -3.1, 0.5, 12.5, 3.1, 1.1, C, bevel=0.1)


@piece("busSign")
def _(p):
    p.box(12.9, -2.4, 6.95, 13.12, 2.4, 7.6, C, bevel=0.06)


# ------------------------------------------------------------------ people
# About 5.9 studs tall: hip at 2.3, shoulder at 4.3.

@piece("pLeg")
def _(p):
    p.puff(-0.42, -0.4, -2.05, 0.42, 0.4, 0.2, C, e=0.6, nu=12, nv=8)
    p.puff(-0.42, -0.42, -2.3, 0.8, 0.42, -1.75, C, e=0.6, nu=12, nv=6)  # shoe


@piece("pArm")
def _(p):
    p.puff(-0.32, -0.3, -1.75, 0.32, 0.3, 0.25, C, e=0.6, nu=10, nv=8)


@piece("pHand")
def _(p):
    p.puff(-0.3, -0.28, -2.15, 0.3, 0.28, -1.6, C, e=0.8, nu=10, nv=6)


@piece("pTorso")
def _(p):
    p.puff(-0.62, -1.0, 2.1, 0.62, 1.0, 4.6, C, e=0.5, nu=14, nv=8)


@piece("pCoat")
def _(p):
    p.puff(-0.7, -1.08, 1.5, 0.7, 1.08, 4.65, C, e=0.45, nu=14, nv=8)


@piece("pHead")
def _(p):
    p.puff(-0.72, -0.76, 4.55, 0.72, 0.76, 6.0, C, e=0.75, nu=14, nv=10)
    p.puff(-0.25, -0.3, 4.35, 0.25, 0.3, 4.7, C, e=0.8, nu=8, nv=6)  # neck


@piece("pHairA")
def _(p):
    p.puff(-0.86, -0.84, 5.3, 0.62, 0.84, 6.18, C, e=0.7, nu=14, nv=8)
    p.puff(-0.9, -0.8, 4.9, -0.2, 0.8, 5.8, C, e=0.7, nu=12, nv=8)


@piece("pHairB")
def _(p):
    p.puff(-0.88, -0.88, 5.25, 0.66, 0.88, 6.2, C, e=0.7, nu=14, nv=8)
    p.puff(-1.0, -0.86, 4.0, -0.15, 0.86, 5.9, C, e=0.6, nu=12, nv=8)


@piece("pHat")
def _(p):
    p.lathe(0, 0, [(0, 6.5), (0.5, 6.45), (0.74, 6.2), (0.76, 5.85), (1.15, 5.8), (1.15, 5.68), (0, 5.68)], C, n=16)


# ------------------------------------------------------------------- trees

@piece("treeTrunk")
def _(p):
    p.lathe(0, 0, [(0, 0), (0.75, 0), (0.55, 1.2), (0.45, 5.5), (0.38, 8.2), (0, 8.4)], C, n=10)
    p.tube([(0, 0, 5.4), (1.3, 0.4, 7.4), (1.9, 0.6, 8.8)], 0.26, C, n=8)
    p.tube([(0, 0, 6.2), (-1.2, -0.8, 7.8), (-1.6, -1.2, 9.0)], 0.24, C, n=8)


@piece("treeLeaves")
def _(p):
    for x, y, z, r in ((0, 0, 11.6, 3.6), (2.6, 0.8, 10.2, 2.8), (-2.4, -1.4, 10.4, 2.9), (0.4, 2.6, 10.0, 2.6),
                       (-0.6, -2.6, 9.8, 2.5), (1.2, -1.2, 13.4, 2.4), (-1.4, 1.2, 13.0, 2.3)):
        p.puff(x - r, y - r, z - r * 0.9, x + r, y + r, z + r * 0.9, C, e=0.85, nu=12, nv=8)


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
        obs.append(p.finish(scene, ((i % 6) * 30, (i // 6) * 16, 0)))
    return scene, obs


def data(obs):
    """Middle and size of each piece in the game's axes (x, up, y)."""
    out = {}
    for ob in obs:
        xs = [v.co.x for v in ob.data.vertices]
        ys = [-v.co.y for v in ob.data.vertices]
        zs = [v.co.z for v in ob.data.vertices]
        out[ob.name] = [round(q, 4) for q in ((min(xs) + max(xs)) / 2, (min(zs) + max(zs)) / 2, (min(ys) + max(ys)) / 2,
                                               max(xs) - min(xs), max(zs) - min(zs), max(ys) - min(ys))]
    return out


def run():
    os.makedirs(OUT, exist_ok=True)
    scene, obs = build()
    old = bpy.context.window.scene
    bpy.context.window.scene = scene
    COSY["shade_and_unwrap"](scene, obs)
    for ob in obs:
        COSY["final_material"](ob)
    COSY["OUT"] = OUT
    COSY["export"](scene, obs, "hablox_city_set1.fbx")
    bpy.context.window.scene = old
    with open(os.path.join(OUT, "city_set1.json"), "w") as f:
        json.dump(data(obs), f)
    return obs


if __name__ == "__main__":
    run()
