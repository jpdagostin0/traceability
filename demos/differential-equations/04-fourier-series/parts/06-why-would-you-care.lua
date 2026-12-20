-- WhyWouldYouCare (_2019/diffyq/part4/pi_creature_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- "Who cares!": a student objects, the teacher points at the screen.
local m = require 'manim'

return function(scene)
  scene:section('Who cares?', { source = 138 })
  scene:clear()
  local s = m.TeacherStudents(scene)
  scene:add(s.creatures)
  local screen = s:get_screen()
  s:student_says('Who cares!', { target_mode = 'sassy', index = 3 })
  s.teacher:change_mode('guilty')
  scene:wait()
  s:remove_bubbles()
  s.teacher:change_mode('raise_right_hand')
  s:play_student_changes({ 'pondering', 'erm', 'thinking' }, { look_at = screen })
  s:look_at(screen)
  scene:wait(5)
end
