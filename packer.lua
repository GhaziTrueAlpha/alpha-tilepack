-- TilePack manifest parser and padded shelf packer.
local M = {}

local function fail(msg) error("tilepack: " .. msg, 0) end

local function pow2(n)
  local p = 1
  while p < n do p = p * 2 end
  return p
end
M.pow2 = pow2

function M.parse_manifest(text)
  if type(text) ~= "string" then fail("manifest must be text") end
  local items, seen = {}, {}
  local order = 0
  for raw in (text .. "\n"):gmatch("(.-)\n") do
    local line = raw:gsub("\r$", ""):gsub("#.*$", ""):match("^%s*(.-)%s*$")
    if line ~= "" then
      local name, w, h = line:match("^([%w_%-%.]+)%s+(%d+)%s+(%d+)$")
      if not name then fail("bad manifest line: " .. line) end
      w, h = tonumber(w), tonumber(h)
      if w < 1 or h < 1 then fail("sprite dimensions must be positive: " .. name) end
      if w > 4096 or h > 4096 then fail("sprite too large: " .. name) end
      if seen[name] then fail("duplicate sprite name: " .. name) end
      seen[name] = true
      order = order + 1
      items[#items + 1] = { name = name, w = w, h = h, order = order }
    end
  end
  if #items == 0 then fail("manifest has no sprites") end
  return items
end

function M.pack(items, opts)
  opts = opts or {}
  local padding = opts.padding
  if padding == nil then padding = 0 end
  if type(padding) ~= "number" or padding ~= padding or padding < 0 or padding % 1 ~= 0 or padding == math.huge then
    fail("padding must be a non-negative integer")
  end
  local wantPow2 = opts.pow2 and true or false
  local width = opts.width or 64
  local sorted = {}
  for i = 1, #items do
    sorted[i] = { name = items[i].name, w = items[i].w, h = items[i].h, order = items[i].order or i }
  end
  table.sort(sorted, function(a, b)
    if a.h ~= b.h then return a.h > b.h end
    if a.w ~= b.w then return a.w > b.w end
    if a.name ~= b.name then return a.name < b.name end
    return a.order < b.order
  end)
  local placements, shelves = {}, {}
  local y, usedW, usedH = padding, 0, 0
  for _, it in ipairs(sorted) do
    local placed = false
    for _, s in ipairs(shelves) do
      if s.h >= it.h and s.x + it.w + padding <= width then
        placements[it.name] = { x = s.x, y = s.y, w = it.w, h = it.h }
        s.x = s.x + it.w + padding
        placed = true
        break
      end
    end
    if not placed then
      if padding + it.w + padding > width then
        fail("width " .. width .. " cannot fit " .. it.name .. " with padding " .. padding)
      end
      shelves[#shelves + 1] = { y = y, h = it.h, x = padding + it.w + padding }
      placements[it.name] = { x = padding, y = y, w = it.w, h = it.h }
      y = y + it.h + padding
    end
    local p = placements[it.name]
    if p.x + p.w + padding > usedW then usedW = p.x + p.w + padding end
    if p.y + p.h + padding > usedH then usedH = p.y + p.h + padding end
  end
  local aw, ah = usedW, usedH
  if wantPow2 then
    aw = pow2(aw)
    ah = pow2(ah)
  else
    aw = width
  end
  return { width = aw, height = ah, placements = placements, padding = padding, count = #sorted, area = aw * ah }
end

return M
