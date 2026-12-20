-- DualityReview: a quick duality review (stand-in pi creatures).
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Quick duality review', { source = 122 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local words = m.TexText('Quick', 'duality', 'review', { arg_separator = ' ' })
  words[2]:set_color_by_gradient(m.BLUE, m.YELLOW)
  staging:teacher_says(words, { target_mode = 'surprised' })
  staging:play_student_changes({ 'pondering' })
  staging:blink()
  staging:blink(staging:get_students()[2])
end
