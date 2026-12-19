-- ExamplePlease: a student asks for an example; the teacher holds up
-- f(x) = x^2.
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Example?', { source = 177 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:student_says('Example?', { index = 1 })
  staging:teacher_holds_up(m.Tex('f(x) = x^2'):scale(1.5))
  scene:wait(2)
end
