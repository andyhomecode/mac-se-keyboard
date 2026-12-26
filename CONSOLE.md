# The console: a little Mac SE

2026-12-26. A plan. Andy has ordered the screen and the board. Nothing is built or tried. It's as well as the Bluetooth keypad in [PLAN.md](PLAN.md), not instead of it.

A little Macintosh SE, 5.3 inches wide, with a tiny keyboard pushed up against it, all one piece, on one USB-C cord. It shows
the same picture as the Mac SE, sent over Wi-Fi, and sends its two wheels and six buttons back the same way. What the controls do and when each is sent is in
[FROM_MONITOR_PROJECT.MD](FROM_MONITOR_PROJECT.MD).

## In short

- **Screen:** Waveshare [5-DSI-TOUCH-A](https://www.waveshare.com/5-dsi-touch-a.htm), 720 x 1280, $36.99. Andy chose a 5.3-inch case on 2026-12-26, which is the smallest that this screen fits.
- **Computer:** Waveshare [ESP32-P4-NANO](https://www.waveshare.com/esp32-p4-nano.htm), from $19.99, with Wi-Fi. It drives the screen and reads the controls. No
  nice!nano: that one is for Bluetooth and batteries, and this has a cord and Wi-Fi.
- **Server:** the display service already offers all that a first version needs, so nothing has to change there.
- **Buy the screen and board first** and prove they work together. The case depends on them.

## Why this screen

The picture is 512 x 342 dots, all black or white, with a lot of dithering. It has to be enlarged by a whole number, or the
patterns turn to mush. So the real question isn't only the shape but **1024 x 684: every dot doubled.** No panel in the right shape (3:2) and size
turned up, so the plan is a wider one whose edges are hidden behind the bezel. A Mac's tube has a black border as well.

| Screen | Dots | Width | Picture | |
|---|---|---|---|---|
| [7inch DSI LCD (E)](https://www.waveshare.com/7inch-dsi-lcd-e.htm), $66.99 | 1280 x 800 | 170.2 mm (6.7") | 121 x 81 mm (4.8 x 3.2") | Too wide. Wide by nature, so nothing needs rotating. Needs chip revision 3 or later |
| **5-DSI-TOUCH-A** | 720 x 1280 | 129 mm (5.1") | 88 x 59 mm (3.5 x 2.3") | **This one.** Works with any chip revision. Has to be rotated |
| [ESP32-P4 with 7" screen, in one](https://www.waveshare.com/esp32-p4-wifi6-touch-lcd-7-8-10.1.htm) | 720 x 1280 | 192.6 mm (7.6") | 124 x 83 mm | Simplest, but the case would be nearly 8" |
| [M5Stack Tab5](https://docs.m5stack.com/en/core/Tab5) | 1280 x 720 | 128 mm | About as the 5" | Its button has to be pressed to turn it on, so not by itself after a power cut |
| 7" 1024 x 600, on most ESP32 boards | 1024 x 600 | about 165 mm | | 84 lines short |
| 8" 1024 x 768 | 1024 x 768 | 174 mm | 162 mm wide | Fits the dots exactly, but fills the whole face, and needs HDMI or LVDS |

The picture is half the width of a real SE's (at 72 dots to the inch).

**It's tall by nature,** 720 across and 1280 down, so the picture has to be turned a quarter turn when its dots are doubled. That's one loop, done once for each picture, with nothing else to
draw. Waveshare's [software for the board](https://github.com/waveshareteam/Waveshare-ESP32-components/blob/master/bsp/esp32_p4_nano/README.md) supports this screen with either revision of the
chip, but the panel comes in more than one version, which has to be picked in its settings.

## What talks to what

```
  thinkcentre                          console
  display service  -- /stream.bin ->   ESP32-P4  -- DSI -->  screen
     port 8343     -- /status.json ->     |      -- 5 V -->
                   <-- /key/<name> --     |
                                       2 wheels, 6 buttons, a pin each
```

- **Down:** `GET /stream.bin` is the picture, 512 x 342 with one bit a dot, as only what's changed. The Mac's own ESP32 and the server's web page use the same one, so if it works in a browser, the server's
  side is right. It's one message after another: a letter, a length in two bytes (high one first), and that many bytes packed with zlib, which always unpack to 21,888.
  - `K` is a whole picture: top row first, leftmost dot in the high bit, 1 for white. The first message is one, and then about one every 30 seconds.
  - `C` is the dots to flip: XOR it with the picture you have. Do every one, in order, but only the latest has to be shown.
  - A length of 0 means nothing's changed. It comes after 5 seconds without anything else, only to say the server's still there.
  - **After 15 seconds with nothing, the connection is lost:** close it and connect again. The same goes for an unknown letter or a wrong size.
  - It's little for Wi-Fi: in one minute (2026-12-26) about 0.07 Mbit/s, 0.22 in the busiest second, most messages under 500 bytes, up to 30 a second. A message can't be more than about 22 KB, so leave room for that.
- `GET /screen.bin` is one whole picture without compression, 21,888 bytes. It's the easiest to begin with. `GET /stream` is PNGs, which this doesn't need.
- **Up:** `POST /key/<name>`, with the names from the other file. No body. It answers 202. Send them **one at a time, in order,** from a queue of their own, so a slow one never
  holds up the picture. The server closes the connection after each one.
- **State:** `GET /status.json` once a second. When `off` is true, turn the backlight off. A black picture on a lit LCD still glows.
- **When it's off,** let go of the stream as well. The server stops drawing when nobody's watching, and a key press wakes it.

**It shows what the Mac shows, and controls it** (Andy, 2026-12-26). There's one show, and everyone sees the same picture, so when the Mac's on, the console's wheels and buttons work it
too. That needs no work. It has to run just as well with the Mac off. For now Power only blanks the picture on both. Switching the Mac itself
on and off from here comes later, with the smart outlet.

**Later, maybe a second display service,** for a console in another room or much farther away, with a show of its own. So keep the server's address a setting, not part of the
program, and don't assume there's only one. Farther away also means not on the home network, and the server has no password today: that needs solving first.

### On the ESP32

ESP-IDF, with Waveshare's `esp32_p4_nano` package for the screen. No LVGL: it's one picture, not an interface.

1. A task holds the stream, unpacks each message, flips what's changed, turns the picture and doubles the dots into a frame that isn't showing. Then it swaps them, so there's no tearing.
2. If pictures come faster than they can be drawn, it still does every message's flips, but only draws the latest.
3. A task reads the controls. The chip's pulse counters do the wheels, so no click is lost while it draws. Presses and holds follow the rules in the other file.
4. If it loses the server (15 seconds with nothing from the stream) it keeps trying, and shows what's wrong on the screen, as Andy wants for the Mac's own ESP32:
   the Happy Mac while the server's starting, a hotspot with a QR code if there's no Wi-Fi, and the error itself for anything else.
5. Updates over Wi-Fi, so it needn't be unplugged from its supply. The board's own USB port can be reached from the back as well.

White can be tinted a little toward blue, like the Mac's tube. Choose it by eye beside the real one.

### Controls

Two wheels at three pins each and six buttons: 12 pins. The board has 28 free. Every one goes to its own pin and to ground, with no matrix.

**The same switches, keycaps and wheels as the keypad,** so there's one set of drawings. Both together need 12 switches and four encoders. Already ordered: 14 switches with spares, and
one encoder. **So: three more encoders, the same model.**

## The case

**It's a Mac SE with a keyboard stuffed right up to it** (Andy, 2026-12-26), instead of the '70s terminal it began as.
It's a real one at 55%, then made shorter and shallower, with a plain front: he had the grooves, the floppy slot, the apple and the name taken off, and the frame made the same width on all four sides of the picture, so it came out nearly a cube.

| | Ours | A real SE at 55% | A real SE |
|---|---|---|---|
| Wide | 134.2 mm (5.3") | 134 mm | 246 mm |
| Tall | 129.3 mm (5.1") | 188 mm | 345 mm |
| Deep, the Mac | 82.4 mm (3.2") | 151 mm | 277 mm |
| Deep, with the keyboard | 132.4 mm (5.2") | | |

**The width comes from the screen:** its glass is 129 mm wide, plus 0.4 of play and two walls of 2.4. That sets the scale.

**So does the height.** There are 23 mm on each side of the picture, most of them the panel's own dark edges, so Andy wanted 23 above and below as well. That leaves 16 mm over the glass and under it, for the screws that hold it.
The picture starts 47 mm off the desk, 12 over the tops of the wheels.

**The depth comes from the computer:** it lies flat with its port at the back, and its network and USB sockets come right up behind the skirt's front, under the screen. Only a smaller board would make it shallower. There are 65 mm of height or more over it.

**The parts are in `case/console.scad`,** with stand-ins for what goes inside. `case/console-check.py` checks that each is in one piece, fits the printer and hits nothing. It's a draft from the makers' drawings: **measure the real parts before printing.**

**There's a mockup in 3D** beside a full-size SE, in `case/console-mockup/`. Run `build.py` and open `index.html`. It shows those same parts, whole, cut open or taken apart. If the outside changes, change `OURS` in `template.html` too. `stills.sh` makes `pictures/`, and `paper.py` makes `actual-size.pdf`: the front, the keyboard, the side and the back at their real size on letter paper. `fold.py` makes `fold-up.pdf`: the case as blocks to cut out, fold and tape, at its real size, on four letter pages, with the keys and wheels just drawn on. What they make has Apple's icons in it, so it stays out of git.

![The console](case/console-mockup/pictures/console-corner.png)

**What makes it an SE,** measured off Andy's model of the SE/30, a dock for an iPod nano (`macicons/mac_se30_nano_dock_-_thingiverse.stl`), and photographs. That model is within 3% of Apple's
dimensions. It's for measuring only: check its license on Thingiverse before using any of its shape as it is.

- The front leans back 5.5 degrees and overhangs the skirt, which is set back 20 mm on ours.
- **The skirt has grooves all around, and some go right through, to vent the case** (Andy). On ours the wall is 4 mm there, a groove is 1.5 wide and 2.5 deep, and they're 3.8 apart. Every other one on the sides and the back is open,
  15 mm tall: 28 openings, about 6 square cm in all. The front has none, since the keyboard's in the way, and there's a plain patch around the USB-C port.
- A sloping surround around the screen, with 2 mm of black around the picture.
- The top slopes down to a slanted corner at the back, with the handle: a hand goes in under a bar, 20 mm high.
- **Slots under the handle let the warm air out** (Andy): 9 of them, 1.9 mm wide, down the wall behind the hand and on across the floor under it, between the two screws. That's about 6 square cm, about as much as the skirt lets in. Nothing that minds a drip should sit right below them.
- A seam behind the front, where the real case comes apart. The front's outside corners are as sharp as the housing's, 1.6 mm (Andy). A real one's are rounder.

**The keyboard** is a slab like Apple's, as wide as the Mac. It comes out 50 mm and goes 19 mm in under the front, up to the foot, which is also where to fasten it and pass its wires. It's 17 mm high in front and 23 where it goes under: 2 more than it was, so hand-soldered wires fit under the front switches, at the same slope.

```
   (Apps)   [Power] [Lock] [Play/Pause]   (Inside)
            [Quiet] [Mute] [Screen Saver]
```

- **Tight spots:** 5 mm on each side of a wheel, and 4 between the back row and the Mac. Check that a finger fits there, in C5. Under the front row's pins there are 3.6 mm for wires, going by the usual drawings: measure the real switches and encoders. The encoders are turned a quarter, so their pins are at the left and right, halfway up the slope.
- **Icons:** Screen Saver is now `sleep`, the two Zs, in `case/icons.scad`. Andy asked for it instead of the toaster. Power, Lock, Play/Pause, Quiet and Mute are as they were in the other file.
- **On the wheels:** the Macintosh's application icon (the diamond with a hand writing) on Apps, and the command key's flower on Inside. Both are Kare's originals: the first off the 1984 system disk,
  32 x 32, and the other from the Chicago font, 9 x 9. They're printed on, so they turn with it, and Andy knows.
  On a 28 mm wheel a dot of the application icon is about 0.6 mm, finer than the 0.8 on the keycaps, so print one to see.
- **Five printed parts,** put together much as a real Mac is, with no screws showing from the front or the sides:

  | Part | How it's held |
  |---|---|
  | `front` | The screen drops in from behind. Two hooks at the bottom drop in behind the skirt |
  | `bracket` | Four M2.5 screws into the panel's own posts, and four M3 into the front, over and under the screen. Its window leaves the panel's cables free |
  | `housing`, with the skirt | Two M3 screws up under the handle go forward into the bracket |
  | `base`, one tray for the Mac and the keyboard | Four M3 screws from below into the housing. The board and the weights sit in it |
  | `keytop` | Four M3 screws from below, through the base. The switches clip in from above, and the wheels' encoders go in from below |

  To open it, take out the housing's four screws from below and unplug the cord and the screen: the board and the keys come away together, still wired.
- **Brass inserts, melted in:** fourteen M3, 5 mm long, in 4 mm holes 6.5 deep. Brands differ, so print a test block first. About 220 C for PLA, lightly, and flush.
- **Printing:** the largest is the base, at 134 mm, so all of them fit the Mini. The front goes face down.
- **Bezel opening:** 92.3 x 63 mm, to leave a thin black border around the picture and hide the rest of the panel.
- **Inside:** the panel is under 10 mm deep and the board is 50 x 50 mm, so it's mostly air. Put a weight in the bottom, or turning a wheel will push the whole thing around. Keep the
  board's antenna away from the panel and the weight.
- **The board's own USB-C port is the power socket** (Andy). The board lies flat with that edge against the back wall, in the middle, and the port shows through a 15 x 9 opening in the skirt, 11 mm off the desk. It sits 4 mm in, so a plug's body has to go into
  the opening: a standard one is up to about 12.4 x 6.6. Its edge stops just short of the wall, so the base still drops straight down. No extension to buy. The board's antenna is on the opposite edge, so it's low down in front, under the screen. Check the Wi-Fi with the metal-backed screen in place, in C1, before fixing the weights' positions.

## To buy

| | About |
|---|---|
| 5-DSI-TOUCH-A | $37 |
| ESP32-P4-NANO | $20 and up, by kit |
| Three EC11 encoders, the same as the first | a few dollars |
| A 5 V 3 A USB-C supply | |
| Rubber feet, screws, thin wire, a weight | |
| Maybe an 8 ohm 2 W speaker for the board's connector. The display makes no sound yet | |

The screen and the board are ordered. The screen's box has a 12 cm DSI cable, which should be the one for this board: check when it comes.

## Steps

Each uses only what's already proven.

- [ ] **C1. Board and screen.** Run Waveshare's demo. *Done when:* the screen lights from USB-C alone.
- [ ] **C2. One picture.** Fetch `/screen.bin` every second and double it. *Done when:* a dithered picture has even dots under a magnifying glass.
- [ ] **C3. Live.** The stream. *Done when:* the toasters fly smoothly for an hour, and it comes back by itself after the server or the Wi-Fi restarts.
- [ ] **C4. Controls, on a breadboard.** *Done when:* it passes the checklist in the other file, with the server's log or screen instead of `evtest`, and a wheel feels immediate.
- [ ] **C5. Cardboard.** The case in heavy paper or cardboard at full size, from `fold-up.pdf`, with the real screen in it. *Done when:* Andy likes the height, the tilt and the wheels. Compare with the SE.
- [ ] **C6. Print a corner of the bezel** and one wheel with its key row, to check the fit, before the whole thing.
- [ ] **C7. Case, errors and updates over Wi-Fi, assembly.** *Done when:* it's been on for a day without getting hot, and starts by itself after its cord is pulled.

**This could come before the keypad.** The server takes its keys today, while the Bluetooth side isn't written. And it's a quick
way to find out how the wheels and buttons should feel, before the keypad's case is designed around them.

## Not known yet

- How much power the screen takes at full brightness, and so how warm the case gets. Measure in C1.
- Whether the backlight dims far enough for a dark living room.
- The depth and the tilt: C5.
- Whether 28 mm wheels are nice for going through 80 apps. Try one on the encoder in C4.
