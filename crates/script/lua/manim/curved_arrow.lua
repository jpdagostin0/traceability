-- Arrows along circular arcs (manim's CurvedArrow, and Arrow's path_arc).

local shared = require 'manim.shared'
local M, I = shared.M, shared.I
local cos, sin, tan, abs = math.cos, math.sin, math.tan, math.abs

--- An arrow from `start` to `end_` bending along a circular arc that turns
--- by `angle` (counterclockwise for positive angles, like manim's
--- `Arrow(..., path_arc=angle)`), with a tip at the end. `buff` (0.25)
--- trims both ends along the arc; `color` (WHITE), `stroke_width` (4),
--- `tip_length` (0.3). Ends given as mobjects use their centres.
function M.CurvedArrow(start, end_, opts)
  opts = opts or {}
  local angle = opts.angle or opts.path_arc or (math.pi / 2)
  local a = I.is_mobject(start) and start:get_center() or I.tovec(start)
  local b = I.is_mobject(end_) and end_:get_center() or I.tovec(end_)
  local d = b - a
  local len = I.norm(d)
  local pts = {}
  local n = 48
  if abs(angle) < 1e-6 or len < 1e-9 then
    pts = { a, b }
  else
    local perp = I.vec(-d[2], d[1], 0) * (1 / len)
    local c = (a + b) * 0.5 + perp * ((len / 2) / tan(angle / 2))
    local r = I.norm(a - c)
    local trim = (opts.buff or 0.25) / r
    if trim * 2 >= abs(angle) then trim = 0 end
    local sign = angle > 0 and 1 or -1
    local v = a - c
    for i = 0, n do
      local t = sign * trim + (angle - 2 * sign * trim) * i / n
      pts[#pts + 1] = c + I.vec(v[1] * cos(t) - v[2] * sin(t), v[1] * sin(t) + v[2] * cos(t), v[3])
    end
  end
  local arrow = M.VMobject(pts, { color = opts.color or M.WHITE, stroke_width = opts.stroke_width or 4 })
  arrow:add_tip({ tip_length = opts.tip_length or 0.3 })
  return arrow
end
