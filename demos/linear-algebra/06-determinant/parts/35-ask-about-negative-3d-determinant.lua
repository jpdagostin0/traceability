-- AskAboutNegaive3DDeterminant: what would a negative 3D determinant mean? (stand-in pi creatures)
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Negative in 3D?', { source = 414 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:student_says('What would det$(M) < 0$ mean?')
  staging:blink()
  staging:get_teacher():change_mode('pondering')
  scene:wait()
  staging:blink()
end
