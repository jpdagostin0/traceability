-- FeelsALittleCramped: "Kind of cramped, isn't it?" "Sure, but think
-- locally."
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Kind of cramped', { source = 304 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local screen = staging:get_screen()
  scene:add(staging:get_pi_creatures(), screen)
  staging:student_says("Kind of cramped,\\\\ isn't it?", { target_mode = 'sassy' })
  scene:wait()
  staging:teacher_says('Sure, but think \\\\ locally')
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = screen })
  scene:wait(3)
end
