#!/usr/bin/env python3
"""HABLOX interface art ("hotel stationery"), drawn from scratch in code.

Run:  python3 hud_art.py [output folder]      (needs Pillow)

Writes 1x and 4x PNGs, two 4x sprite sheets with JSON, a labelled preview and
a 1600x900 HUD mock-up. Everything is hard-edged: no anti-aliasing, no blur.

ICONS are text grids. Only the coloured inside is drawn; the 1px dark outline is
added automatically, so every icon has the same line weight. A '#' pixel is
shaded automatically from the top left using the ramp named in the icon entry.
"""
import json
import os
import sys
from PIL import Image

OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.expanduser("~/Desktop/HABLOX-assets/hud")
S = 4

# ---------------------------------------------------------------- palette
PAL = {
    'k': '#24150f',                                              # outline
    '1': '#3f2416', '2': '#5f3923', '3': '#845433', '4': '#ad7a4a',  # walnut
    '5': '#c9a878', '6': '#e6cf9f', '7': '#f7e9c9', '8': '#fffaea',  # cream
    'a': '#8a5518', 'b': '#c98a26', 'c': '#f0bd45', 'd': '#ffe391',  # brass
    'n': '#1a2142', 'N': '#2c3a6d', 'm': '#48599c', 'M': '#7c90d6',  # night
    'g': '#2a7a60', 'G': '#4dba8d', 'h': '#a0ecc4',                  # mint
    'r': '#a23a36', 'R': '#e8675a', 'q': '#ffa48a',                  # coral
    's': '#2c6ea6', 'S': '#56b1e4', 't': '#b2e7fc',                  # sky
    'v': '#6c266e', 'V': '#b14ba2', 'w': '#ea94d6',                  # berry
    'x': '#57525c', 'y': '#8c8794', 'z': '#bfbcc6', 'Z': '#eceaf0',  # pewter
}
C = {k: tuple(int(v[i:i + 2], 16) for i in (1, 3, 5)) + (255,) for k, v in PAL.items()}
K = C['k']
CLEAR = (0, 0, 0, 0)
# light, mid, dark
RAMP = {'brass': 'dcb', 'mint': 'hGg', 'coral': 'qRr', 'sky': 'tSs', 'berry': 'wVv',
        'cream': '876', 'pewter': 'Zzy', 'walnut': '432', 'night': 'MmN'}


def new(w, h, c=CLEAR):
    return Image.new('RGBA', (w, h), c)


def rect(im, x, y, w, h, c):
    if w > 0 and h > 0:
        im.paste(C[c] if isinstance(c, str) else c, (x, y, x + w, y + h))


def put(im, x, y, c):
    if 0 <= x < im.width and 0 <= y < im.height:
        im.putpixel((x, y), C[c] if isinstance(c, str) else c)


def x_up(im, n):
    return im.resize((im.width * n, im.height * n), Image.NEAREST)


