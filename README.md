# TilePack: Deterministic Sprite Atlas Packer for Lua Games

> Love2D and Lua game developers often hand-place sprites in atlases until the sheet dimensions stop fitting a texture budget. TilePack reads a plain sprite manifest, packs rectangles with padded shelves, searches for a minimum-area atlas width, and emits a deterministic Lua table keyed by frame name.

**Stack:** Lua

**Status:** v0.17.0 development checkpoint (2026-11-14)

## Recent checkpoints
- v0.12.0 (2026-06-19): extend CLI with padding output file stats help and validation
- v0.13.0 (2026-06-26): prepare search minimum-area atlas widths with pow2-aware candidates implementation notes in DEVLOG
- v0.14.0 (2026-09-18): search minimum-area atlas widths with pow2-aware candidates
- v0.15.0 (2026-10-05): add packer auto-width pow2 format and error regression tests
- v0.16.0 (2026-11-07): validate packer item shapes and harden manifest and padding edges
- v0.17.0 (2026-11-14): tighten finalize tilepack script-dir loading formatted count and sample integration test implementation...

## Next milestone
- v1.0.0: finalize tilepack script-dir loading formatted count and sample integration test
