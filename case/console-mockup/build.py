#!/usr/bin/env python3
"""Puts the pictures, the icons and the parts from console.scad into template.html, as index.html.  python3 case/console-mockup/build.py

The two on the wheels are Apple's, so apple-icons.json and all that's made here stay out of git. They're from mac-se-monitor: art.original("application"),
and character 0x11 of Chicago 12."""
import base64
import json
import os
import re
import struct
import subprocess
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
os.chdir(HERE)
icons = open("../icons.scad").read()
ours = open("../../FROM_MONITOR_PROJECT.MD").read()


def scad(name):
    return re.findall(r'"([.#]+)"', re.search(rf"^{name} = \[(.*?)\];", icons, re.S | re.M)[1])


def drawn():
    """The padlock, the bell and the loudspeaker are side by side in the notes."""
    rows = re.search(r"^Lock +Quiet +Mute\n\n(.*?)\n```", ours, re.S | re.M)[1].split("\n")
    out = []
    for a, b in ((0, 11), (14, 27), (30, 45)):
        some = [r.ljust(45)[a:b] for r in rows]
        while not some[-1].strip():
            some.pop()
        out.append(some)
    return out


play = ["#..........", "##.........", "###...##.##", "####..##.##", "#####.##.##", "####..##.##", "###...##.##", "##.........", "#.........."]
lock, quiet, mute = drawn()
look = dict(power=scad("power"), saver=scad("sleep"), lock=lock, quiet=quiet, mute=mute, play=play)
for name, rows in json.load(open("apple-icons.json")).items():
    look[name] = rows
pictures = {f[2:-4]: "data:image/png;base64," + base64.b64encode(open("screens/" + f, "rb").read()).decode() for f in sorted(os.listdir("screens"))}


def part(job):
    """One of console.scad's, made again only if that's changed. Whole numbers, 200 to the mm."""
    name, cut = job
    path = f"parts/{name}{'-cut' if cut else ''}.stl"
    if not os.path.exists(path) or os.path.getmtime(path) < os.path.getmtime("../console.scad"):
        subprocess.run(["openscad", "-D", f'show="{name}"', "-D", f"cut={'true' if cut else 'false'}", "-o", path, "../console.scad"], check=True, capture_output=True, timeout=120)
    numbers = [round(float(n) * 200) for row in re.findall(r"vertex (\S+) (\S+) (\S+)", open(path).read()) for n in row]
    return base64.b64encode(struct.pack(f"<{len(numbers)}h", *numbers)).decode()


os.makedirs("parts", exist_ok=True)
names = sorted(set(re.findall(r'if \(name == "(\w+)"\)', open("../console.scad").read())))
with ThreadPoolExecutor(6) as pool:
    packed = list(pool.map(part, [(n, c) for n in names for c in (False, True)]))
parts = {n: packed[2 * k:2 * k + 2] for k, n in enumerate(names)}
page = open("template.html").read()
page = page.replace("/*PICTURES*/{}", json.dumps(pictures)).replace("/*ICONS*/{}", json.dumps(look)).replace("/*PARTS*/{}", json.dumps(parts))
open("index.html", "w").write(page)
print(len(page))
