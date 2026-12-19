-- WhyNegativeScaling: why does negative area relate to orientation flipping? (stand-in pi creatures)
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Why negative?', { source = 297 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:student_says('Why does negative area \\\\ relate to orientation-flipping?')
  for _, i in ipairs({ 1, 3 }) do staging:get_students()[i]:change_mode('confused') end
  staging:blink()
  scene:wait()
  staging:blink()
end
