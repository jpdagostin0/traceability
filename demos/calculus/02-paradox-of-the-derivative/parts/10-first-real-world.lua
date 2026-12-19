-- FirstRealWorld: "First, the real world." A TeacherStudentsScene with
-- stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('First, the real world', { source = 271 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says('First, the real world.')
  staging:play_student_changes({ 'happy', 'hooray', 'happy' })
  scene:wait(3)
end
