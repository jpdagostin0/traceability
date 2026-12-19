-- Torus: manimgl's Torus surface.

local shared = require 'manim.shared'
local M = shared.M
local sin, cos, TAU = math.sin, math.cos, 2 * math.pi

--- A torus around the z axis (manimgl's `Torus`): `r1` (3) from the axis to
--- the tube's centre, tube radius `r2` (1); u runs around the axis, v around
--- the tube from its inner equator. Other options as for `Surface`.
function M.Torus(opts)
  opts = opts or {}
  local r1, r2 = opts.r1 or 3, opts.r2 or 1
  local s = M.Surface(function(u, v)
    local w = r1 - r2 * cos(v)
    return { w * cos(u), w * sin(u), -r2 * sin(v) }
  end, {
    u_range = opts.u_range or { 0, TAU }, v_range = opts.v_range or { 0, TAU },
    resolution = opts.resolution or { 64, 32 },
    color = opts.color or M.BLUE_D, opacity = opts.opacity or opts.fill_opacity,
  })
  if opts.center then s:shift(opts.center) end
  return s
end
