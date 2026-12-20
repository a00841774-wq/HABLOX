# HABLOX city pieces, set 4: New York. House fronts (two brick walk-ups, a
# brownstone, an iron loft, a pre-war block), three stepped towers with their
# own crowns, two glass towers and a plain block to look down on.
#
# How to use: in Blender's Scripting tab, open this file and press Run.
# It makes its own scene called "HABLOX_City4" and never touches others.
#
# Same rules as set 1: 1 unit = 1 stud, every piece is one plain colour so the
# game paints it, stands on z = 0, and its front is +X. A house front hangs on
# the wall x = 0, its middle at y = 0; the towers stand round (0, 0).
# The shapes are our own: no real building is copied.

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

SCENE = "HABLOX_City4"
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


def pane(x, y0, y1, z0, z1, arch=0.0):
    if not arch:
        return [(x, y0, z0), (x, y1, z0), (x, y1, z1), (x, y0, z1)]
    mid, r = (y0 + y1) / 2, (y1 - y0) / 2
    top = [(x, mid + r * math.cos(a), z1 - arch + arch * math.sin(a)) for a in [math.pi * k / 8 for k in range(9)]]
    return [(x, y0, z0), (x, y1, z0)] + top


# ------------------------------------------------------------ house fronts

def front(name, width, floors, ys, half, z0, pitch, high, lintel, seed, lit=0.4, arch=0.0, shop=True):
    rnd = random.Random(seed)
    wins = [(y, z0 + r * pitch) for r in range(floors) for y in ys]
    on = [w for w in wins if rnd.random() < lit]
    top = z0 + floors * pitch

    @piece(name + "Glass")
    def _(p):
        panes(p, [pane(0.14, y - half, y + half, z, z + high, arch) for y, z in wins])

    @piece(name + "Lit")
    def _(p):
        panes(p, [pane(0.2, y - half, y + half, z, z + high, arch) for y, z in on])

    @piece(name + "Frame")
    def _(p):
        out = []
        for y, z in wins:
            t = 0.28
            out += [(0, y - half - t, z, 0.34, y - half, z + high), (0, y + half, z, 0.34, y + half + t, z + high)]
            out += [(0, y - half, z + high * 0.5 - 0.14, 0.3, y + half, z + high * 0.5 + 0.14)]
            if half > 1.8:
                out += [(0, y - 0.12, z, 0.28, y + 0.12, z + high)]
            if not arch:
                out += [(0, y - half - t, z + high - 0.05, 0.34, y + half + t, z + high + t)]
        boxes(p, out)

    @piece(name + "Trim")
    def _(p):
        out = []
        for y, z in wins:
            out.append((0, y - half - 0.6, z - 0.55, 0.75, y + half + 0.6, z))  # the sill
            if lintel == "hood":
                out.append((0, y - half - 0.5, z + high + 0.1, 0.5, y + half + 0.5, z + high + 0.9))
                out.append((0, y - half - 0.8, z + high + 0.9, 0.9, y + half + 0.8, z + high + 1.3))
            elif lintel == "flat":
                out.append((0, y - half - 0.5, z + high + 0.1, 0.4, y + half + 0.5, z + high + 1.0))
                out.append((0, y - 0.35, z + high, 0.6, y + 0.35, z + high + 1.25))
        h = width / 2
        if lintel == "iron":
            # columns stacked floor on floor, a shelf between floors
            edge = [ys[0] - half - 0.6] + [(a + b) / 2 for a, b in zip(ys, ys[1:])] + [ys[-1] + half + 0.6]
            out = []
            for y in edge:
                out.append((0, y - 0.55, 11.4, 0.9, y + 0.55, top))
                for r in range(floors):
                    z = z0 + r * pitch
                    out.append((0, y - 0.8, z + high - 0.5, 1.15, y + 0.8, z + high + 0.1))
                    out.append((0, y - 0.8, z - 0.6, 1.15, y + 0.8, z))
            for r in range(floors):
                z = z0 + r * pitch
                out.append((0, -h, z + high + 0.5, 0.6, h, z + high + 1.6))
                out.append((0, -h, z + high + 1.6, 1.3, h, z + high + 2.0))
        if lintel == "block":
            out.append((0, -h, z0 + 2 * pitch - 1.7, 0.7, h, z0 + 2 * pitch - 1.0))
            out.append((0, -h, top - pitch - 1.7, 0.7, h, top - pitch - 1.0))
        out.append((0, -h, 10.9, 0.8, h, 11.7))  # the ledge over the shops
        boxes(p, out)

    if shop:
        @piece(name + "Shop")
        def _(p):
            h = width / 2
            out = [(0, -h + 0.4, 0, 0.7, h - 0.4, 1.8), (0, -h + 0.4, 8.6, 1.0, h - 0.4, 10.6)]
            for y in (-h + 0.4, -h + 6.6, -1.7, 1.1, h - 7.2, h - 1.0):
                out.append((0, y, 0, 0.9, y + 0.6, 8.8))
            boxes(p, out)

        @piece(name + "ShopGlass")
        def _(p):
            h = width / 2
            panes(p, [pane(0.4, -h + 0.8, h - 0.8, 1.6, 8.7)])

        @piece(name + "Awning")
        def _(p):
            # two slanting awnings with a scalloped edge, the door between
            h = width / 2
            b = bmesh.new()
            for y0, y1 in ((-h + 0.8, -1.9), (1.9, h - 0.8)):
                q = [b.verts.new(v) for v in ((0.9, y0, 9.2), (4.4, y0, 7.2), (4.4, y1, 7.2), (0.9, y1, 9.2), (0.9, y0, 7.2), (0.9, y1, 7.2))]
                b.faces.new((q[0], q[1], q[2], q[3]))
                b.faces.new((q[0], q[4], q[1]))
                b.faces.new((q[3], q[2], q[5]))
                n = max(3, int((y1 - y0) / 1.2))
                for k in range(n):
                    a, c = y0 + (y1 - y0) * k / n, y0 + (y1 - y0) * (k + 1) / n
                    m = (a + c) / 2
                    b.faces.new([b.verts.new(v) for v in ((4.4, a, 7.2), (4.4, a + 0.1, 6.6), (4.4, m, 6.35), (4.4, c - 0.1, 6.6), (4.4, c, 7.2))])
            p._take(b, C)
    return top


