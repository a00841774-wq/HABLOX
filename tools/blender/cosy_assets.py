# HABLOX cosy furniture and room pieces, built from code inside Blender.
#
# How to use: in Blender's Scripting tab, open this file and press Run.
# It makes its own scene called "HABLOX_Cosy" and never touches other scenes.
#
# 1 Blender unit = 1 stud. A piece faces +X. (x, y) here are studs from the
# corner of the piece's first tile, y pointing the same way as tile y in the
# game, so it is flipped when it goes into Blender (which is right-handed).

import math
import os
import random

import bmesh
import bpy
from mathutils import Matrix, Vector

SCENE = "HABLOX_Cosy"
OUT = os.path.expanduser("~/Desktop/HABLOX-assets")
PIX = 0.2  # studs per art pixel, same as World3D.PIXEL

# Palette (warm and a little faded, like a lived-in lounge)
OAK = 0xC98A4B
OAK_LIGHT = 0xDDA463
WALNUT = 0x7C4A2A
WALNUT_DARK = 0x5A3320
CREAM = 0xF6E7C8
RED = 0xC9463D
RED_DARK = 0x9C302E
TEAL = 0x3FA79B
TEAL_DARK = 0x2B7F78
MUSTARD = 0xEDB33F
CORAL = 0xE97F5F
BRASS = 0xD9A441
TERRA = 0xC4683F
TERRA_DARK = 0xA04F2E
SOIL = 0x4A3222
LEAF = 0x4F9D4B
LEAF_LIGHT = 0x79BF59
LEAF_DARK = 0x35773E
PLUM = 0x7B4B94
PLUM_DARK = 0x56336E
LILAC = 0xBFA3D9
WHITE = 0xF8F4EA
PINK = 0xF08FA8
SKY = 0x7FB4D6


# ---------------------------------------------------------------- materials

def srgb(c):
    c /= 255.0
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def rgb(h, f=1.0):
    return tuple(min(srgb(v) * f, 1.0) for v in ((h >> 16) & 255, (h >> 8) & 255, h & 255)) + (1.0,)


def material(color, style="plain", axis="z"):
    """Colours snapped to a 0.2 stud grid (pixel look), darkened in corners
    and lightened on edges. Everything goes to Emission so it can be baked."""
    name = "hx_%06x_%s_%s" % (color, style, axis)
    m = bpy.data.materials.get(name)
    if m:
        return m
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    N, L = nt.nodes.new, nt.links.new

    def math_node(op, a, b):
        n = N("ShaderNodeMath")
        n.operation = op
        for i, v in enumerate((a, b)):
            if isinstance(v, (int, float)):
                n.inputs[i].default_value = v
            else:
                L(v, n.inputs[i])
        return n.outputs[0]

    coord = N("ShaderNodeTexCoord")
    off = N("ShaderNodeVectorMath")
    off.operation = "ADD"
    off.inputs[1].default_value = (0.0137, 0.0171, 0.0113)
    L(coord.outputs["Object"], off.inputs[0])
    snap = N("ShaderNodeVectorMath")
    snap.operation = "SNAP"
    step = [PIX, PIX, PIX]
    if style == "wood":
        step["xyz".index(axis)] = PIX * 5
    snap.inputs[1].default_value = step
    L(off.outputs[0], snap.inputs[0])

    noise = N("ShaderNodeTexWhiteNoise")
    noise.noise_dimensions = "3D"
    L(snap.outputs[0], noise.inputs["Vector"])
    ramp = N("ShaderNodeValToRGB")
    ramp.color_ramp.interpolation = "CONSTANT"
    shades = {
        "wood": ((0.0, 0.80), (0.22, 0.92), (0.55, 1.0), (0.85, 1.12)),
        "fabric": ((0.0, 0.88), (0.25, 1.0), (0.8, 1.09)),
        "leaf": ((0.0, 0.84), (0.3, 1.0), (0.75, 1.16)),
        "plain": ((0.0, 0.96), (0.3, 1.0), (0.85, 1.04)),
    }[style]
    els = ramp.color_ramp.elements
    while len(els) < len(shades):
        els.new(0.5)
    for el, (pos, f) in zip(els, shades):
        el.position = pos
        el.color = rgb(color, f)
    L(noise.outputs["Value"], ramp.inputs["Fac"])

    ao = N("ShaderNodeAmbientOcclusion")
    ao.samples = 16
    ao.inputs["Distance"].default_value = 1.4
    shade = math_node("ADD", math_node("MULTIPLY", math_node("POWER", ao.outputs["AO"], 1.3), 0.55), 0.45)

    # Edge highlight: where a rounded normal differs from the real one.
    bev = N("ShaderNodeBevel")
    bev.samples = 4
    bev.inputs["Radius"].default_value = 0.07
    geo = N("ShaderNodeNewGeometry")
    dot = N("ShaderNodeVectorMath")
    dot.operation = "DOT_PRODUCT"
    L(bev.outputs[0], dot.inputs[0])
    L(geo.outputs["Normal"], dot.inputs[1])
    edge = math_node("MULTIPLY", math_node("SUBTRACT", 1.0, dot.outputs["Value"]), 0.9)
    total = math_node("ADD", shade, math_node("MULTIPLY", edge, shade))

    mul = N("ShaderNodeVectorMath")
    mul.operation = "SCALE"
    L(ramp.outputs["Color"], mul.inputs[0])
    L(total, mul.inputs["Scale"])
    em = N("ShaderNodeEmission")
    L(mul.outputs[0], em.inputs["Color"])
    out = N("ShaderNodeOutputMaterial")
    L(em.outputs[0], out.inputs["Surface"])
    m.diffuse_color = rgb(color)
    return m


def wood(c, axis="z"):
    return (c, "wood", axis)


def fabric(c):
    return (c, "fabric", "z")


def leafy(c):
    return (c, "leaf", "z")


def plain(c):
    return (c, "plain", "z")


# ------------------------------------------------------------ mesh builder

