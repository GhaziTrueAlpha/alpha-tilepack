# TilePack: Deterministic Sprite Atlas Packer for Lua Games

> Love2D and Lua game developers often hand-place sprites in atlases until the sheet dimensions stop fitting a texture budget. TilePack reads a plain sprite manifest, packs rectangles with padded shelves, searches for a minimum-area atlas width, and emits a deterministic Lua table keyed by frame name.

**Stack:** Lua

**Status:** v0.2.0 development checkpoint (2019-11-25)

## Recent checkpoints
- v0.1.0 (2019-11-20): bootstrap manifest parser and unpadded fixed-width shelf packer
- v0.2.0 (2019-11-25): review add validated padding and padded atlas bounds to packer implementation notes in DEVLOG

## Next milestone
- v0.3.0: add validated padding and padded atlas bounds to packer
