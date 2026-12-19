-- LetsSwitchToTheTransformationalView: "Lose the graphs!"
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Lose the graphs', { source = 612 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says('Lose the \\\\ graphs!', { target_mode = 'hooray' })
  staging:play_student_changes({ 'hooray', 'erm', 'surprised' })
  scene:wait(5)
end
