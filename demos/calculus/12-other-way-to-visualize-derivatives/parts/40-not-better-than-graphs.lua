-- NotBetterThanGraphs: "Um, yeah, I'll stick with graphs thanks" - "You must
-- flex those conceptual muscles".
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Not better than graphs', { source = 810 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local screen = staging:get_screen()
  scene:add(staging:get_pi_creatures())
  staging:student_says("Um, yeah, I'll stick \\\\ with graphs thanks", { target_mode = 'sassy' })
  staging.teacher:change_mode('guilty')
  staging:play_student_changes({ 'sad', 'sassy', 'hesitant' })
  scene:wait(2)
  staging.teacher:change_mode('raise_right_hand')
  staging:remove_bubbles()
  staging:play_student_changes({ 'confused', 'confused', 'confused' }, { look_at = screen })
  scene:wait(3)
  scene:section('Flex those conceptual muscles', { source = 824 })
  staging:teacher_says('You must flex those \\\\ conceptual muscles')
  staging:play_student_changes({ 'thinking', 'thinking', 'thinking' }, { look_at = staging.teacher.eyes })
  scene:wait(3)
end
