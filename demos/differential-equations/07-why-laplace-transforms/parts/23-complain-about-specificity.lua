-- ComplainAboutSpecificity (derivative_supplements.py): "But, that's
-- just one example!" "One with the seeds of generality."
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivative_supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Just one example?', 1185)
  local staging = m.TeacherStudents(scene)
  local morty, stds = staging:get_teacher(), staging:get_students()
  scene:add(staging:get_pi_creatures())
  local screen = staging:get_screen()
  staging:student_says("But, that's just\\\\ one example!", { index = 2, target_mode = 'angry', added_anims = {
    stds[1]:animate():change('pondering', screen), stds[3]:animate():change('erm', screen),
    morty:animate():change('guilty'),
  } })
  scene:wait(2)
  staging:teacher_says('One with the\\\\ seeds of generality', { added_anims = {
    stds[2]:animate():change('pondering'), stds[3]:animate():change('thinking'),
  } })
  scene:wait(3)
end
