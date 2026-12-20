-- WhyLearnIt: a student asks why learn it at all.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Why learn it?', { source = 61 })
  local staging = C.teacher_students(scene)
  staging:student_says('What?!? Then why \\\\ learn it?', { index = 3, target_mode = 'angry' })
  staging:play_student_changes({ 'angry', 'angry', 'angry' })
  scene:wait()
  staging.teacher:change_mode('raise_right_hand')
  staging:remove_bubbles()
  staging:look_at(staging:get_screen())
  scene:wait(10)
end
