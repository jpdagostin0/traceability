-- ReflectOnQuadraticApproximation: cos(0.1) from the quadratic, 0.995,
-- against the true value. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('cos(0.1) is about 0.995', { source = 323 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local function approx(s)
    local t = m.Tex('\\cos(', s, ')', '\\approx', '1 - \\frac{1}{2}', '(', s, ')', '^2')
    t:next_to(staging.students, m.UP, 2)
    return t
  end
  local approx_at_x, approx_at_point = approx('x'), approx('0.1')
  local approx_rhs = m.Tex('=', '0.995')
  approx_rhs:next_to(approx_at_point, m.RIGHT)
  local real_result = m.Tex('\\cos(', '0.1', ')', '=', string.format('%.7f\\dots', math.cos(0.1)))
  real_result:shift(approx_rhs[1]:get_center() - real_result[4]:get_center())
  for _, mob in ipairs({ approx_at_point, real_result }) do
    mob[2]:set_color(m.YELLOW)
  end
  approx_at_point[7]:set_color(m.YELLOW)
  real_result:set_fill(nil, 0)
  local teacher = staging:get_teacher()
  scene:play(m.Write(approx_at_x, { run_time = 2 }), teacher:animate():change('raise_right_hand', approx_at_x))
  scene:wait(2)
  scene:play(m.ReplacementTransform(approx_at_x, approx_at_point))
  scene:wait()
  scene:play(m.Write(approx_rhs))
  scene:wait(2)
  scene:play(real_result:animate():shift(1.5 * m.DOWN):set_fill(nil, 1))
  staging:play_student_changes({ 'hooray', 'hooray', 'hooray' }, { look_at = real_result })
  scene:wait(2)
  scene:play(m.FadeOut(approx_at_point), m.FadeOut(approx_rhs), m.FadeOut(real_result))
  staging:play_student_changes({ 'plain', 'plain', 'plain' })
end
