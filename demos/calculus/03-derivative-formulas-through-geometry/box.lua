-- Boxes for the cube scene: a rectangular box as six one-cell surfaces.
--
-- Part of the chapter adapted from 3Blue1Brown's "Derivative formulas
-- through geometry" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local M = {}

--- The box with lowest corner `o` and sides `s` (both { x, y, z }), in
--- `color`; each face is a flat surface, darkened by a fixed amount per
--- direction (top brightest) so the box reads as solid under flat shading.
function M.box(o, s, color)
  local x0, y0, z0 = o[1], o[2], o[3]
  local x1, y1, z1 = x0 + s[1], y0 + s[2], z0 + s[3]
  local function face(f, shade)
    return m.Surface(f, { u_range = { 0, 1 }, v_range = { 0, 1 }, resolution = { 1, 1 },
      color = m.interpolate_color(color, m.BLACK, shade) })
  end
  local function l(a, b, t) return a + (b - a) * t end
  return m.VGroup(
    face(function(u, v) return { l(x0, x1, u), l(y0, y1, v), z0 } end, 0.6),
    face(function(u, v) return { l(x0, x1, u), l(y0, y1, v), z1 } end, 0),
    face(function(u, v) return { l(x0, x1, u), y0, l(z0, z1, v) } end, 0.25),
    face(function(u, v) return { l(x0, x1, u), y1, l(z0, z1, v) } end, 0.5),
    face(function(u, v) return { x0, l(y0, y1, u), l(z0, z1, v) } end, 0.55),
    face(function(u, v) return { x1, l(y0, y1, u), l(z0, z1, v) } end, 0.4)
  )
end

return M
