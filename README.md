# TilePack: Deterministic Sprite Atlas Packer for Lua Games

> Love2D and Lua game developers often hand-place sprites in atlases until the sheet dimensions stop fitting a texture budget. TilePack reads a plain sprite manifest, packs rectangles with padded shelves, searches for a minimum-area atlas width, and emits a deterministic Lua table keyed by frame name.

**Stack:** Lua

**Status:** v0.11.0 development checkpoint (2023-06-04)

## Recent checkpoints
- v0.6.0 (2021-03-13): clarify add deterministic Lua table formatter and use it in tilepack CLI implementation notes in DEVLOG
- v0.7.0 (2022-03-27): add deterministic Lua table formatter and use it in tilepack CLI
- v0.8.0 (2022-11-18): add mixed sprite sample manifest with comments and varied sizes
- v0.9.0 (2022-11-29): summarize add power-of-two atlas rounding to packer and CLI flag implementation notes in DEVLOG
- v0.10.0 (2023-05-23): add power-of-two atlas rounding to packer and CLI flag
- v0.11.0 (2023-06-04): refine extend CLI with padding output file stats help and validation implementation notes in DEVLOG

## Next milestone
- v0.12.0: extend CLI with padding output file stats help and validation
