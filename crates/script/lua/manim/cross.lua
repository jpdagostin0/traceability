-- Cross: two red strokes over a mobject (manim's shape_matchers.Cross).

local shared = require 'manim.shared'
local M = shared.M

--- An X over `mob`'s bounding box: `opts.stroke_color` (RED),
--- `opts.stroke_width` (6; manim's tapered widths take their maximum).
function M.Cross(mob, opts)
  opts = opts or {}
  local width = opts.stroke_width
  if type(width) == 'table' then
    local w = 0
    for _, x in ipairs(width) do w = math.max(w, x) end
    width = w
  end
  local style = { color = opts.stroke_color or opts.color or M.RED, stroke_width = width or 6 }
  local ul, dr = mob:get_corner(M.UL), mob:get_corner(M.DR)
  local ur, dl = mob:get_corner(M.UR), mob:get_corner(M.DL)
  local cross = M.VGroup(M.Line(ul, dr, style), M.Line(ur, dl, style))
  return cross
end
