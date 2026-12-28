# Plan and notes

Last updated 2026-12-24. Nothing is built yet. The test keycaps are ready to print, the outside of the case is
designed and approved, and the firmware is written but hasn't run on a board. It compiled before the knob and Power changes, not yet since. Next steps are in [todo.txt](todo.txt).

There's a second device now, too, with a screen, a cord and Wi-Fi, and the same wheels and buttons: [CONSOLE.md](CONSOLE.md).

## What it does

It's a small battery-powered Bluetooth LE keypad with 14 keys and a knob, in the style of the Mac SE. Every key and knob action sends its own code, mostly F13 to F24.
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
| Power | Select (HID 0x77, `KEY_FRONT` on Linux) | Power on/off, details to be decided |
| Knob, turned left | Stop (HID 0x78, `KEY_STOP` on Linux) | Not assigned |
| Knob, turned right | Again (HID 0x79, `KEY_AGAIN` on Linux) | Not assigned |
| Knob, pressed | Menu (HID 0x76, `KEY_PROPS` on Linux) | Not assigned |

This table is the whole agreement with the display project, `mac-se-monitor`, which is separate. Reading the keys and acting on
them is that project's job.

No two controls share a code, and the knob sends one key press per click. All of F13 to F24 are used, so a new
function needs a code outside that range, as Trash, Power and the knob do.

Hold Power for half a second for the settings, and keep holding it: Left picks Bluetooth host 1, Right picks host 2, Magnifier switches between USB
and Bluetooth, Sleep forgets the current host, and Bomb restarts the board to load firmware.
A shorter press sends Power's code when you let go. A long one sends nothing by itself.

Only the chosen host gets the keys. It doesn't switch by itself between the thinkcentre and the ESP32 inside the Mac.

## New controls wanted (2026-12-25)

What Andy wants now, instead of the 14 keys and one knob above. The layout is open: try several. Nothing here has been changed to match yet, so the
table above, the wiring, the firmware, the case and the keycaps are all still the old design.

**[FROM_MONITOR_PROJECT.MD](FROM_MONITOR_PROJECT.MD) has the details** (updated 2026-12-26): what each control does on the display now, exactly when each code is
sent, suggested codes and settings, and how to test it. Where it differs from the rest of this file, it's the newer one.

**Two jog wheels that also press,** Apps on the left and Inside on the right:

| Wheel | Turned | Pressed | Held for half a second |
|---|---|---|---|
| Apps | Goes through all the apps, one at a time | Opens the one that's picked | What's pinned, or in the list of apps, the picked one's options |
| Inside | Goes through what's in the app | Opens or closes the details | Back one level, or in some apps a box of choices |

A hold is sent while the wheel's still down, and then nothing when it's let go, so a press can only be sent on release.

**Six buttons:**

| Button | What it's for |
|---|---|
| Power | Screen on or off |
| Lock | Stay on the current app for an hour |
| Play/Pause | Pauses the Sonos, or lets it go on (it was Info) |
| Quiet | Only emergencies, then no alerts at all, then all of them again |
| Mute | Sound on or off |
| Screen Saver | Flying toasters, or others |

That's 14 codes: turned left, turned right, pressed and held for each wheel, and one for each button. As before, every control sends its own, with one key press per
click of a wheel. The display's web page has these controls already, to try out how they feel.

To work out: the layouts, a second encoder (the pins are there, since eight keys go), codes for the second wheel, which icon goes on each button, and where the
settings go, since holding Power and pressing Left, Right, Magnifier, Sleep or Bomb uses keys that may not be there.

## Parts

- **Board:** nice!nano v2 (nRF52840, USB-C, LiPo charging). Ordered 2026-12-24.
- **Switches:** 14 Outemu Silent Gray (tactile, 3-pin), plus spares. Wires are soldered straight to the pins, no sockets.
  If they have a dustproof wall around the stem, check that the cap's post fits inside it (`stem_d`).
- **Knob:** EC11 rotary encoder with a push switch and 20 clicks per turn. The knob itself is printed.
- **Battery:** 750 mAh LiPo and a battery connector for the board, ordered 2026-12-24. Still needs a slide switch. Check the
  polarity before connecting it.
