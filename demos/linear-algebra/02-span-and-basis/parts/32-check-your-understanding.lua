-- CheckYourUnderstanding: the teacher says "Quiz time!".
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Quiz time', { source = 546 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says('Quiz time!')
  staging:blink(staging:get_students()[2])
  scene:wait()
  staging:blink(staging:get_students()[3])
  -- Room for the narration's long line about the puzzle.
  scene:wait(3)
end
