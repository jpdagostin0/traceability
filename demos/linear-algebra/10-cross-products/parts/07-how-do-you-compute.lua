-- HowDoYouCompute: a student asks how to compute it.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('How do you compute this?', { source = 135 })
  scene:clear()
  C.flat(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:student_says('How do you \\\\ compute this?', { target_mode = 'raise_left_hand' })
  -- random_blink(2)
  staging:blink()
  scene:wait(0.5)
  staging:blink(staging:get_students()[2])
end
