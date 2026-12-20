-- Underline: a line under a mobject (manim's shape_matchers.Underline).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I

--- A line under `mob`, `buff` (SMALL_BUFF) below it (manim's Underline).
function M.Underline(mob, opts)
  opts = opts or {}
  local buff = opts.buff or M.SMALL_BUFF
  local y = mob:get_bottom()[2] - buff
  return M.Line(I.vec(mob:get_left()[1], y, 0), I.vec(mob:get_right()[1], y, 0),
    { color = opts.color or M.WHITE, stroke_width = opts.stroke_width or 4 })
end
