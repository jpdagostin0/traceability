-- ReferenceAnalyticContinuation: the teacher names it, analytic
-- continuation, while the students ponder.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_supplements.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('Analytic continuation', { source = 1243 })
  scene:clear()
  L.flat(scene)
  local staging = m.TeacherStudents(scene)
  local morty = staging:get_teacher()
  scene:add(staging:get_pi_creatures())
  local words = m.Text('Analytic\nContinuation', { font_size = 60 }):next_to(morty, m.UP, m.LARGE_BUFF)
  words:set_x(morty:get_left()[1])
  words:shift_onto_screen()
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = words })
  scene:play(m.Write(words))
  scene:wait(8)
  staging:play_student_changes({ 'erm', 'thinking', 'pondering' }, { look_at = 3 * m.UP })
  scene:wait(8)
  staging:play_student_changes({ 'pondering', 'tease', 'thinking' }, { look_at = words })
  scene:wait(6)
end
