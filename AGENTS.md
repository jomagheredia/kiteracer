# kiteracer

ASCII animation lab in vanilla JS and Canvas 2D. The canvas is the product and the panel is how you steer it. `PRODUCT.md` says what it is for and `DESIGN.md` how it should look: read `DESIGN.md` before you change the interface.

This is the only instructions file. `CLAUDE.md` imports it.

## Constraints

No bundler, no JS libraries, no WebGL, and every file in `src/` under 800 lines. This keeps the project readable and lets the HTML export work. `scripts/check.sh` enforces it, so if you need to break one of these, ask first.

## Easy to get wrong

- Scripts are classic `<script src>` tags that share globals, so their order in `src/index.html` matters.
- The HTML player export inlines the files listed in `PLAYER_SOURCES` in `src/js/export.js`. A new engine file has to go in both places, or the exported player breaks while the app still works.
- That export uses `fetch`, so test it from a local server, not from `file://`.
- The first image comes from Wikimedia Commons. If it fails to load, the engine's own field appears. That is expected.
- Colors here are HEX on purpose: palettes are converted to RGB for the canvas. Don't move them to OKLCH.
- Easing is hand-written in `src/js/math.js`.

## Done means checked

- `bash scripts/check.sh` passes. CI runs it on every PR.
- You served `src/` (`python3 -m http.server 8000 --directory src`), looked at the canvas, and used every control you touched, in dark and light mode.
- If you touched the engine, you exported a PNG and an HTML player and opened both.

Branches go to `staging` first and then to `main`, which Netlify publishes. Leave merging to a person.
