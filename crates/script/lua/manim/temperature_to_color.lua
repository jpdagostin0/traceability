-- temperature_to_color: 3Blue1Brown's heat colour scale (blue, teal, green,
-- yellow, red from cold to hot), used by the 2019 heat equation videos to
-- colour rods and temperature graphs.

local shared = require 'manim.shared'
local M = shared.M
local floor, max, min = math.floor, math.max, math.min

M.TEMPERATURE_COLORS = { M.BLUE, M.TEAL, M.GREEN, M.YELLOW, 0xFF0000 }

--- The colour of temperature `temp` on a scale from `min_temp` (-1, blue)
--- to `max_temp` (1, red); temperatures outside the scale clamp to its ends.
function M.temperature_to_color(temp, min_temp, max_temp)
  min_temp, max_temp = min_temp or -1, max_temp or 1
  local colors = M.TEMPERATURE_COLORS
  local alpha = max(0, min(1, (temp - min_temp) / (max_temp - min_temp)))
  local n = #colors - 1
  local index = min(n - 1, floor(alpha * n))
  return M.interpolate_color(colors[index + 1], colors[index + 2], alpha * n - index)
end
