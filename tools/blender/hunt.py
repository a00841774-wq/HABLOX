# The lost room keys of the hotel (client/Hunt): a big old-fashioned brass key
# with a red room tag, standing up so it can turn in the air.
#
# How to use: exec it with HERE set to this folder and call run("hunt").

import os

HERE = globals().get("HERE") or os.path.dirname(os.path.abspath(__file__))
PETS = {"__name__": "pets", "HERE": HERE}
with open(os.path.join(HERE, "pets.py")) as _f:
    exec(compile(_f.read(), "pets.py", "exec"), PETS)
C, piece, spun, torus, run = (PETS[k] for k in ("C", "piece", "spun", "torus", "run"))


@piece("hunt", "huntKey")
def _(p):
    # The bow: three rings, like a clover, round a small heart of brass.
    for y, z in ((0, 2.62), (-0.4, 2.0), (0.4, 2.0)):
        torus(p, (0, y, z), (1, 0, 0), 0.3, 0.11)
    p.puff(-0.13, -0.2, 2.0, 0.13, 0.2, 2.4, C, e=0.9)
    # The stem, with two collars, and a ball at the end.
    spun(p, (0, 0, 1.78), (0, 0, -1), [
        (0, 0), (0.16, 0), (0.24, 0.06), (0.24, 0.14), (0.15, 0.2), (0.12, 0.26), (0.12, 0.34), (0.2, 0.38), (0.2, 0.44), (0.12, 0.48),
        (0.115, 1.5), (0.17, 1.56), (0.17, 1.64), (0.08, 1.72), (0, 1.74)], n=22)
    # The teeth.
    p.puff(-0.09, 0.05, 0.3, 0.09, 0.56, 0.5, C, e=0.35)
    p.puff(-0.09, 0.05, 0.62, 0.09, 0.46, 0.8, C, e=0.35)
    p.puff(-0.09, 0.4, 0.3, 0.09, 0.6, 0.64, C, e=0.35)


@piece("hunt", "huntTag")
def _(p):
    p.puff(-0.07, -1.12, 0.78, 0.07, -0.5, 1.72, C, e=0.4, rot=("X", -14))


@piece("hunt", "huntTagMark")
def _(p):
    torus(p, (0.06, -0.8, 1.22), (1, 0, 0), 0.17, 0.045)
    torus(p, (-0.06, -0.8, 1.22), (1, 0, 0), 0.17, 0.045)
    # The little ring that holds the tag on the key.
    torus(p, (0, -0.62, 1.78), (1, 0.3, 0), 0.2, 0.04)