class Piece:
    def __init__(self, name, res=1024, plain_color=None):
        self.name, self.res, self.plain_color = name, res, plain_color
        self.bm = bmesh.new()
        self.mats = []

    def _mat(self, spec):
        if spec not in self.mats:
            self.mats.append(spec)
        return self.mats.index(spec)

    def _take(self, part, spec, matrix=None):
        """Copies a small bmesh into this piece."""
        if matrix is not None:
            bmesh.ops.transform(part, matrix=matrix, verts=part.verts)
        # game y -> Blender -y (mirrors, so faces are turned back around)
        bmesh.ops.transform(part, matrix=Matrix.Diagonal((1, -1, 1, 1)), verts=part.verts)
        bmesh.ops.recalc_face_normals(part, faces=part.faces)
        idx = self._mat(spec)
        remap = {v: self.bm.verts.new(v.co) for v in part.verts}
        for f in part.faces:
            nf = self.bm.faces.new([remap[v] for v in f.verts])
            nf.material_index = idx
            nf.smooth = True
        part.free()

    def box(self, x0, y0, z0, x1, y1, z1, spec, bevel=0.08, seg=2, rot=None):
        p = bmesh.new()
        bmesh.ops.create_cube(p, size=1.0)
        size = Vector((x1 - x0, y1 - y0, z1 - z0))
        mid = Vector(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2))
        bmesh.ops.transform(p, matrix=Matrix.Diagonal((*size, 1)), verts=p.verts)
        b = min(bevel, min(size) * 0.45)
        if b > 0.005:
            bmesh.ops.bevel(p, geom=p.edges[:], offset=b, segments=seg, profile=0.5, affect="EDGES")
        mat = Matrix.Translation(mid)
        if rot:
            mat = mat @ Matrix.Rotation(math.radians(rot[1]), 4, rot[0])
        self._take(p, spec, mat)

    def puff(self, x0, y0, z0, x1, y1, z1, spec, e=0.38, rot=None, nu=24, nv=12):
        """A soft pillow shape (superellipsoid) filling the given box."""
        p = bmesh.new()

        def pw(v):
            return math.copysign(abs(v) ** e, v)

        a, b, c = (x1 - x0) / 2, (y1 - y0) / 2, (z1 - z0) / 2
        rings = []
        for i in range(1, nv):
            t = -math.pi / 2 + math.pi * i / nv
            rings.append([
                p.verts.new((a * pw(math.cos(t)) * pw(math.cos(2 * math.pi * j / nu)),
                             b * pw(math.cos(t)) * pw(math.sin(2 * math.pi * j / nu)),
                             c * pw(math.sin(t))))
                for j in range(nu)])
        for r0, r1 in zip(rings, rings[1:]):
            for j in range(nu):
                k = (j + 1) % nu
                p.faces.new((r0[j], r0[k], r1[k], r1[j]))
        lo, hi = p.verts.new((0, 0, -c)), p.verts.new((0, 0, c))
        for j in range(nu):
            k = (j + 1) % nu
            p.faces.new((lo, rings[0][k], rings[0][j]))
            p.faces.new((hi, rings[-1][j], rings[-1][k]))
        mat = Matrix.Translation(((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2))
        if rot:
            for axis, deg in (rot if isinstance(rot[0], tuple) else (rot,)):
                mat = mat @ Matrix.Rotation(math.radians(deg), 4, axis)
        self._take(p, spec, mat)

    def lathe(self, cx, cy, profile, spec, n=20, matrix=None):
        """Spins (radius, z) points around the upright axis at (cx, cy)."""
        p = bmesh.new()
        rings = []
        for r, z in profile:
            if r < 1e-4:
                rings.append([p.verts.new((0, 0, z))])
            else:
                rings.append([p.verts.new((r * math.cos(2 * math.pi * j / n), r * math.sin(2 * math.pi * j / n), z)) for j in range(n)])
        for a, b in zip(rings, rings[1:]):
            for j in range(n):
                k = (j + 1) % n
                vs = []
                for v in (a[j % len(a)], a[k % len(a)], b[k % len(b)], b[j % len(b)]):
                    if v not in vs:
                        vs.append(v)
                if len(vs) > 2:
                    p.faces.new(vs)
        for ring in (rings[0], rings[-1]):
            if len(ring) > 1 and profile[0] != profile[-1]:
                p.faces.new(ring)
        m = Matrix.Translation((cx, cy, 0))
        self._take(p, spec, m @ matrix if matrix is not None else m)

    def tube(self, pts, r, spec, n=8):
        """A round bar through a list of points."""
        p = bmesh.new()
        pts = [Vector(q) for q in pts]
        rings = []
        for i, q in enumerate(pts):
            d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
            side = d.cross(Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((1, 0, 0))).normalized()
            up = side.cross(d)
            rings.append([p.verts.new(q + (side * math.cos(2 * math.pi * j / n) + up * math.sin(2 * math.pi * j / n)) * r) for j in range(n)])
        for a, b in zip(rings, rings[1:]):
            for j in range(n):
                k = (j + 1) % n
                p.faces.new((a[j], a[k], b[k], b[j]))
        p.faces.new(rings[0])
        p.faces.new(rings[-1])
        self._take(p, spec)

    def leaf(self, base, yaw, length, width, rise, droop, spec, n=6):
        """One curved leaf with a fold down the middle and some thickness."""
        p = bmesh.new()
        d = Vector((math.cos(yaw), math.sin(yaw), 0))
        s = Vector((-d.y, d.x, 0))
        base = Vector(base)
        top, bot = [], []
        for i in range(n + 1):
            t = i / n
            c = base + d * (length * t) + Vector((0, 0, rise * t - droop * t * t))
            w = width * math.sin(math.pi * min(t * 0.86 + 0.1, 1.0)) ** 0.8 * 0.5
            if i == n:
                w = 0.02
            top.append([p.verts.new(c + s * w + Vector((0, 0, w * 0.35))), p.verts.new(c + Vector((0, 0, 0.04))), p.verts.new(c - s * w + Vector((0, 0, w * 0.35)))])
            bot.append([p.verts.new(v.co - Vector((0, 0, 0.07))) for v in top[-1]])
        for i in range(n):
            for k in range(2):
                p.faces.new((top[i][k], top[i][k + 1], top[i + 1][k + 1], top[i + 1][k]))
                p.faces.new((bot[i][k], bot[i + 1][k], bot[i + 1][k + 1], bot[i][k + 1]))
            p.faces.new((top[i][0], top[i + 1][0], bot[i + 1][0], bot[i][0]))
            p.faces.new((top[i][2], bot[i][2], bot[i + 1][2], top[i + 1][2]))
        for i in (0, n):
            p.faces.new((top[i][0], top[i][1], bot[i][1], bot[i][0]))
            p.faces.new((top[i][1], top[i][2], bot[i][2], bot[i][1]))
        self._take(p, spec)

    def ring(self, cx, cy, z, radius, half_w, half_h, spec, n=56):
        """A flat rope ring (one round of a braided rug)."""
        prof = [(radius + half_w * math.cos(a), z + half_h * math.sin(a)) for a in [2 * math.pi * k / 8 for k in range(9)]]
        prof[-1] = prof[0]
        self.lathe(cx, cy, prof, spec, n=n)

    def finish(self, scene, at):
        me = bpy.data.meshes.new(self.name)
        bmesh.ops.remove_doubles(self.bm, verts=self.bm.verts, dist=1e-5)
        bmesh.ops.triangulate(self.bm, faces=[f for f in self.bm.faces if len(f.verts) > 4])
        self.bm.to_mesh(me)
        self.bm.free()
        for spec in self.mats:
            me.materials.append(material(*spec))
        ob = bpy.data.objects.new(self.name, me)
        ob["res"] = self.res
        if self.plain_color is not None:
            ob["plain"] = self.plain_color
        ob.location = at
        scene.collection.objects.link(ob)
        return ob


# --------------------------------------------------------------- furniture

def turned_leg(p, x, y, h, spec, r=0.17):
    p.lathe(x, y, [(r * 0.75, 0), (r * 0.95, 0.12), (r * 0.8, 0.3), (r * 1.15, h * 0.45), (r * 0.85, h * 0.6), (r * 1.3, h * 0.72), (r * 1.3, h)], spec, n=12)


def make_chair():
    p = Piece("chair")
    for x, y in ((0.95, 0.95), (0.95, 3.05), (3.05, 0.95), (3.05, 3.05)):
        turned_leg(p, x, y, 1.65, wood(WALNUT))
    p.box(0.75, 0.75, 1.55, 3.25, 3.25, 1.95, wood(OAK, "y"), 0.12)
    p.tube([(0.95, 0.95, 0.7), (3.05, 0.95, 0.7)], 0.08, wood(WALNUT, "x"))
    p.tube([(0.95, 3.05, 0.7), (3.05, 3.05, 0.7)], 0.08, wood(WALNUT, "x"))
    p.puff(0.8, 0.72, 1.85, 3.32, 3.28, 2.6, fabric(RED))
    p.puff(0.74, 0.66, 2.1, 3.38, 3.34, 2.3, fabric(RED_DARK), e=0.25)
    for x, y in ((1.65, 1.5), (1.65, 2.5), (2.5, 1.5), (2.5, 2.5)):
        p.puff(x - 0.09, y - 0.09, 2.5, x + 0.09, y + 0.09, 2.66, fabric(CREAM), e=1, nu=8, nv=6)
    # Back: two posts with little knobs, a curved top and a soft pad.
    for y in (0.86, 3.14):
        p.tube([(0.95, y, 1.7), (0.85, y, 3.6), (0.62, y, 6.0)], 0.16, wood(OAK), n=10)
        p.lathe(0.6, y, [(0, 6.42), (0.13, 6.36), (0.2, 6.2), (0.13, 6.04), (0.1, 5.9)][::-1], wood(WALNUT), n=12)
    arc = [(0.66 - 0.06 * math.sin(math.pi * i / 10), 0.86 + 2.28 * i / 10, 5.6 + 0.42 * math.sin(math.pi * i / 10)) for i in range(11)]
    p.tube(arc, 0.2, wood(OAK, "y"), n=10)
    p.tube([(0.84, 0.86, 3.2), (0.84, 3.14, 3.2)], 0.12, wood(OAK, "y"))
    p.puff(0.58, 1.08, 3.3, 1.12, 2.92, 5.72, fabric(RED), rot=("Y", -6))
    for y in (1.6, 2.4):
        for z in (4.1, 4.9):
            p.puff(1.0 - (z - 4) * 0.1, y - 0.09, z - 0.09, 1.2 - (z - 4) * 0.1, y + 0.09, z + 0.09, fabric(CREAM), e=1, nu=8, nv=6)
    return p


def make_sofa():
    p = Piece("sofa")
    for x in (0.65, 3.35):
        for y in (0.6, 7.4):
            p.lathe(x, y, [(0.14, 0), (0.2, 0.1), (0.26, 0.5), (0.26, 0.62)], wood(WALNUT), n=12)
    p.box(0.35, 0.35, 0.5, 3.62, 7.65, 1.65, fabric(TEAL_DARK), 0.22, 3)
    p.box(0.22, 0.3, 1.2, 1.25, 7.7, 5.05, fabric(TEAL_DARK), 0.42, 4)  # back
    for y0, y1 in ((0.12, 0.95), (7.05, 7.88)):  # rolled arms
        p.box(0.35, y0 + 0.1, 0.6, 3.6, y1 - 0.1, 3.1, fabric(TEAL_DARK), 0.16, 3)
        p.lathe(0, 0, [(0.001, 0), (0.36, 0.0), (0.46, 0.1), (0.46, 3.3), (0.36, 3.4), (0.001, 3.4)], fabric(TEAL), n=18,
                matrix=Matrix.Translation((0.3, (y0 + y1) / 2, 3.2)) @ Matrix.Rotation(math.pi / 2, 4, "Y"))
        p.puff(3.62, (y0 + y1) / 2 - 0.13, 3.07, 3.78, (y0 + y1) / 2 + 0.13, 3.33, wood(BRASS), e=1, nu=10, nv=6)
    for y0, y1 in ((0.95, 3.98), (4.02, 7.05)):
        p.puff(1.0, y0, 1.5, 3.82, y1, 2.62, fabric(TEAL), e=0.3)
        p.puff(0.96, y0 - 0.03, 1.98, 3.87, y1 + 0.03, 2.14, fabric(TEAL_DARK), e=0.2)
        p.puff(0.85, y0 + 0.03, 2.4, 1.75, y1 - 0.03, 5.25, fabric(TEAL), e=0.36, rot=("Y", -7))
    # Pillows
    p.puff(1.55, 1.05, 2.5, 2.05, 2.6, 4.05, fabric(MUSTARD), e=0.5, rot=(("Y", -18), ("Z", 12)))
    p.puff(1.6, 5.5, 2.5, 2.1, 6.95, 3.95, fabric(CORAL), e=0.5, rot=(("Y", -18), ("Z", -14)))
    # Knitted blanket over the right arm
    cols = [CREAM, CREAM, CORAL, CREAM, MUSTARD, CREAM, CORAL, CREAM, CREAM]
    for i, c in enumerate(cols):
        x0 = 1.75 + i * 0.16
        path = [(x0, 7.95, 1.5), (x0, 7.98, 3.15)]
        path += [(x0, 7.465 + 0.52 * math.cos(a), 3.2 + 0.52 * math.sin(a)) for a in [math.pi * k / 6 for k in range(0, 7)]]
        path += [(x0, 6.93, 2.72)]
        p.tube(path, 0.1, fabric(c), n=6)
        p.tube([(x0, 7.95, 1.5), (x0, 7.97, 1.22)], 0.045, fabric(CREAM), n=5)
    return p


def make_table():
    p = Piece("table")
    for x in (0.72, 3.28):
        for y in (0.72, 3.28):
            turned_leg(p, x, y, 3.0, wood(WALNUT), 0.19)
    p.box(0.6, 0.6, 2.7, 3.4, 3.4, 3.12, wood(WALNUT, "y"), 0.06)
    for i in range(4):
        y0 = 0.25 + i * 0.875
        p.box(0.25, y0 + 0.012, 3.1, 3.75, y0 + 0.863, 3.5, wood((OAK, OAK_LIGHT, OAK, OAK_LIGHT)[i], "x"), 0.07)
    # Crochet doily, vase with flowers
    p.lathe(1.5, 1.5, [(0.001, 3.5), (0.72, 3.5), (0.76, 3.52), (0.72, 3.55), (0.001, 3.55)], fabric(CREAM), n=24)
    p.lathe(1.5, 1.5, [(0.2, 3.54), (0.34, 3.7), (0.36, 3.95), (0.2, 4.25), (0.17, 4.4), (0.25, 4.5), (0.17, 4.5), (0.12, 4.4)], plain(SKY), n=16)
    for a, l, c in ((0.3, 0.42, PINK), (1.7, 0.36, MUSTARD), (2.9, 0.46, CORAL), (4.2, 0.4, WHITE), (5.4, 0.34, PINK), (0, 0.0, MUSTARD)):
        tip = (1.5 + l * math.cos(a), 1.5 + l * math.sin(a), 5.25 - l * 0.6)
        p.tube([(1.5, 1.5, 4.35), (1.5 + l * 0.4 * math.cos(a), 1.5 + l * 0.4 * math.sin(a), 4.8), tip], 0.035, leafy(LEAF_DARK), n=5)
        for k in range(5):
            b = a + k * 2 * math.pi / 5
            q = (tip[0] + 0.13 * math.cos(b), tip[1] + 0.13 * math.sin(b), tip[2])
            p.puff(q[0] - 0.1, q[1] - 0.1, q[2] - 0.07, q[0] + 0.1, q[1] + 0.1, q[2] + 0.07, fabric(c), e=1, nu=7, nv=5)
        p.puff(tip[0] - 0.08, tip[1] - 0.08, tip[2] - 0.02, tip[0] + 0.08, tip[1] + 0.08, tip[2] + 0.13, fabric(MUSTARD if c != MUSTARD else WALNUT), e=1, nu=7, nv=5)
    for a in (1.0, 3.5, 5.0):
        p.leaf((1.5, 1.5, 4.4), a, 0.6, 0.24, 0.35, 0.3, leafy(LEAF), n=4)
    # Books and a mug of cocoa
    p.box(2.45, 0.7, 3.5, 3.35, 1.95, 3.7, plain(TEAL), 0.04)
    p.box(2.5, 0.72, 3.53, 3.38, 1.93, 3.67, plain(CREAM), 0.01)
    p.box(2.5, 0.8, 3.7, 3.3, 1.9, 3.87, plain(CORAL), 0.04, rot=("Z", 14))
    p.lathe(2.75, 2.75, [(0.001, 3.5), (0.42, 3.5), (0.46, 3.56), (0.001, 3.56)], plain(CREAM), n=18)
    p.lathe(2.75, 2.75, [(0.22, 3.55), (0.27, 3.62), (0.27, 4.05), (0.22, 4.05), (0.22, 3.96), (0.001, 3.96)], plain(RED), n=16)
    p.lathe(2.75, 2.75, [(0.001, 3.975), (0.215, 3.975), (0.215, 3.985), (0.001, 3.99)], plain(WALNUT_DARK), n=16)
    p.puff(2.68, 2.68, 3.94, 2.84, 2.84, 4.06, plain(WHITE), e=0.6, nu=8, nv=6)
    p.tube([(2.75, 3.0, 3.95)] + [(2.75, 3.0 + 0.17 * math.sin(a), 3.8 + 0.15 * math.cos(a)) for a in [math.pi * k / 6 for k in range(1, 6)]] + [(2.75, 3.0, 3.66)], 0.045, plain(RED), n=6)
    return p


def make_lamp():
    p = Piece("lamp")
    p.lathe(2, 2, [(0.001, 0), (0.82, 0), (0.86, 0.1), (0.8, 0.22), (0.5, 0.32), (0.24, 0.5), (0.15, 0.7)], wood(WALNUT), n=24)
    p.lathe(2, 2, [(0.1, 0.6), (0.1, 2.2), (0.2, 2.35), (0.24, 2.5), (0.2, 2.65), (0.1, 2.8), (0.1, 4.8), (0.18, 4.9), (0.18, 5.05), (0.1, 5.15), (0.1, 9.7)], plain(BRASS), n=14)
    p.lathe(2, 2, [(0.1, 9.55), (0.22, 9.65), (0.2, 9.85), (0.08, 9.95), (0.001, 10.0)], plain(BRASS), n=14)
    for z, r in ((6.72, 1.52), (9.5, 0.93)):  # trim on the shade
        p.ring(2, 2, z, r, 0.07, 0.09, fabric(CORAL), n=32)
    for k in range(24):  # tassels
        a = 2 * math.pi * k / 24
        x, y = 2 + 1.52 * math.cos(a), 2 + 1.52 * math.sin(a)
        p.tube([(x, y, 6.7), (x, y, 6.36)], 0.06, fabric(MUSTARD if k % 2 else CORAL), n=5)
    p.tube([(2.45, 2.0, 6.9), (2.45, 2.0, 5.75)], 0.025, plain(BRASS), n=5)
    p.puff(2.36, 1.91, 5.58, 2.54, 2.09, 5.8, plain(BRASS), e=1, nu=8, nv=6)
    return p


def make_lamp_shade():
    p = Piece("lampGlow", plain_color=CREAM)
    bm = bmesh.new()
    n = 48
    rings = []
    for z, r in ((6.72, 1.5), (7.6, 1.3), (8.6, 1.08), (9.5, 0.91)):  # softly pleated
        rings.append([bm.verts.new((2 + (r + (0.035 if j % 2 else -0.035)) * math.cos(2 * math.pi * j / n), 2 + (r + (0.035 if j % 2 else -0.035)) * math.sin(2 * math.pi * j / n), z)) for j in range(n)])
    for a, b in zip(rings, rings[1:]):
        for j in range(n):
            bm.faces.new((a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]))
    bm.faces.new(rings[0])
    bm.faces.new(rings[-1])
    p._take(bm, fabric(CREAM))
    return p


