-- DontKnowHowToHandleNonConstant: the students unsure; only constant
-- velocity is easy. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Only constant velocity is easy', { source = 305 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  for _, c in ipairs(staging:get_pi_creatures():get_family()) do
    if c.change_mode then c:change_mode('maybe') end
  end
  staging:look_at(m.UP * 4)
  scene:wait(3)
end
