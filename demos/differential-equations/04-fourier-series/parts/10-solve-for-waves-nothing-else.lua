-- SolveForWavesNothingElse (_2019/diffyq/part4/pi_creature_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- "Sure, we can solve it for sums of waves... but nothing else!"
local m = require 'manim'

return function(scene)
  scene:section('Only for sums of waves?', { source = 261 })
  scene:clear()
  local s = m.TeacherStudents(scene)
  scene:add(s.creatures)
  local screen = s:get_screen()
  s.teacher:change_mode('guilty')
  s:student_says('Sure, we can\\\\solve it for\\\\sums of waves...', { target_mode = 'sassy', index = 3 })
  s:play_student_changes({ 'pondering', 'pondering', 'sassy' })
  s:look_at(screen)
  scene:wait(1)
  s:student_says('But nothing else!', { target_mode = 'angry', index = 2 })
  s:play_student_changes({ 'concerned_musician', 'concerned_musician', 'angry' })
end
