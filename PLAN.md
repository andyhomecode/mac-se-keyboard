# Plan and notes

Last updated 2026-12-23. Nothing is built yet. The test keycaps are ready to print, and the firmware compiles but hasn't
run on a board.

## What it does

It's a small battery-powered Bluetooth LE keypad with 14 keys and a knob, in the style of the Mac SE. Each key sends its own code, mostly F13 to F24.
It knows nothing about scenes: the Mac SE server decides what each key means. Almost nothing else uses those codes, so
they won't clash with typing.

| Key | Sends | On the Mac SE |
|---|---|---|
| Moon | F13 | Moon |
| Radar | F14 | Weather radar |
| Airport | F15 | Plane on approach |
| Clip Art | F16 | Latest message |
| Toasters | F17 | Flying toasters |
| Next | F18 | Next scene |
| Sleep | F19 | Blank the screen |
| Left | F20 | Move left within a display |
| Magnifier | F21 | Zoom or select within a display |
| Right | F22 | Move right within a display |
| Happy Mac | F23 | Not assigned |
| Bomb | F24 | Not assigned |
| Trash | Execute (HID 0x74, `KEY_OPEN` on Linux) | Not assigned |
| Watch | Select (HID 0x77, `KEY_FRONT` on Linux) | Not assigned |
| Knob, turned | F20 and F22 | Same as Left and Right |
| Knob, pressed | F21 | Same as Magnifier |

This table is the whole agreement between the two projects. The same table is in `mac-se-monitor`'s `PLAN.md` ("The
keyboard"), so change both together. Reading the keys and acting on them is that project's job.

The knob and the top row are set separately in the firmware, so either can change. All of F13 to F24 are used, so a new
function needs a code outside that range, as Trash and Watch do.

Hold the knob down for the settings: Left picks Bluetooth host 1, Right picks host 2, Magnifier switches between USB
and Bluetooth, Sleep forgets the current host, and Bomb restarts the board to load firmware.

Only the chosen host gets the keys. It doesn't switch by itself between the thinkcentre and the ESP32 inside the Mac.

## Parts

- **Board:** nice!nano v2 or compatible: nRF52840, USB-C, LiPo charging.
- **Switches:** 14 MX tactile, plus spares. Exact model not chosen.
- **Knob:** EC11 rotary encoder with a push switch and 20 clicks per turn. The knob itself is printed.
- **Battery:** protected 3.7 V LiPo, about 500 to 1000 mAh, with a slide switch. Check its polarity before connecting it.
- **Other:** rubber feet, screws, thin wire, platinum gray and black PLA.
- **Printer:** Prusa Mini+, one color, 180 mm bed.

### Wiring

Each switch goes from its own pin to ground. No circuit board or diodes. The numbers are Pro Micro pins, with the
chip's name in brackets, which is what the nice!nano prints (017 means P0.17).

| | | | |
|---|---|---|---|
| Left 2 (017) | Magnifier 3 (020) | Right 4 (022) | Knob |
| Moon 5 (024) | Radar 6 (100) | Airport 7 (011) | |
| Clip Art 8 (104) | Toasters 9 (106) | Next 21 (031) | Trash 0 (008) |
| Happy Mac 20 (029) | Bomb 19 (002) | Sleep 18 (115) | Watch, in the middle of the board (101) |

Knob: press 15 (113), A 14 (111), B 1 (006), common to ground. Avoid 10 and 16, which are also the chip's NFC pins.
Free: 102 and 107, in the middle of the board.

## Keycaps

- `case/keycap.scad` is one cap, and `case/icons.scad` holds the 16 x 16 icons. `case/build.py` exports both parts to `case/out/`.
- **Two colors on a one-color printer:** caps print face down. The black icon is only the first layer (0.2 mm), then the
  filament changes to gray, which prints around and over it. In PrusaSlicer, load `NAME-icon.stl` and `NAME-cap.stl`
  together as one object with several parts, give them different extruders, and use `M600` as the tool change so it pauses.
  The first layer must be 0.2 mm.
- **Icon size:** `build.py --test` makes the Happy Mac at 16 x 16 (0.8 mm pixels) and at the original 32 x 32 (0.4 mm).
- **Icons:** our own drawings, based on the original Susan Kare Macintosh ones where one exists. Apple's originals are in `macicons/`,
  which stays out of git, and so does anything made from them.

## Steps

- [ ] **1. Test keycaps.** Print the two from `build.py --test`. *Done when:* one fits a real switch (adjust `stem_gap`) and
      we've picked an icon size.
- [ ] **2. Breadboard.** The board and two switches pair with a computer, then the knob, then all the keys. Check with `evtest`.
      *Done when:* it reconnects by itself after being switched off and on.
- [ ] **3. Range and battery test.** Use it from where it will sit, and measure the battery drain.
- [ ] **4. Case.** Design it around the real parts: a sloped wedge with rubber feet, the battery in the
      tall back, a USB-C opening and power switch, and nothing metal near the antenna.
- [ ] **5. All the caps, wiring and assembly.**

## Firmware

ZMK v0.3, in `firmware/`. To build it, set up [ZMK's tools](https://zmk.dev/docs/development/local-toolchain/setup), then from that workspace:

```
west build -s zmk/app -b nice_nano_v2 -- -DSHIELD=mac_se_keypad \
  -DZMK_CONFIG=<this repo>/firmware/config -DZMK_EXTRA_MODULES=<this repo>/firmware
```

Double-tap reset (or hold the knob and press Bomb), then copy `build/zephyr/zmk.uf2` to the drive that appears.

## Open questions

- 16 x 16 or 32 x 32 icons?
- Which switches?
- Deep sleep saves battery but loses the first key press. It's off until we've measured the drain.

## Decisions

- **Its own project** (2026-12-23), moved out of `mac-se-monitor`.
- **For the Mac SE only** (2026-12-23). An earlier idea was a wired Wi-Fi remote that also controlled a second display.
- **Plain keyboard, F13 to F24** (2026-12-23), so a key's job can change without touching the keyboard.
- **Battery, not a cord** (2026-12-23). So the board is an nRF52840, which uses far less power than the spare ESP32-S3, and
  the firmware is ZMK.
- **Equal-size keys, Mac SE style, for a desk** (2026-12-23). Sleep is no longer a wide key.
- **Top row for moving within a display, plus a knob on the right that does the same** (2026-12-23).
- **Layout A: 14 keys, two of them under the knob** (2026-12-23), about 94 x 110 mm. Mock-ups of it and the two we passed over
  are in `case/layouts.scad`, pictured in `case/layouts.png`.
