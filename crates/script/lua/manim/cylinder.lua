-- Cylinders (manim's Cylinder surface).

local shared = require 'manim.shared'
local M = shared.M
local sin, cos, TAU = math.sin, math.cos, 2 * math.pi

--- The side of a cylinder of `radius` (1) and `height` (2) about the z axis,
--- centred at the origin (manim's Cylinder, without caps). `color` (BLUE),
--- `opacity` (1), `resolution` ({ 2, 48 }: along the height, around).
function M.Cylinder(opts)
  opts = opts or {}
  local r, h = opts.radius or 1, opts.height or 2
  local res = opts.resolution or { 2, 48 }
  local s = M.Surface(function(u, v)
    return { r * cos(v), r * sin(v), u }
  end, { u_range = { -h / 2, h / 2 }, v_range = { 0, TAU }, resolution = res,
    color = opts.color or M.BLUE, opacity = opts.opacity })
  s.resolution = res
  return s
end
