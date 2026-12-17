#!/usr/bin/env lua
-- TilePack CLI: pack a sprite manifest into a deterministic Lua atlas table.
local script = arg and arg[0] or ""
local dir = script:match("^(.*)[/\\][^/\\]+$") or "."
package.path = dir .. "/?.lua;" .. package.path
local packer = require("packer")
local format = require("format")

local function usage()
  return "Usage: lua tilepack.lua <manifest> [--width N] [--padding N] [--pow2] [--out FILE]"
end

local function fail(msg, code)
  io.stderr:write("tilepack: " .. msg .. "\n")
  os.exit(code or 2)
end

local opts, manifest, outPath = { padding = 0, pow2 = false }, nil, nil
local i = 1
while i <= #arg do
  local a = arg[i]
  if a == "--help" or a == "-h" then
    print(usage())
    os.exit(0)
  elseif a == "--pow2" then
    opts.pow2 = true
  elseif a == "--width" or a == "--padding" or a == "--out" then
    local v = arg[i + 1]
    if not v then fail("missing value for " .. a) end
    if a == "--out" then
      outPath = v
    else
      local n = tonumber(v)
      if not n or n ~= n or n < 0 or n % 1 ~= 0 or (a == "--width" and n < 1) then
        fail("bad value for " .. a .. ": " .. v)
      end
      opts[a == "--width" and "width" or "padding"] = n
    end
    i = i + 1
  elseif a:sub(1, 1) == "-" then
    fail("unknown option: " .. a)
  else
    if manifest then fail("multiple manifest paths") end
    manifest = a
  end
  i = i + 1
end
if not manifest then fail("missing manifest path") end
local fh, err = io.open(manifest, "rb")
if not fh then fail("cannot read " .. manifest .. ": " .. tostring(err), 1) end
local text = fh:read("a")
fh:close()
local ok, atlas, luaText = pcall(function()
  local items = packer.parse_manifest(text)
  local packed = packer.pack(items, opts)
  return packed, format.to_lua(packed)
end)
if not ok then
  fail(tostring(atlas):gsub("^tilepack:%s*", ""), 1)
end
if outPath then
  local out, oerr = io.open(outPath, "wb")
  if not out then fail("cannot write " .. outPath .. ": " .. tostring(oerr), 1) end
  out:write(luaText)
  out:close()
else
  io.write(luaText)
end
io.stderr:write(string.format("packed %d sprites into %dx%d (padding %d, area %d)\n", atlas.count, atlas.width, atlas.height, atlas.padding, atlas.area))