# ---------------------------------------------------------------- icons
def parse(art, ramp='brass', size=16, at=None):
    rows = [r.strip() for r in art.strip().split('\n')]
    w, h = max(map(len, rows)), len(rows)
    assert w <= size - 2 and h <= size - 2, (w, h, art)
    ox, oy = at or ((size - w) // 2, (size - h) // 2)
    px = {(ox + x, oy + y): c for y, r in enumerate(rows) for x, c in enumerate(r) if c != '.'}
    im = new(size, size)
    hi, mid, lo = RAMP[ramp]
    for (x, y), c in px.items():
        if c == '#':
            up, dn = (x, y - 1) in px, (x, y + 1) in px
            lf, rt = (x - 1, y) in px, (x + 1, y) in px
            c = hi if not up or (not lf and dn) else lo if not dn or not rt else mid
        put(im, x, y, c)
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if (x + dx, y + dy) not in px:
                put(im, x + dx, y + dy, 'k')
    return im


def flip(art):
    rows = [r.strip() for r in art.strip().split('\n')]
    w = max(map(len, rows))
    return '\n'.join(r.ljust(w, '.')[::-1] for r in rows)


def layers(*parts):
    """Stack outlined parts, back to front: (art, ramp, (x, y))."""
    im = new(16, 16)
    for art, ramp, at in parts:
        im.alpha_composite(parse(art, ramp, at=at))
    return im


ARROW_DIAG = """
..#######
...######
....#####
...######
..####.##
.####...#
####.....
.##......
"""
ARROW_UP = """
...#...
..###..
.#####.
#######
..###..
..###..
..###..
..###..
..###..
..###..
"""
FLOOR = """
....4444....
..44444444..
444444444444
334444444422
..33444422..
....3322....
"""
SLABS = """
wwwwwwwwwV
VVVVVVVVVv
kkkkkkkkkk
4444444443
3333333332
kkkkkkkkkk
4444444443
3333333332
"""


def upend(art):
    return '\n'.join(reversed(art.strip().split('\n')))


ROT = """
....#####...##
..########.###
.####...######
.##......#####
###.....######
##............
##............
##............
##..........##
###........###
.##........##.
.####....####.
..##########..
....######....
"""
UNDO = """
...##.........
..###.........
.#########....
###########...
.###########..
..###....####.
...##.....###.
..........###.
.........####.
...#########..
...########...
"""

ICONS = {}


def icon(name, art, ramp='brass'):
    ICONS[name] = parse(art, ramp)


icon('key', """
..dddc........
.dccccb.......
dcc..ccb......
dc....cb......
dc....cb......
ccc..ccb......
.ccccccbb.....
..bbbbdccb....
.......dccb...
........dccbb.
.........dccb.
........bbdccb
........bb.ccb
............b.
""")
icon('elevator', """
44444444444443
3nndnnnnccccc2
3ndddnnnncccn2
3dddddnnnncnn2
22222222222222
3ZzzzykkZzzzy2
3ZzzzykkZzzzy2
3ZzzzykkZzzzy2
3ZzzzykkZzzzy2
3ZzzzykkZzzzy2
3ZzzzykkZzzzy2
3ZzzzykkZzzzy2
3yyyyykkyyyyy2
22222222222222
""")
icon('bag', """
....dccb....
...dc..cb...
...c....b...
qqqqqqqqqqqR
qRkRRRRRkRRr
qRRRRRRRRRRr
qRR77RR77RRr
qR77777776Rr
qR77777776Rr
qRR777776RRr
qRRR7776RRRr
qRRRR76RRRRr
RRRRRRRRRRRr
rrrrrrrrrrrr
""")
icon('suitcase', """
.....xxxx.....
....xx..xx....
44444444444443
43d333333d3332
43cb33333cb332
43cb33333cb332
43cb33333cb332
22cb22222cb221
33ca33333ca332
33cb33333cb332
33cb33333cb332
33cb33333cb332
22222222222221
""")
icon('bell', """
......dc......
.....cccb.....
......kk......
....ddcccb....
..dddcccccbb..
.dd8cccccccbb.
.d8ccccccccbb.
dd8cccccccccbb
dcccccccccccbb
bbbbbbbbbbbbba
.kkkkkkkkkkkk.
33333333333332
22222222222221
""")
icon('hammer', """
ZZZ..ZZZZ.....
Zzzzzzzzzzzz..
Zzzzzzzzzzzzz.
zzzzzzzzzyyzzz
yyy..yyyy..yzz
yyy..443....yy
.....443......
.....443......
.....443......
.....443......
.....qRr......
.....qRr......
.....qRr......
.....rrr......
""")
icon('camera', """
...yyyy.......
..zzzzzz..RR..
ZZZZZZZZZZZZZz
yyyyykkkkyyyyx
222kkttSSkk221
33kktSSSsskk32
33ktSSSSSssk32
33ktSSSSSssk32
33kkSSSSsskk32
333kksssskk332
22222kkkk22221
""")
icon('envelope', """
88888888888887
8k7777777777k6
87k77777777k76
877k777777k776
8777kkRRkk7776
877777RR777776
87777RRRR77776
8777kRRRrk7776
877k77rr77k776
87k77777777k76
76666666666665
""")
icon('smile', """
....dddddd....
..dddccccccc..
.ddcccccccccb.
.dcccccccccbb.
ddccckcccckccb
dcccckcccckccb
dcccckcccckccb
dccccccccccccb
dcRccccccccRcb
dccckccccckccb
.cccckkkkkccb.
.ccccc88ccccb.
..bcccccccbb..
....bbbbbb....
""")
icon('phone', """
mmmmmmmmmN
mNNNkkNNNn
mttttttttn
mtRRtGGSSn
mtRRtGGSSn
mtttttttSn
mtccSwwSSn
mtccSwwSSn
mtSSSSSSSn
mSSSSSSSsn
mSSSSSSssn
mNNNMMNNNn
Nnnnnnnnnn
""")
icon('say', """
..8888888888..
.888888888888.
88888888888887
88kk88kk88kk87
88kk88kk88kk87
88888888888887
88888888888877
.888888888877.
..8888777777..
...888........
...88.........
...8..........
""")
icon('zoom_in', """
...ssss.......
..stttts......
.stt88tts.....
stt8888tts....
stt8888tts....
.stt88tts.....
..stttts......
...sssscc.....
.......bcc....
........bcc...
.........bcc..
..........bb..
""")
# The two currencies: Monies (earned) is a fat gold coin, Habloxs (bought) a
# cut berry gem.
icon('monies', """
....dddddd....
..dddddddccc..
.dddbbbbbbccb.
.ddbcccccc8cb.
ddbcaccccacdcb
ddbcaaccaacdcb
dcbcacaacacdcb
dcbcacaacacdcb
ccbcaccccacdbb
ccbcaccccacdbb
.ccbcccccc8bb.
.ccc888888bbb.
..cccbbbbbbb..
....bbbbbb....
""")
icon('habloxs', """
...wwwwwwww...
..w8wwwwwwVV..
.w8wVVVVVVVVv.
w8wV8VVVV8VVvv
wwVV8VVVV8VVvv
wwVV8VVVV8VVvv
.wVV888888Vvv.
.wVV8VVVV8Vvv.
..VV8VVVV8vv..
..VV8VVVV8vv..
...VVVVVVvv...
....VVVVvv....
.....VVvv.....
......vv......
""")
icon('coin', """
....dddddd....
..dddddddccc..
.dddbbbbbbccb.
.ddbcccccc8cb.
ddbccaccaccdcb
ddbccaccaccdcb
dcbccaaaaccdcb
dcbccaaaaccdcb
ccbccaccaccdbb
ccbccaccaccdbb
.ccbcccccc8bb.
.ccc888888bbb.
..cccbbbbbbb..
....bbbbbb....
""")
icon('credit', """
dddddddddddddc
dMMMMMMMMkMMmc
dMmmmcmmmkmmNb
.MmmcccmmNmmN.
.MccccccckNmN.
..mmcccmmNmm..
.MmccmccmkNmN.
.MmcmmmcmNmmN.
dmmmmmmmmkmmNb
dNNNNNNNNNNNNb
cbbbbbbbbbbbbb
""")
icon('door', """
4444444443
4111111112
4144444312
4142234212
4142234212
4142234212
4143334312
4133333dc2
4144433b12
4142234212
4142234212
4142234212
4143334312
4122222212
""")
icon('door_ask', """
4444444443
4333333332
4338888332
4388338832
4388338832
4333338832
4333388332
4333883332
4333883332
4333333dc2
4333883cb2
4333883332
4333333332
4222222222
""")
icon('friends', """
.........222..
...333..22222.
..33333.25552.
..36663..555..
..36663.......
...666..tSSSs.
.......tSSSSSs
.hhGGG..SSSSSs
hhGGGGG.SSSSSs
hGGGGGGgSSSSSs
hGGGGGGgSSSSSs
hGGGGGGgssssss
gggggggg......
""")
icon('everyone', """
44444444443...
41111111113...
41dddddd433...
41dddd84333...
41dddd43333...
41d88d43333...
41d88d43333...
41dddd433dc...
41dddd433cb...
41dddd43333...
41dddd43333...
41ccccc4333...
41cccccc433...
3........32...
""")
icon('key_pass', """
.ddc..........
dcccb.........
dc.cb..yyyy...
dc.cb.yZ..zy..
dcccb.yz..zy..
.ccb..yz..zy..
.dcb.ddddddddc
.dcb.dcccccccb
.dcb.dccckkccb
.dcccdccckkccb
.dcb.dccckkccb
.dcccdcccccccb
.bcb.bbbbbbbbb
""")
icon('stairs_up', """
...h......8877
..hGG.....3332
.hGGGG....3332
hGGGGGg...3332
..hGg.....3332
..hGg.88887777
..ggg.33333332
......33333332
......33333332
88888877777777
33333333333332
33333333333332
22222222222222
""")
icon('plus', """
....####....
....####....
....####....
....####....
############
############
############
############
....####....
....####....
....####....
....####....
""", 'mint')
icon('minus', """
############
############
############
############
""", 'coral')
icon('rotate_right', ROT, 'sky')
icon('rotate_left', flip(ROT), 'sky')
icon('undo', UNDO, 'brass')
icon('redo', flip(UNDO), 'brass')
icon('trash', """
....yyyy....
ZZZZZZZZZZZz
zzzzzzzzzzzy
.kkkkkkkkkk.
.Zzxzzxzzxy.
.Zzxzzxzzxy.
.Zzxzzxzzxy.
.Zzxzzxzzxy.
.Zzxzzxzzxy.
.Zzxzzxzzxy.
.Zzxzzxzzxy.
..zzzzzzzy..
..yyyyyyyx..
""")
icon('brush', """
...........44.
..........4433
.........44332
........44332.
.......44332..
......44332...
....ZZ4332....
...Zzzy32.....
..qzzzzy......
.qRRzzy.......
.RRRRy........
qRRRRr........
RRRRr.........
Rrrr..........
""")
ICONS['stack_up'] = layers((SLABS, 'walnut', (1, 7)), (ARROW_UP, 'mint', (8, 1)))
ICONS['stack_down'] = layers((SLABS, 'walnut', (1, 7)), (upend(ARROW_UP), 'coral', (8, 2)))
icon('tick', """
...........##.
..........####
.........#####
........#####.
##.....#####..
###...#####...
#####.####....
#########.....
.#######......
..#####.......
...###........
....#.........
""", 'mint')
icon('cross', """
.##......##.
####....####
#####..#####
.##########.
..########..
...######...
...######...
..########..
.##########.
#####..#####
####....####
.##......##.
""", 'coral')
icon('close', """
88......87
888....877
.888..877.
..888877..
...8877...
...8777...
..877776..
.877..776.
877....776
77......66
""")
icon('lock', """
...yyyyyy...
..yZzzzzzy..
..yZ....zy..
..yZ....zy..
..yZ....zy..
dddddddddddc
dccccccccccb
dcccckkccccb
dcccckkccccb
dcccckkccccb
dcccckkccccb
dccccccccccb
bbbbbbbbbbba
""")
icon('star', """
......dd......
......dc......
.....ddcb.....
.....dccb.....
dddddddccccccb
ddccccccccccb.
.ddcccccccbb..
..ddcccccbb...
...dccccccb...
...dccccccb...
..dccccccccb..
..dcccbbcccb..
.dccbb..bbccb.
.bbb......bbb.
""")
icon('gift', """
..ddc....ddc..
.dc.cb..dc.cb.
.cb..cddc..cb.
..bbbbccbbbb..
wwwwwwdcwwwwwV
VVVVVVdcVVVVVv
kkkkkkbbkkkkkk
.wVVVVdcVVVVv.
.wVVVVdcVVVVv.
.wVVVVdcVVVVv.
.wVVVVdcVVVVv.
.wVVVVdcVVVVv.
.vvvvvbbvvvvv.
""")
icon('calendar', """
...y......y...
..Zy.....Zy...
qqqqqqqqqqqqqR
qRRRRRRRRRRRRr
rrrrrrrrrrrrrr
88888888888886
87777777777gg6
8777777777gGg6
87gg77777gGg76
87gGg777gGg776
877gGg7gGg7776
8777gGgGg77776
87777gGg777776
66666666666665
""")
icon('scroll', """
.888888888887.
87777777777776
65555555555555
.k8777777776k.
..87kkkkkk76..
..8777777776..
..87kkkkkk76..
..8777777776..
..87kkkk7RR6..
..877777RqRr..
.k87777kRRRrk.
888888888rr887
87777777777776
65555555555555
""")
icon('trophy', """
..dddddddccb..
ddd8ccccccbbb
d.d8ccccccb.b
d.d8ccccccb.b
dcd8ccccccbcb
.dd8ccccccbb.
...d8ccccb....
....dcccb.....
.....dcb......
......cb......
....dccccb....
...33333332...
...32222221...
""")
icon('gear', """
.....ZZZz.....
.ZZ..Zzzy..Zz.
.ZzzZzzzzzzzy.
..zzzzzzzzzy..
..Zzzyyyyzzy..
ZZzzy....Zzzzz
Zzzzy....Zzzzy
Zzzzy....Zzzzy
zyzzy....Zzyyy
..ZzzZZZZzzy..
..zzzzzzzzzy..
.Zzzzzzzzzzzy.
.zy..Zzzy..yy.
.....yyyy.....
""")
icon('speaker', """
.....Zz.......
....Zzz...tS..
...Zzzz...tS..
ZZZzzzz....tS.
Zzzzzzz....tS.
Zzzzzzz....tS.
Zzzzzzz....tS.
Zzzzzzz....tS.
yyyzzzy....tS.
...yzzy...tS..
....yzy...tS..
.....yy.......
""")
icon('music', """
....wwwwwwwwV.
....wVVVVVVVv.
....wVVVVVVVv.
....wVvvvvwVv.
....wVv...wVv.
....wVv...wVv.
....wVv...wVv.
....wVv...wVv.
.wwwwVv.wwwVv.
wVVVVVvwVVVVv.
wVVVVVvwVVVVv.
wVVVVv.wVVVv..
.vvvv...vvv...
""")
icon('wave', """
.....dc.dc....
.dc..dckdcb...
.dck.dckdcbdc.
..dckdckdckdc.
..dckdckdckdc.
...dcccccccdc.
...dcccccccccb
dc.dcccccccccb
dccdcccccccccb
.dcccccccccccb
..dccccccccccb
...dcccccccbb.
....cccccccb..
.....bbbbbb...
""")
icon('dance', """
.......333....
......33333...
hG....36663...
hGG...36663...
.hGG...666.hGg
..hGG.....hGg.
...hGGGGGGGG..
....hGGGGGg...
.....hGGGg....
.....NNNNNN...
....MNNnMNNn..
...MNn...MNn..
..MNn...MNn...
..222..MNn....
""")
icon('sit', """
....333.......
...33333......
...36663......
ww.36663......
wV..666.......
wV.hGGGg......
wV.GGGGGg.....
wV.GGkGGG66...
wV.GGGkkk.....
wV.MmmmmmmN...
wwwwwwwwkmN...
VVVVVVVVkmN...
wV....wVkmN...
wV....wVk222..
""")
icon('search', """
...cccc.......
..cttttc......
.ct88ttSc.....
ct8ttttSSc....
ct8ttttSSc....
cttttttSsc....
ctttttSSsc....
.cSSSSSsc.....
..cSsssccb....
...cccc.dccb..
.........dccb.
..........dccb
...........cc.
""")
icon('heart', """
..qqq....qqR..
.qqqRR..qRRRR.
qq8qRRRRRRRRRr
q8qRRRRRRRRRRr
qqRRRRRRRRRRRr
qRRRRRRRRRRRRr
qRRRRRRRRRRRRr
.RRRRRRRRRRRr.
..RRRRRRRRRr..
...RRRRRRRr...
....RRRRRr....
.....RRRr.....
......rr......
""")
icon('info', """
....tttttt....
..ttSSSSSSSS..
.ttSSS88SSSSs.
.tSSSS88SSSSs.
ttSSSSSSSSSSss
tSSSS888SSSSSs
tSSSSS88SSSSSs
tSSSSS88SSSSSs
tSSSSS88SSSSSs
SSSSSS88SSSSss
.SSSS8888SSSs.
.SSSSSSSSSSss.
..SsSSSSSSss..
....ssssss....
""")
icon('megaphone', """
..........qR..
........qqRRr.
......qqRRRRr.
.88.qqRRRRRRr.
8777RRRRRRRRr.
8777RRRRRRRRrc
8777RRRRRRRRrb
8777RRRRRRRRr.
6666RRRRRRRRr.
.66.rrRRRRRRr.
..kZyk.rrRRRr.
..Zzy....rrRr.
..Zzy......r..
..yyy.........
""")


def app(name, bg, art):
    hi, mid, lo = RAMP[bg]
    g = [list('.' + hi * 12 + '.')] + [[hi] + [mid] * 12 + [lo] for _ in range(12)] + [list('.' + lo * 12 + '.')]
    rows = [r.strip() for r in art.strip().split('\n')]
    oy = (14 - len(rows)) // 2
    for y, r in enumerate(rows):
        ox = (14 - len(r)) // 2
        for x, c in enumerate(r):
            if c != '.':
                g[oy + y][ox + x] = c
    icon(name, '\n'.join(''.join(r) for r in g))


app('app_postcards', 'sky', """
kkkkkkkkkkkk
k8888888888k
k8hhhh88RR8k
k8hGGh88RR8k
k8GggG88888k
k8GggG8xxx8k
k8888888888k
k8xxxx8xxx8k
kkkkkkkkkkkk
""")
app('app_lift', 'night', """
....dd....
...dddc...
..ddddcc..
.dddddccc.
..........
..........
.cccccbbb.
..ccccbb..
...ccbb...
....bb....
""")
app('app_room_keys', 'berry', """
.kkkk.......
kdddck......
kdkkckkkkkkk
kdkkcdddddck
kdkkcbbcbcbk
kcccbkkbkbkk
.kkkk.kkkkk.
""")

# floor tile with the arrow leaving the edge that will grow
ICONS['arrow_grow_ne'] = layers((FLOOR, 'walnut', (1, 9)), (ARROW_DIAG, 'mint', (6, 1)))
ICONS['arrow_grow_se'] = layers((FLOOR, 'walnut', (1, 1)), (upend(ARROW_DIAG), 'mint', (6, 7)))
ICONS['arrow_grow_sw'] = layers((FLOOR, 'walnut', (3, 1)), (flip(upend(ARROW_DIAG)), 'mint', (1, 7)))
ICONS['arrow_grow_nw'] = layers((FLOOR, 'walnut', (3, 9)), (flip(ARROW_DIAG), 'mint', (1, 1)))

# Gems: every rarity has its own cut as well as its own colour (colour-blind safe).
GEMS = {
    'common': ('8Zzyx', """
...11112...
.111122222.
11001222223
11012222233
12222222233
12222222333
.222223333.
...33334...
"""),
    'uncommon': ('8hGgg', """
..00000011..
.0111111123.
011333333233
013011112233
013111112233
013111122233
013111222233
013112222233
012222222233
.1333333344.
..33444444..
"""),
    'rare': ('8tSsN', """
.....00.....
...001112...
.0011111222.
001133333233
011300112233
011301122233
011311222233
011312222233
012222222334
.2233333344.
...333344...
.....44.....
"""),
    'epic': ('8wVvv', """
...011122...
..01111222..
.0111112223.
011111122233
111111122233
222222233344
.2222223334.
..22222334..
...222234...
....2233....
.....23.....
"""),
    'legendary': ('8dcba', """
...01111223...
..0012211233..
.001222211233.
00122222211233
33333333333444
00112222223344
.011222223344.
..0112223344..
...01222334...
....012334....
.....1234.....
......24......
"""),
}
for nm, (ramp, art) in GEMS.items():
    icon('gem_' + nm, ''.join(ramp[int(c)] if c.isdigit() else c for c in art))

# ---------------------------------------------------------------- 9-slice pieces
PIECES = {}   # name -> (image, (left, top, right, bottom))


def piece(name, im, l, t, r, b):
    assert l + r < im.width and t + b < im.height, name
    PIECES[name] = (im, (l, t, r, b))


def notch(im, n=1):
    """Knock the corner pixels off so the shape stays square-ish but hand-made."""
    for i in range(n):
        for j in range(n - i):
            for x in (i, im.width - 1 - i):
                for y in (j, im.height - 1 - j):
                    put(im, x, y, CLEAR)


def rivet(im, x, y):
    rect(im, x - 1, y - 1, 5, 5, '1')
    for px in ((-1, -1), (3, -1), (-1, 3), (3, 3)):
        put(im, x + px[0], y + px[1], '2')
    rect(im, x, y, 3, 3, 'c')
    put(im, x, y, '8'); put(im, x + 1, y, 'd'); put(im, x, y + 1, 'd')
    rect(im, x + 1, y + 2, 2, 1, 'b'); put(im, x + 2, y + 1, 'b'); put(im, x + 2, y + 2, 'a')


def walnut(w, h, dark=False):
    """Solid walnut slab: 2px outline, 1px top highlight, bottom shade."""
    hi, mid, lo = '432' if not dark else '321'
    im = new(w, h, K)
    rect(im, 2, 2, w - 4, h - 4, mid)
    rect(im, 2, 2, w - 4, 1, '4')
    rect(im, 2, 3, 1, h - 5, hi)
    rect(im, 2, h - 3, w - 4, 1, lo)
    rect(im, w - 3, 3, 1, h - 5, lo)
    notch(im, 2)
    put(im, 2, 2, 'k'); put(im, w - 3, 2, 'k'); put(im, 2, h - 3, 'k'); put(im, w - 3, h - 3, 'k')
    return im


def window(w, h, top):
    im = walnut(w, h)
    # wood grain: runs along each rail, so it survives stretching
    rect(im, 3, 5, w - 6, 1, '2')
    rect(im, 3, h - 6, w - 6, 1, '2')
    rect(im, 5, 3, 1, h - 6, '2')
    rect(im, w - 6, 3, 1, h - 6, '2')
    if top > 9:
        rect(im, 3, 5, w - 6, top - 7, '3')
        rect(im, 3, 9, w - 6, 1, '2')
        rect(im, 3, 15, w - 6, 1, '2')
        rect(im, 3, top - 3, w - 6, 1, 'b')          # brass inlay under the title
        rect(im, 3, top - 2, w - 6, 1, '2')
    rect(im, 8, top - 1, w - 16, h - top - 7, 'k')   # inner lip
    rect(im, 9, top, w - 18, h - top - 9, '7')
    rect(im, 9, top, w - 18, 1, '5')
    rect(im, 9, top, 1, h - top - 9, '6')
    rect(im, 10, h - 10, w - 19, 1, '8')
    for x in (4, w - 7):
        for y in (4, h - 7):
            rivet(im, x, y)
    return im


piece('window', window(40, 40, 9), 12, 12, 12, 12)
piece('window_titled', window(40, 56, 24), 12, 27, 12, 12)

im = walnut(28, 28)
rect(im, 4, 4, 20, 20, '1'); rect(im, 5, 5, 18, 18, '7')
rect(im, 5, 5, 18, 1, '5'); rect(im, 5, 5, 1, 18, '6'); rect(im, 6, 22, 17, 1, '8')
for x, y in ((3, 3), (23, 3), (3, 23), (23, 23)):
    rect(im, x, y, 2, 2, 'b'); put(im, x, y, 'd')
piece('panel', im, 8, 8, 8, 8)

im = walnut(40, 32, dark=True)
rect(im, 3, 5, 34, 1, '1'); rect(im, 3, 25, 34, 1, '1'); rect(im, 3, 26, 34, 1, '3')
for x in (4, 33):
    rivet(im, x, 8); rivet(im, x, 20)
piece('bar_dark', im, 12, 13, 12, 13)

# tabs sit on top of a window; the active one opens into the paper
im = new(24, 22, K)
rect(im, 2, 2, 20, 20, '3'); rect(im, 2, 2, 20, 1, '4')
rect(im, 4, 4, 16, 18, '1'); rect(im, 5, 5, 14, 17, '7'); rect(im, 5, 5, 14, 1, '8')
rect(im, 2, 3, 1, 19, '4'); rect(im, 21, 3, 1, 19, '2')
notch(im, 2)
for y in (20, 21):
    for x in (0, 1, 22, 23):
        put(im, x, y, 'k')
piece('tab_active', im, 8, 8, 8, 4)
im = new(24, 22)
rect(im, 0, 3, 24, 19, 'k'); rect(im, 2, 5, 20, 17, '2'); rect(im, 2, 5, 20, 1, '4')
rect(im, 2, 6, 1, 16, '3'); rect(im, 21, 6, 1, 16, '1'); rect(im, 2, 19, 20, 1, '1'); rect(im, 0, 20, 24, 2, 'k')
for x, y in ((0, 3), (1, 3), (0, 4), (23, 3), (22, 3), (23, 4)):
    put(im, x, y, CLEAR)
piece('tab_inactive', im, 8, 8, 8, 5)

BTN = {  # highlight, face, bottom edge, deep edge
    'cream': ('8', '7', '5', '4'),
    'brass': ('8', 'c', 'b', 'a'),
    'coral': ('q', 'R', 'r', 'r'),
}


def button(kind, state):
    hi, face, edge, deep = BTN[kind]
    if state == 'hover':
        face = {'cream': '8', 'brass': 'd', 'coral': 'q'}[kind]
        hi = '8'
    if state == 'disabled':
        hi, face, edge = 'Z', 'z', {'cream': 'y', 'brass': 'b', 'coral': 'r'}[kind]   # greyed face, material lip
        deep = {'cream': 'x', 'brass': 'a', 'coral': 'r'}[kind]
    w = h = 24
    im = new(w, h)
    top, lip = (2, 2) if state == 'pressed' else (0, 4)
    rect(im, 0, top, w, h - top, 'k')
    rect(im, 1, top + 1, w - 2, h - top - 2, edge)
    rect(im, 1, h - 2, w - 2, 1, deep)
    fh = h - top - 2 - lip
    rect(im, 1, top + 1, w - 2, fh, face)
    if state == 'pressed':
        rect(im, 1, top + 1, w - 2, 2, edge)            # face is now in shadow at the top
        rect(im, 1, top + 1, 1, fh, edge)
    else:
        rect(im, 1, top + 1, w - 2, 1, hi)
        rect(im, 1, top + 1, 1, fh, hi)
    rect(im, 1, top + 1 + fh, w - 2, 1, edge)
    if state == 'hover':
        rect(im, 1, 1, w - 2, 1, '8'); rect(im, 1, 1, 1, fh, '8')
    for x in (0, w - 1):
        for y in (top, h - 1):
            put(im, x, y, CLEAR)
    for x in (1, w - 2):
        for y in (top + 1, h - 2):
            put(im, x, y, 'k')
    return im


for kind in BTN:
    for st in ('normal', 'hover', 'pressed', 'disabled'):
        piece(f'button_{kind}_{st}', button(kind, st), 6, 8, 6, 8)

im = new(24, 20, K)
rect(im, 1, 1, 22, 18, '3'); rect(im, 1, 18, 22, 1, '4')
rect(im, 2, 2, 20, 16, '8'); rect(im, 2, 2, 20, 2, '5'); rect(im, 2, 4, 1, 14, '6')
notch(im); piece('input_field', im, 5, 6, 5, 5)

im = new(28, 28, K)
rect(im, 1, 1, 26, 26, '4'); rect(im, 1, 1, 26, 1, '3'); rect(im, 1, 1, 1, 26, '3')
rect(im, 2, 2, 24, 24, '6'); rect(im, 2, 2, 24, 2, '5'); rect(im, 2, 2, 2, 24, '5')
rect(im, 4, 25, 22, 1, '8'); rect(im, 25, 4, 1, 22, '8')
notch(im); piece('slot_normal', im, 6, 6, 6, 6)
im = new(28, 28, K)
rect(im, 1, 1, 26, 26, 'c'); rect(im, 1, 1, 26, 1, '8'); rect(im, 1, 1, 1, 26, 'd')
rect(im, 1, 26, 26, 1, 'b'); rect(im, 26, 2, 1, 25, 'b')
rect(im, 3, 3, 22, 22, 'a'); rect(im, 4, 4, 20, 20, '8')
for sx in (0, 1):
    for sy in (0, 1):                                    # brass corner brackets
        for i in range(4):
            for a, b in ((4 + i, 4), (4, 4 + i)):
                put(im, 27 - a if sx else a, 27 - b if sy else b, 'b')
notch(im); piece('slot_selected', im, 9, 9, 9, 9)

im = new(24, 24, K)
rect(im, 1, 1, 22, 22, 'b'); rect(im, 1, 1, 22, 1, 'd'); rect(im, 1, 1, 1, 22, 'c')
rect(im, 2, 2, 20, 20, 'n'); rect(im, 3, 3, 18, 18, 'N'); rect(im, 3, 3, 18, 1, 'm')
notch(im)
for x in (1, 22):
    for y in (1, 22):
        put(im, x, y, 'k')
piece('tooltip', im, 6, 6, 6, 6)

im = new(48, 28, K)
rect(im, 2, 2, 44, 24, 'c'); rect(im, 2, 2, 44, 1, '8'); rect(im, 2, 3, 1, 22, 'd')
rect(im, 2, 24, 44, 2, 'b'); rect(im, 45, 3, 1, 23, 'b'); rect(im, 2, 25, 44, 1, 'a')
for x, y, w, h in ((5, 5, 38, 1), (5, 22, 38, 1), (5, 5, 1, 18), (42, 5, 1, 18)):
    rect(im, x, y, w, h, 'a')                            # engraved line
for x, y, w, h in ((6, 6, 36, 1), (5, 23, 38, 1), (43, 5, 1, 19), (6, 6, 1, 16)):
    rect(im, x, y, w, h, 'd')
for x in (5, 39):                                        # corner screws
    for y in (5, 20):
        rect(im, x, y, 4, 4, 'b'); rect(im, x, y, 3, 3, 'd')
        put(im, x, y, '8'); put(im, x, y + 2, 'a'); put(im, x + 1, y + 1, 'a'); put(im, x + 2, y, 'a')
        put(im, x + 3, y, 'c'); put(im, x, y + 3, 'c')
notch(im, 2); piece('plaque_brass', im, 12, 12, 12, 12)

im = new(32, 14, K)
rect(im, 1, 1, 30, 12, '3'); rect(im, 1, 1, 30, 1, '4'); rect(im, 1, 12, 30, 1, '2')
rect(im, 2, 2, 28, 10, 'k'); rect(im, 3, 3, 26, 8, '1'); rect(im, 3, 10, 26, 1, '2')
notch(im); piece('progress_frame', im, 5, 5, 5, 5)
for nm, (a, b, c) in (('mint', 'hGg'), ('brass', 'dcb')):
    im = new(12, 8)
    rect(im, 0, 0, 12, 8, b); rect(im, 0, 0, 12, 1, a); rect(im, 1, 2, 10, 1, a)
    rect(im, 0, 6, 12, 2, c); rect(im, 11, 1, 1, 7, c)
    piece('progress_fill_' + nm, im, 3, 3, 3, 3)

im = new(12, 24, K)
rect(im, 1, 1, 10, 22, '2'); rect(im, 2, 2, 8, 20, '1'); rect(im, 9, 2, 1, 20, '2')
notch(im); piece('scroll_track', im, 4, 4, 4, 4)
im = new(12, 20, K)
rect(im, 1, 1, 10, 18, 'c'); rect(im, 1, 1, 10, 1, '8'); rect(im, 1, 1, 1, 17, 'd')
rect(im, 10, 2, 1, 17, 'b'); rect(im, 1, 17, 10, 2, 'b')
# grip lines live in the fixed top/bottom slices so they never stretch
for y in (4, 6, 13, 15):
    rect(im, 3, y, 6, 1, 'a'); rect(im, 3, y + 1, 6, 1, 'd')
notch(im); piece('scroll_thumb', im, 3, 8, 3, 8)

# speech note: a slip of paper with a coral margin line, folded corner and a tail
im = new(40, 32)
rect(im, 0, 0, 40, 25, 'k'); rect(im, 1, 1, 38, 23, '7'); rect(im, 1, 1, 38, 1, '8')
rect(im, 1, 23, 38, 1, '5'); rect(im, 38, 1, 1, 22, '6')
rect(im, 5, 1, 1, 23, 'q')
for i in range(6):
    for j in range(6):
        x, y = 39 - i, j
        if i + j < 5:
            put(im, x, y, CLEAR)
        elif i + j == 5:
            put(im, x, y, 'k')
for j in range(1, 6):
    for i in range(1, 6):
        if i + j > 5:
            put(im, 39 - i, j, '6')
rect(im, 34, 5, 5, 1, '5'); rect(im, 34, 1, 1, 4, '5')
for j in range(6):
    w = 7 - j
    rect(im, 9, 24 + j, w + 2, 1, 'k'); rect(im, 10, 24 + j, w, 1, '7' if j else '5')
rect(im, 9, 24, 1, 1, 'k'); rect(im, 10, 24, 7, 1, '7')
rect(im, 9, 30, 2, 1, 'k')
for x, y in ((0, 0), (0, 24), (39, 24)):
    put(im, x, y, CLEAR)
piece('toast_note', im, 18, 8, 8, 10)


def slice9(name, w, h):
    """Stretch a piece exactly the way Roblox does, at 1x."""
    src, (l, t, r, b) = PIECES[name]
    out = new(w, h)
    sx, sy = (0, l, src.width - r, src.width), (0, t, src.height - b, src.height)
    dx, dy = (0, l, w - r, w), (0, t, h - b, h)
    for i in range(3):
        for j in range(3):
            a = src.crop((sx[i], sy[j], sx[i + 1], sy[j + 1]))
            size = (dx[i + 1] - dx[i], dy[j + 1] - dy[j])
            if min(size) > 0:
                out.paste(a.resize(size, Image.NEAREST), (dx[i], dy[j]))
    return out


# Paper flecks, as a transparent tile laid over any cream panel. It is separate because
# flecks baked into a 9-slice centre would smear when the panel is resized.
def paper_tile():
    im = new(32, 32)
    for x, y, w, c in ((3, 2, 2, '6'), (14, 5, 1, '8'), (24, 3, 1, '6'), (29, 9, 2, '8'), (8, 11, 1, '6'),
                       (18, 12, 2, '6'), (2, 17, 1, '8'), (12, 19, 1, '6'), (26, 18, 1, '6'), (21, 23, 2, '8'),
                       (6, 25, 2, '6'), (15, 28, 1, '6'), (28, 27, 1, '6'), (10, 30, 1, '8')):
        rect(im, x, y, w, 1, c)
    return im


TILE = paper_tile()

# ---------------------------------------------------------------- pixel lettering (preview only)
FONT = {}
_F = """
A .##. #..# #..# #### #..# #..# #..#|B ###. #..# #..# ###. #..# #..# ###.|C .### #... #... #... #... #... .###
D ###. #..# #..# #..# #..# #..# ###.|E #### #... #... ###. #... #... ####|F #### #... #... ###. #... #... #...
G .### #... #... #.## #..# #..# .###|H #..# #..# #..# #### #..# #..# #..#|I ### .#. .#. .#. .#. .#. ###
J ..## ...# ...# ...# ...# #..# .##.|K #..# #..# #.#. ##.. #.#. #..# #..#|L #... #... #... #... #... #... ####
M #...# ##.## #.#.# #.#.# #...# #...# #...#|N #..# ##.# ##.# #.## #.## #..# #..#|O .##. #..# #..# #..# #..# #..# .##.
P ###. #..# #..# ###. #... #... #...|Q .##. #..# #..# #..# #..# #.#. .#.#|R ###. #..# #..# ###. #.#. #..# #..#
S .### #... #... .##. ...# ...# ###.|T ##### ..#.. ..#.. ..#.. ..#.. ..#.. ..#..|U #..# #..# #..# #..# #..# #..# .##.
V #...# #...# #...# #...# .#.#. .#.#. ..#..|W #...# #...# #...# #.#.# #.#.# ##.## #...#|X #..# #..# .##. .##. .##. #..# #..#
Y #...# #...# .#.#. ..#.. ..#.. ..#.. ..#..|Z #### ...# ..#. .#.. .#.. #... ####
a .... .... .##. ...# .### #..# .###|b #... #... ###. #..# #..# #..# ###.|c ... ... .## #.. #.. #.. .##
d ...# ...# .### #..# #..# #..# .###|e .... .... .##. #..# #### #... .###|f .## #.. ##. #.. #.. #.. #..
g .... .... .### #..# #..# #..# .### ...# .##.|h #... #... ###. #..# #..# #..# #..#|i # . # # # # #
j .# .. .# .# .# .# .# .# #.|k #... #... #..# #.#. ##.. #.#. #..#|l # # # # # # #
m ..... ..... ####. #.#.# #.#.# #.#.# #.#.#|n .... .... ###. #..# #..# #..# #..#|o .... .... .##. #..# #..# #..# .##.
p .... .... ###. #..# #..# #..# ###. #... #...|q .... .... .### #..# #..# #..# .### ...# ...#|r ... ... #.# ##. #.. #.. #..
s ... ... .## #.. .#. ..# ##.|t #.. #.. ##. #.. #.. #.. .##|u .... .... #..# #..# #..# #..# .###
v ..... ..... #...# #...# .#.#. .#.#. ..#..|w ..... ..... #.#.# #.#.# #.#.# #.#.# .#.#.|x ... ... #.# #.# .#. #.# #.#
y .... .... #..# #..# #..# #..# .### ...# .##.|z .... .... #### ..#. .#.. #... ####
0 .##. #..# #.## #..# ##.# #..# .##.|1 .# ## .# .# .# .# .#|2 .##. #..# ...# ..#. .#.. #... ####
3 ###. ...# ...# .##. ...# ...# ###.|4 #..# #..# #..# #### ...# ...# ...#|5 #### #... ###. ...# ...# #..# .##.
6 .##. #... #... ###. #..# #..# .##.|7 #### ...# ...# ..#. ..#. .#.. .#..|8 .##. #..# #..# .##. #..# #..# .##.
9 .##. #..# #..# .### ...# ...# .##.|. . . . . . . #|, . . . . . . # #|! # # # # # . #|: . . # . . # .
- ... ... ... ### ... ... ...|' # # . . . . .|? ##. ..# ..# .#. .#. ... .#.|_ .... .... .... .... .... .... ####
/ ..# ..# .#. .#. .#. #.. #..|+ ... ... .#. ### .#. ... ...|x ... ... #.# #.# .#. #.# #.#
"""
for _part in _F.strip().replace('\n', '|').split('|'):
    _g = _part.split(' ')
    FONT[_g[0]] = [_r for _r in _g[1:]]


def text_w(s):
    return sum(3 if ch == ' ' else len(FONT[ch][0]) + 1 for ch in s) - 1


def text(im, x, y, s, c='1', shadow=None, align='l'):
    if align != 'l':
        x -= text_w(s) // 2 if align == 'c' else text_w(s)
    for dy, col in (((1, shadow),) if shadow else ()) + ((0, c),):
        cx = x
        for ch in s:
            if ch == ' ':
                cx += 3
                continue
            for j, r in enumerate(FONT[ch]):
                for i, p in enumerate(r):
                    if p == '#':
                        put(im, cx + i, y + j + dy, col)
            cx += len(FONT[ch][0]) + 1


def paste(im, part, x, y):
    im.alpha_composite(part, (x, y))


def tile_paper(im, x, y, w, h):
    for ty in range(y, y + h, 32):
        for tx in range(x, x + w, 32):
            paste(im, TILE.crop((0, 0, min(32, x + w - tx), min(32, y + h - ty))), tx, ty)


# ---------------------------------------------------------------- export
def save(im, *path):
    p = os.path.join(OUT, *path)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    im.save(p)


def export():
    for n, im in ICONS.items():
        assert im.size == (16, 16), n
        save(im, '1x', 'icons', n + '.png'); save(x_up(im, S), '4x', 'icons', n + '.png')
    for n, (im, _) in PIECES.items():
        save(im, '1x', 'slices', n + '.png'); save(x_up(im, S), '4x', 'slices', n + '.png')
    save(TILE, '1x', 'paper_tile.png'); save(x_up(TILE, S), '4x', 'paper_tile.png')

    cols, cell = 16, 16 * S
    rows = -(-len(ICONS) // cols)
    sheet, info = new(cols * cell, rows * cell), {}
    for i, (n, im) in enumerate(ICONS.items()):
        x, y = i % cols * cell, i // cols * cell
        paste(sheet, x_up(im, S), x, y)
        info[n] = dict(x=x, y=y, w=cell, h=cell)
    save(sheet, 'sheets', 'icons_4x.png')
    with open(os.path.join(OUT, 'sheets', 'icons_4x.json'), 'w') as f:
        json.dump(dict(image='icons_4x.png', scale=S, width=sheet.width, height=sheet.height,
                       cell=cell, sprites=info), f, indent=1)

    gap, W = 8, 1024
    x = y = gap
    shelf, info, spots = 0, {}, []
    for n, (im, m) in sorted(PIECES.items(), key=lambda kv: (-kv[1][0].height, kv[0])):
        big = x_up(im, S)
        if x + big.width + gap > W:
            x, y, shelf = gap, y + shelf + gap, 0
        spots.append((big, x, y))
        l, t, r, b = (v * S for v in m)
        info[n] = dict(x=x, y=y, w=big.width, h=big.height,
                       slice=dict(left=l, top=t, right=r, bottom=b),
                       sliceCenter=[l, t, big.width - r, big.height - b],
                       slice_1x=dict(zip(('left', 'top', 'right', 'bottom'), m)),
                       size_1x=[im.width, im.height])
        x += big.width + gap
        shelf = max(shelf, big.height)
    H = y + shelf + gap
    assert H <= 1024 and sheet.height <= 1024
    sheet = new(W, H)
    for big, x, y in spots:
        paste(sheet, big, x, y)
    save(sheet, 'sheets', 'slices_4x.png')
    with open(os.path.join(OUT, 'sheets', 'slices_4x.json'), 'w') as f:
        json.dump(dict(image='slices_4x.png', scale=S, width=W, height=H, gap=gap, sprites=info), f, indent=1)


def preview():
    W = 640
    im = new(W, 1400, C['5'])
    rect(im, 0, 0, W, 1400, '6')
    text(im, 10, 8, 'HABLOX hotel stationery - icons 16 x 16', '1')
    cw, ch, cols = 69, 52, 9
    for i, (n, ic) in enumerate(ICONS.items()):
        x, y = 10 + i % cols * cw, 24 + i // cols * ch
        rect(im, x, y, cw - 4, ch - 4, '7')
        paste(im, x_up(ic, 2), x + 4, y + 3)
        paste(im, ic, x + 39, y + 18)
        s = n.replace('arrow_grow', 'grow').replace('legendary', 'legend')
        text(im, x + (cw - 4) // 2, y + 37, s, '1', align='c')
    y = 24 + -(-len(ICONS) // cols) * ch + 8
    text(im, 10, y, '9-slice pieces: original size, then stretched. Numbers are slice margins left, top, right, bottom', '1')
    y += 14
    x, shelf = 10, 0
    for n, (p, m) in PIECES.items():
        big = slice9(n, max(p.width * 2, 64), max(p.height + 14, 30) if p.height > 14 else p.height)
        w = max(p.width + 6 + big.width, text_w(n)) + 12
        if x + w > W - 4:
            x, y, shelf = 10, y + shelf + 8, 0
        paste(im, p, x, y); paste(im, big, x + p.width + 6, y)
        text(im, x, y + big.height + 4, n, '1')
        text(im, x, y + big.height + 14, ','.join(map(str, m)), '3')
        x += w
        shelf = max(shelf, big.height + 24)
    y += shelf + 8
    text(im, 10, y, 'paper_tile overlay', '1')
    rect(im, 10, y + 12, 160, 40, '7'); tile_paper(im, 10, y + 12, 160, 40)
    text(im, 190, y, 'palette', '1')
    for i, k in enumerate(PAL):
        rect(im, 190 + i % 18 * 20, y + 12 + i // 18 * 20, 18, 18, k)
    save(x_up(im.crop((0, 0, W, y + 62)), 2), 'preview_all.png')


def lobby(im):
    """Simple stand-in room so the HUD can be judged over something busy."""
    W, H = im.size
    rect(im, 0, 0, W, H, 'n')
    cx, cy, tw, th, n = 268, 150, 28, 14, 16
    for y in range(H):                      # two walls
        for x in range(W):
            dx = abs(x - cx)
            base = cy + dx / 2
            if dx <= n * tw / 2 and base - 92 <= y < base:
                h = base - y
                left = x < cx
                c = ('N' if left else 'm') if h > 36 else ('2' if left else '3')
                if 34 < h <= 37 or h < 4:
                    c = '1' if h < 4 else '4'
                elif h <= 34 and int(dx) % 18 == 0:
                    c = '1' if left else '2'
                elif h >= 89:
                    c = '4'
                elif dx < 200 and 48 < h < 78 and dx % 66 > 22 and dx % 66 < 50:
                    c = 'b' if h < 50 or h > 76 or dx % 66 < 24 or dx % 66 > 48 else ('d' if (dx % 66 - h) % 22 > 6 else 'c')
                put(im, x, y, c)
            u, v = (x - cx) / tw + (y - cy) / th, (y - cy) / th - (x - cx) / tw
            if 0 <= u < n and 0 <= v < n:
                c = '43'[(int(u) + int(v)) % 2]
                if 4 <= u < 12 and 4 <= v < 12:
                    c = 'R' if 4.4 <= u < 11.6 and 4.4 <= v < 11.6 else '6'
                    if 5 <= u < 11 and 5 <= v < 11 and not (5.4 <= u < 10.6 and 5.4 <= v < 10.6):
                        c = 'q'
                elif min(u % 1, v % 1) < .06:
                    c = '2'
                put(im, x, y, c)
            elif (u < n + .7 and v < n + .7 and u > 0 and v > 0):
                put(im, x, y, '1')


def guest(im, x, y, hair, top, legs):
    g = """
...hhhh...
..hhhhhh..
..hffffh..
..hfkfkf..
...ffff...
..tttttt..
.tttttttt.
.ttttttTt.
.ttttttTt.
.fttttTTf.
...lllL...
...lllL...
...ll.L...
...kk.kk..
"""
    ramp = {'h': hair, 'f': '6', 'k': 'k', 't': top[0], 'T': top[1], 'l': legs[0], 'L': legs[1]}
    art = ''.join(ramp.get(c, c) for c in g)
    paste(im, parse(art), x, y)


def mockup():
    im = new(800, 450)
    lobby(im)
    guest(im, 268, 245, '1', 'Gg', 'mN')
    guest(im, 318, 262, 'b', 'Vv', '32')
    guest(im, 225, 210, 'r', 'Ss', 'yx')
    t = slice9('toast_note', 112, 36)
    paste(im, t, 270, 208)
    text(im, 280, 214, 'Welcome! Try the', '1'); text(im, 280, 224, 'rooftop pool?', '1')

    # player badge
    paste(im, slice9('panel', 150, 46), 8, 8); tile_paper(im, 14, 14, 138, 34)
    paste(im, slice9('slot_selected', 32, 32), 15, 15)
    face = """
...2222222..
..222222222.
.22233333222
.23666666322
.26666666632
.26k666k6652
.26k666k6652
..666666665.
..6R6666R65.
..666kkk665.
...6666665..
.hhh6666GGg.
hhGGGGGGGGGg
hGGGGGGGGGGg
"""
    paste(im, parse(face), 23, 23)
    text(im, 53, 15, 'Guest 01', '1')
    paste(im, ICONS['trophy'], 133, 13)
    text(im, 130, 16, 'Lv 12', '3', align='r')
    paste(im, slice9('progress_frame', 78, 14), 52, 29)
    paste(im, slice9('progress_fill_mint', 46, 8), 55, 32)
    paste(im, ICONS['star'], 133, 29)

    # plaque
    paste(im, slice9('plaque_brass', 178, 38), 311, 8)
    paste(im, ICONS['friends'], 326, 19)
    text(im, 408, 16, 'The Grand Lobby', '1', 'd', 'c')
    text(im, 408, 28, '24 guests here', '2', 'd', 'c')

    # wallet
    paste(im, slice9('bar_dark', 172, 34), 620, 8)
    paste(im, ICONS['coin'], 636, 17); text(im, 656, 21, '3,480', 'd', 'k')
    paste(im, ICONS['credit'], 694, 17); text(im, 714, 21, '125', 't', 'k')
    paste(im, slice9('button_brass_normal', 22, 22), 752, 14)
    paste(im, ICONS['plus'], 755, 14)

    # shop window: category tabs stand in the title bar, the active one opens into the paper
    wx, wy, ww, wh = 520, 64, 268, 276
    paste(im, slice9('window_titled', ww, wh), wx, wy)
    for i, ic in enumerate(('sit', 'brush', 'door', 'gift')):
        x = wx + 102 + i * 32
        paste(im, slice9('tab_active' if i == 0 else 'tab_inactive', 30, 23 if i == 0 else 21), x, wy + 2)
        paste(im, ICONS[ic], x + 7, wy + 7)
    tile_paper(im, wx + 10, wy + 25, ww - 20, wh - 35)
    paste(im, ICONS['bag'], wx + 11, wy + 4)
    text(im, wx + 31, wy + 9, 'Hotel Shop', '8', '1')
    paste(im, slice9('button_coral_normal', 20, 20), wx + ww - 30, wy + 2)
    paste(im, ICONS['close'], wx + ww - 28, wy + 2)
    paste(im, slice9('input_field', 148, 20), wx + 14, wy + 30)
    paste(im, ICONS['search'], wx + 17, wy + 32); text(im, wx + 36, wy + 37, 'Search furniture', '4')
    paste(im, slice9('button_cream_normal', 62, 22), wx + 168, wy + 29)
    text(im, wx + 199, wy + 35, 'Newest', '1', align='c')
    wares = [('suitcase', 'common', 40), ('bell', 'common', 60), ('door', 'uncommon', 95), ('gift', 'rare', 180),
             ('phone', 'uncommon', 120), ('music', 'epic', 350), ('trophy', 'legendary', 900), ('speaker', 'rare', 210)]
    for i, (ic, gem, price) in enumerate(wares):
        x, y = wx + 14 + i % 4 * 55, wy + 56 + i // 4 * 66
        paste(im, slice9('slot_selected' if i == 5 else 'slot_normal', 50, 46), x, y)
        paste(im, x_up(ICONS[ic], 2), x + 9, y + 8)
        paste(im, ICONS['gem_' + gem], x + 33, y + 1)
        paste(im, ICONS['coin'], x + 4, y + 47)
        text(im, x + 22, y + 52, str(price), '1')
    paste(im, slice9('scroll_track', 12, 128), wx + 240, wy + 56)
    paste(im, slice9('scroll_thumb', 12, 46), wx + 240, wy + 58)
    paste(im, slice9('panel', 240, 70), wx + 14, wy + 193)
    paste(im, ICONS['gem_epic'], wx + 22, wy + 200)
    text(im, wx + 42, wy + 205, 'Velvet Jukebox', 'v')
    text(im, wx + 24, wy + 220, 'Plays soft lobby tunes for', '2')
    text(im, wx + 24, wy + 231, 'everyone in your suite.', '2')
    text(im, wx + 24, wy + 245, 'You own 0', '4')
    paste(im, slice9('button_brass_hover', 72, 26), wx + 172, wy + 226)
    paste(im, ICONS['coin'], wx + 178, wy + 229); text(im, wx + 198, wy + 234, 'Buy 350', '1')

    # bottom bar
    names = [('Hotel', 'elevator'), ('Shop', 'bag'), ('Bag', 'suitcase'), ('Friends', 'friends'),
             ('Build', 'hammer'), ('Emotes', 'smile'), ('Camera', 'camera'), ('Phone', 'phone')]
    bw = 46
    bx = 400 - (len(names) * bw + 28) // 2
    paste(im, slice9('bar_dark', len(names) * bw + 28, 56), bx, 388)
    for i, (n, ic) in enumerate(names):
        x = bx + 16 + i * bw
        st = 'pressed' if n == 'Shop' else 'hover' if n == 'Build' else 'normal'
        d = 2 if st == 'pressed' else 0
        paste(im, slice9('button_cream_' + st, 42, 40), x, 395)
        paste(im, ICONS[ic], x + 13, 399 + d)
        text(im, x + 21, 418 + d, n, '1', align='c')
    paste(im, slice9('tooltip', 92, 20), bx + 160, 364)
    text(im, bx + 206, 370, 'Build your suite', '8', align='c')
    # notices
    paste(im, slice9('button_coral_normal', 14, 17), bx + 16 + 3 * bw + 32, 390)
    text(im, bx + 16 + 3 * bw + 37, 394, '3', '8')
    save(x_up(im, 2), 'mockup_hud_1600x900.png')


if __name__ == '__main__':
    export()
    preview()
    mockup()
    print(len(ICONS), 'icons,', len(PIECES), '9-slice pieces ->', OUT)
