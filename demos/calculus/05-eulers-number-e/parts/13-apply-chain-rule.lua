-- ApplyChainRule: the derivative of e^(3t) by the chain rule is
-- 3 e^(3t). A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('The chain rule', { source = 528 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher = staging:get_teacher()
  scene:add(staging:get_pi_creatures())
  local eq = m.Tex('{d(', 'e^', '{3', 't}', ')', '\\over', 'dt}', '=', '3', 'e^', '{3', 't}')
  eq:next_to(teacher, m.UL)
  eq:shift(m.UP)
  eq:set_color_by_tex('3', m.BLUE)
  local deriv = m.VGroup(eq[1], eq[2], eq[3], eq[4], eq[5], eq[6], eq[7])
  local exponent = m.VGroup(eq[11], eq[12])
  local circle = m.Circle({ color = m.YELLOW })
  circle:replace(exponent, { stretch = true })
  circle:scale(1.5)

  staging:teacher_says('Think of the \\\\ chain rule')
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  local bubble = staging.bubbles[teacher]
  staging.bubbles[teacher] = nil
  scene:play(m.Write(deriv), m.FadeOut(bubble), teacher:animate():change_mode('raise_right_hand'))
  scene:wait(2)
  scene:play(m.TransformFromCopy(eq[2], eq[10], { path_arc = -math.pi, run_time = 2 }),
    m.TransformFromCopy(eq[3], eq[11], { path_arc = -math.pi, run_time = 2 }),
    m.TransformFromCopy(eq[4], eq[12], { path_arc = -math.pi, run_time = 2 }),
    m.Write(eq[8]))
  scene:play(teacher:animate():change_mode('happy'))
  scene:wait()
  scene:play(m.Create(circle))
  scene:play(m.TransformFromCopy(eq[11], eq[9]))
  scene:play(m.FadeOut(circle))
  scene:wait(3)
end