def cornice(name, width, z, kind):
    @piece(name + "Cornice")
    def _(p):
        h = width / 2
        if kind == "brackets":
            out = [(0, -h, z, 0.6, h, z + 2.6), (0, -h, z + 2.6, 2.4, h, z + 3.2), (0, -h, z + 3.2, 2.9, h, z + 3.9)]
            n = int(width / 2.6)
            for k in range(n + 1):
                y = -h + 0.5 + (width - 1) * k / n
                out += [(0, y - 0.3, z + 0.5, 1.3, y + 0.3, z + 2.6), (1.3, y - 0.3, z + 1.6, 2.1, y + 0.3, z + 2.6)]
            if width < 25:
                out += [(0, -2.4, z + 3.9, 1.6, 2.4, z + 5.1), (0, -1.5, z + 5.1, 1.4, 1.5, z + 5.9)]
        elif kind == "steps":
            # brick teeth under a low stepped wall
            out = [(0, -h, z, 0.5, h, z + 0.6), (0, -h, z + 1.8, 1.0, h, z + 2.6)]
            n = int(width / 1.6)
            for k in range(n):
                y = -h + 0.4 + (width - 0.8) * (k + 0.5) / n
                out.append((0, y - 0.35, z + 0.6, 0.8, y + 0.35, z + 1.8))
            out += [(-0.9, -h, z + 2.6, 0.4, h, z + 3.6), (-0.9, -h * 0.45, z + 3.6, 0.4, h * 0.45, z + 5.0), (-1.1, -h * 0.48, z + 5.0, 0.6, h * 0.48, z + 5.5)]
        else:
            out = [(0, -h, z, 0.5, h, z + 1.2), (0, -h, z + 1.2, 1.2, h, z + 1.8), (0, -h, z + 1.8, 2.0, h, z + 2.6)]
            n = int(width / 1.5)
            for k in range(n):
                y = -h + (width) * (k + 0.5) / n
                out.append((0, y - 0.35, z + 0.5, 0.9, y + 0.35, z + 1.2))
        boxes(p, out)


