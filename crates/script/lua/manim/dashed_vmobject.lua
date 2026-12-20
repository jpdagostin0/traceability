-- DashedVMobject and ShowCreationThenFadeAround (manim's DashedVMobject and
-- the 2019 videos' ShowCreationThenFadeAround).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local sqrt = math.sqrt

--- A copy of `vmob` drawn as `opts.num_dashes` (15) dashes: every path leaf
--- gets a dash length of its arc length over twice the dash count.
function M.DashedVMobject(vmob, opts)
  opts = opts or {}
  local n = opts.num_dashes or 15
  local result = vmob:copy()
  for _, leaf in ipairs(result:family_leaves()) do
    local p = leaf.points
    if leaf.kind == 'path' and p and #p >= 6 then
      local total = 0
      for i = 4, #p, 3 do
        local dx, dy, dz = p[i] - p[i - 3], p[i + 1] - p[i - 2], p[i + 2] - p[i - 1]
        total = total + sqrt(dx * dx + dy * dy + dz * dz)
      end
      leaf.dash_length = total / (2 * n)
    end
  end
  I.touch(result)
  return result
end

--- Draws a rectangle around `mob`, then fades it (manim's
--- ShowCreationThenFadeAround; `opts.surrounding_rectangle_config` styles
--- the rectangle, YELLOW by default).
function M.ShowCreationThenFadeAround(mob, opts)
  opts = opts or {}
  local config = opts.surrounding_rectangle_config or {}
  local rect = M.SurroundingRectangle(mob, { buff = config.buff,
    color = config.stroke_color or config.color or M.YELLOW, stroke_width = config.stroke_width })
  local o = {}
  for k, v in pairs(opts) do if k ~= 'surrounding_rectangle_config' then o[k] = v end end
  return M.ShowCreationThenFadeOut(rect, o)
end
