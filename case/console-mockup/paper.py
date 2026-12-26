#!/usr/bin/env python3
"""Makes actual-size.pdf from index.html: the front, the keyboard, the side and the back at their real size on letter paper.  python3 case/console-mockup/paper.py

The front is seen straight on, and the keyboard from right above. The screen leans back 5 degrees, which would make its
picture a little shorter in that view, so it's put in afterward at its own size."""
import base64
import io
import os
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
WORK = sys.argv[1] if len(sys.argv) > 1 else tempfile.mkdtemp()
DOT = 12                                                    # pixels to a millimeter: 305 to the inch
EDGE = 2                                                    # millimeters around it
W, H, BACK, OUT = 134.2, 129.3, 82.4, 50                   # the console: wide, tall, and how far it goes back and comes out from the foot of the Mac's front
PICTURE = os.path.join(HERE, "screens", "2 Notice Board.png")
SHAPE = (88.3, 59.0)                                        # and how big that is
VIEWS = dict(front=(W + 2 * EDGE, H + 2 * EDGE), keys=(W + 2 * EDGE, OUT), side=(BACK + OUT + 2 * EDGE, H + 2 * EDGE), back=(W + 2 * EDGE, H + 2 * EDGE))
EXTRA = """
{ watcher.disconnect(); controls.dispose()
  const view = "%(name)s", W = %(w)s, H = %(h)s, c = parts.console, {a, front, mid} = c.userData
  for (const p of Object.values(parts)) { p.visible = p == c; p.position.set(0, 0, 0) }
  Object.values(rulers).forEach(r => r.visible = false); card.visible = desk.visible = false
  scene.background = new THREE.Color("#fff")
  if (view == "front") { SCREEN.map = null; SCREEN.color.set("#050505"); SCREEN.needsUpdate = true }
  stage.style.cssText = `position:fixed;inset:0;z-index:9;width:%(across)spx;height:%(down)spx;background:#fff`; say.remove()
  camera = new THREE.OrthographicCamera(-W / 2, W / 2, H / 2, -H / 2, 1, 3000)
  if (view == "front") camera.position.set(0, H / 2 - %(edge)s, 1500)
  if (view == "side") { camera.position.set(-1500, H / 2 - %(edge)s, (%(out)s - %(back)s) / 2); camera.rotation.y = -Math.PI / 2; sun.position.set(-620, 500, 380) }
  if (view == "back") { camera.position.set(0, H / 2 - %(edge)s, -1500); camera.rotation.y = Math.PI; sun.position.set(320, 620, -480) }
  if (view == "keys") { const n = new THREE.Vector3(0, Math.cos(a), Math.sin(a)); camera.rotation.x = a - Math.PI / 2; camera.position.set(0, front + %(out)s / 2 * Math.sin(a), %(out)s - %(out)s / 2 * Math.cos(a)).addScaledVector(n, 1000) }
  camera.updateMatrixWorld(); renderer.setPixelRatio(1); renderer.setSize(%(across)s, %(down)s); draw()
  console.log("MIDDLE " + (1 - c.userData.middle.clone().project(camera).y) / 2 * H) }
"""


def chrome(*args):
    return subprocess.run(["google-chrome", "--headless=new", "--use-angle=swiftshader", "--enable-unsafe-swiftshader", "--hide-scrollbars",
                           "--user-data-dir=" + tempfile.mkdtemp(dir=WORK), *args], capture_output=True, text=True, timeout=55)


def view(name):
    across, down = (round(v * DOT) for v in VIEWS[name])
    w, h = across / DOT, down / DOT
    page = open(os.path.join(HERE, "index.html")).read()
    end = "watcher.observe(stage)\n"
    assert page.count(end) == 1
    page = page.replace(end, end + EXTRA % dict(name=name, w=w, h=h, across=across, down=down, edge=EDGE, out=OUT, back=BACK))
    stem = os.path.join(WORK, name)
    open(stem + ".html", "w").write(page)
    said = chrome(f"--window-size={across},{down + 300}", "--virtual-time-budget=9000", "--enable-logging=stderr", f"--screenshot={stem}.png", f"file://{stem}.html#console").stderr
    middle = [float(line.split("MIDDLE ")[1].split('"')[0]) for line in said.splitlines() if "MIDDLE " in line]
    Image.open(stem + ".png").convert("RGB").crop((0, 0, across, down)).save(stem + ".png")       # the window has to be taller: Chrome keeps some of it
    return w, h, middle[0]


def ruler(x, y, words):
    return (f'<div class="ruler" style="left:{x}mm;top:{y}mm">' + "".join(f'<i style="left:{25.4 * n}mm"></i>' for n in range(5))
            + f'</div><p style="left:{x + 106}mm;top:{y - 2}mm">{words}</p>')


def main():
    big = Image.open(PICTURE).convert("1").resize((512 * 6, 342 * 6), Image.NEAREST)      # big enough that no printer smooths the dots
    out = io.BytesIO(); big.save(out, "PNG")
    picture = "data:image/png;base64," + base64.b64encode(out.getvalue()).decode()
    with ThreadPoolExecutor(4) as pool:
        (w, h, middle), (kw, kh, _), (sw, sh, _), (bw, bh, _) = pool.map(view, VIEWS)
    left, top, (pw, ph), check = (215.9 - w) / 2, 13, SHAPE, "4 inches. If it isn\u2019t, print at 100%, not \u201cFit\u201d."
    at = lambda x, y, w, h: f'style="left:{x}mm;top:{y}mm;width:{w}mm;height:{h}mm"'
    image = lambda name: f'<img src="file://{WORK}/{name}.png" '
    side = (215.9 - sw) / 2
    html = os.path.join(WORK, "paper.html")
    open(html, "w").write("""<!DOCTYPE html><meta charset="utf-8"><title>The console, actual size</title><style>
@page{size:8.5in 11in;margin:0}*{margin:0;-webkit-print-color-adjust:exact}
section{position:relative;width:8.5in;height:11in;overflow:hidden;font:3.2mm/1.3 "Helvetica Neue",Arial,sans-serif}
section>*{position:absolute}h1{font-size:4.8mm;line-height:1.2}
.ruler{width:101.6mm;border-top:.3mm solid}.ruler i{position:absolute;top:-2mm;height:4mm;border-left:.3mm solid;margin-left:-.15mm}</style>""" + f"""<section>
<h1 style="left:{left + EDGE}mm;top:6.5mm">The front, actual size</h1>
{image("front")}{at(left, top, w, h)}>
<img src="{picture}" {at((215.9 - pw) / 2, top + middle - ph / 2, pw, ph)}>
<p style="left:{left + EDGE}mm;top:{top + h + .2}mm">Its keyboard, from above</p>
{image("keys")}{at(left, top + h + 5, kw, kh)}>
{ruler(left + EDGE, top + h + kh + 9, check)}</section><section>
{image("side")}{at(side, 13, sw, sh)}>
<h1 style="left:{side + EDGE}mm;top:6.5mm">The side, actual size</h1>
{ruler(side + EDGE, 19 + sh, check)}</section><section>
{image("back")}{at(left, 13, bw, bh)}>
<h1 style="left:{left + EDGE}mm;top:6.5mm">The back, actual size</h1>
{ruler(left + EDGE, 19 + bh, check)}</section>""")
    pdf = os.path.join(HERE, "actual-size.pdf")
    chrome("--no-pdf-header-footer", "--allow-file-access-from-files", f"--print-to-pdf={pdf}", "file://" + html)
    print(pdf, os.path.getsize(pdf))


main()
