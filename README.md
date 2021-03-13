# TilePack: Deterministic Sprite Atlas Packer for Lua Games

> Love2D and Lua game developers often hand-place sprites in atlases until the sheet dimensions stop fitting a texture budget. TilePack reads a plain sprite manifest, packs rectangles with padded shelves, searches for a minimum-area atlas width, and emits a deterministic Lua table keyed by frame name.

**Stack:** Lua

**Status:** v0.6.0 development checkpoint (2021-03-13)

## Recent checkpoints
- v0.1.0 (2019-11-20): bootstrap manifest parser and unpadded fixed-width shelf packer
- v0.2.0 (2019-11-25): review add validated padding and padded atlas bounds to packer implementation notes in DEVLOG
- v0.3.0 (2019-12-02): add validated padding and padded atlas bounds to packer
- v0.4.0 (2020-12-14): harden manifest parsing and make sprite ordering fully deterministic
- v0.5.0 (2021-03-07): add fixed-width tilepack CLI printing a basic Lua frame table
- v0.6.0 (2021-03-13): clarify add deterministic Lua table formatter and use it in tilepack CLI implementation notes in DEVLOG

## Next milestone
- v0.7.0: add deterministic Lua table formatter and use it in tilepack CLI
