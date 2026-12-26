#!/usr/bin/env python3
"""Checks console.scad: is each printed part in one piece, does it fit the printer, and does anything collide?  python3 case/console-check.py"""
import itertools
import os
import re
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor

SCAD = os.path.join(os.path.dirname(os.path.abspath(__file__)), "console.scad")
PRINTED = ["front", "bracket", "housing", "base", "keytop"]
INSIDE = ["panel", "board", "sockets", "pins", "plug", "weight", "switches", "encoders", "screws_bracket", "screws_handle", "screws_base"]
MEANT = [("panel", "screws_bracket")]                       # these go into the panel's own posts
BED = 180
os.chdir(tempfile.mkdtemp())


def made(name, *args):
    """The triangles of what OpenSCAD makes, and whether it complained."""
    said = subprocess.run(["openscad", "-o", name + ".stl", *args], capture_output=True, text=True, timeout=120).stderr
    if not os.path.exists(name + ".stl"):
        return [], "ERROR" in said
    rows = [tuple(map(float, r)) for r in re.findall(r"vertex (\S+) (\S+) (\S+)", open(name + ".stl").read())]
    return [rows[i:i + 3] for i in range(0, len(rows), 3)], "ERROR" in said


def volume(t):
    return abs(sum(a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0]) for a, b, c in t)) / 6


def box(points):
    return [(min(p[k] for p in points), max(p[k] for p in points)) for k in range(3)]


def part(name):
    t, bad = made(name, "-D", f'show="{name}"', SCAD)
    assert t and not bad, name
    up = {}

    def top(a):
        while up.setdefault(a, a) != a:
            a = up[a]
        return a
    for a, b, c in t:
        up[top(a)] = top(b)
        up[top(b)] = top(c)
    return name, volume(t), box([p for x in t for p in x]), len({top(a) for a in list(up)})


def hit(pair):
    a, b = pair
    name = f"{a}-{b}"
    open(name + ".scad", "w").write(f'intersection() {{ import("{a}.stl"); import("{b}.stl"); }}')
    t, bad = made(name, name + ".scad")
    if bad:                                                 # the saved ones are rounded, and sometimes no longer closed: start over from the source
        t, bad = made(name + "-again", "-D", f'hit=["{a}","{b}"]', SCAD)
        assert not bad, pair
    return pair, volume(t), t and box([p for x in t for p in x])


with ThreadPoolExecutor(6) as pool:
    boxes, wrong = {}, 0
    for name, v, b, pieces in pool.map(part, PRINTED + INSIDE):
        boxes[name] = b
        if name in PRINTED:
            size = [hi - lo for lo, hi in b]
            fine = pieces == 1 and max(size) < BED
            wrong += not fine
            print(f"{name:8} {' x '.join(f'{s:.1f}' for s in size)} mm, {v * .00124:.0f} g if solid", "" if fine else f"  WRONG: {pieces} pieces")
    pairs = [p for p in itertools.combinations(PRINTED + INSIDE, 2) if p not in MEANT]
    near = [(a, b) for a, b in pairs if all(min(x[1], y[1]) > max(x[0], y[0]) for x, y in zip(boxes[a], boxes[b]))]
    for pair, v, where in pool.map(hit, near):
        if v > .05:
            wrong += 1
            print("COLLIDE", *pair, f"{v:.1f} cubic mm at", [tuple(round(x, 1) for x in r) for r in where])
print(f"{len(pairs)} pairs, {len(near)} of them near each other.", f"{wrong} wrong" if wrong else "Nothing collides.")
raise SystemExit(bool(wrong))
