#!/usr/bin/env lua
-- TilePack CLI: pack a sprite manifest at a fixed atlas width.
local packer = require("packer")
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
io.write("return { width = ", atlas.width, ", height = ", atlas.height, ", frames = {\n")
local names = {}
for name in pairs(atlas.placements) do names[#names + 1] = name end
table.sort(names)
for _, name in ipairs(names) do
  local p = atlas.placements[name]
  io.write(string.format("  [%q] = { x = %d, y = %d, w = %d, h = %d },\n", name, p.x, p.y, p.w, p.h))
end
io.write("} }\n")
