-- The 3D picture of 4:04-4:36 (the video's LabeledThreeDVector, rendered
-- separately in 3D): x, y and z axes seen from above and in front, and the
-- vector (2, 1, 3) with its three steps. Built once and shared by parts
-- 06-08.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local T = {}

local function p(x, y, z) return C.project(x, y, z) + T.offset end

function T.build()
  T.offset = m.LEFT * 2.5 + m.DOWN * 0.5
  local function axis(a, b, color)
    return m.Arrow(a, b, { buff = 0, color = color, stroke_width = 3 })
  end
  T.x_axis = axis(p(-4, 0, 0), p(4.5, 0, 0), m.WHITE)
  T.y_axis = axis(p(0, -4, 0), p(0, 4.5, 0), m.WHITE)
  T.z_axis = axis(p(0, 0, -2.5), p(0, 0, 4), m.WHITE)
  T.x_label = m.Tex('x'):next_to(T.x_axis:get_end(), m.DL, 0.1)
  T.y_label = m.Tex('y'):next_to(T.y_axis:get_end(), m.RIGHT, 0.1)
  T.z_label = m.Tex('z', { color = m.Z_COLOR }):next_to(T.z_axis:get_end(), m.UP, 0.1)
  -- Faint unit grid on the xy-plane.
  T.grid = m.VGroup()
  for k = -3, 3 do
    if k ~= 0 then
      T.grid:add(m.Line(p(k, -3, 0), p(k, 3, 0), { color = m.BLUE_D, stroke_width = 1 }))
      T.grid:add(m.Line(p(-3, k, 0), p(3, k, 0), { color = m.BLUE_D, stroke_width = 1 }))
    end
  end
  local v = { 2, 1, 3 }
  T.vector = m.Arrow(p(0, 0, 0), p(v[1], v[2], v[3]), { buff = 0, color = m.YELLOW })
  T.steps = {
    m.Line(p(0, 0, 0), p(v[1], 0, 0), { color = m.X_COLOR, stroke_width = 5 }),
    m.Line(p(v[1], 0, 0), p(v[1], v[2], 0), { color = m.Y_COLOR, stroke_width = 5 }),
    m.Line(p(v[1], v[2], 0), p(v[1], v[2], v[3]), { color = m.Z_COLOR, stroke_width = 5 }),
  }
  return T
end

return T