def make_plant():
    p = Piece("plant")
    rnd = random.Random(7)
    p.lathe(2, 2, [(0.001, 0), (1.0, 0), (1.12, 0.1), (1.12, 0.22), (1.0, 0.24), (0.95, 0.14), (0.001, 0.14)], plain(TERRA_DARK), n=24)
    p.lathe(2, 2, [(0.001, 0.14), (0.7, 0.14), (0.95, 1.55), (1.1, 1.58), (1.12, 2.0), (0.98, 2.0), (0.92, 1.8), (0.001, 1.8)], plain(TERRA), n=24)
    for k in range(12):  # painted zigzag
        a = 2 * math.pi * k / 12
        r = 0.9
        p.puff(2 + r * math.cos(a) - 0.09, 2 + r * math.sin(a) - 0.09, 1.0 + (0.14 if k % 2 else 0), 2 + r * math.cos(a) + 0.09, 2 + r * math.sin(a) + 0.09, 1.18 + (0.14 if k % 2 else 0), plain(CREAM), e=0.6, nu=8, nv=6)
    p.lathe(2, 2, [(0.001, 1.9), (0.5, 1.88), (0.93, 1.8)][::-1], leafy(SOIL), n=20)
    tints = [LEAF, LEAF_LIGHT, LEAF_DARK]
    for tier, (count, z, l, rise, droop, w) in enumerate(((8, 1.9, 1.95, 1.9, 1.7, 0.95), (8, 2.5, 1.75, 2.6, 1.5, 0.9), (6, 3.2, 1.35, 2.9, 1.0, 0.8), (4, 3.9, 0.8, 2.6, 0.5, 0.65))):
        for k in range(count):
            a = 2 * math.pi * k / count + tier * 0.4 + rnd.uniform(-0.12, 0.12)
            f = rnd.uniform(0.88, 1.08)
            p.leaf((2, 2, z), a, l * f, w, rise * f, droop, leafy(tints[(k + tier) % 3]), n=7)
    p.tube([(2, 2, 1.8), (2.02, 2, 4.2)], 0.13, wood(LEAF_DARK), n=8)
    return p


