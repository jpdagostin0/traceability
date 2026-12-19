-- AskHowToCompute: how do you compute this? (stand-in pi creatures)
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('How to compute it?', { source = 451 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local student = staging:get_students()[2]
  staging:student_says('How do you \\\\ compute this?')
  student:change_mode('confused')
  staging:blink()
  scene:wait()
  staging:blink()
end
