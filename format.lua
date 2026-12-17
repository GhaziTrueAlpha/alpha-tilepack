-- Format a shelf-packed atlas as a deterministic Lua table.
local M = {}

local function quote(s)
  return string.format("%q", s)
end

function M.to_lua(atlas)
  local names = {}
  for name in pairs(atlas.placements) do names[#names + 1] = name end
  table.sort(names)
  local lines = {
    "return {",
    string.format("  width = %d,", atlas.width),
    string.format("  height = %d,", atlas.height),
    string.format("  padding = %d,", atlas.padding or 0),
    string.format("  count = %d,", atlas.count or #names),
    "  frames = {",
  }
  for _, name in ipairs(names) do
    local p = atlas.placements[name]
    lines[#lines + 1] = string.format("    [%s] = { x = %d, y = %d, w = %d, h = %d },", quote(name), p.x, p.y, p.w, p.h)
  end
  lines[#lines + 1] = "  },"
  lines[#lines + 1] = "}"
  return table.concat(lines, "\n") .. "\n"
end

return M