cornice("nyWalkA", 24, front("nyWalkA", 24, 5, (-9, -3, 3, 9), 1.55, 12.6, 8, 5.2, "hood", 1), "brackets")
cornice("nyWalkB", 24, front("nyWalkB", 24, 4, (-9, -3, 3, 9), 1.5, 12.6, 8, 5.0, "flat", 2), "steps")
cornice("nyLoft", 30, front("nyLoft", 30, 5, (-12, -6, 0, 6, 12), 2.3, 12.6, 9, 6.6, "iron", 3, 0.3, arch=1.6), "dentils")
cornice("nyFlats", 28, front("nyFlats", 28, 10, (-10.8, -7, -1.9, 1.9, 7, 10.8), 1.35, 12.6, 8, 5.0, "block", 4, 0.38), "dentils")
cornice("nyBrown", 20, front("nyBrown", 20, 3, (-6.4, 0, 6.4), 1.5, 13.6, 8.4, 5.8, "hood", 5, 0.45, shop=False), "brackets")


@piece("nyBrownStoop")
def _(p):
    # the high front steps, the door's surround and the garden wall
    out = []
    for k in range(6):
        out.append((0, -9.2, 0, 7.6 - k * 1.05, -3.6, 0.75 * (k + 1)))
    for y in (-9.8, -3.6):
        out += [(0, y, 0, 2.4, y + 0.6, 5.4), (2.4, y, 0, 8.2, y + 0.6, 1.2)]
    out += [(0, -9.3, 4.5, 0.7, -8.4, 11.2), (0, -4.4, 4.5, 0.7, -3.5, 11.2), (0, -9.8, 11.2, 1.8, -3.0, 12.0)]
    out += [(5.4, -3.0, 0, 5.8, 10, 1.4)]
    boxes(p, out)


@piece("nyBrownDoor")
def _(p):
    boxes(p, [(0, -8.4, 4.5, 0.25, -6.5, 10.4), (0, -6.3, 4.5, 0.25, -4.4, 10.4)])


@piece("nyBrownIron")
def _(p):
    out = []
    for y in (-9.5, -3.3):
        for k in range(6):
            x = 7.6 - k * 1.05
            z = 0.75 * (k + 1)
            out.append((x - 0.08, y - 0.08, 0.6, x + 0.08, y + 0.08, z + 2.6))
            if k:
                out.append((x, y - 0.1, z + 2.4, x + 1.05, y + 0.1, z + 2.65))
    for k in range(12):
        y = -2.6 + k * 1.1
        out.append((5.52, y - 0.08, 1.4, 5.68, y + 0.08, 3.4))
    out.append((5.5, -3.0, 3.0, 5.7, 10, 3.2))
    boxes(p, out)


@piece("nyBrownLow")
def _(p):
    # the parlour windows beside the door and the garden flat's below
    panes(p, [pane(0.16, y - 1.5, y + 1.5, 5, 11) for y in (0.4, 6.4)] + [pane(0.16, y - 1.5, y + 1.5, 1.2, 3.8) for y in (0.4, 6.4)])


# ---------------------------------------------------------------- towers

def sides(hx, hy):
    """For each wall: how far out, half its width, and a turn."""
    return ((hx, hy, 0), (hy, hx, 1), (hx, hy, 2), (hy, hx, 3))


def spin(v, k):
    x, y, z = v
    return ((x, y, z), (-y, x, z), (-x, -y, z), (y, -x, z))[k]


def turned(box, k):
    a, b = spin(box[:3], k), spin(box[3:], k)
    return tuple(min(a[i], b[i]) for i in range(3)) + tuple(max(a[i], b[i]) for i in range(3))


