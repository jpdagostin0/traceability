-- AskAboutNaturalLog: implicit differentiation finds new derivatives; the
-- derivative of e^x is e^x, but what is the derivative of ln(x)?
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (_2017/eoc/chapter6.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('New derivative formulas', { source = 753.2 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging.creatures)
  local teacher = staging:get_teacher()
  local exp_deriv = m.Tex('{d(', 'e^x', ')', '\\over', 'dx}', '=', 'e^x')
  exp_deriv[2]:set_color(m.BLUE)
  exp_deriv[7]:set_color(m.BLUE)
  local log_deriv = m.Tex('{d(', '\\ln(x)', ')', '\\over', 'dx}', '= ???')
  log_deriv[2]:set_color(m.GREEN)
  for _, deriv in ipairs({ exp_deriv, log_deriv }) do
    deriv:next_to(teacher:get_corner(m.UL), m.UP)
  end

  staging:teacher_says(m.VGroup(m.TexText('We can find'), m.TexText('new derivatives')):arrange(m.DOWN, m.SMALL_BUFF),
    { target_mode = 'hooray' })
  staging:play_student_changes({ 'happy', 'happy', 'happy' })
  teacher:change_mode('raise_right_hand')
  staging:remove_bubbles()
  scene:play(m.Write(exp_deriv))
  scene:wait()
  for _, student in ipairs(staging:get_students()) do student:change_mode('confused') end
  scene:play(m.Write(log_deriv), exp_deriv:animate():next_to(log_deriv, m.UP, m.LARGE_BUFF))
  scene:wait(3)
end
