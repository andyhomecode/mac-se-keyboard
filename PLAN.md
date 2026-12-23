# Plan and notes

Last updated 2026-12-23. Nothing is built yet.

## What it does

It's a plain Bluetooth LE keyboard that sends F13 to F24, one per key. It knows nothing about scenes: the Mac SE
server decides what each key means. Almost nothing else uses those codes, so they won't clash with typing.

| Key | Sends | On the Mac SE |
|---|---|---|
| Moon | F13 | Moon |
| Radar | F14 | Weather radar |
| Airport | F15 | Plane on approach |
| Clip Art | F16 | Latest message |
| Toasters | F17 | Flying toasters |
| Next | F18 | Next scene |
| Sleep (wide) | F19 | Blank the screen |

This table is the whole agreement between the two projects. The same table is in `mac-se-monitor`'s `PLAN.md`
("The keyboard"), so change both together. Reading the keys and acting on them is that project's job.

It connects to the thinkcentre (the server) if that's in range, otherwise to the ESP32 inside the Mac.

## Parts

- **Brain:** the spare ESP32-S3 N16R8, a clone dev board. It only does Bluetooth LE, not the older kind.
- **Switches:** MX-style, 7 of them. Exact model not chosen.
- **Wiring:** each switch goes from its own pin to ground, using the chip's internal pull-ups. GPIO 4, 5, 6, 7, 15, 16, 17
  and 18 are free: 7 keys and one spare. No circuit board or diodes.
  Avoid GPIO35-37 (used by the PSRAM), 0, 3, 45 and 46 (boot settings), 19 and 20 (USB), 43 and 44 (serial).
- **Printer:** Prusa Mini+, one color, 180 mm bed.

## Case and keycaps

- Our own design in OpenSCAD. Inspiration: [ASK60](https://geekhack.org/index.php?topic=103683.0).
- **Two colors on a one-color printer:** print the caps face down with flat tops. The icons go in the first layer in black, then
  pause, change filament, and the beige prints around and over them. All the caps on one plate, so it's
  one or two changes in total.
- **Icons:** redrawn at 16 x 16, 0.8 mm per pixel, so 12.8 mm across. Start from the original Susan Kare
  Macintosh icons wherever one exists. `mac-se-monitor/server/getfonts.py` unpacks them. They're Apple's, so
  the unpacked files stay out of git.

## Steps

- [ ] **1. One keycap.** Tests the fit on the switch, the icon size and the filament change.
- [ ] **2. Breadboard.** The ESP32 and two switches pair with a computer and send F13 and F14.
      *Done when:* it reconnects by itself after being unplugged.
- [ ] **3. Range test.** Run it from where the Mac will sit, paired with the thinkcentre. (Any Bluetooth keyboard gives a rough
      answer sooner.) *Done when:* we know which end it connects to.
- [ ] **4. Case,** sized around the real board, switches and cord.
- [ ] **5. All the caps, wiring and assembly.**

## Open questions

- Cord or battery? It shapes the case, so decide before step 4. Leaning towards a coiled USB cord, for power only: it
  suits the era, with no charging and no waiting for it to wake up.
- Does the clone board have an antenna on the board or only a connector? It matters for range and for the case.
- Which Bluetooth keyboard library, and does it support F13 to F24?
- Which switches?

## Decisions

- **Its own project** (2026-12-23), moved out of `mac-se-monitor`.
- **For the Mac SE only** (2026-12-23). An earlier idea was a wired Wi-Fi remote that also controlled a second display.
- **Plain keyboard, F13 to F24** (2026-12-23), so a key's job can change without touching the keyboard.