def make_rug():
    p = Piece("rug")
    p.lathe(4, 4, [(0.001, 0), (3.5, 0), (3.5, 0.1), (0.001, 0.1)], fabric(PLUM_DARK), n=56)
    cols = [PLUM, CREAM, PLUM_DARK, CORAL, MUSTARD, CREAM, PLUM, LILAC, PLUM_DARK, CREAM, CORAL, PLUM]
    for i, c in enumerate(cols):
        p.ring(4, 4, 0.11, 0.14 + i * 0.295, 0.16, 0.12, fabric(c), n=max(16, 14 + i * 4))
    for k in range(44):
        a = 2 * math.pi * k / 44
        c, s = math.cos(a), math.sin(a)
        p.tube([(4 + 3.5 * c, 4 + 3.5 * s, 0.08), (4 + 3.85 * c, 4 + 3.85 * s, 0.06)], 0.06, fabric(CREAM), n=5)
    return p


STONES = [0x8D8578, 0x9C9485, 0x7A7268, 0xA89C88, 0x857B70]


def stones(p, rnd, x0, x1, y0, y1, z0, z1, rows, width=1.0):
    """Rows of chunky uneven stones on a dark mortar block."""
    p.box(x0, y0 + 0.05, z0, x1 - 0.12, y1 - 0.05, z1 - 0.12, plain(0x4E463F), 0.0)
    dz = (z1 - z0) / rows
    for r in range(rows):
        n = max(1, round((y1 - y0) / width))
        cuts = [y0] + sorted(y0 + (y1 - y0) * (i + rnd.uniform(-0.22, 0.22) + (0.25 if r % 2 else -0.1)) / n for i in range(1, n)) + [y1]
        for a, b in zip(cuts, cuts[1:]):
            p.box(x0 + 0.1, a + 0.03, z0 + r * dz + 0.03, x1 + rnd.uniform(-0.06, 0.08), b - 0.03, z0 + (r + 1) * dz - 0.03, plain(rnd.choice(STONES)), 0.12)


