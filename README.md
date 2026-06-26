# TilePack: Deterministic Sprite Atlas Packer for Lua Games

> Love2D and Lua game developers often hand-place sprites in atlases until the sheet dimensions stop fitting a texture budget. TilePack reads a plain sprite manifest, packs rectangles with padded shelves, searches for a minimum-area atlas width, and emits a deterministic Lua table keyed by frame name.

**Stack:** Lua

**Status:** v0.13.0 development checkpoint (2026-06-26)

## Recent checkpoints
- v0.8.0 (2022-11-18): add mixed sprite sample manifest with comments and varied sizes
- v0.9.0 (2022-11-29): summarize add power-of-two atlas rounding to packer and CLI flag implementation notes in DEVLOG
- v0.10.0 (2023-05-23): add power-of-two atlas rounding to packer and CLI flag
- v0.11.0 (2023-06-04): refine extend CLI with padding output file stats help and validation implementation notes in DEVLOG
- v0.12.0 (2026-06-19): extend CLI with padding output file stats help and validation
- v0.13.0 (2026-06-26): prepare search minimum-area atlas widths with pow2-aware candidates implementation notes in DEVLOG

## Next milestone
- v0.14.0: search minimum-area atlas widths with pow2-aware candidates
