-- ThisIsAStandardFormula. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('A standard formula', { source = 743 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says('You will see this \\\\ in your texts', { run_time = 1 })
  staging:play_student_changes({ 'sad', 'sad', 'sad' }, { look_at = 4 * m.UP })
  scene:wait(2)
end
