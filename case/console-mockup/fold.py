#!/usr/bin/env python3
"""Makes fold-up.pdf: the case as blocks to cut out of letter paper, fold and tape, at its real size.  python3 case/console-mockup/fold.py

The sizes are console.scad's. Run build.py first: the icons come from index.html."""
import base64
import io
import json
import math
import os
import re
import subprocess
import tempfile

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
os.chdir(HERE)
W, D, FOOT, LEAN, TUCK, FRONT = 134.2, 82.4, 24.9, math.radians(5.5), 19.6, 104.9        # FRONT: up its slope
H = FOOT + FRONT * math.cos(LEAN)
SKIRT = 23.3
# From the side: back from the bottom edge of the front, and up. Each edge is a panel, in order
MAC = [(TUCK, SKIRT - .3), (0, FOOT), (FRONT * math.sin(LEAN), H), (D - 18, H - 2.7 - (D - 18 - 32.85) * .107), (D, H - 32.2 - (D - 38) * .0587), (D, 0), (TUCK, 0)]
KEYBOARD = [(19, 19.8), (-1, 23.3), (-50, 17), (-50, 0), (19, 0)]
TAB = 8
U = 19.05
ICONS = json.loads(re.search(r"^const ICONS = (\{.*\})$", open("index.html").read(), re.M)[1])
CUT, FOLD, THIN = 'fill="none" stroke="#000" stroke-width=".35"', 'fill="none" stroke="#000" stroke-width=".25" stroke-dasharray="2 1.4"', 'fill="none" stroke="#999" stroke-width=".2"'


def lengths(shape):
    return [math.dist(a, b) for a, b in zip(shape, shape[1:] + shape[:1])]


def line(x1, y1, x2, y2, how):
    return f'<line x1="{x1:.3f}" y1="{y1:.3f}" x2="{x2:.3f}" y2="{y2:.3f}" {how}/>'


def path(points, how, close=True):
    return "<path d=\"M" + "L".join(f"{x:.3f},{y:.3f}" for x, y in points) + ("Z" if close else "") + f'" {how}/>'


def rect(x, y, w, h, how, r=0):
    return f'<rect x="{x:.3f}" y="{y:.3f}" width="{w:.3f}" height="{h:.3f}" rx="{r}" {how}/>'


def words(x, y, text, size=3.2, how='text-anchor="middle"'):
    return f'<text x="{x:.3f}" y="{y:.3f}" font-size="{size}" {how}>{text}</text>'


def icon(name, x, y, size):
    rows = ICONS[name]
    dot = size / max(len(rows), max(map(len, rows)))
    left, top = x - dot * max(map(len, rows)) / 2, y - dot * len(rows) / 2
    return "".join(rect(left + c * dot, top + r * dot, dot + .02, dot + .02, 'fill="#000"') for r, row in enumerate(rows) for c, on in enumerate(row) if on == "#")


def strip(x, y, w, panels, names, last):
    """Panels one under another, with tabs down both sides, and one at the end. last: at "top" or "bottom"."""
    out, outline_left, outline_right, at = [], [], [], y
    for k, tall in enumerate(panels):
        slant = min(4, tall / 4)
        outline_right += [(x + w, at), (x + w + TAB, at + slant), (x + w + TAB, at + tall - slant), (x + w, at + tall)]
        outline_left += [(x, at), (x - TAB, at + slant), (x - TAB, at + tall - slant), (x, at + tall)]
        out += [line(x, at, x, at + tall, FOLD), line(x + w, at, x + w, at + tall, FOLD)]
        for side in (x - TAB / 2, x + w + TAB / 2):
            out.append(words(side, at + tall / 2 + 1, names[k], 3))
        if k:
            out.append(line(x, at, x + w, at, FOLD))
        at += tall
    if last == "top":
        out.append(line(x, y, x + w, y, FOLD))
        ends = [(x, y), (x + 4, y - TAB), (x + w - 4, y - TAB), (x + w, y)], []
    else:
        out.append(line(x, at, x + w, at, FOLD))
        ends = [], [(x + w, at), (x + w - 4, at + TAB), (x + 4, at + TAB), (x, at)]
    out.append(path(ends[0] + outline_right + ends[1] + outline_left[::-1], CUT))
    return "".join(out)


def grooves(x, y, long, plain=0):
    """The skirt's, with its open ones dark, as in console.scad. x, y: its top left."""
    room = long - 10
    n = round((room / 3.9 - .4) / 2) * 2 + 1
    step = room / (n - .6)
    out = [line(x, y, x + long, y, THIN)]
    for k in range(n):
        if plain and abs(-room / 2 + (k + .2) * step) <= plain / 2:
            continue
        at = x + 5 + k * step
        out.append(rect(at, y, step * .4, SKIRT, 'fill="#ddd"'))
        if k % 2:
            out.append(rect(at, y + 4, step * .4, SKIRT - 8, 'fill="#333"'))
    return "".join(out)


