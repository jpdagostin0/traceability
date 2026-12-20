-- ButWeCanDoBetter: the teacher promises something better than brute
-- force (stand-in pi creatures).
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('But we can do better', { source = 107 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says('But we can do \\\\ better than that')
  staging:play_student_changes({ 'happy', 'happy', 'happy' })
  staging:blink()
  staging:blink(staging:get_students()[1])
end
