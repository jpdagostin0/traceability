-- HowDoesThisHelp: a student objects that one hard question became
-- another; the teacher concedes. A TeacherStudentsScene with stand-in pi
-- creatures.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('How does this help?', { source = 510 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:student_says('How does this help?!', { target_mode = 'angry', run_time = 1 })
  staging:play_student_changes({ 'confused', 'angry', 'confused' })
  scene:wait(2)
  staging:teacher_says("You're right.", { target_mode = 'shruggie', run_time = 1 })
  staging:play_student_changes({ 'sassy', 'sassy', 'sassy' })
  scene:wait(2)
end
