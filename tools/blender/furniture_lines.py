# HABLOX furniture lines: basics, cabin, loft and arcade (about 12 pieces each).
#
# How to use: in Blender's Scripting tab, open this file and press Run.
# It makes its own scene called "HABLOX_Lines" and never touches other scenes.
# It borrows the helpers (mesh builder, bake maths) from cosy_assets.py, which
# has to sit in the same folder.
#
# Same rules as the cosy set: 1 unit = 1 stud, 1 tile = 4 studs, a piece faces
# +X, and (x, y) are studs from the corner of its first tile (y as in the game).
# A footprint is w tiles along x and d tiles along y, so a bed is w2 (headboard
# at the back, x = 0) and a sofa is d2.

import json
import math
import os
import random
import zlib

import bmesh
import bpy
from mathutils import Matrix, Vector

HERE = globals().get("HERE") or os.path.dirname(os.path.abspath(__file__))
COSY = {"__name__": "cosy_assets"}
with open(os.path.join(HERE, "cosy_assets.py")) as _f:
    exec(compile(_f.read(), "cosy_assets.py", "exec"), COSY)

SCENE = "HABLOX_Lines"
OUT = os.path.expanduser("~/Desktop/HABLOX-assets/lines")
TEX = os.path.join(OUT, "textures")
PIX = COSY["PIX"]
rgb, cosy_material, select_only = COSY["rgb"], COSY["material"], COSY["select_only"]
wood, fabric, leafy, plain = COSY["wood"], COSY["fabric"], COSY["leafy"], COSY["plain"]
LEAF, LEAF_LIGHT, LEAF_DARK, SOIL = COSY["LEAF"], COSY["LEAF_LIGHT"], COSY["LEAF_DARK"], COSY["SOIL"]
pi, sin, cos = math.pi, math.sin, math.cos

# ---------------------------------------------------------------- palettes
# M is a line's main colour and MD its darker shade. Only those two change in
# the colour variants. Plants share the leaf greens of the cosy set.

# basics: pale wood dipped in white paint, plain soft cloth
BIRCH, BIRCH_D, LINEN, WHITE, INK, MARIGOLD = 0xE0B67E, 0xB98650, 0xE8DAC0, 0xF8F3E6, 0x57504E, 0xF2A532
B_M, B_D = 0x86B089, 0x5E8A66
# cabin: logs, plaid, warm wood
PINE, BARK, LOGEND, WALNUT, CREAM, HONEY = 0xC98A4B, 0x744A2D, 0xEBC68C, 0x8F5733, 0xF4E4C4, 0xEFB23C
C_M, C_D = 0xC6433B, 0x8E2C30
# loft: worn leather, black metal, crates
IRON, CRATE, CRATE_D, BONE, BRICK, SUN = 0x3B3942, 0xCB9C62, 0x966A40, 0xECE0CA, 0xB65A43, 0xF0B02E
L_M, L_D = 0xB8693D, 0x85472C
# arcade: neon on midnight purple
NIGHT, PURPLE, CYAN, YELLOW, MILK, CHROME = 0x33284F, 0x6A4BB0, 0x3CCBDC, 0xFFD045, 0xF6F0FF, 0xAEB6CE
A_M, A_D = 0xE84F9C, 0xA8307A

WAYS = {  # the three colours every piece of a line comes in
    "basics": [("Sage", {}), ("Sky", {B_M: 0x7CABCC, B_D: 0x527FA6}), ("Rose", {B_M: 0xE39B93, B_D: 0xBD6E6C})],
    "cabin": [("Berry Red", {}), ("Forest", {C_M: 0x55905A, C_D: 0x356042}), ("Lake Blue", {C_M: 0x4F7FB5, C_D: 0x345583})],
    "loft": [("Cognac", {}), ("Olive", {L_M: 0x858F55, L_D: 0x5C653B}), ("Denim", {L_M: 0x5B78A6, L_D: 0x3E5479})],
    "arcade": [("Hot Pink", {}), ("Turquoise", {A_M: 0x2FC2B4, A_D: 0x1E8787}), ("Tangerine", {A_M: 0xFF8B3E, A_D: 0xC95B27})],
}


# ---------------------------------------------------------------- patterns
# A pattern is a little pixel picture (rows from top to bottom, hex colours)
# laid over a surface on the 0.2 stud grid. C(colour) applies the variant.

def mix(a, b, t):
    return sum(round(((a >> s) & 255) * (1 - t) + ((b >> s) & 255) * t) << s for s in (16, 8, 0))


PATTERNS = {}


def pattern(fn):
    PATTERNS[fn.__name__] = fn
    return fn


@pattern
def plaid(C):
    m, d, c = C(C_M), C(C_D), CREAM
    line = [d, d, d, d, m, m, c, m, m, m]

    def px(i, j):
        a, b = line[i], line[j]
        if c in (a, b):
            return mix(a if b == c else b, c, 0.75)
        return mix(d, 0x000000, 0.22) if a == b == d else mix(a, b, 0.5)
    return [[px(i, j) for i in range(10)] for j in range(10)]


