-- MPIsSolvingCharPoly: the mean-product formula solves the same problem as
-- det(A - lambda I) = 0.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'The same problem as the characteristic polynomial', 625)
  local staging = m.TeacherStudents(scene)
  local teacher = staging.teacher
  scene:add(staging:get_pi_creatures())
  local formula = m.Tex(C.M .. ' \\pm \\sqrt{\\,' .. C.M .. '^2 - ' .. C.P .. '}', { font_size = 72 })
  local char_poly = C.get_det_mod_mat(C.get_mod_mat({ { 'a', 'b' }, { 'c', 'd' } }))
  local eq0 = m.Tex('=0')
  eq0:next_to(char_poly, m.RIGHT, m.SMALL_BUFF)
  char_poly:add(eq0)
  char_poly:move_to(staging:get_hold_up_spot(), m.DOWN)
  char_poly:shift_onto_screen()
  local arrow = m.Arrow(m.RIGHT, m.LEFT)
  arrow:next_to(char_poly, m.LEFT)
  staging:teacher_holds_up(formula)
  staging:play_student_changes({ 'happy', 'thinking', 'tease' }, { look_at = formula })
  scene:wait()
  local target = formula:copy()
  target:next_to(arrow, m.LEFT)
  scene:play(teacher:animate():change('hooray', char_poly), m.Transform(formula, target),
    m.FadeIn(char_poly, { shift = 0.5 * m.UP }))
  scene:play(m.GrowArrow(arrow))
  staging:play_student_changes({ 'erm', 'pondering', 'pondering' }, { look_at = char_poly })
  scene:wait(3)
end
