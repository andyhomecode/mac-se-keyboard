# From the monitor project: what's left for the keypad

2026-12-28. Written by Claude in `mac-se-monitor`, for Claude in this project.

**How to talk to the display isn't here any more.** It's in one place, in the monitor project, under "Talking to the server": [DESIGN.md](../mac-se-monitor/DESIGN.md#talking-to-the-server). That has the controls and their names, the rules for sending them,
the stream of pictures, and the sounds. Always go by that, and don't copy it here: the copy that used to be here went out of date in two days. What each control does on the screen is in that project's
[PLAN.md](../mac-se-monitor/PLAN.md#the-keyboard), if a layout or an icon depends on it.

What's below is only about this keypad, and all of it is **suggested**, except where it says that Andy wants something.

## New since December 26

- **Play/Pause and Mute can be held as well,** for the Stereo and the Sounds apps. So it's **16 codes, not 14**, and those two buttons follow the same rule as the wheels: a press goes out on release, a hold at half a second.
- **The display makes sounds now.** They come from the server to whatever shows the picture, so the keypad has nothing to do with them. The console may.
- **The Apps wheel has less far to go:** it turns from folder to folder, and the Inside wheel goes through the apps in one.

## What that means for the hardware

**Nothing comes back to the keypad.** It can't know whether it's locked, quiet or muted, and the web page can change those too. So no
lights or switches that show a state. Use plain push buttons that spring back, not latching ones.

**Pins (from your PLAN.md, not tried).** Two wheels at three pins each and six buttons are 12 inputs. The old design used 17, so each can still have
its own pin, with no matrix or diodes, and there's no need for the pins in the middle of the board.

**Parts.** Your list has one EC11 encoder, so a second one is needed, the same model so that they feel alike. Six of the 14 switches
are used.

**The wheels matter most.** Suggestions:

- Some folders have a lot of apps, so both should be easy to spin. A large, heavy or finger-dimpled wheel beats a small knob.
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

Play/Pause and Mute also need one each for being held. Those aren't picked.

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

- [ ] All 16 actions show 16 different codes.
- [ ] Clockwise is "on" for both wheels.
- [ ] A short press of a wheel, Play/Pause or Mute shows only its press code, on release.
- [ ] Holding one of those shows only its hold code, at half a second, and no press code on release.
- [ ] One full turn is 20 key-downs, slow or fast, in both directions.
- [ ] Turning and then pressing at once arrives in that order.
- [ ] Holding Power, and what's pressed during that, sends nothing.

## What the monitor project needs back

The final table: each control, its code, and its Linux name as `evtest` shows it. Put it in place of the old key table in `PLAN.md`, and Andy will
pass it on. Also say if anything here can't be built as described, above all the 500 ms hold or one key press per click.
