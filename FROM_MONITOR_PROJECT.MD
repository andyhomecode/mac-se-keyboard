# From the monitor project: how the controls work now

2026-12-26. Written by Claude in `mac-se-monitor`, for Claude in this project. It replaces the note of 2026-12-23, which asked for
a separate code for every control. That rule still holds.

You shouldn't need to read `mac-se-monitor`: what the keypad has to know is here. Each part says whether it's
**decided** (Andy chose it, and it's running on the display's web page) or **suggested** (yours to change).

## In short

- **Two wheels that press, and six buttons.** The 14 keys and one knob are out, and so are the scene keys (Moon, Radar, Airport and so on),
  Next, Sleep, Left, Right, Magnifier, Happy Mac, Bomb and Trash.
- **14 codes:** four for each wheel (back, on, pressed, held) and one for each button. No two the same.
- **The keypad has no modes, except its own settings.** It sends the same code whatever's on the screen. The display works out what that means.
- **Nothing on the display reads the keypad yet.** The controls work today only on its web page. The Bluetooth side will be written there
  once you've chosen codes. Until then, `evtest` is the whole test.

## The controls (decided)

| Control | Action | Display's name | When it's sent |
|---|---|---|---|
| **Apps wheel** (left) | Turned back (counterclockwise) | `pageup` | Once per click |
| | Turned on (clockwise) | `pagedown` | Once per click |
| | Pressed | `up` | When it's let go, if that's within half a second |
| | Held | `up-hold` | At half a second, while it's still down |
| **Inside wheel** (right) | Turned back (counterclockwise) | `left` | Once per click |
| | Turned on (clockwise) | `right` | Once per click |
| | Pressed | `down` | When it's let go, if that's within half a second |
| | Held | `down-hold` | At half a second, while it's still down |
| **Power** | Pressed | `power` | When it's let go, because holding it is for the keypad's settings |
| **Lock** | Pressed | `lock` | At once |
| **Play/Pause** | Pressed | `play` | At once |
| **Quiet** | Pressed | `quiet` | At once |
| **Mute** | Pressed | `mute` | At once |
| **Screen Saver** | Pressed | `saver` | At once |

The display's names are only for matching the two projects up. They aren't key codes: `pageup` doesn't mean send Page Up.

### Rules for sending

1. **A press or a hold, never both.** After a hold, letting go must not send the press code. If it did, holding would
   open or close something as well.
2. **The hold goes out at 500 ms, not on release.** People keep holding until they see something happen.
3. **One key press per click of a wheel,** never skipping or adding any. No acceleration: the display would have to know about it.
4. **Presses arrive in the order they were made.** Turning and then pressing at once is the most common thing anyone does with it.
5. **Holding a button doesn't repeat it.** Linux makes its own repeats for a key that stays down, and the display will
   ignore those and act only on the first key-down. So a hold code may stay down until the wheel's let go.
6. **There's no press-and-turn, and no double press.** Nothing needs them.

## What they do on the display (decided)

This is so you can judge layouts, icons and how the wheels should feel. None of it belongs in the firmware.

Andy's rule for the two wheels: **the left one only picks and manages apps. Everything inside an app is the right one,** holding
included. The display's own words say "the right knob" ("Hold the right knob to change that"), so **the Apps wheel has to be to the left of
the Inside wheel** in every layout. On the web page they're at the two ends, with the buttons between them in two rows:

```
            Power    Lock    Play/Pause
  (Apps)                                   (Inside)
            Quiet    Mute    Screen Saver
```

That's how it's being tried out, not a layout for the case.

### Apps wheel

- **Turned:** goes through every app, one per click, in a list over the picture: the recent ones, what's pinned, those on the desktop, then
  each folder's, and round again. There's no going into folders and back out any more.
- **The first touch only brings the list up,** a press included. It always starts at the recent ones, and goes away after 10 seconds without a key.
- **Pressed:** opens the app that's picked.
- **Held:** a short list of the pinned apps. Turn to pick, press to open, hold again to put it away.
- **Held while the big list is up:** options for the picked app (Pin, Hide, Time to Show). Turn to go between them, press to change one, and
  hold either wheel to put the box away.

It's a long walk: about 80 apps, plus up to 7 recent ones and 12 pinned. **At 20 clicks a turn, that's four or five full turns.**

### Inside wheel

- **Turned:** goes through what's in the app: planes, headlines, stocks, days, pages. In many apps, the details open by themselves after it
  has rested for 2.5 seconds.
- **Pressed:** opens the details at once, or closes them.
- **Held:** back one level. It closes the details, or lets the app run itself again.
- **Held, in some apps:** something of their own. Usually it's a box of choices (Alerts, Moon, Horoscope, Magic 8 Ball). The Notice Board asks whether to throw the
  notice away, the Stereo opens its catalog of playlists, and the Planetarium calls a flying saucer.
- **In the Stereo:** turning skips songs, and pressing pauses the music or lets it go on.
- After 30 seconds without a key, most apps go back to running themselves.

While the list of apps is up, the Inside wheel works it too: turning moves through it, pressing opens the app, and holding puts the list away.
While an alert box is up, pressing or holding either wheel closes it, and turning does nothing.

### Buttons

| Button | What it does | How you can tell |
|---|---|---|
| Power | Turns the picture off, and on again. Later it's to switch the Mac itself, through a smart outlet | The screen's black |
| Lock | Stays on this app for an hour. Again: lets go | A padlock in the menu bar |
| Play/Pause | Pauses the real Sonos in the room, or lets it go on. It leaves the screen as it is, even if that's off | A short note |
| Quiet | Three steps: only emergencies until 4 AM, then no alerts at all until 4 AM, then all of them again | A note. No alerts: also a crossed-out bell in the menu bar |
| Mute | Sound off, or on. The display makes no sound yet, so it only remembers | A crossed-out loudspeaker in the menu bar |
| Screen Saver | A screen saver, a different one each time. Again: back to the show | It's on the screen |

