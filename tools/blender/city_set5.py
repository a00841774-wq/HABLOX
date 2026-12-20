# HABLOX city pieces, set 5: the street. An umbrella, a subway entrance, a
# bicycle, a newspaper box and a heap of rubbish bags.
#
# How to use: in Blender's Scripting tab, open this file and press Run.
# It makes its own scene called "HABLOX_City5" and never touches others.
# Same rules as set 1: 1 unit = 1 stud, one plain colour a piece, front +X.

import json
import math
import os
import random

import bmesh
import bpy

HERE = globals().get("HERE") or os.path.dirname(os.path.abspath(__file__))
SET1 = {"__name__": "city_assets", "HERE": HERE}
with open(os.path.join(HERE, "city_assets.py")) as _f:
    exec(compile(_f.read(), "city_assets.py", "exec"), SET1)

SCENE = "HABLOX_City5"
OUT = SET1["OUT"]
COSY, C, WHITE, Piece = SET1["COSY"], SET1["C"], SET1["WHITE"], SET1["Piece"]

PIECES = []


def piece(name):
    def wrap(fn):
        PIECES.append((name, fn))
        return fn
    return wrap


def boxes(p, items):
    """Many sharp boxes (x0, y0, z0, x1, y1, z1) at once."""
    b = bmesh.new()
    for x0, y0, z0, x1, y1, z1 in items:
        v = [b.verts.new(q) for q in ((x0, y0, z0), (x1, y0, z0), (x1, y1, z0), (x0, y1, z0), (x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1))]
        for f in ((3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
            b.faces.new([v[i] for i in f])
    p._take(b, C)


def panes(p, items):
    """Flat shapes; each item is a list of corners."""
    b = bmesh.new()
    for q in items:
        b.faces.new([b.verts.new(v) for v in q])
    p._take(b, C)


def slab(p, pts, y0, y1):
    """A flat shape in (x, z), from y0 to y1."""
    b = bmesh.new()
    a = [b.verts.new((x, y0, z)) for x, z in pts]
    c = [b.verts.new((x, y1, z)) for x, z in pts]
    b.faces.new(a)
    b.faces.new(c[::-1])
    for i in range(len(pts)):
        j = (i + 1) % len(pts)
        b.faces.new((a[j], a[i], c[i], c[j]))
    p._take(b, C)


# -------------------------------------------------------------- umbrella
# Held at (0, 0); the canopy is 4.6 wide and its tip at 4.2.

def canopy(p, odd):
    b = bmesh.new()
    n, rows = 8, 4
    for k in range(n):
        if k % 2 != odd:
            continue
        a0, a1 = 2 * math.pi * k / n, 2 * math.pi * (k + 1) / n
        grid = []
        for r in range(rows + 1):
            t = r / rows
            rad, z = 2.3 * math.sin(t * 1.25) / math.sin(1.25), 4.0 - 1.25 * (1 - math.cos(t * 1.35)) / (1 - math.cos(1.35))
            line = []
            for i in range(5):
                f = i / 4
                a = a0 + (a1 - a0) * f
                pull = 1 - 0.1 * t * math.sin(math.pi * f)
                line.append(b.verts.new((rad * pull * math.cos(a), rad * pull * math.sin(a), z + 0.12 * t * math.sin(math.pi * f))))
            grid.append(line)
        for r in range(rows):
            for i in range(4):
                q = [grid[r][i], grid[r][i + 1], grid[r + 1][i + 1], grid[r + 1][i]]
                b.faces.new(q)
    p._take(b, C)


@piece("umbrellaA")
def _(p):
    canopy(p, 0)


@piece("umbrellaB")
def _(p):
    canopy(p, 1)


@piece("umbrellaPole")
def _(p):
    p.tube([(0, 0, 0), (0, 0, 4.35)], 0.07, C, n=6)
    p.tube([(0, 0, 0.05), (0.04, 0, -0.3), (0.2, 0, -0.42), (0.36, 0, -0.3)], 0.11, C, n=6)


# -------------------------------------------------------- subway entrance
# 11 long along Y, 4.6 across; the steps go down from y = 5 to y = -5.

def step(k):
    y1 = 4.7 - k * 1.05
    return (-1.9, y1 - 1.0, 0.02, 1.9, y1, 0.1)


@piece("subwayStepsA")
def _(p):
    boxes(p, [step(k) for k in range(0, 3)])


@piece("subwayStepsB")
def _(p):
    boxes(p, [step(k) for k in range(3, 6)])


@piece("subwayHole")
def _(p):
    boxes(p, [(-2.0, -5.1, 0, 2.0, 5.0, 0.04), (-1.9, -5.0, 0.04, 1.9, -1.7, 0.1)])


@piece("subwayRail")
def _(p):
    out = [(-2.4, -5.5, 0, -1.95, 5.2, 0.7), (1.95, -5.5, 0, 2.4, 5.2, 0.7), (-2.4, -5.5, 0, 2.4, -5.05, 0.7)]
    for x in (-2.2, 2.2):
        out += [(x - 0.12, -5.4, 3.2, x + 0.12, 5.2, 3.5), (x - 0.08, -5.4, 1.9, x + 0.08, 5.2, 2.05)]
        for k in range(15):
            y = -5.2 + k * 0.72
            out.append((x - 0.06, y - 0.06, 0.6, x + 0.06, y + 0.06, 3.3))
        out.append((x - 0.22, 4.9, 0, x + 0.22, 5.34, 6.4))  # the lamp posts
        out.append((x - 0.22, -5.5, 0, x + 0.22, -5.06, 3.9))
    out += [(-2.2, -5.4, 3.2, 2.2, -5.16, 3.5), (-2.2, 4.98, 5.3, 2.2, 5.26, 5.5)]
    for k in range(6):
        x = -1.8 + k * 0.72
        out.append((x - 0.06, -5.34, 0.6, x + 0.06, -5.22, 3.3))
    boxes(p, out)


@piece("subwayGlobe")
def _(p):
    for x in (-2.2, 2.2):
        p.puff(x - 0.6, 4.52, 6.3, x + 0.6, 5.72, 7.5, C, e=1.0, nu=14, nv=8)


@piece("subwayBoard")
def _(p):
    boxes(p, [(-1.95, 4.9, 4.0, 1.95, 5.34, 5.3)])


# --------------------------------------------------------------- bicycle

@piece("bikeFrame")
def _(p):
    for path in ([(-1.3, 0, 1), (-0.5, 0, 2.5), (0.95, 0, 2.6), (1.35, 0, 1)], [(-1.3, 0, 1), (0, 0, 0.95), (0.95, 0, 2.5)], [(0, 0, 0.95), (-0.6, 0, 2.95)], [(0.95, 0, 2.5), (0.85, 0, 3.2)]):
        p.tube(path, 0.1, C, n=6)


@piece("bikeDark")
def _(p):
    for x in (-1.3, 1.35):
        pts = [(x + 0.95 * math.cos(2 * math.pi * k / 18), 0, 1.02 + 0.95 * math.sin(2 * math.pi * k / 18)) for k in range(19)]
        p.tube(pts, 0.1, C, n=5)
        for k in range(4):
            a = math.pi * k / 4
            p.tube([(x - 0.9 * math.cos(a), 0, 1.02 - 0.9 * math.sin(a)), (x + 0.9 * math.cos(a), 0, 1.02 + 0.9 * math.sin(a))], 0.025, C, n=4)
    p.tube([(0.85, -0.75, 3.35), (0.85, 0, 3.2), (0.85, 0.75, 3.35)], 0.08, C, n=6)
    p.puff(-1.05, -0.28, 2.9, -0.2, 0.28, 3.2, C, e=0.6, nu=12, nv=6)


# ------------------------------------------------- newspaper box and bags

@piece("newsBox")
def _(p):
    p.box(-0.7, -0.8, 1.1, 0.7, 0.8, 3.7, C, bevel=0.12)
    p.box(-0.25, -0.25, 0, 0.25, 0.25, 1.2, C, bevel=0.02)
    p.box(-0.6, -0.6, 0, 0.6, 0.6, 0.18, C, bevel=0.04)


@piece("newsBoxGlass")
def _(p):
    boxes(p, [(0.7, -0.6, 2.1, 0.76, 0.6, 3.4)])


@piece("bags")
def _(p):
    for x, y, z, r, h in ((0, -1.5, 0, 1.05, 1.5), (0.3, 0.3, 0, 1.15, 1.7), (-0.3, 1.9, 0, 0.95, 1.35), (0, -0.6, 1.1, 0.9, 1.3)):
        p.puff(x - r, y - r, z, x + r, y + r, z + h, C, e=0.8, nu=12, nv=7)
        p.lathe(x, y, [(0.28, z + h - 0.15), (0.12, z + h + 0.1), (0.34, z + h + 0.42), (0, z + h + 0.36)], C, n=7)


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
        obs.append(p.finish(scene, ((i % 6) * 16, (i // 6) * 16, 0)))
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
    COSY["export"](scene, obs, "hablox_city_set5.fbx")
    bpy.context.window.scene = old
    with open(os.path.join(OUT, "city_set5.json"), "w") as f:
        json.dump(SET1["data"](obs), f)
    return obs


if __name__ == "__main__":
    run()
