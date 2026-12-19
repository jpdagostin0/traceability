-- AskAboutAverageOfContinuousVariables: "The average ... of a continuous
-- thing?" A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('The average of a continuous thing?', { source = 88 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:student_says('The average \\dots of a \\\\ continuous thing?', { target_mode = 'sassy' })
  staging:play_student_changes({ 'confused', 'sassy', 'confused' })
  scene:play(staging:get_teacher():animate():change_mode('happy'))
  scene:wait(2)
end
