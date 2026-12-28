# Mac SE keyboard

Read [PLAN.md](PLAN.md) first: it has the design, the steps and the decisions. Keep it up to date.

- This project is separate from the display it controls (`mac-se-monitor`). Never change anything there, and don't read it
  unless explicitly asked, except for one section: "Talking to the server" in `../mac-se-monitor/DESIGN.md`. Read that before
  any work on the controls or the console, and only that, since the file is long. Never keep a copy of it here.
- Work straight on `main`, no branches or pull requests. Commit and push only when asked.
- Use original Susan Kare Macintosh icons wherever one exists. Keep Apple's files out of git.
- Case and keycaps are OpenSCAD (`openscad` is installed). Firmware is ZMK, in `firmware/`, pinned to v0.3.
- `macicons/` holds reference icons. They're Apple's, so it's ignored by git.
- Shrink photos to about 1400 pixels and strip their metadata before adding them.
