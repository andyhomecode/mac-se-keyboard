# Mac SE keyboard

Read [PLAN.md](PLAN.md) first: it has the design, the steps and the decisions. Keep it up to date.

- The display it controls is in `~/code/mac-se-monitor`. Look there for context, but don't change it from here
  without asking. The key table in both `PLAN.md` files must match.
- Work straight on `main`, no branches or pull requests. Commit and push only when asked.
- Use original Susan Kare Macintosh icons wherever one exists. Keep Apple's files out of git.
- Case and keycaps are OpenSCAD (`openscad` is installed). Firmware is ZMK, in `firmware/`, pinned to v0.3.
- `macicons/` holds reference icons. They're Apple's, so it's ignored by git.
- Shrink photos to about 1400 pixels and strip their metadata before adding them.
