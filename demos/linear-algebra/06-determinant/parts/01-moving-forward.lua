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
  grid:add(m.Arrow(m.ORIGIN, m.vec(0.9, 0.45, 0), { buff = 0, color = m.X_COLOR }))
  grid:add(m.Arrow(m.ORIGIN, m.vec(0.5, 1, 0), { buff = 0, color = m.Y_COLOR }))
  grid:scale(0.55)
  -- get_bubble(direction = RIGHT, width = 5): a thought bubble, turned by
  -- pi/12 and set above the student, its right edge 0.5 left of the
  -- student's.
  local bubble = m.ThoughtBubble(grid, { direction = m.RIGHT })
  bubble:rotate(-math.pi / 12)
  bubble:next_to(student, m.UP, m.MED_SMALL_BUFF, m.RIGHT)
  bubble:shift(m.LEFT * 0.5)
  bubble:shift_onto_screen()
  scene:play(m.Create(bubble), m.ApplyMethod(student, function(c) c:change_mode('pondering') end))
  scene:wait(2)
end
