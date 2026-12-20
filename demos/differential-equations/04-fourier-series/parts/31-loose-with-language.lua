-- LooseWithLanguage (_2019/diffyq/part4/pi_creature_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- "Complex number" and "vector", used loosely as one.
local m = require 'manim'

return function(scene)
  scene:section('Loose with language', { source = 838 })
  scene:clear()
  local s = m.TeacherStudents(scene)
  scene:add(s.creatures)
  local terms = m.VGroup(m.TexText('“Complex number”'):set_color(m.YELLOW), m.TexText('“Vector”'):set_color(m.BLUE))
  terms:scale(1.5)
  terms:arrange(m.DOWN, m.LARGE_BUFF)
  terms:to_edge(m.UP)
  terms:set_x(s.students:get_center()[1])
  s:teacher_says('Loose with\\\\language', { run_time = 2 })
  scene:play(m.FadeIn(terms[2], { shift = m.DOWN }))
  s:play_student_changes({ 'thinking', 'pondering', 'erm' }, { look_at = terms })
  scene:play(m.FadeInFromDown(terms[1]))
  local a, b = terms[1]:get_center(), terms[2]:get_center()
  scene:play(terms[1]:animate():move_to(b), terms[2]:animate():move_to(a))
  scene:wait(1)
end