def stepped(name, tiers, seed, pier=5.0, floor=7.0, lit=0.4, rows=False):
    rnd = random.Random(seed)
    glass, dark, piers, on = [], [], [], []
    for n, (hx, hy, z0, z1) in enumerate(tiers):
        base = 12 if n == 0 else z0 + 1.5
        count = max(1, int((z1 - 1.5 - base) / floor))
        for out, half, k in sides(hx, hy):
            cols = max(2, int(round((2 * half - 1.6) / pier)))
            step = (2 * half - 1.6) / cols
            for c in range(cols + 1):
                y = -half + 0.8 + c * step
                piers.append(turned((out, y - 0.7, z0, out + 0.7, y + 0.7, z1 + 0.9), k))
            for c in range(cols):
                y = -half + 0.8 + (c + 0.5) * step
                w = step / 2 - 0.9
                dark.append([spin(v, k) for v in pane(out + 0.12, y - step / 2 + 0.7, y + step / 2 - 0.7, base - 1, base + count * floor)])
                for r in range(count):
                    z = base + r * floor
                    glass.append([spin(v, k) for v in pane(out + 0.2, y - w, y + w, z, z + floor * 0.62)])
            for r in range(count):
                whole = rnd.random() < lit
                for c in range(cols):
                    if (whole and rnd.random() < 0.85) if rows else rnd.random() < lit:
                        y = -half + 0.8 + (c + 0.5) * step
                        w = step / 2 - 0.9
                        z = base + r * floor
                        on.append([spin(v, k) for v in pane(out + 0.28, y - w, y + w, z, z + floor * 0.62)])
        hx2, hy2 = hx - 0.3, hy - 0.3
        dark.append([(-hx2, -hy2, z1 + 0.06), (hx2, -hy2, z1 + 0.06), (hx2, hy2, z1 + 0.06), (-hx2, hy2, z1 + 0.06)])

    @piece(name + "Body")
    def _(p):
        out = [(-a, -b, z0, a, b, z1) for a, b, z0, z1 in tiers] + piers
        for a, b, z0, z1 in tiers:  # a low wall round each terrace
            out += [(-a, -b, z1, a, -b + 0.7, z1 + 1.3), (-a, b - 0.7, z1, a, b, z1 + 1.3), (-a, -b, z1, -a + 0.7, b, z1 + 1.3), (a - 0.7, -b, z1, a, b, z1 + 1.3)]
        a, b = tiers[0][0], tiers[0][1]
        out.append((-a - 0.9, -b - 0.9, 0, a + 0.9, b + 0.9, 3))
        out.append((-a - 0.9, -b - 0.9, 9.6, a + 0.9, b + 0.9, 10.8))
        boxes(p, out)

    @piece(name + "Dark")
    def _(p):
        panes(p, dark)

    @piece(name + "Glass")
    def _(p):
        panes(p, glass)

    @piece(name + "Lit")
    def _(p):
        panes(p, on)


stepped("nyDecoA", [(21, 21, 0, 62), (16.5, 16.5, 62, 92), (12, 12, 92, 132), (8.5, 8.5, 132, 146)], 11)
stepped("nyDecoB", [(21, 18, 0, 48), (17, 14, 48, 70), (13, 11, 70, 118)], 12)
stepped("nyDecoC", [(20, 20, 0, 40), (15, 15, 40, 100), (11, 11, 100, 114)], 13)


@piece("nyDecoACrown")
def _(p):
    # a fan: fins that rise to the middle, on all four sides
    out = []
    for k in range(4):
        for i in range(-4, 5):
            h = 15 * math.cos(i / 4 * 1.2)
            out.append(turned((7.4, i * 1.8 - 0.5, 147, 8.6, i * 1.8 + 0.5, 147 + h), k))
    for i, (r, z) in enumerate(((7, 152), (5.2, 157), (3.4, 162), (1.8, 168))):
        out.append((-r, -r, 147 if i == 0 else z - 6, r, r, z))
    boxes(p, out)
    p.lathe(0, 0, [(1.1, 168), (0.6, 178), (0.12, 196), (0, 196)], C, n=8)


@piece("nyDecoAGlow")
def _(p):
    out = []
    for k in range(4):
        for i in range(-3, 3):
            h = 15 * math.cos((abs(i + 0.5) + 0.5) / 4 * 1.2) - 1.5
            out.append([spin(v, k) for v in pane(7.6, i * 1.8 + 0.55, i * 1.8 + 1.25, 148, 147 + h)])
    panes(p, out)


