-- LetsRecap: the teacher proposes a recap. A TeacherStudentsScene with
-- stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section("Let's recap", { source = 978 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says("Let's recap", { target_mode = 'hesitant' })
  staging:play_student_changes({ 'happy', 'happy', 'happy' })
  scene:wait(3)
end
