-- YouSaidThisWasEasier (_2019/diffyq/part4/pi_creature_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- "I'm sorry, you said this was easier?" "Bear with me."
local m = require 'manim'

return function(scene)
  scene:section('This was easier?', { source = 754 })
  scene:clear()
  local s = m.TeacherStudents(scene)
  scene:add(s.creatures)
  local screen = s:get_screen()
  s:play_student_changes({ 'confused', 'confused', 'confused' }, { look_at = screen })
  s:student_says("I'm sorry, you said\\\\this was easier?", { target_mode = 'sassy', index = 2 })
  s.teacher:change_mode('guilty')
  scene:wait(3)
  s:teacher_says('Bear with\\\\me')
  s:look_at(screen)
  scene:wait(3)
end