def make_fireplace():
    p = Piece("fireplace")
    rnd = random.Random(11)
    stones(p, rnd, 0.45, 3.5, 0.3, 7.7, 0, 0.42, 1, 1.5)  # hearth
    stones(p, rnd, 0.45, 2.5, 0.5, 2.2, 0.4, 4.6, 5)
    stones(p, rnd, 0.45, 2.5, 5.8, 7.5, 0.4, 4.6, 5)
    stones(p, rnd, 0.45, 2.5, 0.5, 7.5, 4.6, 5.9, 1, 1.15)
    p.box(0.45, 2.1, 0.4, 0.75, 5.9, 4.7, plain(0x3A302B), 0.0)
    p.box(0.45, 0.2, 5.85, 2.95, 7.8, 6.3, wood(WALNUT_DARK, "y"), 0.1)  # mantel
    p.box(0.45, 0.45, 5.6, 2.7, 7.55, 5.9, wood(WALNUT, "y"), 0.06)
    stones(p, rnd, 0.45, 1.75, 1.5, 6.5, 6.3, 11.4, 5, 1.2)  # chimney
    p.box(0.4, 1.3, 11.35, 1.95, 6.7, 11.8, wood(WALNUT_DARK, "y"), 0.08)
    for y in (2.7, 5.3):  # iron grate and logs
        p.tube([(2.0, y, 0.4), (2.0, y, 1.1)], 0.07, plain(0x2B2829), n=6)
        p.tube([(1.0, y, 0.75), (2.15, y, 0.75)], 0.06, plain(0x2B2829), n=6)
    for a, b, z in ((1.25, 1.35, 1.0), (1.8, 1.7, 1.0), (1.5, 1.6, 1.38)):
        p.tube([(a, 2.55, z), (b, 5.45, z + 0.04)], 0.24, wood(WALNUT, "y"), n=10)
    # On the mantel: candles, a little framed heart, books, a trailing plant
    for y, h in ((1.0, 0.7), (1.45, 0.45)):
        p.lathe(2.3, y, [(0.001, 6.3), (0.2, 6.3), (0.22, 6.36), (0.13, 6.4), (0.13, 6.4 + h), (0.001, 6.4 + h)], plain(WHITE), n=12)
    p.box(1.95, 2.6, 6.3, 2.1, 3.9, 7.55, wood(OAK), 0.05)
    p.box(2.05, 2.74, 6.44, 2.14, 3.76, 7.41, plain(CREAM), 0.0)
    for dy in (-0.14, 0.14):
        p.puff(2.08, 3.25 + dy - 0.19, 6.85, 2.2, 3.25 + dy + 0.19, 7.2, plain(RED), e=0.9, nu=10, nv=6)
    p.puff(2.08, 3.04, 6.62, 2.19, 3.46, 7.06, plain(RED), e=1, nu=4, nv=6)
    for i, (c, h) in enumerate(((TEAL, 1.0), (MUSTARD, 0.85), (CORAL, 1.05))):
        p.box(1.9, 4.4 + i * 0.27, 6.3, 2.6, 4.64 + i * 0.27, 6.3 + h, plain(c), 0.04)
    p.lathe(2.3, 6.5, [(0.001, 6.3), (0.3, 6.3), (0.42, 6.85), (0.36, 6.85), (0.001, 6.75)], plain(TERRA), n=14)
    for k in range(13):
        p.leaf((2.3, 6.5, 6.8), k * 0.484, rnd.uniform(0.6, 0.95), 0.32, 0.5, 0.95, leafy((LEAF, LEAF_LIGHT, LEAF_DARK)[k % 3]), n=5)
    for dy in (-0.25, 0.1, 0.4):
        for k in range(5):
            p.leaf((2.98, 6.5 + dy, 6.5 - k * 0.36), 0.8 * (-1) ** k, 0.34, 0.24, 0.08, 0.22, leafy((LEAF, LEAF_LIGHT)[k % 2]), n=3)
    return p


def make_fireplace_glow():
    p = Piece("fireplaceGlow", plain_color=0xFF9A3C)
    for y, h, r in ((3.0, 1.0, 0.3), (3.5, 1.7, 0.42), (4.05, 2.15, 0.48), (4.6, 1.55, 0.4), (5.05, 0.95, 0.28)):
        p.lathe(1.55, y, [(0.001, 1.35), (r, 1.65), (r * 0.8, 1.35 + h * 0.5), (r * 0.3, 1.35 + h * 0.82), (0.001, 1.35 + h)], plain(MUSTARD), n=8)
    for y, z in ((1.0, 7.1), (1.45, 6.85)):  # candle flames
        p.lathe(2.3, y, [(0.001, z), (0.08, z + 0.12), (0.001, z + 0.36)], plain(MUSTARD), n=8)
    return p