@piece("nyDecoBCrown")
def _(p):
    # rings stacked like a top
    p.lathe(0, 0, [(0, 119), (9.5, 119), (9.5, 122), (8, 122), (8, 126), (8.8, 126), (8.8, 128), (6.4, 128), (6.4, 132), (7.2, 132), (7.2, 134), (4.6, 134), (4.6, 138), (5.2, 138), (5.2, 140), (2.2, 143), (0.7, 148), (0.15, 162), (0, 162)], C, n=20)


@piece("nyDecoBGlow")
def _(p):
    p.lathe(0, 0, [(8.2, 122.6), (8.2, 125.6)], C, n=20)
    p.lathe(0, 0, [(6.6, 128.6), (6.6, 131.6)], C, n=20)
    p.lathe(0, 0, [(4.8, 134.6), (4.8, 137.6)], C, n=20)


@piece("nyDecoCCrown")
def _(p):
    # a lantern house with a keyhole on each side, under a steep copper roof
    out = [(-8, -8, 115, 8, 8, 133)]
    for k in range(4):
        out += [turned((8, -8.6, 115, 8.8, -6.4, 136), k), turned((8, 6.4, 115, 8.8, 8.6, 136), k)]
    boxes(p, out)
    b = bmesh.new()
    low = [b.verts.new(v) for v in ((-9.2, -9.2, 133), (9.2, -9.2, 133), (9.2, 9.2, 133), (-9.2, 9.2, 133))]
    mid = [b.verts.new(v) for v in ((-5.4, -5.4, 145), (5.4, -5.4, 145), (5.4, 5.4, 145), (-5.4, 5.4, 145))]
    tip = b.verts.new((0, 0, 163))
    b.faces.new(low[::-1])
    for i in range(4):
        j = (i + 1) % 4
        b.faces.new((low[i], low[j], mid[j], mid[i]))
        b.faces.new((mid[i], mid[j], tip))
    p._take(b, C)
    p.lathe(0, 0, [(0.5, 161), (0.12, 172), (0, 172)], C, n=6)


@piece("nyDecoCGlow")
def _(p):
    out = []
    for k in range(4):
        hole = [(8.12, 3 * math.cos(a), 127 + 3 * math.sin(a)) for a in [math.radians(-60 + 300 * i / 14) for i in range(15)]]
        out.append([spin(v, k) for v in hole + [(8.12, -2.4, 117), (8.12, 2.4, 117)]])
    panes(p, out)


