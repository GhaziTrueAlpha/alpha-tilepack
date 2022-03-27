#!/usr/bin/env lua
-- TilePack CLI: pack a sprite manifest at a fixed atlas width.
local packer = require("packer")
local format = require("format")
local width, manifest
local i = 1
while i <= #arg do
  if arg[i] == "--width" then
    i = i + 1
    width = tonumber(arg[i])
  else
    manifest = arg[i]
  end
  i = i + 1
end
if not manifest or not width then
  io.stderr:write("Usage: lua tilepack.lua <manifest> --width N\n")
  os.exit(2)
end
local fh = assert(io.open(manifest, "rb"))
local text = fh:read("a")
fh:close()
local items = packer.parse_manifest(text)
local atlas = packer.pack(items, { width = width })
io.write(format.to_lua(atlas))
