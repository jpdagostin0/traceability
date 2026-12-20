-- AreYouPausingAndPondering: the teacher checks the students are
-- thinking it through.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Pause and ponder', { source = 688 })
  local staging = C.teacher_students(scene)
  staging:play_student_changes({ 'guilty', 'guilty', 'guilty' }, { run_time = 0.5 })
  staging:teacher_says('Are you pausing \\\\ and pondering?', { target_mode = 'sassy' })
  scene:wait()
  staging.teacher:change_mode('raise_right_hand')
  staging:remove_bubbles()
  staging:look_at(staging:get_screen())
  scene:wait(6)
end
