#!/usr/bin/env python3
"""Export keycaps as STL files in case/out/, two per cap: NAME-icon.stl (black) and NAME-cap.stl (gray).

  build.py happymac bomb    our 16 x 16 icons
  build.py --test           Happy Mac at 16 x 16 and at the original 32 x 32, side by side

The 32 x 32 one is read from macicons/, which is Apple's and not in git, so nothing made from it is either.
"""
import json
import subprocess
import sys
from pathlib import Path

CASE = Path(__file__).resolve().parent
OUT = CASE / "out"


def export(name, out, extra=()):
    OUT.mkdir(exist_ok=True)
    for part in ("icon", "cap"):
        target = OUT / f"{out}-{part}.stl"
        args = ["openscad", "-o", str(target), "-D", f'name="{name}"', "-D", f'part="{part}"', *extra]
        r = subprocess.run([*args, str(CASE / "keycap.scad")], capture_output=True, text=True)
        if r.returncode or "WARNING" in r.stderr or "ERROR" in r.stderr:
            sys.exit(r.stderr)
        print(target.relative_to(CASE.parent))


def original_happy_mac():
    """The top left icon of the sheet, where every pixel is drawn 2 x 2."""
    from PIL import Image

    sheet = Image.open(CASE.parent / "macicons/kare-iconsss.jpg").convert("L").crop((60, 56, 110, 120))
    return ["".join("#" if sheet.getpixel((x, y)) < 128 else "." for x in range(0, 50, 2)) for y in range(0, 64, 2)]


if __name__ == "__main__":
    names = sys.argv[1:]
    if not names:
        sys.exit(__doc__)
    if names == ["--test"]:
        export("happymac", "test16")
        export("happymac", "test32", ["-D", "rows=" + json.dumps(original_happy_mac())])
    else:
        for n in names:
            export(n, n)
