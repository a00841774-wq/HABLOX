# HABLOX moving pieces: shapes made frame by frame in Blender, which the game
# shows one after another (like a flip book), and parts that spin.
#
#   fire1..6, fireCore1..6   the fireplace's flames, six frames that loop
#   wheelHub                 the spokes of a car's wheel, spun by the game
#
# How to use: in Blender's Scripting tab, open this file and press Run.
# It makes its own scene called "HABLOX_Anim" and never touches others.
#
# The flames sit where the fireplace's old still flames sat, measured from
# the fireplace's own corner (see make_fireplace_glow in cosy_assets.py).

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

SCENE = "HABLOX_Anim"
OUT = os.path.expanduser("~/Desktop/HABLOX-assets/anim")
COSY, C, WHITE, Piece, wheels = SET1["COSY"], SET1["C"], SET1["WHITE"], SET1["Piece"], SET1["wheels"]

PIECES = []


def piece(name):
    def wrap(fn):
        PIECES.append((name, fn))
        return fn
    return wrap



FRAMES = 6
TONGUES = ((3.0, 1.0, 0.3), (3.5, 1.7, 0.42), (4.05, 2.15, 0.48), (4.6, 1.55, 0.4), (5.05, 0.95, 0.28))


def wave(frame, k, speed=1):
    """A value from -1 to 1 that comes back to where it began after FRAMES."""
    return math.sin(2 * math.pi * (frame * speed / FRAMES) + k * 2.4)


def flames(p, frame, size, x):
    for k, (y, h, r) in enumerate(TONGUES):
        tall = h * size * (1 + 0.28 * wave(frame, k) + 0.12 * wave(frame, k + 3, 2))
        wide = r * size * (1 - 0.12 * wave(frame, k))
        lean = 0.16 * wave(frame, k + 1.3)
        part = bmesh.new()
        n = 8
        prof = [(0.001, 0), (wide, 0.3), (wide * 0.8, tall * 0.5), (wide * 0.3, tall * 0.82), (0.001, tall)]
        rings = []
        for rr, z in prof:
            off = lean * z + 0.05 * wave(frame, k + z, 2) * z
            if rr < 0.01:
                rings.append([part.verts.new((0, off, z))])
            else:
                rings.append([part.verts.new((rr * math.cos(2 * math.pi * j / n), off + rr * math.sin(2 * math.pi * j / n), z)) for j in range(n)])
        for a, b in zip(rings, rings[1:]):
            for j in range(n):
                j2 = (j + 1) % n
                vs = []
                for v in (a[j % len(a)], a[j2 % len(a)], b[j2 % len(b)], b[j % len(b)]):
                    if v not in vs:
                        vs.append(v)
                part.faces.new(vs)
        p._take(part, C, Matrix.Translation((x, y, 1.35)))


def make_fire(frame):
    def build(p):
        flames(p, frame, 1.0, 1.55)
        for k, (y, z) in enumerate(((1.0, 7.1), (1.45, 6.85))):  # the candles on the mantel
            tip = 0.05 * wave(frame, k + 7)
            part = bmesh.new()
            top = part.verts.new((0, tip, 0.36 + 0.06 * wave(frame, k + 5)))
            bottom = part.verts.new((0, 0, 0))
            ring = [part.verts.new((0.08 * math.cos(2 * math.pi * j / 6), tip * 0.3 + 0.08 * math.sin(2 * math.pi * j / 6), 0.12)) for j in range(6)]
            for j in range(6):
                part.faces.new((bottom, ring[(j + 1) % 6], ring[j]))
                part.faces.new((ring[j], ring[(j + 1) % 6], top))
            p._take(part, C, Matrix.Translation((2.3, y, z)))
    return build


def make_core(frame):
    def build(p):
        flames(p, (frame + 2) % FRAMES, 0.55, 1.75)
    return build


for _f in range(FRAMES):
    PIECES.append(("fire%d" % (_f + 1), make_fire(_f)))
    PIECES.append(("fireCore%d" % (_f + 1), make_core(_f)))


# The spokes of a wheel: five arms and a cap, round its own middle, lying
# across the car (it spins round Y).
@piece("wheelHub")
def _(p):
    p.lathe(0, 0, [(0, -0.07), (0.26, -0.07), (0.26, 0.07), (0, 0.07)], C, n=10,
            matrix=Matrix.Rotation(math.radians(90), 4, "X"))
    for k in range(5):
        arm = bmesh.new()
        bmesh.ops.create_cube(arm, size=1.0)
        bmesh.ops.transform(arm, matrix=Matrix.Diagonal((0.64, 0.1, 0.22, 1)), verts=arm.verts)
        p._take(arm, C, Matrix.Rotation(math.radians(k * 72), 4, "Y") @ Matrix.Translation((0.42, 0, 0)))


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
    COSY["export"](scene, obs, "hablox_anim_set1.fbx")
    bpy.context.window.scene = old
    with open(os.path.join(OUT, "anim_set1.json"), "w") as f:
        json.dump(SET1["data"](obs), f)
    return obs


if __name__ == "__main__":
    run()
