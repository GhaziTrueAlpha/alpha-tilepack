package.path = "./?.lua;" .. package.path
local packer = require("packer")
local format = require("format")
local checks = 0

local function check(cond, msg)
  if not cond then error("FAIL: " .. msg, 2) end
  checks = checks + 1
end

local function eq(actual, expected, msg)
  check(actual == expected, msg .. " (got " .. tostring(actual) .. ", want " .. tostring(expected) .. ")")
end

local function expect_error(fn, pat, msg)
  local ok, err = pcall(fn)
  check(not ok, msg .. " should fail")
  check(tostring(err):find(pat) ~= nil, msg .. " error text: " .. tostring(err))
end

local items = packer.parse_manifest("b 4 4\na 8 6\nc 4 6\n")
check(#items == 3, "manifest item count")
local atlas = packer.pack(items, { width = 16, padding = 1 })
eq(atlas.width, 16, "fixed width kept")
eq(atlas.height, 13, "padded shelf height")
eq(atlas.placements.a.x, 1, "widest tall sprite x")
eq(atlas.placements.a.y, 1, "widest tall sprite y")
eq(atlas.placements.c.x, 10, "second tall sprite x")
eq(atlas.placements.b.y, 8, "wrapped shelf y")

local p2 = packer.pack(items, { width = 16, padding = 1, pow2 = true })
eq(p2.width, 16, "pow2 width")
eq(p2.height, 16, "pow2 height")

local auto = packer.pack(items, { padding = 1 })
eq(auto.width, 20, "auto width packs one shelf")
eq(auto.height, 8, "auto height")
eq(auto.placements.b.x, 15, "auto places third sprite on first shelf")

local zp = packer.pack(packer.parse_manifest("x 4 4\ny 4 4\n"), { padding = 0 })
eq(zp.width, 8, "zero padding width")
eq(zp.height, 4, "zero padding height")
local single = packer.pack(packer.parse_manifest("solo 7 3\n"), { padding = 2 })
eq(single.width, 11, "single sprite auto width includes outer padding")
eq(single.height, 7, "single sprite auto height includes outer padding")
eq(single.placements.solo.x, 2, "single sprite offset by padding")

local ap = packer.pack(items, { padding = 1, pow2 = true })
eq(ap.width, 32, "pow2 auto width wins area tie by lower height")
eq(ap.height, 8, "pow2 auto height")
eq(ap.area, 256, "pow2 auto area")

local lua = format.to_lua(atlas)
check(lua:find("  width = 16,", 1, true) ~= nil, "format width line")
check(lua:find("  count = 3,", 1, true) ~= nil, "format count line")
check(lua:find('    ["a"] = { x = 1, y = 1, w = 8, h = 6 },', 1, true) ~= nil, "format frame line")
check(lua:find('    ["b"] = { x = 1, y = 8, w = 4, h = 4 },', 1, true) ~= nil, "format second shelf frame")
local chunk = load(lua)
eq(type(chunk), "function", "formatted atlas is valid Lua")
local loaded = chunk()
eq(loaded.frames.a.x, 1, "loaded frame x")
eq(loaded.frames.c.x, 10, "loaded second frame x")
eq(loaded.frames.b.y, 8, "loaded frame y")
eq(loaded.padding, 1, "loaded atlas padding")
eq(loaded.count, 3, "loaded atlas count")

local crlf = packer.parse_manifest("# header\r\n\r\nfoo 2 3 # trailing\r\n")
eq(#crlf, 1, "crlf and comments ignored")
eq(crlf[1].name, "foo", "crlf sprite name parsed")

local sfh = assert(io.open("sample/sprites.txt", "rb"))
local sample_items = packer.parse_manifest(sfh:read("a"))
sfh:close()
eq(#sample_items, 7, "sample sprite count")
local sample_atlas = packer.pack(sample_items, { padding = 1, pow2 = true })
check(sample_atlas.width >= sample_atlas.height, "sample atlas is landscape")
local sample_lua = format.to_lua(sample_atlas)
check(load(sample_lua) ~= nil, "sample atlas emits valid Lua")
for _, it in ipairs(sample_items) do
  check(sample_atlas.placements[it.name] ~= nil, "sample sprite placed: " .. it.name)
end

expect_error(function() packer.parse_manifest("") end, "no sprites", "empty manifest")
expect_error(function() packer.parse_manifest("a 1 1\na 2 2\n") end, "duplicate", "duplicate sprite names")
expect_error(function() packer.parse_manifest("not a sprite line") end, "bad manifest", "malformed manifest line")
expect_error(function() packer.pack(items, { width = 5 }) end, "cannot fit", "oversized fixed width")
expect_error(function() packer.pack(items, { padding = -1 }) end, "padding", "negative padding")
expect_error(function() packer.pack(items, { padding = 2.5 }) end, "padding", "fractional padding")
expect_error(function() packer.pack(items, { padding = 5000 }) end, "padding", "excessive padding")
expect_error(function() packer.pack(items, { width = 0 }) end, "width", "zero fixed width")
expect_error(function() packer.pack({}, {}) end, "non%-empty", "empty packer input")
expect_error(function() packer.pack({{ name = "bad", w = 0, h = 4 }}, {}) end, "dimensions", "zero sprite dimension")
expect_error(function() packer.pack({{ name = "huge", w = 5000, h = 4 }}, {}) end, "dimensions", "oversized direct sprite")
expect_error(function() packer.pack({{ name = "", w = 4, h = 4 }}, {}) end, "name", "blank sprite name")
io.write("ok - ", checks, " checks\n")
