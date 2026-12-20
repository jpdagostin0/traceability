-- FormulaOutOfContext (_2019/diffyq/part4/pi_creature_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The formula alone, to horrified students.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Out of context', { source = 1210 })
  scene:clear()
  local s = m.TeacherStudents(scene)
  scene:add(s.creatures)
  local formula = m.Tex('c_{\\textcolor{' .. C.YELLOW .. '}{n}} = \\int_0^1 e^{-2\\pi i {\\textcolor{' .. C.YELLOW
    .. '}{n}} {\\textcolor{' .. C.PINK .. '}{t}}} f({\\textcolor{' .. C.PINK .. '}{t}})\\,d{\\textcolor{' .. C.PINK
    .. '}{t}}', { display = true })
  formula:scale(1.5)
  formula:next_to(s.students, m.UP, m.LARGE_BUFF)
  scene:add(formula)
  s:play_student_changes({ 'horrified', 'horrified', 'horrified' }, { look_at = formula })
  s.teacher:change_mode('tease')
  scene:play(m.Blink(s.teacher))
  scene:wait(3)
end