def page(title, body):
    ruler = line(20, 268, 121.6, 268, CUT) + "".join(line(20 + 25.4 * k, 266, 20 + 25.4 * k, 270, CUT) for k in range(5))
    return (f'<svg viewBox="0 0 215.9 279.4">{words(20, 13, title, 4.6, "font-weight=\"bold\"")}{body}{ruler}'
            + words(125, 269, "4 inches. If it isn’t, print at 100%, not “Fit”.", 3.2, "") + "</svg>")


def steps(x, y, lines):
    return "".join(words(x, y + 4.7 * k, t, 3.3, "") for k, t in enumerate(lines))


lip, front, top, slant, back, bottom, inner = lengths(MAC)
left = (215.9 - W) / 2
mid = left + W / 2

# 1. The front, the top and the slanted corner
y = 27
panels = [slant, top, front, lip]
one = [strip(left, y, W, panels, "DCBA", "top")]
face = y + slant + top
centre = face + front / 2
picture = Image.open("screens/2 Notice Board.png").convert("1").resize((512 * 6, 342 * 6), Image.NEAREST)
png = io.BytesIO(); picture.save(png, "PNG")
one.append(rect(mid - 56.75, centre - 42.1, 113.5, 84.2, THIN, 4.4))
one += [line(mid + a * 55.6, centre + b * 40.9, mid + a * 45.6, centre + b * 31, THIN) for a in (-1, 1) for b in (-1, 1)]
one.append(rect(mid - 46.15, centre - 31.5, 92.3, 63, 'fill="#000"', 2.2))
one.append(f'<image href="data:image/png;base64,{base64.b64encode(png.getvalue()).decode()}" x="{mid - 44.15}" y="{centre - 29.5}" width="88.3" height="59" preserveAspectRatio="none"/>')
one.append(line(left, face - 22.9, left + W, face - 22.9, THIN))
one.append(rect(mid - 27.25, y, 54.5, slant + 6.4, 'fill="#eee" stroke="#999" stroke-width=".2"'))
one += [words(mid, y + slant / 2 + 4, "The handle: cut it out", 3), words(mid, y + slant / 2 + 8, "to try your hand in it", 3), words(mid, face - 32, "Top"), words(mid, y + sum(panels) - lip / 2 + 1, "Underneath, over the keyboard")]
one.append(words(mid, y - TAB / 2 + 1, "E", 3))

# 2. The back, the bottom and the front of the skirt
y = 22
two = [strip(left, y, W, [back, bottom, inner], "EFG", "bottom")]
two.append(grooves(left + .8, y + back - SKIRT, W - 1.6, 21))
two.append(rect(mid - 7.5, y + back - 11.2 - 4.5, 15, 9, 'fill="#fff" stroke="#000" stroke-width=".3"', 3) + rect(mid - 4.5, y + back - 11.2 - 1.6, 9, 3.2, 'fill="#000"', 1.5))
two += [words(mid, y + 25, "Back"), words(mid, y + back - 18, "Power", 2.6), words(mid, y + back + bottom / 2, "Bottom"), words(mid, y + back + bottom + inner / 2 + 1, "Front of the skirt, behind the keyboard"), words(mid, y + back + bottom + inner + TAB / 2 + 1, "A", 3)]
two.append(steps(20, 219, ["<tspan font-weight='bold'>The Mac</tspan>", "1. Cut around the outside of each piece. Score the dashed lines with a dry ballpoint, and fold them back.",
                           "2. Tape page 1’s long tab E inside the top of the back, and page 2’s long tab A inside the edge of A. That one folds forward.",
                           "    Now it’s a loop.", "3. Close it with the two sides from page 3. Each tab goes inside the side’s edge with the same letter.",
                           "Heavy paper holds its shape better. If yours is thin, stuff the blocks with crumpled paper before you close them."]))


# 3. The sides
def outline(shape, x, y, flip):
    high = max(p[1] for p in shape)
    ends = min(p[0] for p in shape), max(p[0] for p in shape)
    return lambda p: (x + (ends[1] - p[0] if flip else p[0] - ends[0]), y + high - p[1])


