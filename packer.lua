-- TilePack manifest parser and fixed-width shelf packer.
local M = {}

local function fail(msg) error("tilepack: " .. msg, 0) end

function M.parse_manifest(text)
  local items = {}
  for line in (text .. "\n"):gmatch("(.-)\n") do
    line = line:match("^%s*(.-)%s*$")
    if line ~= "" and line:sub(1, 1) ~= "#" then
      local name, w, h = line:match("^([%w_%-%.]+)%s+(%d+)%s+(%d+)$")
      if not name then fail("bad manifest line: " .. line) end
      items[#items + 1] = { name = name, w = tonumber(w), h = tonumber(h), order = #items + 1 }
    end
  end
  if #items == 0 then fail("manifest has no sprites") end
  return items
end

function M.pack(items, opts)
  opts = opts or {}
  local width = opts.width or 64
  local sorted = {}
  for i = 1, #items do
    sorted[i] = { name = items[i].name, w = items[i].w, h = items[i].h, order = items[i].order or i }
  end
  table.sort(sorted, function(a, b)
    if a.h ~= b.h then return a.h > b.h end
    if a.name ~= b.name then return a.name < b.name end
    return a.order < b.order
  end)
  local placements, shelves = {}, {}
  local y, usedW, usedH = 0, 0, 0
  for _, it in ipairs(sorted) do
    local placed = false
    for _, s in ipairs(shelves) do
      if s.h >= it.h and s.x + it.w <= width then
        placements[it.name] = { x = s.x, y = s.y, w = it.w, h = it.h }
        s.x = s.x + it.w
        placed = true
        break
      end
    end
    if not placed then
      if it.w > width then fail("width " .. width .. " cannot fit " .. it.name) end
      shelves[#shelves + 1] = { y = y, h = it.h, x = it.w }
      placements[it.name] = { x = 0, y = y, w = it.w, h = it.h }
      y = y + it.h
    end
    local p = placements[it.name]
    if p.x + p.w > usedW then usedW = p.x + p.w end
    if p.y + p.h > usedH then usedH = p.y + p.h end
  end
  return { width = width, height = usedH, placements = placements, count = #sorted, padding = 0, area = width * usedH }
end

return M
