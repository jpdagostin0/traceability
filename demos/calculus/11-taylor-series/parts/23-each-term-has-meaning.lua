-- EachTermHasMeaning. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Each term has meaning', { source = 1022 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  staging:get_pi_creatures():scale(0.8):shift(m.UP)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says('Each term \\\\ has meaning!', { target_mode = 'hooray' })
  staging:play_student_changes({ 'thinking', 'thinking', 'thinking' }, { look_at = 4 * m.UP })
  scene:wait(3)
end
