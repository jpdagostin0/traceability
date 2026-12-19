-- TellMeThatsNotSurprising: the teacher delighted. A TeacherStudentsScene
-- with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section("Tell me that's not surprising", { source = 484 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says("Tell me that's \\\\ not surprising!", { target_mode = 'hooray', run_time = 1 })
  scene:wait(3)
end
