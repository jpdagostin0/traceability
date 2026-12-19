-- LookToFunctionsMeaning: the teacher says to look to the function's
-- actual meaning. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section("The function's meaning", { source = 881 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says("Look to the function's \\\\ actual meaning")
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  scene:wait(3)
end
