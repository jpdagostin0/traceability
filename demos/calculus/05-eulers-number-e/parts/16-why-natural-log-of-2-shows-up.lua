-- WhyNaturalLogOf2ShowsUp: d(e^(ct))/dt = c e^(ct); 2 = e^ln(2), so
-- 2^t = e^(ln(2) t), whose derivative is ln(2) 2^t, and ln(2) is
-- 0.6931... A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local function get_exp_C(C)
  local result = m.Tex('{d(', 'e^', '{' .. C, 't}', ')', '\\over', 'dt}', '=', C, 'e^', '{' .. C, 't}')
  result:set_color_by_tex(C, m.BLUE)
  return result
end

return function(scene)
  scene:section('e to the c t', { source = 578 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher = staging:get_teacher()
  local students = staging:get_students()
  scene:add(staging:get_pi_creatures())

  -- add_e_to_the_three_t
  local exp_c = get_exp_C('c')
  exp_c:next_to(teacher, m.UL)
  scene:play(m.FadeIn(exp_c, { run_time = 2, lag_ratio = 0.5 }), teacher:animate():change_mode('raise_right_hand'))
  scene:wait()
  staging:look_at(m.LEFT * 4 + m.UP)
  scene:wait(3)

  -- show_e_to_log_2
  scene:section('2 is e to the ln(2)', { source = 593 })
  local equation = m.Tex('2', '^t', '= e^', '{\\ln(2)', 't}')
  equation:move_to(exp_c)
  local t_group = m.VGroup(equation[2], equation[5])
  local non_t_group = m.VGroup(equation[1], equation[3], equation[4])
  local log_words = m.TexText("``$e$ to the ", '\\emph{what}', " equals 2?''")
  log_words:set_color_by_tex('what', m.BLUE)
  log_words:next_to(equation, m.UL)
  local log_words_arrow = m.Arrow(log_words:get_right(), equation[4]:get_corner(m.UL), { color = m.BLUE })
  local derivative = m.Tex('\\ln(2)', '2', '^t', '=', '\\ln(2)', 'e^', '{\\ln(2)', 't}')
  derivative:move_to(equation)
  for _, tex in ipairs({ equation, derivative }) do
    tex:set_color_by_tex('ln(2)', m.BLUE)
    tex:set_color_by_tex('t', m.YELLOW)
  end
  local derivative_arrow = m.Arrow(m.UP * 1.5, m.ORIGIN, { buff = 0, color = m.WHITE })
  derivative_arrow:next_to(derivative[4], m.UP)
  local derivative_symbol = m.TexText('Derivative')
  derivative_symbol:next_to(derivative_arrow, m.RIGHT)

  local exp_c_target = exp_c:copy()
  exp_c_target:next_to(equation, m.LEFT, 2 * m.LARGE_BUFF)
  exp_c_target:to_edge(m.UP)
  scene:play(m.Write(non_t_group), m.Transform(exp_c, exp_c_target))
  staging:play_student_changes({ 'confused', 'sassy', 'erm' })
  scene:play(m.Write(log_words), m.Create(log_words_arrow, { run_time = 2,
    rate_func = m.squish_rate_func(m.smooth, 0.5, 1) }))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = log_words })
  scene:wait(2)

  t_group:save_state()
  t_group:shift(m.UP)
  t_group:set_opacity(0)
  scene:play(m.Restore(t_group, { run_time = 2, lag_ratio = 0.5 }), teacher:animate():change_mode('speaking'))
  scene:wait(2)
  scene:play(m.FocusOn(exp_c))
  scene:play(m.Indicate(exp_c, { scale_factor = 1.05 }))
  scene:wait(2)

  scene:section('The derivative of 2^t', { source = 620 })
  scene:play(equation:animate():next_to(derivative_arrow, m.UP):shift(m.RIGHT * m.MED_SMALL_BUFF),
    m.FadeOut(m.VGroup(log_words, log_words_arrow)), teacher:animate():change_mode('raise_right_hand'))
  scene:play(m.Create(derivative_arrow), m.Write(derivative_symbol), m.Write(derivative))
  scene:wait(3)
  scene:play(teacher:animate():change_mode('happy'))
  scene:wait(2)

  local student = students[2]
  local ln = derivative[1]:copy()
  local rhs = m.Tex(string.format('=%.4f\\dots', math.log(2)))
  local ln_target = ln:copy():next_to(student, m.UL, m.MED_LARGE_BUFF)
  scene:play(m.Transform(ln, ln_target), student:animate():change_mode('raise_left_hand'))
  rhs:next_to(ln, m.RIGHT)
  scene:play(m.Write(rhs))
  scene:wait(2)
end
