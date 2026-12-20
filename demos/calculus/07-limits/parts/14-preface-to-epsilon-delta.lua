-- PrefaceToEpsilonDeltaDefinition: the (epsilon, delta) definition;
-- "Isn't that pretty technical?"; it's a glimpse of real analysis. A
-- TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('The epsilon-delta definition', { source = 481 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher, students = staging:get_teacher(), staging:get_students()
  scene:add(staging:get_pi_creatures())
  local title = m.Tex('(\\epsilon, \\delta) \\text{ definition}')
  title:next_to(teacher:get_corner(m.UL), m.UP)
  title:save_state()
  title:shift(m.DOWN)
  title:set_fill(nil, 0)

  scene:play(m.Restore(title), teacher:animate():change_mode('raise_right_hand'))
  staging:play_student_changes({ 'confused', 'confused', 'confused' })
  scene:wait()
  staging:student_says("Isn't that pretty \\\\ technical?", { target_mode = 'guilty' })
  scene:play(title:animate():to_edge(m.UP), teacher:animate():change('plain', students[2].eyes))
  staging:look_at(teacher.eyes, { who = students })
  scene:wait()
  staging:remove_bubbles()
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = m.UL * 4 })
  scene:play(teacher:animate():look_at(m.UL * 4))
  scene:wait(3)
  local words = m.TexText("It's a glimpse of\\\\", 'real analysis', { arg_separator = ' ' })
  words:set_color_by_tex('real', m.YELLOW)
  staging:teacher_says(words)
  staging:play_student_changes({ 'happy', 'happy', 'happy' })
  scene:wait(6)
end
