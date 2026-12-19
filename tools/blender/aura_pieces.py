# HABLOX aura pieces: what floats round Legendary, Exotic and Mythic
# furniture. The game sizes, colours and moves them (shared/World3D.dress
# and client/Alive).
#
#   auraRing    a flat ring of runes that lies on the floor, 1 stud across
#   auraShard   a crystal, 1 stud tall
#   auraStar    a six-pointed spark, 1 stud across
#
# How to use: in Blender's Scripting tab, open this file and press Run.
# It makes its own scene called "HABLOX_Aura" and never touches others.
# Every piece is built round its own middle.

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

SCENE = "HABLOX_Aura"
OUT = os.path.expanduser("~/Desktop/HABLOX-assets/aura")
COSY, C, WHITE, Piece, wheels = SET1["COSY"], SET1["C"], SET1["WHITE"], SET1["Piece"], SET1["wheels"]

PIECES = []


def piece(name):
    def wrap(fn):
        PIECES.append((name, fn))
        return fn
    return wrap




def spike(p, tip, wide, n=4, turn=0.0):
    """Two pyramids base to base: from -tip to +tip (a vector), `wide` across."""
    from mathutils import Vector
    tip = Vector(tip)
    up = tip.normalized()
    side = up.cross(Vector((0, 0, 1)) if abs(up.z) < 0.9 else Vector((1, 0, 0))).normalized()
    other = up.cross(side)
    b = bmesh.new()
    top, bottom = b.verts.new(tip), b.verts.new(-tip)
    ring = [b.verts.new((side * math.cos(turn + 2 * math.pi * j / n) + other * math.sin(turn + 2 * math.pi * j / n)) * wide) for j in range(n)]
    for j in range(n):
        k = (j + 1) % n
        b.faces.new((ring[j], ring[k], top))
        b.faces.new((ring[k], ring[j], bottom))
    for f in b.faces:
        f.smooth = False
    p._take(b, C)


@piece("auraRing")
def _(p):
    # two thin bands, and twelve little diamonds between them like runes
    for r, w in ((0.5, 0.022), (0.4, 0.014)):
        p.lathe(0, 0, [(r - w, -0.012), (r + w, -0.012), (r + w, 0.012), (r - w, 0.012), (r - w, -0.012)], C, n=40)
    for k in range(12):
        a = 2 * math.pi * k / 12
        b = bmesh.new()
        long = 0.05 if k % 3 else 0.085
        pts = [(0.45 + long, 0), (0.45, 0.022), (0.45 - long, 0), (0.45, -0.022)]
        rot = Matrix.Rotation(a, 4, "Z")
        top = [b.verts.new(rot @ __import__("mathutils").Vector((x, y, 0.012))) for x, y in pts]
        bot = [b.verts.new(rot @ __import__("mathutils").Vector((x, y, -0.012))) for x, y in pts]
        b.faces.new(top)
        b.faces.new(bot[::-1])
        for i in range(4):
            j = (i + 1) % 4
            b.faces.new((top[j], top[i], bot[i], bot[j]))
        p._take(b, C)


@piece("auraShard")
def _(p):
    spike(p, (0, 0, 0.5), 0.17, n=5)


@piece("auraStar")
def _(p):
    spike(p, (0, 0, 0.5), 0.1, n=4, turn=math.pi / 4)
    spike(p, (0.5, 0, 0), 0.1, n=4, turn=math.pi / 4)
    spike(p, (0, 0.5, 0), 0.1, n=4, turn=math.pi / 4)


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
    COSY["export"](scene, obs, "hablox_aura_set1.fbx")
    bpy.context.window.scene = old
    with open(os.path.join(OUT, "aura_set1.json"), "w") as f:
        json.dump(SET1["data"](obs), f)
    return obs


if __name__ == "__main__":
    run()