def flat(shape, names, x, y, flip, title):
    to = outline(shape, x, y, flip)
    points = [to(p) for p in shape]
    out, cx, cy = [path(points, CUT)], sum(p[0] for p in points) / len(points), sum(p[1] for p in points) / len(points)
    around = sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(points, points[1:] + points[:1]))
    inside = 1 if around > 0 else -1                        # which way around it goes, so the letters aren't cut off
    for (a, b), n in zip(zip(points, points[1:] + points[:1]), names):
        mx, my, long = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2, math.dist(a, b)
        nx, ny = (b[1] - a[1]) / long, (a[0] - b[0]) / long
        out.append(words(mx - inside * nx * 3.2, my - inside * ny * 3.2 + 1, n, 3, 'text-anchor="middle" stroke="#fff" stroke-width="1.6" paint-order="stroke"'))
    out.append(words(cx, cy, title))
    return "".join(out), to


three = []
for k, (flip, title) in enumerate(((True, "The Mac’s left side"), (False, "The Mac’s right side"))):
    y, x = 24, 14 + k * 100
    body, to = flat(MAC, "ABCDEFG", x, y, flip, title)
    a, b = to((22.79 + .06, SKIRT)), to((22.79 + FRONT * math.sin(LEAN), H - 2.5))
    x0 = min(to((TUCK, 0))[0], to((D, 0))[0])
    three += [grooves(x0, y + H - SKIRT, D - TUCK), line(*a, *b, THIN), body]
for k, (flip, title) in enumerate(((True, "Keyboard’s left side"), (False, "Keyboard’s right side"))):
    three.append(flat(KEYBOARD, "HIJKL", 14 + k * 100, 170, flip, title)[0])


# 4. The keyboard
slope, deck, lip_, under, rear = lengths(KEYBOARD)
y = 24
four = [strip(left, y, W, [slope, deck, lip_, under, rear], "HIJKL", "bottom")]
d = y + slope + deck                                        # its front edge
four += [rect(mid - 1.5 * U - .8, d - 26.55 - U - .8, 3 * U + 1.6, 2 * U + 1.6, THIN), words(mid, y + slope / 2 + 1, "This part goes under the Mac")]
for r, row in enumerate((("power", "lock", "play"), ("quiet", "mute", "saver"))):         # the keys and the wheels, just drawn on
    for c, name in enumerate(row):
        cx, cy = mid + (c - 1) * U, d - 26.55 + (r - .5) * U
        four += [rect(cx - 9.05, cy - 9.05, 18.1, 18.1, 'fill="none" stroke="#000" stroke-width=".3"', 1.4), rect(cx - 7.2, cy - 7.2, 14.4, 14.4, THIN, 1.2), icon(name, cx, cy, 11.5)]
for side, name in ((-1, "application"), (1, "command")):
    cx, cy = mid + side * 46.8, d - 26.55
    four += [f'<circle cx="{cx}" cy="{cy}" r="{r}" {how}/>' for r, how in ((14, CUT), (12.9, THIN))] + [icon(name, cx, cy, 25 * (.5 if name == "command" else .81))]
four += [words(mid, d + lip_ / 2 + 1, "Front edge"), words(mid, d + lip_ + under / 2, "Bottom"), words(mid, d + lip_ + under + rear / 2 + 1, "Back, against the skirt"), words(mid, d + lip_ + under + rear + TAB / 2 + 1, "H", 3)]
four.append(steps(20, 222, ["<tspan font-weight='bold'>The keyboard</tspan>", "1. Cut, score and fold it as the Mac. Tape the long tab H inside the other end, and close it with its two sides from page 3.",
                            "2. Push it in under the front of the Mac, until its back touches the skirt."]))

pages = [page("1 of 4: the Mac’s front and top", "".join(one)), page("2 of 4: the Mac’s back and bottom", "".join(two)), page("3 of 4: the sides", "".join(three)), page("4 of 4: the keyboard", "".join(four))]
work = tempfile.mkdtemp()
html = os.path.join(work, "fold.html")
open(html, "w").write('<!DOCTYPE html><meta charset="utf-8"><title>The console, to fold</title><style>@page{size:8.5in 11in;margin:0}*{margin:0;-webkit-print-color-adjust:exact}'
                      'svg{display:block;width:8.5in;height:11in;overflow:hidden;break-after:page;font-family:"Helvetica Neue",Arial,sans-serif}svg:last-child{break-after:auto}image{image-rendering:pixelated}</style>' + "".join(pages))
subprocess.run(["google-chrome", "--headless=new", "--user-data-dir=" + work, "--no-pdf-header-footer", "--print-to-pdf=" + os.path.join(HERE, "fold-up.pdf"), "file://" + html], capture_output=True, timeout=55, check=True)
print("The Mac's panels:", *(f"{v:.1f}" for v in lengths(MAC)), "The keyboard's:", *(f"{v:.1f}" for v in lengths(KEYBOARD)))
