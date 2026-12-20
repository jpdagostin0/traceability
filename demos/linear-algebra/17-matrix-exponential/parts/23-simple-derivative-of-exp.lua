-- SimpleDerivativeOfExp (a TeacherStudentsScene): a student thinks
-- d/dt e^{rt} = r e^{rt}, the teacher points to a screen.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('The derivative of e to the rt', { source = 931 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local s = staging:get_students()
  local s0, s1, s2 = s[1], s[2], s[3]
  local morty = staging:get_teacher()
  scene:add(staging:get_pi_creatures())
  local eq = m.Tex('{d \\over dt}', 'e^{rt}', '=', 'r', 'e^{rt}', { display = true })
  eq[4]:set_color(m.TEAL)
  local bubble = s2:get_bubble(eq:copy():set_opacity(0), { kind = 'thought' })
  eq:move_to(bubble.content)
  scene:play(s2:animate():change('pondering', eq), m.FadeIn(bubble.shape, { lag_ratio = 0.2 }))
  scene:play(m.LaggedStart(s0:animate():change('hesitant', eq), s1:animate():change('erm', eq),
    morty:animate():change('tease')), m.Write(m.VGroup(eq[1], eq[2])))
  scene:wait()
  scene:play(m.TransformFromCopy(eq[2], eq[5], { path_arc = 45 * m.DEGREES }), m.Write(eq[3]))
  scene:play(m.FadeTransform(eq[5]:copy(), eq[4], { path_arc = 90 * m.DEGREES }))
  scene:play(m.LaggedStart(s0:animate():change('thinking'), s1:animate():change('tease')))
  scene:wait(2)
  local rect = m.ScreenRectangle({ height = 3.5, fill_color = m.BLACK, fill_opacity = 1, color = m.BLUE_B, stroke_width = 2 })
  rect:to_corner(m.UR)
  scene:play(morty:animate():change('raise_right_hand', rect), m.FadeIn(rect, { shift = m.UP }))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = rect })
  scene:wait(6.5)
end
