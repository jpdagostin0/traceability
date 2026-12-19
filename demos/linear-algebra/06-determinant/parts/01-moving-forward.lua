-- MovingForward: the teacher checks that linear transformations are familiar; a student pictures one (a stand-in pi creature scene).
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Moving forward', { source = 11 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local student = staging:get_students()[2]
  staging:teacher_says("Y'all know about linear \\\\ transformations, right?")
  -- The bubble's green screen held a transformation: a sheared grid here.
  local grid = m.VGroup()
  for k = -2, 2 do
    grid:add(m.Line(m.vec(k - 1, -1, 0), m.vec(k + 1, 1, 0), { color = m.BLUE_D, stroke_width = 2 }))
    grid:add(m.Line(m.vec(-2, k * 0.5, 0), m.vec(2, k * 0.5, 0), { color = m.BLUE_D, stroke_width = 2 }))
  end
  grid:scale(0.45)
  local bubble = student:get_bubble(grid)
  student:change_mode('pondering')
  scene:play(m.Create(bubble))
  scene:wait(2)
end
