-- TilePack shelf packer and sprite manifest parser.
local M = {}

local function fail(msg) error("tilepack: " .. msg, 0) end
M.fail = fail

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
  if type(items) ~= "table" or #items == 0 then fail("sprite list must be a non-empty table") end
  opts = opts or {}
  if type(opts) ~= "table" then fail("options must be a table") end
  local padding = opts.padding
  if padding == nil then padding = 0 end
  if type(padding) ~= "number" or padding ~= padding or padding < 0 or padding % 1 ~= 0 or padding == math.huge or padding > 4096 then
    fail("padding must be a non-negative integer up to 4096")
  end
  local wantPow2 = opts.pow2 and true or false
  local fixed = opts.width
  local sorted = {}
  for i = 1, #items do
    local it = items[i]
    if type(it) ~= "table" or type(it.name) ~= "string" or it.name == "" then
      fail("sprite " .. i .. " needs a non-empty name")
    end
    if type(it.w) ~= "number" or type(it.h) ~= "number" or it.w ~= it.w or it.h ~= it.h
      or it.w < 1 or it.h < 1 or it.w % 1 ~= 0 or it.h % 1 ~= 0 or it.w > 4096 or it.h > 4096 then
      fail("sprite '" .. it.name .. "' needs integer dimensions in 1..4096")
    end
    sorted[i] = { name = it.name, w = it.w, h = it.h, order = it.order or i }
  end
  table.sort(sorted, function(a, b)
    if a.h ~= b.h then return a.h > b.h end
    if a.w ~= b.w then return a.w > b.w end
    if a.name ~= b.name then return a.name < b.name end
    return a.order < b.order
  end)
  local function try_pack(width)
    local placements, shelves = {}, {}
    local y = padding
    local usedW, usedH = 0, 0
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
        if padding + it.w + padding > width then return nil end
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
    end
    return { width = aw, height = ah, placements = placements, padding = padding, count = #sorted, area = aw * ah }
  end
  if fixed ~= nil then
    if type(fixed) ~= "number" or fixed ~= fixed or fixed < 1 or fixed % 1 ~= 0 or fixed == math.huge then
      fail("width must be a positive integer")
    end
    local res = try_pack(fixed)
    if not res then fail("width " .. fixed .. " cannot fit the widest sprite with padding " .. padding) end
    res.width = wantPow2 and pow2(fixed) or fixed
    res.area = res.width * res.height
    return res
  end
  local maxW, sumW = 0, 0
  for _, it in ipairs(sorted) do
    if it.w > maxW then maxW = it.w end
    sumW = sumW + it.w + padding
  end
  sumW = sumW + padding
  local minW = maxW + 2 * padding
  local best
  local function consider(w)
    local res = try_pack(w)
    if res and (not best or res.area < best.area or (res.area == best.area and res.height < best.height)) then
      best = res
    end
  end
  if wantPow2 then
    local w, limit = pow2(minW), pow2(sumW)
    while w <= limit do
      consider(w)
      w = w * 2
    end
  else
    for w = minW, sumW do consider(w) end
  end
  if not best then fail("unable to pack sprites") end
  return best
end

return M