def make_bookshelf():
    p = Piece("bookshelf")
    rnd = random.Random(21)
    dark, mid = WALNUT_DARK, WALNUT
    p.box(0.45, 0.3, 0.0, 2.3, 7.7, 0.4, wood(dark, "y"), 0.05)
    p.box(0.45, 0.35, 0.3, 0.65, 7.65, 8.6, wood(dark), 0.0)
    for y in (0.35, 3.87, 7.4):
        p.box(0.45, y, 0.3, 2.2, y + 0.26, 8.6, wood(mid), 0.05)
    for z in (0.35, 2.35, 4.4, 6.45):
        p.box(0.5, 0.45, z, 2.15, 7.55, z + 0.2, wood(mid, "y"), 0.03)
    p.box(0.35, 0.15, 8.5, 2.5, 7.85, 8.85, wood(dark, "y"), 0.09)
    # Cupboard doors
    for y0 in (0.64, 2.26, 4.16, 5.8):
        p.box(1.98, y0, 0.58, 2.2, y0 + 1.56, 2.32, wood(mid), 0.04)
        p.box(2.12, y0 + 0.25, 0.85, 2.26, y0 + 1.31, 2.05, wood(0x945C36), 0.06)
        p.puff(2.2, y0 + 0.08, 1.35, 2.36, y0 + 0.24, 1.51, plain(BRASS), e=1, nu=8, nv=6)
    cols = [RED, TEAL, MUSTARD, 0x6B7F4E, 0x8C5A7A, CREAM, 0x4D6A8C, CORAL, TEAL_DARK, RED_DARK]
    for z in (2.55, 4.6, 6.65):
        for a, b in ((0.66, 3.82), (4.18, 7.36)):
            y = a
            gap = rnd.uniform(0.5, 0.9)
            while y < b - gap:
                w, h = rnd.uniform(0.17, 0.32), rnd.uniform(1.15, 1.6)
                c = rnd.choice(cols)
                p.box(0.75, y, z, 1.85 + rnd.uniform(-0.1, 0.1), y + w, z + h, plain(c), 0.04, 1)
                if rnd.random() < 0.5:
                    p.box(1.7, y + 0.02, z + h * 0.7, 2.0, y + w - 0.02, z + h * 0.78, plain(BRASS), 0.0)
                y += w + 0.015
    # A plant, a globe and a stack of books on top
    p.lathe(1.4, 1.5, [(0.001, 8.85), (0.36, 8.85), (0.5, 9.55), (0.42, 9.55), (0.001, 9.45)], plain(CREAM), n=16)
    for k in range(14):
        p.leaf((1.4, 1.5, 9.5), k * 0.45, rnd.uniform(0.8, 1.2), 0.36, 0.75, 1.15, leafy((LEAF, LEAF_LIGHT, LEAF_DARK)[k % 3]), n=5)
    for k, c in enumerate((TEAL_DARK, MUSTARD, RED)):
        p.box(0.9, 3.6 + k * 0.06, 8.85 + k * 0.26, 1.95, 5.0 - k * 0.1, 9.09 + k * 0.26, plain(c), 0.04)
    p.lathe(1.4, 6.3, [(0.001, 8.85), (0.4, 8.85), (0.3, 9.0), (0.08, 9.1), (0.08, 9.25), (0.001, 9.25)], wood(OAK), n=14)
    p.puff(0.9, 5.8, 9.2, 1.9, 6.8, 10.2, plain(SKY), e=1, nu=18, nv=12)
    for y, z in ((6.1, 9.75), (6.5, 9.5), (6.35, 9.95)):
        p.puff(1.5, y - 0.2, z - 0.14, 1.92, y + 0.2, z + 0.16, plain(0x7FA65A), e=1, nu=10, nv=6)
    return p


def make_basket():
    p = Piece("logbasket")
    rnd = random.Random(4)
    for i in range(7):
        r = 1.05 + 0.4 * (i / 6) ** 0.8
        p.ring(2, 2, 0.16 + i * 0.27, r, 0.13, 0.16, fabric((0xC8955A, 0xAF7C45)[i % 2]), n=28)
    p.lathe(2, 2, [(0.001, 0.02), (1.05, 0.02), (1.3, 1.5), (0.001, 1.5)], fabric(0x8A5F36), n=24)
    for s in (-1, 1):
        p.tube([(2 + 0.4 * math.cos(a), 2 + s * 1.5, 1.8 + 0.55 * math.sin(a)) for a in [math.pi * k / 8 for k in range(9)]], 0.09, fabric(0xAF7C45), n=6)
    for x, y, z, a in ((1.4, 2, 1.75, 4), (2.0, 2, 1.7, -6), (2.6, 2, 1.75, 5), (1.7, 2, 2.2, -8), (2.3, 2.0, 2.2, 7), (2.0, 2, 2.65, 20)):
        d = Vector((math.sin(math.radians(a)), math.cos(math.radians(a)), rnd.uniform(-0.05, 0.05)))
        m = Vector((x, y, z))
        p.tube([m - d * 1.1, m + d * 1.1], 0.29, wood(0x7A5236, "y"), n=10)
        p.tube([m - d * 1.13, m + d * 1.13], 0.23, plain(0xE2BC84), n=10)
        p.tube([m - d * 1.15, m + d * 1.15], 0.11, plain(0xC6965C), n=8)
    return p


# -------------------------------------------------------------- room shell
# Wall pieces: the wall is the plane x = 0, the room is at +x, and y runs
# 0..4 along the wall. z = 0 is the floor.

def make_wall_panel():
    p = Piece("wallPanel")
    p.box(-0.3, 0, 0, 0.12, 4, 3.5, wood(WALNUT), 0.0)
    p.box(-0.3, 0, 0, 0.32, 4, 0.62, wood(WALNUT_DARK, "y"), 0.0)
    p.box(0.1, 0, 0.6, 0.24, 4, 0.74, wood(WALNUT, "y"), 0.0)
    for y0, y1 in ((0.0, 0.22), (1.89, 2.11), (3.78, 4.0)):
        p.box(0.1, y0, 0.7, 0.22, y1, 3.4, wood(0x8A5431), 0.0)
    for z0, z1 in ((0.72, 0.98), (3.1, 3.42)):
        p.box(0.1, 0, z0, 0.22, 4, z1, wood(0x8A5431, "y"), 0.0)
    for y0, y1 in ((0.42, 1.69), (2.31, 3.58)):
        p.box(0.08, y0, 1.18, 0.2, y1, 2.9, wood(0x945C36), 0.07)
    p.box(-0.3, 0, 3.42, 0.42, 4, 3.6, wood(OAK, "y"), 0.0)
    p.box(-0.3, 0, 3.6, 0.3, 4, 3.75, wood(OAK_LIGHT, "y"), 0.0)
    return p


