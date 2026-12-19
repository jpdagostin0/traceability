-- CoordinatesWereFamiliar: a student knows coordinates already; the teacher
-- says there is a subtlety. A TeacherStudentsScene with stand-in creatures.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('A subtlety', { source = 23 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:student_says('I know this already')
  staging:blink(staging:get_students()[1])
  staging:teacher_says('Ah, but there is a subtlety')
  staging:blink()
  scene:wait()
end
