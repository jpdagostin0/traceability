-- PeakOutsideFlatland: the teacher suggests a peek outside flatland and a
-- student thinks of space (the original's green-screen bubble, filled here
-- with a sketch of a cube).
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

--- A cube drawn in oblique projection, with i-hat, j-hat and k-hat.
local function cube_sketch()
  local d = m.vec(0.45, 0.3, 0)
  local front = m.Square({ side_length = 1, color = m.BLUE_C })
  local back = front:copy():shift(d)
  local g = m.VGroup(back, front)
  for _, c in ipairs({ m.UL, m.UR, m.DL, m.DR }) do
    local p = c * 0.5
    g:add(m.Line(p, p + d, { color = m.BLUE_C }))
  end
  local o = m.vec(-0.5, -0.5, 0)
  g:add(m.Arrow(o, o + m.RIGHT, { buff = 0, color = m.X_COLOR }),
    m.Arrow(o, o + d * 1.6, { buff = 0, color = m.Y_COLOR }),
    m.Arrow(o, o + m.UP, { buff = 0, color = m.Z_COLOR }))
  return g
end

return function(scene)
  scene:section('Peek outside flatland', { source = 43 })
  scene:clear()
  S.flat_camera(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says('Peak outside flatland')
  scene:wait()
  staging:student_says(cube_sketch(), { index = 1, kind = 'thought' })
  scene:wait(3)
end
