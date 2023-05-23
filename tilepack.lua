#!/usr/bin/env lua
-- TilePack CLI: pack a sprite manifest at a fixed atlas width.
local packer = require("packer")
local format = require("format")
local opts = { pow2 = false }
local manifest
local i = 1
while i <= #arg do
  if arg[i] == "--width" then
    i = i + 1
    opts.width = tonumber(arg[i])
  elseif arg[i] == "--pow2" then
    opts.pow2 = true
  else
    manifest = arg[i]
  end
  i = i + 1
end
if not manifest or not opts.width then
  io.stderr:write("Usage: lua tilepack.lua <manifest> --width N [--pow2]\n")
  os.exit(2)
end
local fh = assert(io.open(manifest, "rb"))
local text = fh:read("a")
fh:close()
local items = packer.parse_manifest(text)
local atlas = packer.pack(items, opts)
io.write(format.to_lua(atlas))
