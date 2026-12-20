-- AskAboutComputation: "how do you compute div and curl?"; the teacher
-- points to his Khan Academy work. A TeacherStudentsScene: the pi
-- creatures are stand-ins (see manim/creatures.lua).
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('How to compute them', { source = 619 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher = staging:get_teacher()
  scene:add(staging:get_pi_creatures())
  staging:student_says(m.TexText('Sure, but how do you \\\\ \\textit{compute} \\textbf{div} and \\textbf{curl}?'),
    { target_mode = 'sassy' })
  teacher:change_mode('guilty')
  staging:play_student_changes({ 'confused', 'sassy', 'angry' })
  scene:wait()
  staging:teacher_says(m.TexText('Are you familiar \\\\ with my work \\\\ at Khan Academy?'),
    { target_mode = 'speaking' })
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = staging:get_screen() })
  scene:wait(5)
end
