# TilePack: Deterministic Sprite Atlas Packer for Lua Games

Love2D and Lua game developers often hand-place sprites in atlases until the sheet dimensions stop fitting a texture budget. TilePack reads a plain sprite manifest, packs rectangles with padded shelves, searches for a minimum-area atlas width, and emits a deterministic Lua table keyed by frame name.

**Stack:** Lua  
**Edition:** Public  
**Maintainer:** Alpha Insiders

## Features
- Deterministic shelf packing sorted by height, width, and name
- Automatic minimum-area width search with optional power-of-two dimensions
- Manifest parser with comments, CRLF handling, and duplicate-name rejection
- Lua table emitter plus CLI padding, power-of-two, stats, and output-file flags

## Quick start
```bash
lua tilepack.lua sample/sprites.txt --padding 1 --pow2 --out atlas.lua   (tests: lua test/tilepack_test.lua)
```

## Project layout
- `CHANGELOG.md`
- `LICENSE`
- `README.md`
- `VERSION`
- `docs/DEVLOG.md`
- `format.lua`
- `packer.lua`
- `sample/sprites.txt`
- `test/tilepack_test.lua`
- `tilepack.lua`

## Versioning
This repository follows a versioned commit timeline: each commit in the history records a concrete milestone, starting from 0.1.0 up to v1.0.0. See `CHANGELOG.md` for the full release timeline.

## License
MIT © 2026 Alpha Insiders
