-- MoreTerms: "More terms!" A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('More terms', { source = 384 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says('More terms!', { target_mode = 'surprised' })
  staging:play_student_changes({ 'hooray', 'hooray', 'hooray' })
  scene:wait(3)
end
