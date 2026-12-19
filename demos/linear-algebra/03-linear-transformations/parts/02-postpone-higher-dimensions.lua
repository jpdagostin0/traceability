-- PostponeHigherDimensions: a student asks about three dimensions; all in
-- due time.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('Two dimensions for now', { source = 26 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:student_says('What about 3 dimensions?')
  staging:blink()
  staging:teacher_says('All in due time,\\\\ young padawan')
  staging:blink()
end
