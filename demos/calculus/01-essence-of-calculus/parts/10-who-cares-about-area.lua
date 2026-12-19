-- WhoCaresAboutArea: a student objects, and the teacher points to why
-- areas matter. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Who cares about area?', { source = 655 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local point = m.RIGHT * 2 + m.UP * 3
  staging:student_says('Who cares!?!', { target_mode = 'angry' })
  scene:play(staging:get_teacher():animate():change_mode('guilty'))
  scene:wait()
  staging:remove_bubbles()
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = point })
  staging:look_at(point, { who = { staging:get_teacher() } })
  scene:wait(3)
end