**When the screen's off or a screen saver's on,** the first press only wakes it, with these exceptions:

- Play/Pause always does its job, and doesn't wake anything.
- With a screen saver on, turning or pressing the Inside wheel changes to another one. Holding it wakes the screen.
- With a screen saver on, Power turns the screen off.

## What that means for the hardware

**Nothing comes back to the keypad.** It can't know whether it's locked, quiet or muted, and the web page can change those too. So no
lights or switches that show a state. Use plain push buttons that spring back, not latching ones.

**Pins (from your PLAN.md, not tried).** Two wheels at three pins each and six buttons are 12 inputs. The old design used 17, so each can still have
its own pin, with no matrix or diodes, and there's no need for the pins in the middle of the board.

**Parts.** Your list has one EC11 encoder, so a second one is needed, the same model so that they feel alike. Six of the 14 switches
are used.

**The wheels matter most.** Suggestions:

- The Apps one has to be easy to spin through 80 or more clicks, so a large, heavy or finger-dimpled wheel beats a small knob.
- Clicks should be firm enough that pushing a wheel down doesn't turn it. A stray click opens the wrong app.
- It's used from a couch, looking at a screen about 10 feet away, so the wheels and buttons should be easy to tell apart by feel.

**Icons.** Andy wants original Susan Kare Macintosh ones where they exist, as in your CLAUDE.md. The display shows a padlock, a crossed-out bell
and a crossed-out loudspeaker for Lock, Quiet and Mute, so it would help if the keycaps matched. Those three are our own
drawings: we found no padlock among the originals, and Kare's own loudspeaker came later, with the Control Panel's sound settings, and has
no line through it. Here they are, `#` for black as in `case/icons.scad`, all small enough for 16 x 16:

```
Lock          Quiet           Mute

   #####      #     #              ##
  #     #      #   ###            ###
  # ### #       # #   #          ## #  #   #
  # # # #        #     #      ####  #  ## ##
  # # # #       # #    #      #  #  #   ###
###########     #  #   #      #  #  #    #
#         #     #   #  #      #  #  #    #
#   ###   #    #     #  #     #  #  #   ###
#   ###   #   #       #  #    ####  #  ## ##
#    #    #   ############       ## #  #   #
#    #    #        ###  #         ###
#         #              #         ##
###########
```

You already have `power` in `case/icons.scad`. For Screen Saver, Andy wants `sleep`, the two Zs, not the toaster. Play/Pause needs a new one.
On the wheels go the application icon (Apps) and the command key's flower (Inside).

## Codes (suggested, please choose)

Nothing reads the old codes, so all of them can be used again. This would do, and it's all codes you've already picked out:

| Control | Back | On | Pressed | Held |
|---|---|---|---|---|
| Apps wheel | F13 | F14 | F15 | F16 |
| Inside wheel | F17 | F18 | F19 | F20 |

| Power | Lock | Play/Pause | Quiet | Mute | Screen Saver |
|---|---|---|---|---|---|
| F21 | F22 | F23 | F24 | Execute (0x74, `KEY_OPEN`) | Select (0x77, `KEY_FRONT`) |

**Don't use the real Power, Sleep, Mute or Play/Pause codes,** tempting as they are. The keypad is paired with the thinkcentre, a Linux server.
Linux may act on those itself, and by default systemd shuts the computer down for `KEY_POWER`.

## Firmware (suggested, not compiled or tried)

- **Press or hold:** your `long_press` behavior is nearly right already. For the wheels, make a second one with `bindings = <&kp>, <&kp>;`, still
  `tap-preferred` with `tapping-term-ms = <500>`. Then `&wheel_press F16 F15` is held, then pressed. That sends the hold at half a second and the press on release.
- **Two encoders:** list both in `sensors`, and give `sensor-bindings` one entry for each, in the same order. In the settings layer, too, if the wheels are to do anything there.
- **Fast turns:** spin a wheel as fast as you can and count in `evtest`. 20 clicks must be 20 key-downs over Bluetooth, not only over USB.
  If some are missing, look at ZMK's queue sizes and tap time.
- **Settings:** holding Power still opens them and sends nothing to the display. The five keys they used are gone, but
  there are exactly five other buttons:

| While Power is held | Was | Does |
|---|---|---|
| Lock | Left | Bluetooth host 1 |
| Play/Pause | Right | Bluetooth host 2 |
| Quiet | Magnifier | USB or Bluetooth |
| Mute | Sleep | Forgets this host |
| Screen Saver | Bomb | Restarts to load firmware |

The keypad should be paired with the thinkcentre, not the ESP32 inside the Mac: that loses power along with the Mac, and Power has to work then.

## Done when

With the keypad on Bluetooth and `evtest` running on the computer it's paired with:

- [ ] All 14 actions show 14 different codes.
- [ ] Clockwise is "on" for both wheels.
- [ ] A short press of a wheel shows only its press code, on release.
- [ ] Holding a wheel shows only its hold code, at half a second, and no press code on release.
- [ ] One full turn is 20 key-downs, slow or fast, in both directions.
- [ ] Turning and then pressing at once arrives in that order.
- [ ] Holding Power, and what's pressed during that, sends nothing.

## What the monitor project needs back

The final table: each control, its code, and its Linux name as `evtest` shows it. Put it in place of the old key table in `PLAN.md`, and Andy will
pass it on. Also say if anything here can't be built as described, above all the 500 ms hold or one key press per click.