def sheer(name, hx, hy, high, seed, floor=7.0, lit=0.3):
    """A glass tower: a band of glass on every floor, thin bars down it."""
    rnd = random.Random(seed)
    count = int((high - 12) / floor)

    @piece(name + "Body")
    def _(p):
        boxes(p, [(-hx, -hy, 0, hx, hy, high), (-hx - 0.4, -hy - 0.4, high - 4.5, hx + 0.4, hy + 0.4, high + 1.2), (-hx * 0.6, -hy * 0.5, high, hx * 0.5, hy * 0.6, high + 7)])

    @piece(name + "Glass")
    def _(p):
        out = []
        for d, half, k in sides(hx, hy):
            for r in range(count):
                z = 9 + r * floor
                out.append([spin(v, k) for v in pane(d + 0.12, -half + 0.4, half - 0.4, z, z + floor * 0.68)])
        panes(p, out)

    @piece(name + "Trim")
    def _(p):
        out = []
        for d, half, k in sides(hx, hy):
            n = max(3, int(half * 2 / 4))
            for c in range(n + 1):
                y = -half + 2 * half * c / n
                out.append(turned((d, y - 0.15, 8, d + 0.4, y + 0.15, high - 4.5), k))
        boxes(p, out)

    @piece(name + "Lit")
    def _(p):
        out = []
        for d, half, k in sides(hx, hy):
            n = max(3, int(half * 2 / 4))
            for r in range(count):
                if rnd.random() < lit:
                    a = rnd.randint(0, n // 2)
                    b = rnd.randint(a + 1, n)
                    for c in range(a, b):
                        y0, y1 = -half + 2 * half * c / n + 0.3, -half + 2 * half * (c + 1) / n - 0.3
                        out.append([spin(v, k) for v in pane(d + 0.2, y0, y1, 9 + r * floor, 9 + (r + 0.68) * floor)])
        panes(p, out)


sheer("nyGlassA", 18, 13, 150, 21)
sheer("nyGlassB", 8, 8, 190, 22, lit=0.35)


def lowBlock(name, hx, hy, floors, cols, seed):
    """A whole brick house with windows all round, to look down on."""
    rnd = random.Random(seed)
    high = 12 + floors * 8 + 2
    wins = []
    for d, half, k in sides(hx, hy):
        step = 2 * (half - 1.5) / cols
        wins += [(d, -half + 1.5 + (c + 0.5) * step, 12.6 + r * 8, k) for r in range(floors) for c in range(cols)]

    @piece(name + "Body")
    def _(p):
        boxes(p, [(-hx, -hy, 0, hx, hy, high - 0.6)])

    @piece(name + "Trim")
    def _(p):
        out = [turned((d, y - 2, z + 5.1, d + 0.5, y + 2, z + 6.1), k) for d, y, z, k in wins]
        out += [turned((d, y - 2, z - 0.6, d + 0.6, y + 2, z), k) for d, y, z, k in wins]
        a, b = hx + 1.2, hy + 1.2
        for t in ((-a, -b, high, a, -b + 2.2, high + 2.6), (-a, b - 2.2, high, a, b, high + 2.6), (-a, -b, high, -a + 2.2, b, high + 2.6), (a - 2.2, -b, high, a, b, high + 2.6)):
            out.append(t)
        out.append((-hx - 0.5, -hy - 0.5, 10.6, hx + 0.5, hy + 0.5, 11.4))
        boxes(p, out)

    @piece(name + "Dark")
    def _(p):
        # roof, and the glass of the shops
        out = [[(-hx, -hy, high + 0.3), (hx, -hy, high + 0.3), (hx, hy, high + 0.3), (-hx, hy, high + 0.3)]]
        out += [[spin(v, k) for v in pane(d + 0.15, y - 1.5, y + 1.5, z, z + 5)] for d, y, z, k in wins]
        panes(p, out)

    @piece(name + "Lit")
    def _(p):
        out = [[spin(v, k) for v in pane(d + 0.25, y - 1.5, y + 1.5, z, z + 5)] for d, y, z, k in wins if rnd.random() < 0.4]
        for d, half, k in sides(hx, hy):
            out.append([spin(v, k) for v in pane(d + 0.2, -half + 2, half - 2, 2, 8.4)])
        panes(p, out)


lowBlock("nyBlockA", 20, 20, 5, 6, 31)
lowBlock("nyBlockB", 16, 21, 4, 5, 32)


@piece("stairHouse")
def _(p):
    # the little house on a roof where the stairs come out
    b = bmesh.new()
    s = [(-4, 0), (4, 0), (4, 7.5), (1, 7.5), (-4, 3)]
    a = [b.verts.new((x, -2.6, z)) for x, z in s]
    c = [b.verts.new((x, 2.6, z)) for x, z in s]
    b.faces.new(a)
    b.faces.new(c[::-1])
    for i in range(5):
        j = (i + 1) % 5
        b.faces.new((a[j], a[i], c[i], c[j]))
    p._take(b, C)


@piece("stairHouseDark")
def _(p):
    boxes(p, [(4, -1.4, 0, 4.2, 1.4, 5.6), (0.8, -3.0, 7.5, 4.5, 3.0, 8.0)])


@piece("steamStack")
def _(p):
    p.lathe(0, 0, [(1.5, 0), (1.5, 0.5), (0.95, 0.9), (0.95, 8), (1.1, 8), (1.1, 8.4), (0.8, 8.4)], C, n=14)


@piece("steamStackBands")
def _(p):
    for z in (1.6, 3.9, 6.2):
        p.lathe(0, 0, [(1.0, z), (1.0, z + 1.1)], C, n=14)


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
        obs.append(p.finish(scene, ((i % 8) * 60, (i // 8) * 60, 0)))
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
    COSY["export"](scene, obs, "hablox_city_set4.fbx")
    bpy.context.window.scene = old
    with open(os.path.join(OUT, "city_set4.json"), "w") as f:
        json.dump(SET1["data"](obs), f)
    return obs


if __name__ == "__main__":
    run()
