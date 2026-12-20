-- ButWhy: a student asks "But why?"; the teacher looks guilty. A
-- TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "But why is a sphere's surface area four times
-- its shadow?" (_2018/sphere_area.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('But why?', { source = 143 })
  scene:clear()
  C.flat_camera(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  for _, student in ipairs(staging:get_students()) do student:change_mode('pondering') end
  staging:student_says('But why?', { index = 3, target_mode = 'raise_right_hand' })
  scene:play(staging:get_teacher():animate():change_mode('guilty'))
  scene:wait(5)
end