def make_window():
    p = Piece("window")
    f = wood(OAK, "y")
    fv = wood(OAK, "z")
    p.box(-0.8, 0.0, 5.2, 0.7, 4.0, 5.5, f, 0.06)  # sill
    p.box(-0.8, 0.1, 4.95, 0.35, 3.9, 5.22, f, 0.05)
    p.box(-0.8, 0.0, 5.45, 0.25, 0.32, 11.7, fv, 0.05)
    p.box(-0.8, 3.68, 5.45, 0.25, 4.0, 11.7, fv, 0.05)
    p.box(-0.8, 0.0, 11.45, 0.28, 4.0, 11.9, f, 0.06)
    p.box(-0.35, 1.88, 5.45, 0.08, 2.12, 11.6, fv, 0.04)
    for z in (7.45, 9.45):
        p.box(-0.35, 0.25, z - 0.1, 0.06, 3.75, z + 0.1, f, 0.04)
    # Curtain rod with knobs
    p.tube([(0.62, -0.35, 12.0), (0.62, 4.35, 12.0)], 0.09, plain(BRASS), n=8)
    for y in (-0.42, 4.42):
        p.puff(0.46, y - 0.16, 11.84, 0.78, y + 0.16, 12.16, plain(BRASS), e=1, nu=10, nv=8)
    # Curtains: wavy folds, pulled in by a tie
    for side in (0, 1):
        for i in range(5):
            y_top = 0.02 + i * 0.3
            y_mid = -0.02 + i * 0.14
            y_bot = -0.08 + i * 0.21
            path = [(y_top, 11.95), (y_top * 0.97 + y_mid * 0.03, 10.6), (y_top * 0.6 + y_mid * 0.4, 9.2), (y_mid, 7.9), (y_mid, 7.6), ((y_mid + y_bot) / 2, 6.6), (y_bot, 4.7)]
            pts = [(0.56 + (0.08 if i % 2 else 0.0), (4 - y) if side else y, z) for y, z in path]
            p.tube(pts, 0.2, fabric(CORAL if i % 2 else 0xDB6E52), n=8)
        yc = 3.74 if side else 0.26
        p.puff(0.28, yc - 0.46, 7.62, 0.96, yc + 0.46, 7.88, fabric(MUSTARD), e=0.5)
    # Flower box on the sill
    p.box(0.1, 1.15, 5.5, 0.66, 2.85, 5.95, plain(TERRA), 0.06)
    rnd = random.Random(3)
    for k in range(9):
        y = 1.3 + k * 0.175
        p.leaf((0.4, y, 5.9), rnd.uniform(-1.2, 1.2), 0.45, 0.22, 0.5, 0.35, leafy((LEAF, LEAF_LIGHT, LEAF_DARK)[k % 3]), n=4)
        if k % 2 == 0:
            z = 6.3 + rnd.uniform(0, 0.18)
            p.puff(0.36, y - 0.14, z - 0.12, 0.62, y + 0.14, z + 0.14, fabric((PINK, MUSTARD, WHITE)[(k // 2) % 3]), e=1, nu=8, nv=6)
    return p


def make_door():
    p = Piece("door")
    p.box(-0.3, 0.3, 0, 0.0, 3.7, 7.4, wood(0xA8603A), 0.0)
    for y0, y1 in ((0.42, 1.9), (2.1, 3.58)):
        p.box(-0.05, y0, 0.5, 0.1, y1, 3.1, wood(0xBB7145), 0.07)
    p.box(-0.05, 0.42, 3.4, 0.1, 3.58, 3.75, wood(0xBB7145, "y"), 0.05)
    p.box(-0.05, 0.75, 4.3, 0.09, 3.25, 6.75, wood(WALNUT), 0.06)  # window frame
    for i in range(2):
        for j in range(2):
            p.box(0.0, 0.95 + i * 1.1, 4.5 + j * 1.08, 0.12, 1.95 + i * 1.1, 5.46 + j * 1.08, plain(0xFFD98C), 0.03)
    for y0, y1 in ((0.0, 0.34), (3.66, 4.0)):
        p.box(-0.8, y0, 0, 0.35, y1, 7.5, wood(OAK), 0.06)
    p.box(-0.8, -0.12, 7.4, 0.42, 4.12, 7.9, wood(OAK, "y"), 0.08)
    p.puff(0.1, 3.05, 3.42, 0.42, 3.37, 3.74, plain(BRASS), e=1, nu=12, nv=8)
    # Welcome mat
    p.box(0.55, 0.45, 0.0, 2.35, 3.55, 0.14, fabric(TERRA_DARK), 0.04)
    p.box(0.75, 0.65, 0.05, 2.15, 3.35, 0.17, fabric(MUSTARD), 0.02)
    p.puff(1.15, 1.65, 0.1, 1.75, 2.35, 0.2, fabric(RED), e=0.7, nu=12, nv=6)
    return p


def make_sconce():
    p = Piece("sconce", res=512)
    p.lathe(0, 0, [(0.001, 0), (0.5, 0), (0.5, 0.1), (0.34, 0.2), (0.001, 0.22)], plain(BRASS), n=18,
            matrix=Matrix.Translation((0, 2, 8.0)) @ Matrix.Rotation(math.pi / 2, 4, "Y"))
    p.tube([(0.15, 2, 8.0), (0.6, 2, 7.75), (0.95, 2, 7.85), (1.0, 2, 8.3)], 0.08, plain(BRASS), n=8)
    p.lathe(1.0, 2, [(0.1, 8.2), (0.26, 8.34), (0.26, 8.42), (0.1, 8.5)], plain(BRASS), n=14)
    for z, r in ((8.5, 0.66), (9.6, 0.42)):
        p.ring(1.0, 2, z, r, 0.045, 0.06, fabric(CORAL), n=24)
    return p


def make_sconce_glow():
    p = Piece("sconceGlow", plain_color=0xFFE0A8)
    p.lathe(1.0, 2, [(0.64, 8.5), (0.53, 9.05), (0.4, 9.6)], fabric(CREAM), n=24)
    return p


def garland_path():
    return [(0.45, 4 * i / 16, 13.1 - 0.75 * math.sin(math.pi * i / 16)) for i in range(17)]


def make_garland():
    p = Piece("garland", res=512)
    pts = garland_path()
    p.tube(pts, 0.04, leafy(LEAF_DARK), n=5)
    rnd = random.Random(5)
    for i in range(1, 16):
        x, y, z = pts[i]
        for s in (-1, 1):
            p.leaf((x, y, z), math.pi / 2 * s + rnd.uniform(-0.6, 0.6), 0.36, 0.2, 0.1, 0.22, leafy((LEAF, LEAF_LIGHT, LEAF_DARK)[(i + s) % 3]), n=3)
    return p


def make_garland_bulbs():
    p = Piece("garlandGlow", plain_color=0xFFD27A)
    pts = garland_path()
    for i in (2, 6, 10, 14):
        x, y, z = pts[i]
        p.puff(x - 0.02, y - 0.15, z - 0.46, x + 0.28, y + 0.15, z - 0.08, plain(MUSTARD), e=1, nu=10, nv=8)
    return p


def pixel_picture(p, rows, pal, y0, z0, s, x):
    """Draws a small pixel picture out of flat squares."""
    for r, line in enumerate(rows):
        c = 0
        while c < len(line):
            e = c
            while e < len(line) and line[e] == line[c]:
                e += 1
            z = z0 + (len(rows) - 1 - r) * s
            # Seen from the room (looking at -x), y runs right to left.
            a, b = y0 + (len(line) - e) * s, y0 + (len(line) - c) * s
            p.box(x - 0.05, a, z, x, b, z + s, plain(pal[line[c]]), 0.0)
            c = e


def make_picture_a():
    p = Piece("pictureA", res=512)
    rows = ["ssssssssssssss", "sssssssyyyssss", "ssccssyyyyysss", "scccssyyyyysss", "oooooooyyyoooo", "ooooooooooommo", "omooooooommmmm", "mmmmoommmmmmmm", "ggggggggmmgggg", "gggwwgggggggGg", "ggwwwwgggGgggg", "gGggwwwwgggggg"]
    pal = {"s": 0xF2A07B, "y": 0xFFE08A, "c": 0xFAD6B8, "o": 0xF7BE86, "m": 0x8C6BAE, "g": 0x5E9E62, "G": 0x3F7B4C, "w": 0x79BFD0}
    w, h = 14 * 0.2, 12 * 0.2
    pixel_picture(p, rows, pal, 2 - w / 2, 6.6, 0.2, 0.08)
    y0, y1, z0, z1 = 2 - w / 2, 2 + w / 2, 6.6, 6.6 + h
    for a in ((y0 - 0.25, z0 - 0.25, y1 + 0.25, z0), (y0 - 0.25, z1, y1 + 0.25, z1 + 0.25)):
        p.box(0, a[0], a[1], 0.22, a[2], a[3], wood(OAK, "y"), 0.05)
    for a in ((y0 - 0.25, y0), (y1, y1 + 0.25)):
        p.box(0, a[0], z0 - 0.2, 0.22, a[1], z1 + 0.2, wood(OAK), 0.05)
    return p


def make_picture_b():
    p = Piece("pictureB", res=512)
    cat = ["nnnnnnnnnn", "nnnnnnnyyn", "nknnnknnyn", "nkknkknyyn", "nkkkkknnnn", "nkykyknnnn", "nkkpkknnnn", "nnkkkknnnn", "nnkkkkknnn", "nnkkkkkkkn", "bbbbbbbbbb", "bbbbbbbbbb"]
    pal = {"n": 0x4F5D95, "y": 0xFFE08A, "k": 0x2F2A3E, "p": 0xF08FA8, "b": 0xC98A4B}
    tea = ["ccccccc", "ccwcwcc", "cccwccc", "crrrrrc", "crrrrrr", "crrrrrr", "crrrrrc", "ccrrrcc"]
    pal2 = {"c": 0xF6E7C8, "w": 0xD9C7A0, "r": 0x3FA79B}
    for rows, pl, y0, z0, frame in ((cat, pal, 0.35, 7.0, wood(WALNUT)), (tea, pal2, 2.75 - 0.15, 6.4, wood(MUSTARD))):
        s = 0.18
        w, h = len(rows[0]) * s, len(rows) * s
        pixel_picture(p, rows, pl, y0, z0, s, 0.08)
        p.box(0, y0 - 0.18, z0 - 0.18, 0.2, y0 + w + 0.18, z0, frame, 0.04)
        p.box(0, y0 - 0.18, z0 + h, 0.2, y0 + w + 0.18, z0 + h + 0.18, frame, 0.04)
        p.box(0, y0 - 0.18, z0 - 0.1, 0.2, y0, z0 + h + 0.1, frame, 0.04)
        p.box(0, y0 + w, z0 - 0.1, 0.2, y0 + w + 0.18, z0 + h + 0.1, frame, 0.04)
    return p


# Floor tiles: 4 x 4 studs, top at z = 0.2.

def make_floor(name, seed):
    p = Piece(name, res=512)
    rnd = random.Random(seed)
    p.box(0, 0, 0, 4, 4, 0.1, wood(WALNUT_DARK), 0.0)
    tones = [0xC88A50, 0xBD7F47, 0xD2965A, 0xC28349]
    for i in range(4):
        cut = (1.2, 2.8, 2.0, 0.8)[(i + seed) % 4]
        for a, b in ((0, cut), (cut, 4)):
            p.box(a + 0.025, i + 0.025, 0.02, b - 0.025, i + 0.975, 0.2, wood(rnd.choice(tones), "x"), 0.035, 1)
    return p


def make_carpet():
    p = Piece("carpetTile", res=512)
    p.box(0, 0, 0, 4, 4, 0.16, fabric(0x8E3B4E), 0.0)
    for i in range(20):
        for j in range(20):
            a, b = min(i % 10, 10 - i % 10), min(j % 10, 10 - j % 10)
            if a + b == 5:
                c = 0xA9515F
            elif (i % 10, j % 10) in ((0, 0), (5, 5)):
                c = 0xE7B765
            else:
                continue
            p.box(i * 0.2, j * 0.2, 0.1, i * 0.2 + 0.2, j * 0.2 + 0.2, 0.2, fabric(c), 0.0)
    return p


PIECES = [
    make_chair, make_sofa, make_table, make_lamp, make_lamp_shade, make_plant, make_rug,
    make_wall_panel, make_window, make_door, make_sconce, make_sconce_glow, make_garland, make_garland_bulbs,
    make_picture_a, make_picture_b,
    lambda: make_floor("floorA", 1), lambda: make_floor("floorB", 2), make_carpet,
    make_fireplace, make_fireplace_glow, make_bookshelf, make_basket,
]
# Where each piece stands in the Blender scene (also used to check the
# direction after importing into Studio).
SPACING = 14


def build():
    scene = bpy.data.scenes.get(SCENE) or bpy.data.scenes.new(SCENE)
    for ob in list(scene.collection.objects):
        if ob.type == "MESH":
            me = ob.data
            bpy.data.objects.remove(ob)
            if me.users == 0:
                bpy.data.meshes.remove(me)
    for m in [m for m in bpy.data.materials if m.name.startswith("hx_")]:
        bpy.data.materials.remove(m)
    obs = []
    for i, fn in enumerate(PIECES):
        obs.append(fn().finish(scene, ((i % 5) * SPACING, (i // 5) * SPACING, 0)))
    return scene, obs


def select_only(scene, ob):
    for o in scene.objects:
        o.select_set(False)
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob


def shade_and_unwrap(scene, obs):
    """Run with HABLOX_Cosy as the window's scene."""
    for ob in obs:
        select_only(scene, ob)
        bpy.ops.object.shade_smooth_by_angle(angle=math.radians(50))
        mod = ob.modifiers.new("wn", "WEIGHTED_NORMAL")
        mod.keep_sharp = True
        bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.004)
        bpy.ops.object.mode_set(mode="OBJECT")


def bake(scene, ob, samples=24):
    """Bakes a piece's colours and soft shading into one picture."""
    if "plain" in ob:
        return
    res = ob["res"]
    name = "hablox_" + ob.name
    img = bpy.data.images.get(name)
    if img:
        bpy.data.images.remove(img)
    img = bpy.data.images.new(name, res, res)
    scene.render.engine = "CYCLES"
    scene.cycles.samples = samples
    scene.cycles.device = "GPU"
    scene.render.bake.margin = 6
    for slot in ob.material_slots:
        nt = slot.material.node_tree
        n = nt.nodes.new("ShaderNodeTexImage")
        n.image = img
        n.name = "BAKE"
        nt.nodes.active = n
    select_only(scene, ob)
    bpy.ops.object.bake(type="EMIT")
    for slot in ob.material_slots:
        nt = slot.material.node_tree
        for n in [n for n in nt.nodes if n.type == "TEX_IMAGE"]:
            nt.nodes.remove(n)
    os.makedirs(os.path.join(OUT, "textures"), exist_ok=True)
    img.filepath_raw = os.path.join(OUT, "textures", name + ".png")
    img.file_format = "PNG"
    img.save()


def final_material(ob):
    """Swaps the procedural colours for the one baked picture."""
    name = "HABLOX_" + ob.name
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Roughness"].default_value = 0.85
    if "plain" in ob:
        bsdf.inputs["Base Color"].default_value = rgb(ob["plain"])
    else:
        tex = next((n for n in nt.nodes if n.type == "TEX_IMAGE"), None) or nt.nodes.new("ShaderNodeTexImage")
        tex.image = bpy.data.images["hablox_" + ob.name]
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    ob.data.materials.clear()
    ob.data.materials.append(m)
    for poly in ob.data.polygons:
        poly.material_index = 0


def export(scene, obs, filename):
    for o in scene.objects:
        o.select_set(o in obs)
    bpy.context.view_layer.objects.active = obs[0]
    bpy.ops.export_scene.fbx(filepath=os.path.join(OUT, filename), use_selection=True, object_types={"MESH"},
                             path_mode="COPY", embed_textures=True, mesh_smooth_type="OFF", bake_anim=False)


if __name__ == "__main__":
    scene_, obs_ = build()
    bpy.context.window.scene = scene_
    shade_and_unwrap(scene_, obs_)
    for ob_ in obs_:
        bake(scene_, ob_)
    for ob_ in obs_:
        final_material(ob_)
    export(scene_, obs_, "hablox_cosy_set1.fbx")
