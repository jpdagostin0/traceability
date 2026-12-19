-- TooManySymbols: a student finds this too symbol heavy. A
-- TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Too symbol heavy', { source = 684 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:student_says('Too symbol heavy!', { target_mode = 'pleading' })
  scene:play(staging:get_teacher():animate():change_mode('guilty'))
  scene:wait(3)
end