@pattern
def bricks(C):
    b, mortar = C(BRICK), 0xD8C7AE
    tones = [b, mix(b, 0xFFFFFF, 0.12), mix(b, 0x000000, 0.12), b, mix(b, 0xE8A060, 0.2)]
    rows = []
    for r in range(8):
        for _ in range(2):
            rows.append([mortar if (i + (r % 2) * 3) % 6 == 5 else tones[((i + (r % 2) * 3) // 6 * 3 + r * 2) % 5] for i in range(30)])
        rows.append([mortar] * 30)
    return rows


@pattern
def checks(C):
    return [[C(A_M) if (i // 3 + j // 3) % 2 else MILK for i in range(6)] for j in range(6)]


@pattern
def planks(C):
    tones = [0xA87A50, 0xA3754C, 0xAE8056, 0xA6784E]
    rows = []
    for r in range(8):
        cut = (r * 13) % 32
        for k in range(5):
            rows.append([0x8E6340 if k == 4 or i == cut else tones[(r + (i > cut)) % 4] for i in range(32)])
    return rows


def art(rows, pal):
    """Registers a pixel picture and returns its pattern name."""
    name = "art_%x" % zlib.crc32(repr((rows, sorted(pal.items()))).encode())
    PATTERNS[name] = lambda C: [[C(pal[ch]) for ch in row] for row in rows]
    return name


def img(name, axis="auto", u=0.0, v=0.0, s=PIX, tone="fabric"):
    """Material spec: pattern `name`, its lower left corner at (u, v)."""
    return (0, "img", axis, name, round(u, 3), round(v, 3), s, tone)


def pattern_nodes(nt, name, axis, u0, v0, s, C):
    N, L = nt.nodes.new, nt.links.new
    rows = PATTERNS[name](C)
    h, w = len(rows), len(rows[0])
    key = "hxp_%s_%x" % (name, zlib.crc32(str(rows).encode()))
    im = bpy.data.images.get(key)
    if not im:
        im = bpy.data.images.new(key, w, h)
        px = []
        for row in reversed(rows):
            for c in row:
                px += [((c >> 16) & 255) / 255, ((c >> 8) & 255) / 255, (c & 255) / 255, 1.0]
        im.pixels = px
        im.pack()

    def m(op, a, b):
        n = N("ShaderNodeMath")
        n.operation = op
        for i, v in enumerate((a, b)):
            if isinstance(v, (int, float)):
                n.inputs[i].default_value = v
            else:
                L(v, n.inputs[i])
        return n.outputs[0]
    pos = N("ShaderNodeSeparateXYZ")
    L(N("ShaderNodeTexCoord").outputs["Object"], pos.inputs[0])
    X, Y, Z = pos.outputs
    if axis == "auto":  # pick the flat view that fits the way the face points
        nor = N("ShaderNodeSeparateXYZ")
        L(N("ShaderNodeNewGeometry").outputs["True Normal"], nor.inputs[0])
        ax, ay, az = (m("ABSOLUTE", o, 0) for o in nor.outputs)
        fz = m("GREATER_THAN", m("MULTIPLY", az, 1.3), m("MAXIMUM", ax, ay))
        fx = m("MULTIPLY", m("GREATER_THAN", ax, ay), m("SUBTRACT", 1.0, fz))
        U = m("ADD", X, m("MULTIPLY", fx, m("SUBTRACT", Y, X)))
        V = m("ADD", Z, m("MULTIPLY", fz, m("SUBTRACT", Y, Z)))
    else:
        U, V = {"x": (Y, Z), "y": (X, Z), "z": (X, Y), "t": (Y, X)}[axis]
    if axis == "t":  # flat on a table, read from the +X side
        V = m("MULTIPLY", V, -1.0)
    uv = N("ShaderNodeCombineXYZ")
    L(m("DIVIDE", m("SUBTRACT", U, u0), s * w), uv.inputs[0])
    L(m("DIVIDE", m("SUBTRACT", V, v0), s * h), uv.inputs[1])
    tex = N("ShaderNodeTexImage")
    tex.image = im
    tex.interpolation = "Closest"
    L(uv.outputs[0], tex.inputs[0])
    return tex.outputs["Color"]


def material(color, style="plain", axis="z", *extra, remap=None):
    """The cosy pixel material, plus patterns and colour variants."""
    remap = remap or {}
    C = lambda c: remap.get(c, c)
    if style != "img":
        return cosy_material(C(color), style, axis)
    name_, u, v, s, tone = extra
    tag = "_".join("%x" % remap[k] for k in sorted(remap)) or "base"
    key = ("hxi_%x" % zlib.crc32(repr((axis, extra, tag)).encode()))
    m = bpy.data.materials.get(key)
    if m:
        return m
    m = cosy_material(0xFFFFFF, tone, "z").copy()
    m.name = key
    nt = m.node_tree
    ramp = next(n for n in nt.nodes if n.type == "VALTORGB")
    for el in ramp.color_ramp.elements:  # shade only, no clipping at white
        pass
    col = pattern_nodes(nt, name_, axis, u, v, s, C)
    mul = nt.nodes.new("ShaderNodeVectorMath")
    mul.operation = "MULTIPLY"
    link = next(l for l in nt.links if l.from_node == ramp)
    target = link.to_socket
    nt.links.new(ramp.outputs["Color"], mul.inputs[0])
    nt.links.new(col, mul.inputs[1])
    nt.links.new(mul.outputs[0], target)
    return m


COSY["material"] = material


# ------------------------------------------------------------ mesh builder

class P(COSY["Piece"]):
    """The cosy mesh builder with lighter defaults and more shapes."""

    def box(self, x0, y0, z0, x1, y1, z1, spec, bevel=0.1, seg=1, rot=None):
        super().box(x0, y0, z0, x1, y1, z1, spec, bevel, seg, rot)

    def puff(self, x0, y0, z0, x1, y1, z1, spec, e=0.36, rot=None, nu=16, nv=6):
        super().puff(x0, y0, z0, x1, y1, z1, spec, e, rot, nu, nv)

    def ball(self, x, y, z, r, spec, rz=None, nu=8, nv=6):
        rz = rz or r
        self.puff(x - r, y - r, z - rz, x + r, y + r, z + rz, spec, e=1, nu=nu, nv=nv)

    def pad(self, x0, y0, z0, x1, y1, z1, spec, seam=None, e=0.32):
        """A cushion with a piped seam round the middle."""
        self.puff(x0, y0, z0, x1, y1, z1, spec, e=e, nu=16, nv=8)
        if seam:
            m, h = (z0 + z1) / 2, min(0.11, (z1 - z0) * 0.14)
            self.puff(x0 - 0.06, y0 - 0.06, m - h, x1 + 0.06, y1 + 0.06, m + h, seam, e=0.24, nu=16, nv=4)

    def rr(self, x0, y0, x1, y1, r, z0, z1, spec, b=0.08, n=4):
        """An upright block with rounded corners (seen from above)."""
        p = bmesh.new()

        def outline(i, z):
            pts = []
            rr = max(r - i, 0.02)
            for cx, cy, a0 in ((x1 - r, y1 - r, 0), (x0 + r, y1 - r, 1), (x0 + r, y0 + r, 2), (x1 - r, y0 + r, 3)):
                for k in range(n + 1):
                    a = pi / 2 * (a0 + k / n)
                    pts.append(p.verts.new((cx + rr * cos(a), cy + rr * sin(a), z)))
            return pts
        rings = [outline(b, z0), outline(0, z0 + b), outline(0, z1 - b), outline(b, z1)]
        for a, c in zip(rings, rings[1:]):
            for j in range(len(a)):
                k = (j + 1) % len(a)
                p.faces.new((a[j], a[k], c[k], c[j]))
        p.faces.new(rings[0])
        p.faces.new(rings[-1])
        self._take(p, spec)

    def prism(self, prof, y0, y1, spec, b=0.07):
        """A flat shape drawn in (x, z), given thickness along y."""
        p = bmesh.new()
        a = [p.verts.new((x, y0, z)) for x, z in prof]
        c = [p.verts.new((x, y1, z)) for x, z in prof]
        p.faces.new(a)
        p.faces.new(c)
        for j in range(len(a)):
            k = (j + 1) % len(a)
            p.faces.new((a[j], a[k], c[k], c[j]))
        if b:
            bmesh.ops.recalc_face_normals(p, faces=p.faces)
            bmesh.ops.bevel(p, geom=p.edges[:], offset=b, segments=1, profile=0.5, affect="EDGES")
        self._take(p, spec)

    def log(self, a, b, r, bark=None, n=10):
        """A log with pale cut ends and one ring."""
        a, b = Vector(a), Vector(b)
        d = (b - a).normalized()
        self.tube([a, b], r, bark or wood(WALNUT, "x" if abs(d.x) > 0.7 else "y" if abs(d.y) > 0.7 else "z"), n=n)
        self.tube([a - d * 0.05, b + d * 0.05], r * 0.8, plain(LOGEND), n=n)
        self.tube([a - d * 0.08, b + d * 0.08], r * 0.4, plain(PINE), n=6)

    def stitches(self, a, b, count, spec, r=0.05):
        """A dashed line of thick stitches."""
        a, b = Vector(a), Vector(b)
        d = (b - a) / count
        for i in range(count):
            self.tube([a + d * (i + 0.2), a + d * (i + 0.8)], r, spec, n=4)

    def mug(self, x, y, z, spec, drink=0x5A3320, s=1.0):
        self.lathe(x, y, [(0.001, z), (0.24 * s, z), (0.28 * s, z + 0.08), (0.28 * s, z + 0.56 * s), (0.22 * s, z + 0.56 * s), (0.22 * s, z + 0.46 * s), (0.001, z + 0.46 * s)], spec, n=10)
        self.lathe(x, y, [(0.001, z + 0.48 * s), (0.215 * s, z + 0.48 * s), (0.001, z + 0.49 * s)], plain(drink), n=10)
        self.tube([(x, y + 0.24 * s, z + 0.46 * s), (x, y + 0.46 * s, z + 0.42 * s), (x, y + 0.46 * s, z + 0.18 * s), (x, y + 0.24 * s, z + 0.12 * s)], 0.055, spec, n=5)

    def blade(self, x, y, z, h, w, yaw, lean, spec):
        """An upright stiff leaf."""
        p = bmesh.new()
        prof = [(0, 0.55), (0.35, 1.0), (0.7, 0.85), (1.0, 0.0)]
        rings = []
        for t, f in prof:
            ww, th = w / 2 * f + 0.015, 0.1 * f + 0.02
            cx = lean * t * t
            rings.append([p.verts.new((cx + q * th + abs(s) * 0.1 * w, s * ww, h * t)) for s, q in ((-1, 0), (0, -1), (1, 0), (0, 1))])
        for a, b in zip(rings, rings[1:]):
            for j in range(4):
                p.faces.new((a[j], a[(j + 1) % 4], b[(j + 1) % 4], b[j]))
        p.faces.new(rings[0])
        p.faces.new(rings[-1])
        self._take(p, spec, Matrix.Translation((x, y, z)) @ Matrix.Rotation(yaw, 4, "Z"))

    def bigleaf(self, base, yaw, length, width, pitch, spec):
        """A fat oval leaf on its own plane, tilted by pitch (degrees)."""
        p = bmesh.new()
        prof = [(0, 0.12), (0.2, 0.72), (0.45, 1.0), (0.72, 0.82), (0.92, 0.35), (1.0, 0.03)]
        top, bot = [], []
        for t, f in prof:
            w = width / 2 * f
            z = -0.35 * length * t * t
            row = [(length * t, -w, z + 0.22 * w), (length * t, 0, z), (length * t, w, z + 0.22 * w)]
            top.append([p.verts.new((x, y, zz + 0.05)) for x, y, zz in row])
            bot.append([p.verts.new((x, y, zz - 0.05)) for x, y, zz in row])
        for i in range(len(prof) - 1):
            for k in (0, 1):
                p.faces.new((top[i][k], top[i][k + 1], top[i + 1][k + 1], top[i + 1][k]))
                p.faces.new((bot[i][k], bot[i + 1][k], bot[i + 1][k + 1], bot[i][k + 1]))
            p.faces.new((top[i][0], top[i + 1][0], bot[i + 1][0], bot[i][0]))
            p.faces.new((top[i][2], bot[i][2], bot[i + 1][2], top[i + 1][2]))
        self._take(p, spec, Matrix.Translation(base) @ Matrix.Rotation(yaw, 4, "Z") @ Matrix.Rotation(-math.radians(pitch), 4, "Y"))

    def panel(self, x, y0, y1, z0, rows, pal, thick=0.1, tone="plain", rim=0.0):
        """A pixel picture standing upright, facing +X."""
        s = (y1 - y0) / len(rows[0])
        self.box(x - thick, y0, z0, x, y1, z0 + s * len(rows), img(art(rows, pal), "x", -y1, z0, s, tone), rim)

    def pixels(self, x, y0, y1, z0, rows, on, spec, depth=0.08):
        """Only the lit pixels of a picture, as small raised blocks."""
        s = (y1 - y0) / len(rows[0])
        for r, line in enumerate(rows):
            c = 0
            while c < len(line):
                if line[c] not in on:
                    c += 1
                    continue
                e = c
                while e < len(line) and line[e] in on:
                    e += 1
                z = z0 + (len(rows) - 1 - r) * s
                self.box(x, y1 - e * s, z, x + depth, y1 - c * s, z + s, spec, 0)
                c = e


FONT = {
    "A": ["011110", "110011", "111111", "110011", "110011"], "C": ["011111", "110000", "110000", "110000", "011111"],
    "E": ["111111", "110000", "111110", "110000", "111111"], "K": ["110011", "110110", "111100", "110110", "110011"],
    "L": ["110000", "110000", "110000", "110000", "111111"], "N": ["110011", "111011", "111111", "110111", "110011"],
    "P": ["111110", "110011", "111110", "110000", "110000"], "S": ["011111", "110000", "011110", "000011", "111110"],
    "W": ["110011", "110011", "110111", "111111", "011010"], "Y": ["110011", "110011", "011110", "001100", "001100"],
    "I": ["11", "11", "11", "11", "11"], "!": ["11", "11", "11", "00", "11"], "O": ["011110", "110011", "110011", "110011", "011110"],
}


def word(text):
    return ["0".join(FONT[ch][r] for ch in text) for r in range(5)]


# ------------------------------------------------------------- the catalogue

PIECES = []


def piece(line, id, name, w=1, d=1, seat=None, walk=None, rarity="Common", price=100, res=512, glow=None, ways=None):
    """Registers a piece. seat = (height in art pixels, studs forward)."""
    def deco(fn):
        PIECES.append(dict(line=line, id=id, name=name, w=w, d=d, seat=seat, walk=bool(seat) if walk is None else walk,
                           rarity=rarity, price=price, res=res, glow=glow, ways=ways or WAYS[line], fn=fn))
        return fn
    return deco


# ------------------------------------------------------------------ basics

def dip_leg(p, x, y, x2, y2, h, r=0.2):
    """Basics signature: a pale leg dipped in white paint."""
    p.tube([(x, y, 0.1), (x2, y2, h)], r, wood(BIRCH), n=8)
    k = 0.3
    p.tube([(x, y, 0), (x + (x2 - x) * k, y + (y2 - y) * k, h * k)], r + 0.035, plain(WHITE), n=8)


@piece("basics", "basicsChair", "Simple Chair", seat=(13, 0.3), price=60, res=256)
def _(p, g):
    for sx in (0, 1):
        for sy in (0, 1):
            dip_leg(p, 0.72 + sx * 2.5, 0.72 + sy * 2.56, 1.0 + sx * 2.0, 1.0 + sy * 2.0, 1.75, 0.21)
    p.rr(0.68, 0.7, 3.32, 3.3, 0.45, 1.6, 2.02, wood(BIRCH, "y"), 0.1)
    p.pad(0.85, 0.84, 1.9, 3.26, 3.16, 2.6, fabric(B_M), fabric(B_D))
    for y in (1.05, 2.95):
        p.tube([(0.95, y, 1.8), (0.72, y, 4.6)], 0.18, wood(BIRCH), n=10)
    p.box(0.46, 0.62, 3.75, 0.92, 3.38, 5.5, wood(BIRCH, "y"), 0.2, 2, rot=("Y", -6))
    p.puff(0.68, 0.95, 4.0, 1.04, 3.05, 5.25, fabric(B_M), rot=("Y", -6))


@piece("basics", "basicsStool", "Round Stool", seat=(13, 0), price=50, res=256)
def _(p, g):
    for k in range(4):
        a = pi / 4 + k * pi / 2
        dip_leg(p, 2 + 1.35 * cos(a), 2 + 1.35 * sin(a), 2 + 0.85 * cos(a), 2 + 0.85 * sin(a), 1.8, 0.21)
    p.lathe(2, 2, [(0.001, 1.6), (1.25, 1.6), (1.36, 1.7), (1.36, 1.98), (0.001, 2.0)], wood(BIRCH, "y"), n=20)
    p.lathe(2, 2, [(1.25, 1.95), (1.42, 2.1), (1.42, 2.32), (1.2, 2.54), (0.5, 2.6), (0.001, 2.52)], fabric(B_M), n=20)
    p.ring(2, 2, 2.2, 1.42, 0.07, 0.08, fabric(B_D), n=20)
    p.ball(2, 2, 2.54, 0.16, plain(MARIGOLD), 0.09)


@piece("basics", "basicsArmchair", "Soft Armchair", seat=(13, 0.55), price=140)
def _(p, g):
    for x in (0.75, 3.25):
        for y in (0.7, 3.3):
            dip_leg(p, x, y, x, y, 0.7, 0.24)
    p.box(0.4, 0.4, 0.55, 3.55, 3.6, 1.55, fabric(B_D), 0.25, 2)
    p.puff(0.2, 0.3, 0.9, 1.3, 3.7, 4.9, fabric(B_M), e=0.3, rot=("Y", -4), nu=20)
    for y0, y1 in ((0.1, 0.95), (3.05, 3.9)):
        p.puff(0.35, y0, 0.75, 3.65, y1, 3.35, fabric(B_M), e=0.3, nu=20)
    p.pad(0.95, 0.88, 1.45, 3.72, 3.12, 2.6, fabric(LINEN), fabric(B_D))
    p.puff(1.0, 1.15, 2.5, 1.55, 2.7, 4.0, fabric(MARIGOLD), e=0.5, rot=(("Y", -16), ("X", 8)))


@piece("basics", "basicsTable", "Round Table", price=90, res=512)
def _(p, g):
    for k in range(3):
        a = pi / 3 + k * 2 * pi / 3
        dip_leg(p, 2 + 1.4 * cos(a), 2 + 1.4 * sin(a), 2 + 0.75 * cos(a), 2 + 0.75 * sin(a), 2.9, 0.22)
    p.lathe(2, 2, [(0.001, 2.75), (1.1, 2.8), (1.2, 2.95), (0.001, 3.1)], wood(BIRCH_D), n=20)
    p.lathe(2, 2, [(0.001, 3.0), (1.55, 3.0), (1.72, 3.1), (1.72, 3.38), (1.62, 3.48), (0.001, 3.48)], wood(BIRCH, "y"), n=28)
    p.lathe(2, 2, [(0.001, 3.4), (1.36, 3.4), (1.36, 3.51), (1.3, 3.54), (0.001, 3.54)], plain(B_M), n=28)
    p.lathe(2.45, 1.5, [(0.001, 3.54), (0.42, 3.54), (0.42, 3.6), (0.001, 3.6)], fabric(LINEN), n=14)
    p.mug(2.45, 1.5, 3.6, plain(MARIGOLD), s=1.1)
    p.box(1.05, 1.9, 3.54, 2.0, 3.1, 3.74, plain(INK), 0.04, rot=("Z", 12))
    p.box(1.1, 1.95, 3.72, 1.92, 3.0, 3.9, plain(WHITE), 0.04, rot=("Z", -6))


@piece("basics", "basicsLongTable", "Long Table", d=2, price=130)
def _(p, g):
    for x in (0.7, 3.3):
        for y in (0.85, 7.15):
            dip_leg(p, x, y, x + (2 - x) * 0.1, y + (4 - y) * 0.05, 3.05, 0.25)
    p.box(0.65, 0.8, 2.65, 3.35, 7.2, 3.05, wood(BIRCH_D, "y"), 0.08)
    p.rr(0.28, 0.25, 3.72, 7.75, 0.5, 3.0, 3.5, wood(BIRCH, "y"), 0.12)
    runner = art(["mmllmm"] * 1 + ["dmllmd"] + ["mmllmm"] * 2, {"m": B_M, "d": B_D, "l": LINEN})
    p.box(1.4, 0.12, 2.7, 2.6, 7.88, 3.56, img(runner, "auto", 1.4, 0), 0.06)
    # Fruit bowl, plates
    p.lathe(2, 4, [(0.001, 3.55), (0.35, 3.55), (0.75, 3.95), (0.8, 4.12), (0.68, 4.12), (0.4, 3.85), (0.001, 3.8)], plain(WHITE), n=18)
    for x, y, z in ((1.75, 3.75, 4.1), (2.25, 3.8, 4.1), (2.0, 4.3, 4.1), (2.0, 3.95, 4.42)):
        p.ball(x, y, z, 0.29, plain(MARIGOLD))
    p.leaf((2.0, 3.95, 4.66), 0.6, 0.45, 0.26, 0.2, 0.15, leafy(LEAF), n=3)
    for y in (1.6, 6.4):
        p.lathe(2, y, [(0.001, 3.55), (0.4, 3.55), (0.62, 3.66), (0.4, 3.63), (0.001, 3.62)], plain(WHITE), n=16)


@piece("basics", "basicsBed", "Single Bed", w=2, seat=(13, 0), price=180)
def _(p, g):
    for x in (0.65, 7.3):
        for y in (0.6, 3.4):
            dip_leg(p, x, y, x, y, 1.0, 0.27)
    p.box(0.35, 0.3, 0.75, 7.65, 3.7, 1.35, wood(BIRCH, "x"), 0.12)
    p.box(0.2, 0.15, 0.6, 0.75, 3.85, 4.9, wood(BIRCH, "y"), 0.22, 2)
    p.puff(0.55, 0.45, 2.5, 1.0, 3.55, 4.6, fabric(B_M), e=0.25)
    p.box(0.7, 0.38, 1.25, 7.55, 3.62, 2.35, fabric(WHITE), 0.25, 2)
    p.box(2.9, 0.25, 1.15, 7.68, 3.75, 2.58, fabric(B_M), 0.28, 3)
    p.box(2.45, 0.22, 1.2, 3.35, 3.78, 2.66, fabric(LINEN), 0.2, 2)
    p.puff(0.85, 0.65, 2.15, 2.35, 3.35, 2.95, fabric(WHITE), e=0.45, nu=20)
    for x in (4.4, 5.6, 6.8):  # quilting
        p.tube([(x, 0.22, 1.3), (x, 0.24, 2.4), (x, 0.5, 2.6), (x, 3.5, 2.6), (x, 3.76, 2.4), (x, 3.78, 1.3)], 0.05, fabric(B_D), n=5)
    p.puff(4.7, 1.2, 2.5, 5.9, 2.1, 2.72, plain(MARIGOLD), e=0.2, rot=("Z", 20))  # an open book
    p.puff(4.75, 1.25, 2.6, 5.85, 2.05, 2.8, plain(WHITE), e=0.2, rot=("Z", 20))


@piece("basics", "basicsShelf", "Box Shelf", price=150)
def _(p, g):
    p.box(0.4, 0.3, 0.3, 0.6, 3.7, 7.5, wood(BIRCH_D), 0.02)
    for y in (0.22, 3.48):
        p.box(0.35, y, 0.25, 2.35, y + 0.3, 7.6, wood(BIRCH), 0.08)
        for x in (0.65, 2.05):
            p.tube([(x, y + 0.15, 0), (x, y + 0.15, 0.35)], 0.17, plain(WHITE), n=8)
    for z in (0.35, 2.7, 5.05, 7.4):
        p.box(0.35, 0.3, z, 2.35, 3.7, z + 0.28, wood(BIRCH, "y"), 0.06)
    for y in (0.62, 2.05):  # storage boxes
        p.box(0.75, y, 0.65, 2.28, y + 1.32, 2.15, fabric(B_M), 0.14, 2)
        p.box(2.2, y + 0.4, 1.3, 2.36, y + 0.92, 1.6, plain(WHITE), 0.05)
    y = 0.6
    for w, h, c in ((0.36, 1.6, B_D), (0.3, 1.35, MARIGOLD), (0.4, 1.7, LINEN), (0.3, 1.45, INK), (0.34, 1.6, B_M)):
        p.box(0.8, y, 2.98, 2.0, y + w, 2.98 + h, plain(c), 0.05)
        y += w + 0.03
    p.ball(1.5, 2.98, 3.4, 0.42, plain(WHITE), nu=12, nv=8)
    p.box(0.8, 2.0, 5.33, 1.95, 3.35, 5.6, plain(MARIGOLD), 0.05)
    p.box(0.85, 2.1, 5.6, 1.9, 3.25, 5.85, plain(B_D), 0.05)
    p.lathe(1.4, 1.2, [(0.001, 5.33), (0.36, 5.33), (0.46, 6.0), (0.36, 6.0), (0.001, 5.9)], plain(WHITE), n=12)
    for k in range(7):
        p.leaf((1.4, 1.2, 5.95), k * 0.9, 0.62, 0.32, 0.75, 0.6, leafy((LEAF, LEAF_LIGHT)[k % 2]), n=4)
    p.puff(0.75, 0.8, 7.66, 2.0, 2.4, 8.2, fabric(LINEN), e=0.3)
    p.box(0.8, 2.6, 7.68, 1.9, 3.4, 8.3, plain(B_M), 0.1)


@piece("basics", "basicsLamp", "Tripod Lamp", price=90, glow=0xFFEFC8, res=256)
def _(p, g):
    for k in range(3):
        a = k * 2 * pi / 3
        dip_leg(p, 2 + 1.35 * cos(a), 2 + 1.35 * sin(a), 2 + 0.16 * cos(a), 2 + 0.16 * sin(a), 5.3, 0.17)
    p.lathe(2, 2, [(0.001, 4.9), (0.32, 4.9), (0.4, 5.05), (0.4, 5.35), (0.2, 5.5), (0.14, 6.2), (0.001, 6.2)], plain(INK), n=12)
    p.lathe(2, 2, [(1.36, 5.62), (1.44, 5.66), (1.44, 6.1), (1.36, 6.14)], fabric(B_M), n=24)
    p.lathe(2, 2, [(1.36, 7.86), (1.44, 7.9), (1.44, 8.1), (1.36, 8.14), (1.28, 8.1), (1.28, 7.9)], fabric(B_M), n=24)
    p.tube([(2, 2, 8.0), (2, 2, 8.35)], 0.09, plain(INK), n=6)
    p.ball(2, 2, 8.42, 0.16, plain(MARIGOLD))
    p.tube([(3.2, 2.2, 5.7), (3.2, 2.2, 4.9)], 0.05, plain(INK), n=5)
    p.ball(3.2, 2.2, 4.8, 0.13, plain(MARIGOLD))
    g.lathe(2, 2, [(0.001, 5.7), (1.36, 5.7), (1.36, 8.05), (0.001, 8.05)], plain(LINEN), n=24)


@piece("basics", "basicsCube", "Cube Seat", seat=(13, 0), price=60, res=256)
def _(p, g):
    p.box(0.55, 0.55, 0.0, 3.45, 3.45, 2.2, fabric(B_M), 0.3, 3)
    p.pad(0.55, 0.55, 1.75, 3.45, 3.45, 2.6, fabric(LINEN), e=0.22)
    p.puff(0.45, 0.45, 1.85, 3.55, 3.55, 2.07, fabric(B_D), e=0.2, nu=20, nv=4)
    p.puff(0.45, 0.45, 0.1, 3.55, 3.55, 0.32, fabric(B_D), e=0.2, nu=20, nv=4)
    p.tube([(3.42, 1.4, 1.35), (3.68, 1.6, 1.15), (3.68, 2.4, 1.15), (3.42, 2.6, 1.35)], 0.11, fabric(MARIGOLD), n=6)
    p.ball(2, 2, 2.58, 0.15, plain(MARIGOLD), 0.07)


@piece("basics", "basicsRug", "Soft Rug", w=2, d=2, walk=True, price=120)
def _(p, g):
    n = 38
    rows = []
    for j in range(n):
        row = ""
        for i in range(n):
            a, b = min(i, n - 1 - i), min(j, n - 1 - j)
            e = min(a, b)
            if e < 2:
                row += "d"
            elif e < 4:
                row += "w"
            elif e < 6:
                row += "m"
            else:  # big soft dots
                u, v = (i - 4) % 10, (j - 4) % 10
                dot = (u - 4.5) ** 2 + (v - 4.5) ** 2 < 8
                row += ("y" if ((i - 4) // 10 + (j - 4) // 10) % 3 == 1 else "m") if dot else "l"
        rows.append(row)
    spec = img(art(rows, {"d": B_D, "w": WHITE, "m": B_M, "l": LINEN, "y": MARIGOLD}), "z", 0.2, -7.8)
    p.rr(0.2, 0.2, 7.8, 7.8, 0.9, 0, 0.22, spec, 0.07, n=6)
    for k in range(24):  # tufted edge
        t = 0.9 + 6.2 * (k % 6) / 5
        x, y = ((t, 0.2), (7.8, t), (t, 7.8), (0.2, t))[k // 6]
        p.ball(x, y, 0.12, 0.17, fabric(B_M), 0.12, nu=6, nv=4)


@piece("basics", "basicsPlant", "Snake Plant", price=80, res=512)
def _(p, g):
    p.lathe(2, 2, [(0.001, 0), (0.95, 0), (1.05, 0.1), (1.16, 0.85)], plain(WHITE), n=20)
    p.lathe(2, 2, [(1.14, 0.8), (1.18, 0.85), (1.34, 1.95), (1.28, 2.08), (1.14, 2.08), (1.1, 1.85), (0.001, 1.85)], plain(B_M), n=20)
    p.lathe(2, 2, [(1.12, 1.8), (0.001, 1.95)], leafy(SOIL), n=16)
    rnd = random.Random(3)
    for k in range(13):
        a = k * 2.4
        r = 0.12 + 0.75 * math.sqrt(k / 13)
        h = 4.6 - r * 1.9 + rnd.uniform(-0.3, 0.4)
        x, y = 2 + r * cos(a), 2 + r * sin(a)
        p.blade(x, y, 1.8, h, 0.8, a, 0.2 + r * 0.6, leafy(LEAF_LIGHT))
        p.blade(x + 0.05 * cos(a), y + 0.05 * sin(a), 1.8, h * 0.93, 0.5, a, 0.24 + r * 0.6, leafy(LEAF_DARK if k % 2 else LEAF))
    for x, y in ((2.85, 1.6), (2.7, 2.6)):
        p.ball(x, y, 1.96, 0.18, plain(LINEN), 0.12, nu=6, nv=4)


@piece("basics", "basicsDivider", "Folding Screen", d=2, price=160)
def _(p, g):
    pts = [(1.5, 0.25), (2.4, 2.1), (1.5, 4.0), (2.4, 5.9), (1.5, 7.75)]
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        mid = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        ln = math.hypot(b[0] - a[0], b[1] - a[1]) - 0.1
        deg = math.degrees(math.atan2(b[1] - a[1], b[0] - a[0])) - 90

        def bar(u0, u1, z0, z1, t, spec, bev=0.08):
            # a box in the panel's own frame (u runs along the panel)
            q = Matrix.Rotation(math.radians(deg), 4, "Z") @ Vector((0, (u0 + u1) / 2, 0))
            cx, cy = mid[0] + q.x, mid[1] + q.y
            p.box(cx - t / 2, cy - (u1 - u0) / 2, z0, cx + t / 2, cy + (u1 - u0) / 2, z1, spec, bev, rot=("Z", deg))
        h = ln / 2
        bar(-h, -h + 0.3, 0, 6.9, 0.36, wood(BIRCH))
        bar(h - 0.3, h, 0, 6.9, 0.36, wood(BIRCH))
        for z in (0.5, 4.3, 6.4):
            bar(-h + 0.2, h - 0.2, z, z + 0.32, 0.32, wood(BIRCH, "y"))
        bar(-h + 0.25, h - 0.25, 0.7, 4.4, 0.18, fabric(B_M if i % 2 == 0 else LINEN), 0.02)
        bar(-h + 0.25, h - 0.25, 4.5, 6.5, 0.18, fabric(LINEN if i % 2 == 0 else B_M), 0.02)
        for s in (-1, 1):
            bar(s * (h - 0.15) - 0.17, s * (h - 0.15) + 0.17, 0, 0.6, 0.42, plain(WHITE), 0.05)
    # A scarf thrown over one panel
    for k, c in enumerate((MARIGOLD, MARIGOLD, LINEN, MARIGOLD, MARIGOLD)):
        y = 2.65 + k * 0.2
        x = 2.4 - (y - 2.1) * 0.9 / 1.9
        p.tube([(x + 0.3, y, 4.9), (x + 0.3, y, 6.8), (x + 0.12, y, 7.02), (x - 0.12, y, 7.02), (x - 0.3, y, 6.8), (x - 0.3, y, 5.6)], 0.13, fabric(c), n=6)


# ------------------------------------------------------------------- cabin

PLAID = img("plaid")


def bear(p, x, y, z, s=1.0, body=PINE):
    """A small plush bear, sitting and facing +X."""
    f, c = fabric(body), fabric(CREAM)
    p.ball(x, y, z + 0.4 * s, 0.4 * s, f, 0.45 * s)
    p.ball(x + 0.12 * s, y, z + 0.4 * s, 0.32 * s, c)
    p.ball(x + 0.05 * s, y, z + 1.05 * s, 0.36 * s, f, nu=10)
    p.ball(x + 0.34 * s, y, z + 0.97 * s, 0.15 * s, c)
    p.ball(x + 0.47 * s, y, z + 1.02 * s, 0.06 * s, plain(BARK), nu=6, nv=4)
    for d in (-1, 1):
        p.ball(x, y + d * 0.28 * s, z + 1.36 * s, 0.14 * s, f, nu=6, nv=4)
        p.ball(x + 0.36 * s, y + d * 0.15 * s, z + 1.14 * s, 0.05 * s, plain(BARK), nu=6, nv=4)
        p.ball(x + 0.42 * s, y + d * 0.28 * s, z + 0.17 * s, 0.17 * s, f, nu=6, nv=4)
        p.ball(x + 0.12 * s, y + d * 0.42 * s, z + 0.55 * s, 0.15 * s, f, nu=6, nv=4)


@piece("cabin", "cabinArmchair", "Log Armchair", seat=(13, 0.5), price=160)
def _(p, g):
    b = wood(WALNUT)
    for y in (0.45, 3.55):
        p.log((3.35, y, 0), (3.35, y, 3.1), 0.32)
        p.log((0.6, y, 0), (0.5, y, 5.0), 0.34)
        p.log((0.2, y, 3.35), (3.85, y, 3.35), 0.34)
        p.log((0.4, y, 1.25), (3.6, y, 1.25), 0.24, n=8)
    p.log((3.3, 0.2, 1.1), (3.3, 3.8, 1.1), 0.28)
    p.log((0.5, 0.1, 4.75), (0.5, 3.9, 4.75), 0.3)
    p.box(0.6, 0.6, 1.1, 3.3, 3.4, 1.5, wood(PINE, "y"), 0.08)
    p.puff(0.62, 0.72, 2.0, 1.5, 3.28, 4.95, PLAID, e=0.34, rot=("Y", -8), nu=20, nv=8)
    p.pad(0.95, 0.72, 1.45, 3.62, 3.28, 2.6, PLAID, fabric(C_D))
    p.puff(1.35, 0.95, 2.5, 1.85, 2.2, 3.75, fabric(HONEY), e=0.5, rot=(("Y", -18), ("X", -8)))


@piece("cabin", "cabinSofa", "Log Sofa", d=2, seat=(13, 0.6), price=280)
def _(p, g):
    for y in (0.45, 7.55):
        p.log((3.35, y, 0), (3.35, y, 3.1), 0.32)
        p.log((0.6, y, 0), (0.5, y, 4.9), 0.34)
        p.log((0.2, y, 3.35), (3.85, y, 3.35), 0.34)
        p.log((0.4, y, 1.25), (3.6, y, 1.25), 0.24, n=8)
    p.log((3.3, 0.2, 1.1), (3.3, 7.8, 1.1), 0.28)
    p.log((0.5, 0.1, 4.75), (0.5, 7.9, 4.75), 0.32)
    p.tube([(3.2, 4, 0), (3.2, 4, 1.0)], 0.26, wood(WALNUT), n=8)
    p.box(0.6, 0.6, 1.1, 3.3, 7.4, 1.5, wood(PINE, "y"), 0.08)
    for y0, y1 in ((0.72, 3.98), (4.02, 7.28)):
        p.puff(0.62, y0, 2.0, 1.5, y1, 4.95, PLAID, e=0.3, rot=("Y", -8), nu=20, nv=8)
        p.pad(0.95, y0, 1.45, 3.65, y1, 2.6, PLAID, fabric(C_D))
    p.puff(1.35, 0.9, 2.5, 1.85, 2.3, 3.8, fabric(HONEY), e=0.5, rot=(("Y", -18), ("X", -8)))
    bear(p, 1.95, 3.1, 2.5, 0.95)
    # Fluffy throw over the back and the seat
    for i in range(6):
        y = 5.55 + i * 0.26
        p.tube([(0.1, y, 3.4), (0.15, y, 4.9), (0.5, y, 5.22), (1.0, y, 5.05), (1.55, y, 3.9), (1.75, y, 2.75), (2.9, y, 2.72), (3.72, y, 2.5), (3.8, y, 1.7)], 0.17, fabric(CREAM if i % 3 else HONEY), n=6)


@piece("cabin", "cabinRockingChair", "Rocking Chair", seat=(13, 0.3), rarity="Uncommon", price=320)
def _(p, g):
    for y in (0.75, 3.25):
        arc = [(2 + 2.05 * t, y, 0.2 + 0.62 * t * t) for t in (-0.97, -0.7, -0.35, 0, 0.35, 0.7, 0.95)]
        p.tube(arc, 0.2, wood(WALNUT, "x"), n=8)
        p.tube([(0.95, y, 0.3), (0.95, y, 2.0)], 0.2, wood(PINE), n=8)
        p.tube([(3.05, y, 0.3), (3.0, y, 3.5)], 0.2, wood(PINE), n=8)
        p.tube([(0.95, y, 1.7), (0.75, y, 4.0), (0.35, y, 6.0)], 0.2, wood(PINE), n=8)
        p.ball(0.32, y, 6.12, 0.27, wood(WALNUT))
        p.box(0.6, y - 0.28, 3.42, 3.45, y + 0.28, 3.72, wood(WALNUT, "x"), 0.12)
    p.box(0.8, 0.6, 1.65, 3.3, 3.4, 2.0, wood(PINE, "y"), 0.12)
    p.tube([(3.05, 0.75, 0.95), (3.05, 3.25, 0.95)], 0.13, wood(PINE, "y"), n=6)
    p.pad(0.9, 0.95, 1.9, 3.3, 3.05, 2.6, PLAID, fabric(C_D))
    for y in (1.3, 2.0, 2.7):
        p.tube([(0.85, y, 1.9), (0.72, y, 3.9), (0.38, y, 5.6)], 0.13, wood(PINE), n=6)
    p.box(0.22, 0.6, 5.15, 0.62, 3.4, 5.95, wood(WALNUT, "y"), 0.16, rot=("Y", -10))
    p.box(0.55, 0.7, 2.95, 0.95, 3.3, 3.3, wood(WALNUT, "y"), 0.12, rot=("Y", -5))
    for i in range(7):  # knitted blanket over one arm
        x = 1.35 + i * 0.22
        c = (CREAM, HONEY, CREAM, C_M, CREAM, HONEY, CREAM)[i]
        p.tube([(x, 3.66, 1.9), (x, 3.66, 3.7), (x, 3.45, 3.86), (x, 3.05, 3.86), (x, 2.84, 3.6), (x, 2.84, 2.8)], 0.13, fabric(c), n=6)


@piece("cabin", "cabinBed", "Plaid Log Bed", w=2, d=2, seat=(14, 0), rarity="Uncommon", price=520, res=1024)
def _(p, g):
    for y in (0.5, 7.5):
        p.log((0.55, y, 0), (0.55, y, 5.6), 0.42)
        p.log((7.35, y, 0), (7.35, y, 3.1), 0.4)
        p.log((0.5, y, 1.15), (7.4, y, 1.15), 0.32)
    for z in (2.5, 3.3, 4.1, 4.9):
        p.log((0.55, 0.15, z), (0.55, 7.85, z), 0.4)
    for z in (1.15, 1.95):
        p.log((7.35, 0.15, z), (7.35, 7.85, z), 0.36)
    p.box(0.8, 0.6, 0.9, 7.1, 7.4, 2.4, fabric(CREAM), 0.25, 2)
    p.box(2.9, 0.42, 1.25, 7.08, 7.58, 2.78, PLAID, 0.32, 3)
    p.box(2.35, 0.4, 1.3, 3.4, 7.6, 2.88, fabric(CREAM), 0.24, 2)
    for y0 in (0.85, 4.2):
        p.puff(0.95, y0, 2.15, 2.5, y0 + 2.95, 3.15, fabric(WHITE), e=0.45, nu=20)
    p.puff(1.6, 2.9, 2.5, 2.25, 5.1, 3.75, PLAID, e=0.5, rot=("Y", -24))
    p.box(5.5, 0.36, 1.7, 6.8, 7.64, 3.0, fabric(HONEY), 0.25, 2)  # folded blanket
    for y in (0.34, 7.66):
        p.stitches((5.6, y, 1.85), (6.7, y, 1.85), 5, fabric(CREAM), 0.06)
    for x in (5.65, 6.65):
        p.stitches((x, 0.8, 3.01), (x, 7.2, 3.01), 14, fabric(CREAM), 0.06)
    bear(p, 2.6, 6.1, 2.75, 1.1)


@piece("cabin", "cabinStumpTable", "Stump Table", price=110)
def _(p, g):
    n = 16
    rnd = random.Random(8)
    p.lathe(2, 2, [(0.001, 0), (1.7, 0), (1.62, 0.35), (1.35, 0.9), (1.28, 2.0), (1.38, 2.75), (1.3, 2.9), (0.001, 2.9)], wood(BARK), n=n)
    for k in range(6):  # roots
        a = k * pi / 3 + 0.3
        p.tube([(2 + 1.1 * cos(a), 2 + 1.1 * sin(a), 1.2), (2 + 1.45 * cos(a), 2 + 1.45 * sin(a), 0.5), (2 + 1.85 * cos(a), 2 + 1.85 * sin(a), 0.16)], 0.26, wood(BARK), n=6)
    for k in range(9):  # bark ridges
        a = k * 2 * pi / 9
        h = rnd.uniform(0.3, 0.9)
        p.tube([(2 + 1.3 * cos(a), 2 + 1.3 * sin(a), h), (2 + 1.36 * cos(a), 2 + 1.36 * sin(a), 2.7)], 0.1, wood(WALNUT), n=5)
    p.lathe(2, 2, [(1.22, 2.85), (1.22, 3.0), (0.001, 3.0)], plain(LOGEND), n=n)
    for r in (0.95, 0.62, 0.3):
        p.ring(2, 2, 3.0, r, 0.05, 0.03, plain(PINE), n=14)
    p.box(1.1, 1.0, 2.98, 2.35, 2.35, 3.08, PLAID, 0.02, rot=("Z", 20))
    p.mug(1.75, 1.65, 3.08, plain(C_M), s=1.25)
    p.ball(1.7, 1.6, 3.72, 0.12, plain(CREAM))
    p.ball(1.86, 1.72, 3.72, 0.1, plain(CREAM))
    p.lathe(2.65, 2.55, [(0.001, 3.0), (0.3, 3.0), (0.33, 3.1), (0.16, 3.12), (0.16, 3.6), (0.001, 3.62)], plain(CREAM), n=10)
    for x, y, r in ((3.5, 2.6, 0.26), (3.62, 2.15, 0.18)):  # mushrooms on the root
        p.lathe(x, y, [(0.1, 0), (0.1, 0.4)], plain(CREAM), n=8)
        p.lathe(x, y, [(0.1, 0.36), (r, 0.36), (r * 0.85, 0.36 + r * 0.6), (0.001, 0.36 + r)], plain(C_M), n=10)


@piece("cabin", "cabinCoffeeTable", "Split Log Table", d=2, price=150)
def _(p, g):
    for y in (1.3, 6.7):
        p.log((0.75, y, 0.4), (3.25, y, 0.4), 0.4)
        for x in (1.2, 2.8):
            p.tube([(x, y, 0.4), (x, y, 1.9)], 0.3, wood(WALNUT), n=8)
    # Live edge slab: a wavy plank with bark sides
    rnd = random.Random(2)
    pts = []
    m = 9
    for i in range(m):
        pts.append((0.55 + rnd.uniform(-0.2, 0.2), 0.35 + 7.3 * i / (m - 1)))
    for i in range(m):
        pts.append((3.45 + rnd.uniform(-0.2, 0.2), 7.65 - 7.3 * i / (m - 1)))
    for z0, z1, grow, spec in ((1.75, 2.28, 0.08, wood(BARK, "y")), (2.0, 2.42, -0.08, wood(PINE, "y"))):
        bm = bmesh.new()
        a = [bm.verts.new((2 + (x - 2) * (1 + grow * 0.55), 4 + (y - 4) * (1 + grow * 0.2), z0)) for x, y in pts]
        c = [bm.verts.new((v.co.x, v.co.y, z1)) for v in a]
        bm.faces.new(a)
        bm.faces.new(c)
        for j in range(len(a)):
            k = (j + 1) % len(a)
            bm.faces.new((a[j], a[k], c[k], c[j]))
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bmesh.ops.bevel(bm, geom=bm.edges[:], offset=0.06, segments=1, profile=0.5, affect="EDGES")
        p._take(bm, spec)
    p.box(0.95, 2.7, 2.36, 3.05, 5.5, 2.5, PLAID, 0.03)
    for y in (2.62, 5.58):
        for k in range(7):
            p.box(1.0 + k * 0.3, y - 0.12, 2.4, 1.14 + k * 0.3, y + 0.12, 2.49, fabric(CREAM), 0)
    p.lathe(2.0, 4.1, [(0.001, 2.5), (0.5, 2.5), (0.78, 2.64), (0.5, 2.6), (0.001, 2.6)], plain(CREAM), n=16)
    for x, y, z in ((1.8, 3.85, 2.68), (2.25, 3.95, 2.68), (1.95, 4.4, 2.68), (2.0, 4.08, 2.82)):  # cookies
        p.lathe(x, y, [(0.001, z - 0.08), (0.25, z - 0.06), (0.22, z + 0.06), (0.001, z + 0.08)], plain(PINE), n=10)
        p.ball(x + 0.08, y + 0.05, z + 0.08, 0.06, plain(BARK), nu=5, nv=4)
    p.mug(1.5, 6.4, 2.42, plain(C_M), s=1.2)
    p.mug(2.6, 1.7, 2.42, plain(HONEY), s=1.2)


@piece("cabin", "cabinLantern", "Lantern Post", rarity="Uncommon", price=300, glow=0xFFC766)
def _(p, g):
    p.lathe(1.3, 2, [(0.001, 0), (1.0, 0), (1.05, 0.12), (0.95, 0.6), (0.85, 0.7), (0.001, 0.7)], wood(BARK), n=14)
    p.lathe(1.3, 2, [(0.82, 0.68), (0.8, 0.76), (0.001, 0.76)], plain(LOGEND), n=14)
    p.log((1.3, 2, 0.6), (1.3, 2, 8.2), 0.26)
    p.log((0.6, 2, 7.6), (3.5, 2, 7.6), 0.22, n=8)
    p.tube([(1.4, 2, 6.3), (2.3, 2, 7.5)], 0.16, wood(WALNUT, "x"), n=6)
    p.tube([(3.0, 2, 7.6), (3.0, 2, 6.75)], 0.06, plain(BARK), n=5)
    p.ring(3.0, 2, 7.6, 0.27, 0.07, 0.1, fabric(CREAM), n=12)
    # The lantern
    p.lathe(3.0, 2, [(0.001, 6.85), (0.14, 6.8), (0.3, 6.55), (0.8, 6.3), (0.8, 6.15), (0.001, 6.15)], plain(C_M), n=12)
    p.lathe(3.0, 2, [(0.001, 4.5), (0.72, 4.5), (0.76, 4.6), (0.66, 4.8), (0.001, 4.8)], plain(C_M), n=12)
    for k in range(4):
        a = pi / 4 + k * pi / 2
        p.tube([(3 + 0.64 * cos(a), 2 + 0.64 * sin(a), 4.7), (3 + 0.64 * cos(a), 2 + 0.64 * sin(a), 6.25)], 0.075, plain(C_D), n=5)
    g.lathe(3.0, 2, [(0.001, 4.82), (0.5, 4.82), (0.56, 5.0), (0.56, 5.95), (0.5, 6.13), (0.001, 6.13)], plain(HONEY), n=12)
    # Scarf round the post, a little pine branch
    p.ring(1.3, 2, 5.0, 0.3, 0.14, 0.2, PLAID, n=12)
    p.box(1.45, 2.05, 3.7, 1.65, 2.5, 5.0, PLAID, 0.06)
    for k in range(6):
        p.leaf((1.3, 2, 0.8), k * 1.05, 0.85, 0.3, 0.5, 0.45, leafy((LEAF_DARK, LEAF)[k % 2]), n=3)
    for k in range(3):
        p.ball(1.3 + 0.42 * cos(k * 2.1 + 0.4), 2 + 0.42 * sin(k * 2.1 + 0.4), 0.98, 0.13, plain(C_M), nu=6, nv=4)


@piece("cabin", "cabinRug", "Woven Rug", w=2, d=2, walk=True, price=150)
def _(p, g):
    W, H = 36, 32
    grid = [["c"] * W for _ in range(H)]
    for j in range(H):
        for i in range(W):
            e = min(i, W - 1 - i)
            z = abs((j % 8) - 4)
            if e < 2:
                ch = "b"
            elif e < 4:
                ch = "m"
            elif 5 <= e - z * 0.5 < 7:
                ch = "h"
            elif 7 <= e - z * 0.5 < 10:
                ch = "m"
            elif 10 <= e - z * 0.5 < 11:
                ch = "d"
            else:
                ch = "c"
            grid[j][i] = ch
    tree = ["...g...", "..ggg..", ".ggggg.", "..ggg..", ".ggggg.", "ggggggg", "...b..."]
    for y0 in (2, 12, 22):  # little pine trees down the middle
        for r, row in enumerate(tree):
            for c, ch in enumerate(row):
                if ch != ".":
                    grid[y0 + r][14 + c] = ch
    rows = ["".join(r) for r in grid]
    pal = {"b": BARK, "m": C_M, "d": C_D, "h": HONEY, "c": CREAM, "g": LEAF_DARK}
    p.rr(0.4, 0.8, 7.6, 7.2, 0.15, 0, 0.2, img(art(rows, pal), "z", 0.4, -7.2), 0.06, n=2)
    for k in range(18):
        x = 0.6 + k * 0.4
        for a, b in ((0.85, 0.3), (7.15, 7.7)):
            p.tube([(x, a, 0.1), (x, b, 0.09)], 0.085, fabric(CREAM), n=5)


@piece("cabin", "cabinWardrobe", "Cabin Wardrobe", d=2, rarity="Uncommon", price=480, res=1024)
def _(p, g):
    for y in (0.55, 7.45):
        for x in (0.7, 2.9):
            p.log((x, y, 0), (x, y, 8.6), 0.3)
    p.box(0.45, 0.5, 0.5, 2.9, 7.5, 8.3, wood(WALNUT), 0.05)
    p.box(0.3, 0.2, 0.35, 3.25, 7.8, 0.85, wood(BARK, "y"), 0.1)
    p.box(0.25, 0.1, 8.25, 3.4, 7.9, 8.7, wood(BARK, "y"), 0.12)
    tree = ["......g......", ".....ggg.....", "....ggggg....", ".....ggg.....", "....ggggg....", "...ggggggg...", "....ggggg....", "...ggggggg...", "..ggggggggg..", "......b......", "......b......"]
    for k, y0 in enumerate((0.95, 4.05)):
        y1 = y0 + 3.0
        p.box(2.85, y0, 2.75, 3.12, y1, 8.1, wood(PINE), 0.07)
        p.panel(3.17, y0 + 0.2, y1 - 0.2, 4.2, ["m" * 13] * 1 + [r.replace(".", "m") for r in tree] + ["m" * 13] * 2, {"m": C_M, "g": CREAM, "b": CREAM}, 0.1, rim=0.03)
        for z in (3.05, 7.4):
            p.box(3.05, y0 + 0.2, z, 3.2, y1 - 0.2, z + 0.42, wood(WALNUT, "y"), 0.05)
        p.box(2.85, y0, 1.0, 3.12, y1, 2.55, wood(PINE, "y"), 0.07)
        p.box(3.05, y0 + 0.2, 1.2, 3.17, y1 - 0.2, 2.35, plain(C_M), 0.04)
        p.ball(3.24, (y0 + y1) / 2, 1.8, 0.17, plain(HONEY))
        p.ball(3.28, 3.72 if k == 0 else 4.28, 5.6, 0.17, plain(HONEY))
    # On top: a suitcase, a hat box, skis would be too much
    p.box(0.8, 0.9, 8.7, 2.8, 3.9, 9.7, fabric(HONEY), 0.16, 2)
    for y in (1.5, 3.1):
        p.box(0.76, y, 8.68, 2.86, y + 0.25, 9.75, fabric(BARK), 0.05)
    p.tube([(2.8, 2.1, 9.2), (3.0, 2.2, 9.35), (3.0, 2.65, 9.35), (2.8, 2.75, 9.2)], 0.07, fabric(BARK), n=5)
    p.lathe(1.8, 5.9, [(0.001, 8.7), (1.0, 8.7), (1.0, 9.5), (0.001, 9.5)], PLAID, n=18)
    p.lathe(1.8, 5.9, [(1.0, 9.35), (1.08, 9.38), (1.08, 9.7), (1.0, 9.76), (0.001, 9.78)], fabric(CREAM), n=18)
    for d in (-1, 1):
        p.puff(1.6, 5.9 + (0.0 if d > 0 else -0.6), 9.74, 2.0, 5.9 + (0.6 if d > 0 else 0.0), 10.1, fabric(C_M), e=0.8, nu=8)


@piece("cabin", "cabinChest", "Blanket Chest", d=2, seat=(13, 0.2), price=200)
def _(p, g):
    p.box(0.55, 0.4, 0.3, 3.45, 7.6, 1.75, wood(PINE, "y"), 0.1)
    for y in (0.7, 7.3):
        for x in (0.85, 3.15):
            p.ball(x, y, 0.22, 0.3, wood(BARK), 0.24)
    p.box(0.45, 0.3, 0.3, 3.55, 7.7, 0.6, wood(WALNUT, "y"), 0.1)
    p.box(0.42, 0.25, 1.7, 3.6, 7.75, 2.05, wood(WALNUT, "y"), 0.12)
    p.pad(0.5, 0.35, 1.95, 3.5, 7.65, 2.6, PLAID, fabric(C_D), e=0.2)
    for y in (1.3, 6.3):  # iron bands
        p.box(3.4, y, 0.45, 3.62, y + 0.4, 2.08, plain(BARK), 0.05)
        for z in (0.8, 1.45):
            p.ball(3.62, y + 0.2, z, 0.09, plain(HONEY), nu=6, nv=4)
    p.box(3.5, 3.6, 1.2, 3.68, 4.4, 1.95, plain(HONEY), 0.08)
    p.ball(3.7, 4.0, 1.5, 0.1, plain(BARK), nu=6, nv=4)
    # A blanket corner caught in the lid, a folded one on top
    p.puff(3.42, 4.95, 0.75, 3.72, 5.9, 1.9, fabric(CREAM), e=0.35)
    p.stitches((3.72, 5.05, 0.98), (3.72, 5.8, 0.98), 4, fabric(C_M), 0.05)
    p.puff(1.0, 0.75, 2.45, 3.0, 2.35, 2.85, fabric(CREAM), e=0.25)
    p.puff(1.05, 0.8, 2.75, 2.95, 2.3, 3.15, fabric(HONEY), e=0.25)


@piece("cabin", "cabinFern", "Cabin Fern", price=110)
def _(p, g):
    for k in range(3):
        a = k * 2 * pi / 3
        p.log((2 + 1.25 * cos(a), 2 + 1.25 * sin(a), 0.05), (2 + 0.6 * cos(a), 2 + 0.6 * sin(a), 2.6), 0.2, n=8)
    p.lathe(2, 2, [(0.001, 2.35), (1.0, 2.35), (1.08, 2.45), (1.0, 2.65), (0.001, 2.65)], wood(PINE, "y"), n=16)
    p.lathe(2, 2, [(0.001, 2.65), (0.62, 2.65), (0.9, 3.5), (0.98, 3.95), (0.86, 3.95), (0.8, 3.75), (0.001, 3.75)], plain(C_M), n=16)
    p.ring(2, 2, 3.25, 0.86, 0.05, 0.1, plain(CREAM), n=16)
    rnd = random.Random(5)
    tints = (LEAF, LEAF_LIGHT, LEAF_DARK)
    for tier, (count, l, rise, droop) in enumerate(((9, 1.75, 1.3, 2.3), (8, 1.45, 2.2, 2.1), (5, 0.9, 2.4, 1.2))):
        for k in range(count):
            a = 2 * pi * k / count + tier * 0.35
            f = rnd.uniform(0.9, 1.06)
            p.leaf((2, 2, 3.8), a, l * f, 0.52, rise * f, droop, leafy(tints[(k + tier) % 3]), n=5)
    p.ball(2.95, 2.1, 2.78, 0.16, plain(HONEY), nu=6, nv=4)


@piece("cabin", "cabinLogStool", "Log Stool", seat=(13, 0), price=70, res=256)
def _(p, g):
    p.lathe(2, 2, [(0.001, 0), (1.32, 0), (1.36, 0.1), (1.24, 0.5), (1.22, 1.8), (1.28, 2.0), (1.2, 2.1), (0.001, 2.1)], wood(BARK), n=16)
    for k in range(7):
        a = k * 2 * pi / 7
        p.tube([(2 + 1.25 * cos(a), 2 + 1.25 * sin(a), 0.1), (2 + 1.24 * cos(a), 2 + 1.24 * sin(a), 1.9)], 0.11, wood(WALNUT), n=5)
    p.lathe(2, 2, [(1.22, 2.0), (1.4, 2.14), (1.42, 2.36), (1.2, 2.56), (0.5, 2.62), (0.001, 2.54)], PLAID, n=18)
    p.ring(2, 2, 2.26, 1.41, 0.08, 0.09, fabric(CREAM), n=18)
    p.ball(2, 2, 2.56, 0.16, plain(HONEY), 0.09)
    p.leaf((3.2, 2.2, 1.3), 0.2, 0.5, 0.3, 0.35, 0.2, leafy(LEAF), n=3)
    p.leaf((3.2, 2.1, 1.25), -0.8, 0.42, 0.26, 0.2, 0.2, leafy(LEAF_LIGHT), n=3)
    p.log((2.9, 2.0, 0.9), (3.45, 2.15, 1.35), 0.17, n=7)


# ------------------------------------------------------------------- build

def get_scene():
    scene = bpy.data.scenes.get(SCENE)
    if not scene:
        scene = bpy.data.scenes.new(SCENE)
        scene.render.engine = "CYCLES"
    return scene


def use_scene(scene):
    old = bpy.context.window.scene
    bpy.context.window.scene = scene
    return old


def remove_object(ob):
    data = ob.data
    bpy.data.objects.remove(ob)
    if isinstance(data, bpy.types.Mesh) and data.users == 0:
        bpy.data.meshes.remove(data)


R_, D_ = Vector((0.7071, 0.7071, 0)), Vector((-0.7071, 0.7071, 0))
COLS, STEP_R, STEP_D = 4, 11.6, 13.0


def spot(i, info):
    """Where a piece stands: a grid that looks straight to the camera."""
    c = R_ * ((i % COLS - (COLS - 1) / 2) * STEP_R) + D_ * ((1 - i // COLS) * STEP_D)
    return c - Vector((info["w"] * 2, -info["d"] * 2, 0))


def line_infos(line):
    return [q for q in PIECES if q["line"] == line]


def build(line, only=None):
    """(Re)builds the pieces of a line with their live pixel materials."""
    scene = get_scene()
    out = []
    for i, info in enumerate(line_infos(line)):
        if only and info["id"] not in only:
            continue
        for n in (info["id"], info["id"] + "Glow"):
            ob = scene.objects.get(n)
            if ob:
                remove_object(ob)
        p = P(info["id"], info["res"])
        g = P(info["id"] + "Glow", 64, plain_color=info["glow"]) if info["glow"] is not None else None
        info["fn"](p, g)
        specs = list(p.mats)
        at = spot(i, info)
        ob = p.finish(scene, at)
        ob["line"], ob["hx_specs"] = line, json.dumps(specs)
        made = [ob]
        if g:
            go = g.finish(scene, at)
            go["line"] = line
            made.append(go)
            go.data.materials.clear()
            go.data.materials.append(glow_material(info["glow"]))
            for poly in go.data.polygons:
                poly.material_index = 0
        out += made
    return out


def glow_material(color):
    name = "hxg_%06x" % color
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = rgb(color)
    b.inputs["Emission Color"].default_value = rgb(color)
    b.inputs["Emission Strength"].default_value = 0.85
    return m


def tris(ob):
    return sum(len(f.vertices) - 2 for f in ob.data.polygons)


def stage(scene):
    """Floor, light and camera for the contact sheets."""
    if scene.objects.get("stage_floor"):
        return
    me = bpy.data.meshes.new("stage_floor")
    me.from_pydata([(-70, -70, 0), (70, -70, 0), (70, 70, 0), (-70, 70, 0)], [], [(0, 1, 2, 3)])
    fl = bpy.data.objects.new("stage_floor", me)
    fl.location.z = -0.01
    scene.collection.objects.link(fl)
    m = bpy.data.materials.new("hx_stage_floor")
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Roughness"].default_value = 0.9
    m.node_tree.links.new(pattern_nodes(m.node_tree, "planks", "z", 0, 0, PIX, lambda c: c), b.inputs["Base Color"])
    me.materials.append(m)
    sun = bpy.data.objects.new("stage_sun", bpy.data.lights.new("stage_sun", "SUN"))
    sun.data.energy, sun.data.angle, sun.data.color = 2.6, 0.12, (1, 0.94, 0.84)
    sun.rotation_euler = (math.radians(38), math.radians(8), math.radians(5))
    scene.collection.objects.link(sun)
    cam = bpy.data.objects.new("stage_cam", bpy.data.cameras.new("stage_cam"))
    cam.data.type = "ORTHO"
    cam.data.clip_end = 400
    scene.collection.objects.link(cam)
    scene.camera = cam
    w = bpy.data.worlds.new("stage_world")
    w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value, bg.inputs[1].default_value = (0.95, 0.93, 1.0, 1), 0.75
    scene.world = w
    scene.view_settings.view_transform = "Standard"


def shoot(line, path, size=1600, samples=24, ids=None, labels=False):
    """Renders a line (or a few pieces of it) from the game's camera angle."""
    scene = get_scene()
    stage(scene)
    show = []
    for o in scene.objects:
        if o.type == "MESH" and "line" in o:
            o.hide_render = o["line"] != line or bool(ids and o.name.removesuffix("Glow") not in ids)
            if not o.hide_render:
                show.append(o)
        elif o.type == "FONT":
            o.hide_render = not labels or o.get("line") != line
    scene.objects["stage_floor"].hide_render = False
    look = (D_ + Vector((0, 0, -0.75))).normalized()
    right = R_
    up = right.cross(look)
    pts = [o.matrix_world @ Vector(c) if False else o.location + Vector(c) for o in show for c in o.bound_box]
    us, vs = [q.dot(right) for q in pts], [q.dot(up) for q in pts]
    cam = scene.camera
    W, H = max(us) - min(us) + 3, max(vs) - min(vs) + 3
    cam.data.ortho_scale = max(W, H)
    cam.location = right * ((max(us) + min(us)) / 2) + up * ((max(vs) + min(vs)) / 2) - look * 150
    cam.rotation_euler = look.to_track_quat("-Z", "Y").to_euler()
    rd = scene.render
    rd.engine = "CYCLES"
    scene.cycles.device, scene.cycles.samples, scene.cycles.use_denoising = "GPU", samples, True
    rd.resolution_percentage = 100
    rd.resolution_x, rd.resolution_y = (size, round(size * H / W)) if W > H else (round(size * W / H), size)
    rd.image_settings.file_format = "PNG"
    rd.filepath = path
    old = use_scene(scene)
    bpy.ops.render.render(write_still=True)
    use_scene(old)
