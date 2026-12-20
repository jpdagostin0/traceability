-- TracePropertyAndComputation (a TeacherStudentsScene): what comes next,
-- det(e^{Mt}) = e^{tr(M) t}, diagonalization for easier computation, and
-- e raised to the derivative operator. Stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Next time', { source = 1581 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher = staging:get_teacher()
  scene:add(staging:get_pi_creatures())
  local hold_up_spot = teacher:get_corner(m.UL) + m.vec(-0.3, 0.6, 0)
  local tr = '\\textcolor{' .. m.interpolate_color(m.RED_B, m.RED_B, 0) .. '}{\\text{Tr}}'
  local trace_eq = m.Tex('\\text{Det}', '\\left(e^{Mt}\\right) =', 'e^{' .. tr .. '(M) t}')
  trace_eq[1]:set_color(m.GREEN_D)
  trace_eq:move_to(hold_up_spot, m.DOWN)
  trace_eq:shift_onto_screen()
  scene:play(teacher:animate():change('raise_right_hand', trace_eq), m.FadeIn(trace_eq, { shift = m.UP * 0.5 }))
  staging:play_student_changes({ 'pondering', 'confused', 'pondering' }, { look_at = trace_eq })
  scene:wait(2)
  local text = m.TexText('Diagonalization $\\rightarrow$ Easier computation')
  text:move_to(hold_up_spot, m.DOWN)
  text:shift_onto_screen()
  scene:play(trace_eq:animate():shift(m.UP), m.FadeIn(text, { shift = m.UP * 0.5 }))
  staging:look_at(text)
  scene:wait(3)
  local topics = m.VGroup(trace_eq, text)
  local exp_deriv = m.Tex('e', '{d \\over dx}')
  exp_deriv[1]:scale(2)
  exp_deriv[2]:move_to(exp_deriv[1]:get_corner(m.UR), m.DL)
  exp_deriv:move_to(hold_up_spot, m.DOWN)
  scene:play(m.FadeIn(exp_deriv, { scale = 2 }), topics:animate():scale(0.5):to_corner(m.UL),
    teacher:animate():change('tease', exp_deriv))
  staging:play_student_changes({ 'confused', 'sassy', 'angry' })
  scene:wait(6)
end