- **Other:** rubber feet, screws, thin wire.
- **PLA:** black for the icons, and one of these for the rest. Print a sample and compare it with the Mac in daylight first.
  - Overture Matte PLA, Beige (listed as #E7EFD7), 1.75 mm: seems to match this Mac's yellowed case.
  - Polar Filament [Retro Platinum](https://polarfilament.com/products/retro-platinum-pla-1kg-1): made to match Apple's original, unyellowed Platinum.
- **Printer:** Prusa Mini+, one color, 180 mm bed.

### Wiring

Each switch goes from its own pin to ground. No circuit board or diodes. The numbers are Pro Micro pins, with the
chip's name in brackets, which is what the nice!nano prints (017 means P0.17).

| | | | |
|---|---|---|---|
| Left 2 (017) | Magnifier 3 (020) | Right 4 (022) | Knob |
| Moon 5 (024) | Radar 6 (100) | Airport 7 (011) | |
| Clip Art 8 (104) | Toasters 9 (106) | Next 21 (031) | Trash 0 (008) |
| Happy Mac 20 (029) | Bomb 19 (002) | Sleep 18 (115) | Power, in the middle of the board (101) |

Knob: press 15 (113), A 14 (111), B 1 (006), common to ground. Avoid 10 and 16, which are also the chip's NFC pins.
Free: 102 and 107, in the middle of the board.

## Case

`case/case.scad` has the outside shape, pictured in `case/case.png`. The inside waits for the real parts. About 107 x 101 mm, and
34 mm tall at the back.

The shape follows the [ASK60](https://www.thingiverse.com/thing:4013453) by 4sStylZ (public domain), a cut-down Apple
Standard Keyboard. The same author made a [matching number pad](https://www.thingiverse.com/thing:4052241), the ASK10. What makes it look right:

- A slab of even thickness (20 mm) that curves upward from front to back, not a flat wedge.
- The key rows follow the curve, about 3 degrees more tilt per row, so every key stands the same height above the case. The ASK60's
  don't: its plate is flat. So our switch plate is four flat strips with a slight bend between them, printed to shape.
- A smaller ribbed foot, set back so the slab seems to float at the back. Its hollow is where the board and battery should go.
- One well for all the keys, with a wide frame on three sides and a thin lip in front.
- Soft 3 mm edges. No badge.

The knob is centered beside the top two rows, midway between the keys and the edge of the case.

The tightest gap between the keys and the frame is about 0.6 mm, so print a small test piece before the whole case. To check
that nothing collides, run `openscad -o /tmp/x.stl -D 'show="collisions"' case/case.scad`: it should say the object is empty.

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

Parts are ordered and due in early January 2027.

- [ ] **1. Test keycaps.** Print the two from `build.py --test`. *Done when:* one fits a real switch (adjust `stem_gap`) and
      we've picked an icon size.
- [ ] **2. Breadboard.** The board and two switches pair with a computer, then the knob, then all the keys. Check with `evtest`.
      *Done when:* it reconnects by itself after being switched off and on.
- [ ] **3. Range and battery test.** Use it from where it will sit, and measure the battery drain.
- [ ] **4. Case.** Design the inside around the real parts: switch plate, board and battery in the foot, rubber
      feet, a USB-C opening and power switch, and nothing metal near the antenna.
- [ ] **5. All the caps, wiring and assembly.**

## Firmware

ZMK v0.3, in `firmware/`. To build it, set up [ZMK's tools](https://zmk.dev/docs/development/local-toolchain/setup), then from that workspace:

```
west build -s zmk/app -b nice_nano_v2 -- -DSHIELD=mac_se_keypad \
  -DZMK_CONFIG=<this repo>/firmware/config -DZMK_EXTRA_MODULES=<this repo>/firmware
```

Double-tap reset (or hold Power and press Bomb), then copy `build/zephyr/zmk.uf2` to the drive that appears.

## Wi-Fi instead of Bluetooth?

Andy asked on 2026-12-26 what that would do to the battery. Nothing's decided, so the plan is still Bluetooth. These are estimates for the 750 mAh battery, not measurements:

| | Battery life | First press |
|---|---|---|
| Wi-Fi, always fully on | 6 to 8 hours | Instant |
| Wi-Fi, connected but dozing | 1 to 2 weeks | Nearly instant |
| Wi-Fi, deep sleep after 30 seconds, picked up 20 times a day | 2 to 4 months | 0.3 to 1 second late, sometimes 2 or 3 |
| Bluetooth, as planned | Several months | Nearly instant |

- **For it:** presses go straight to the server, as the console's will (`POST /key/<name>`), with no pairing, from anywhere the Wi-Fi reaches.
- **Against it:** the first press or turn after a nap lags. It also needs a different board and new firmware, since the nice!nano has no Wi-Fi and our ZMK setup is Bluetooth.
- **If we do it:** an ESP32-S3 board with a battery charger and low sleep current, which the spare ones probably aren't. Remember the router's channel and use a fixed address, to reconnect fast.
  Let the chip's small second processor count wheel clicks while the rest wakes. Pick encoders that rest with their contacts open, or they drain the battery. Being awake uses most of the power, so keep the wait before a nap short.
- **Suggested:** stay with Bluetooth here, and let the [console](CONSOLE.md), which has a cord, be the Wi-Fi one. Switch only if Bluetooth doesn't reach.
- **To find out now:** pair any Bluetooth keyboard with the thinkcentre and type from the couch. If it's only a bit short, try a USB Bluetooth adapter on an extension cord.

## Open questions

- 16 x 16 or 32 x 32 icons?
- How does the case split for printing? The curved underside probably needs supports or a separate foot.
- Deep sleep saves battery but loses the first key press. It's off until we've measured the drain.

## Decisions

- **Its own project** (2026-12-23), moved out of `mac-se-monitor`.
- **For the Mac SE only** (2026-12-23). An earlier idea was a wired Wi-Fi remote that also controlled a second display.
- **Plain keyboard, F13 to F24** (2026-12-23), so a key's job can change without touching the keyboard.
- **Battery, not a cord** (2026-12-23). So the board is an nRF52840, which uses far less power than the spare ESP32-S3, and
  the firmware is ZMK.
- **Equal-size keys, Mac SE style, for a desk** (2026-12-23). Sleep is no longer a wide key.
- **Top row for moving within a display, plus a knob on the right** (2026-12-23). The knob first repeated the top row's codes.
- **Every control sends its own code** (2026-12-23), at the display project's request, so the knob got three new ones.
- **The bottom right key is Power, and holding it opens the settings** (2026-12-23). It was Watch, and the settings were on the knob.
- **Layout A: 14 keys, two of them under the knob** (2026-12-23).
- **Case shaped like the Apple Standard Keyboard, after the ASK60** (2026-12-23), replacing a flat wedge that didn't look like one.
  The key rows follow its curve, the knob is centered beside the top two rows, and there's no badge.
