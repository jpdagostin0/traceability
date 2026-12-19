-- HowDoesThisSolveProblems: "Is this... useful?"
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Is this useful?', { source = 338 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:student_says('Is this...useful?', { target_mode = 'confused' })
  staging:play_student_changes({ 'maybe', 'confused', 'sassy' })
  staging.teacher:change_mode('happy')
  scene:wait(3)
end
