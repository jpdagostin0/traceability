-- RelatedRatesExample: a 5 m ladder slides down a wall, its top dropping at
-- 1 m/s; x(t)^2 + y(t)^2 = 5^2 holds at all times, so its derivative
-- 2x dx/dt + 2y dy/dt is 0, which gives dx/dt = 4/3 at the start.
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (_2017/eoc/chapter6.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.ladder'
local PI = math.pi

return function(scene)
  scene:section('A related rates problem', { source = 196.6 })
  scene:clear()
  local st = L.new()

  -- introduce_ladder
  local ladder, wall = L.introduce_ladder(scene, st)
  scene:play(m.ShowCreation(ladder, { run_time = 2 }))
  scene:wait()
  scene:play(m.DrawBorderThenFill(wall), m.Transform(ladder, st.target), { run_time = 2 })
  scene:wait()

  -- write_related_rates
  local related_rates_words = m.TexText('Related rates')
  related_rates_words:to_corner(m.UR)
  scene:play(m.Write(related_rates_words))
  scene:wait()

  scene:section('A sliding ladder', { source = 206.3 })
  L.measure_ladder(scene, st)

  -- slide_ladder
  scene:section('How fast does the bottom move?', { source = 219.6 })
  local x_line, y_line = st.x_and_y_lines[1], st.x_and_y_lines[2]
  local down_arrow = m.Arrow(m.ORIGIN, m.DOWN, { color = m.YELLOW, buff = 0 })
  local left_arrow = m.Arrow(m.ORIGIN, m.LEFT, { color = m.YELLOW, buff = 0 })
  down_arrow:shift(y_line:get_start() + m.RIGHT * m.MED_SMALL_BUFF)
  left_arrow:shift(x_line:get_start() + m.DOWN * m.SMALL_BUFF)
  local speed_label = m.Tex('1 \\frac{\\text{m}}{\\text{s}}')
  speed_label:next_to(down_arrow, m.RIGHT, m.SMALL_BUFF)
  local q_marks = m.Tex('???')
  q_marks:next_to(left_arrow, m.DOWN, m.SMALL_BUFF)

  scene:play(m.ShowCreation(down_arrow))
  scene:play(m.Write(speed_label))
  L.let_ladder_fall(scene, st)
  scene:wait()
  L.reset_ladder(scene, st)
  scene:play(m.ShowCreation(left_arrow))
  scene:play(m.Write(q_marks))
  scene:wait()
  L.let_ladder_fall(scene, st)
  scene:wait()
  L.reset_ladder(scene, st)
  scene:wait()
  st.dy_arrow, st.dy_label, st.dx_arrow, st.dx_label = down_arrow, speed_label, left_arrow, q_marks

  -- ponder_question
  scene:section('Ponder the question', { source = 235.0 })
  local randy = m.Randolph({ mode = 'pondering' })
  randy:to_corner(m.DR)
  randy:look(m.LEFT)
  scene:play(m.FadeIn(randy))
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(randy:animate():change('confused', st.ladder:get_top()))
  scene:play(randy:animate():look_at(st.ladder:get_bottom()))
  scene:play(randy:animate():look_at(st.ladder:get_top()))
  scene:play(m.Blink(randy))
  scene:wait()
  scene:play(m.PiCreatureSays(randy, 'Give names'))
  scene:play(m.Blink(randy))
  scene:play(m.FadeOut(randy), m.FadeOut(randy.bubble))

  -- write_equation
  scene:section('Give names: x(t) and y(t)', { source = 256.8 })
  st.x_and_y_labels = L.get_x_and_y_labels(st.x_and_y_lines)
  local x_label, y_label = st.x_and_y_labels[1], st.x_and_y_labels[2]
  local equation = m.Tex('x(t)', '^2', '+', 'y(t)', '^2', '=', '5^2')
  equation[1]:set_color(m.GREEN)
  equation[4]:set_color(m.RED)
  equation:next_to(related_rates_words, m.DOWN, m.MED_LARGE_BUFF)
  equation:to_edge(m.RIGHT, m.LARGE_BUFF)

  scene:play(m.Write(y_label))
  scene:wait()
  local small = function(t) return 0.2 * m.there_and_back(t) end
  L.let_ladder_fall(scene, st, { rate_func = small, run_time = 3, added_anims = {
    m.UpdateFromAlphaFunc(y_label, function(l, t) l:shift(m.DOWN * (st.start_y / 2) * t) end,
      { rate_func = small, run_time = 3 }),
  } })
  scene:play(m.FocusOn(x_label))
  scene:play(m.Write(x_label))
  scene:wait(2)
  scene:play(m.ReplacementTransform(x_label:copy(), equation[1]),
    m.ReplacementTransform(y_label:copy(), equation[4]),
    m.Write(m.VGroup(equation[2], equation[3], equation[5], equation[6], equation[7])))
  scene:wait(2)
  L.let_ladder_fall(scene, st, { labels = true, rate_func = m.there_and_back, run_time = 6 })
  scene:wait()

  -- isolate_x_of_t
  scene:section('Solve for x(t)?', { source = 290.3 })
  local alt_equation = m.Tex('x(t)', '=', '\\big(5^2', '-', 'y(t)', '^2 \\big)', '^{1/2}')
  alt_equation[1]:set_color(m.GREEN)
  alt_equation[5]:set_color(m.RED)
  alt_equation:next_to(equation, m.DOWN, m.MED_LARGE_BUFF)
  alt_equation:to_edge(m.RIGHT)

  local randy2 = m.Randolph()
  randy2:next_to(alt_equation, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  randy2:look_at(alt_equation)

  local find_dx_dt = m.Tex('\\text{Find } \\,', '{dx', '\\over', 'dt}')
  find_dx_dt:next_to(randy2, m.RIGHT, nil, m.UP)
  m.VGroup(find_dx_dt[2], find_dx_dt[3], find_dx_dt[4]):set_color(m.GREEN)

  scene:play(m.FadeIn(randy2))
  local anims = { randy2:animate():change('raise_right_hand', alt_equation) }
  for i, j in ipairs({ 0, 6, 3, 4, 5, 1, 2 }) do
    anims[#anims + 1] = m.ReplacementTransform(equation[i]:copy(), alt_equation[j + 1], {
      path_arc = PI / 2, run_time = 3, rate_func = m.squish_rate_func(m.smooth, j / 12, (j + 6) / 12),
    })
  end
  scene:play(unpack(anims))
  scene:play(m.Blink(randy2))
  scene:wait()
  scene:play(m.Write(find_dx_dt), randy2:animate():change('pondering', find_dx_dt))
  L.let_ladder_fall(scene, st, { labels = true, run_time = 8, rate_func = m.there_and_back })
  scene:play(m.FadeOut(randy2), m.FadeOut(find_dx_dt), m.FadeOut(alt_equation))
  scene:wait()

  -- discuss_lhs_as_function
  scene:section('A function of time', { source = 317.3 })
  local lhs = m.VGroup(equation[1], equation[2], equation[3], equation[4], equation[5])
  local brace = m.Brace(lhs, m.DOWN)
  local function_of_time = brace:get_text('Function of time')
  local constant_words = m.TexText('that happens to', 'be constant', { color = m.YELLOW })
  constant_words[2]:next_to(constant_words[1], m.DOWN, m.SMALL_BUFF)
  constant_words:next_to(function_of_time, m.DOWN)

  -- d(x(t)^2 + y(t)^2)/dt: the scaffold is written, the inside is the left
  -- side moved in.
  local derivative = m.Tex('{d\\big(', 'x(t)', '^2', '+', 'y(t)', '^2', '\\big)', '\\over', 'dt}')
  derivative:next_to(equation, m.DOWN, m.MED_LARGE_BUFF)
  derivative:shift(m.RIGHT * (equation[1]:get_center()[1] - derivative[2]:get_center()[1]))
  local derivative_interior = m.VGroup(derivative[2], derivative[3], derivative[4], derivative[5], derivative[6])
  local derivative_scaffold = m.VGroup(derivative[1], derivative[7], derivative[8], derivative[9])

  scene:play(m.GrowFromCenter(brace), m.Write(function_of_time))
  scene:wait()
  scene:play(m.Write(constant_words))
  L.let_ladder_fall(scene, st, { labels = true, run_time = 6,
    rate_func = function(t) return 0.5 * m.there_and_back(t) end })
  scene:wait()
  scene:play(m.FadeOut(brace), m.FadeOut(constant_words), m.FadeOut(function_of_time))
  scene:play(m.ReplacementTransform(lhs:copy(), derivative_interior), m.Write(derivative_scaffold))
  scene:wait()

  -- let_dt_pass
  scene:section('Let dt seconds pass', { source = 336.1 })
  local dt_words = m.TexText('After', ' $dt$', ' seconds...')
  dt_words:to_corner(m.UL)
  local dt = dt_words[2]
  dt:set_color(m.YELLOW)
  local dt_brace = m.Brace(dt, m.DOWN)
  local dt_brace_text = dt_brace:get_text('Think 0.01', { color = m.YELLOW })

  local shadow_ladder = st.ladder:copy()
  shadow_ladder:fade(0.5)
  local y_top = st.x_and_y_lines[2]:get_start()
  local x_left = st.x_and_y_lines[1]:get_start()

  scene:play(m.Write(dt_words, { run_time = 2 }))
  scene:play(m.GrowFromCenter(dt_brace), m.Write(dt_brace_text, { run_time = 2 }))
  scene:play(m.FadeOut(st.dy_arrow), m.FadeOut(st.dy_label), m.FadeOut(st.dx_arrow), m.FadeOut(st.dx_label))
  scene:add(shadow_ladder)
  L.let_ladder_fall(scene, st, { labels = true, run_time = 1,
    rate_func = function(t) return 0.1 * m.smooth(t) end })

  local new_y_top = st.x_and_y_lines[2]:get_start()
  local new_x_left = st.x_and_y_lines[1]:get_start()
  local dy_line = m.Line(y_top, new_y_top, { color = m.YELLOW })
  local dy_brace = m.Brace(dy_line, m.RIGHT)
  local dy_label = dy_brace:get_text('$dy$', { color = m.RED })
  local dx_line = m.Line(x_left, new_x_left, { color = m.YELLOW })
  local dx_brace = m.Brace(dx_line, m.DOWN)
  local dx_label = dx_brace:get_text('$dx$', { color = m.GREEN })
  for _, g in ipairs({ { dy_line, dy_brace, dy_label }, { dx_line, dx_brace, dx_label } }) do
    scene:play(m.ShowCreation(g[1]), m.GrowFromCenter(g[2]), m.Write(g[3]), { run_time = 1 })
  end
  scene:wait()
  scene:play(m.Indicate(derivative_interior))
  scene:wait()
  local dy_group = m.VGroup(dy_line, dy_brace, dy_label)
  local dx_group = m.VGroup(dx_line, dx_brace, dx_label)

  -- take_derivative_of_rhs
  scene:section('The right side does not change', { source = 353.0 })
  local equals_zero = m.Tex('= 0')
  equals_zero:next_to(derivative)
  local rhs = equation[7]
  scene:play(m.Write(equals_zero))
  scene:wait()
  scene:play(m.FocusOn(rhs))
  scene:play(m.Indicate(rhs))
  scene:wait()
  L.reset_ladder(scene, st, { labels = true, rate_func = m.there_and_back, run_time = 3 })
  scene:wait()

  -- take_derivative_of_lhs
  scene:section('Differentiate the left side', { source = 363.1 })
  local eq_in = derivative_interior
  local equals_zero_copy = equals_zero:copy()
  local lhs_derivative = m.Tex('2', 'x(t)', '{dx', '\\over', 'dt}', '+', '2', 'y(t)', '{dy', '\\over', 'dt}')
  lhs_derivative[2]:set_color(m.GREEN)
  lhs_derivative[3]:set_color(m.GREEN)
  lhs_derivative[8]:set_color(m.RED)
  lhs_derivative[9]:set_color(m.RED)
  lhs_derivative:next_to(derivative_scaffold, m.DOWN, m.MED_LARGE_BUFF, m.RIGHT)
  equals_zero_copy:next_to(lhs_derivative, m.RIGHT)
  local dx_dt = m.VGroup(lhs_derivative[3], lhs_derivative[4], lhs_derivative[5])
  local dy_dt = m.VGroup(lhs_derivative[9], lhs_derivative[10], lhs_derivative[11])

  local function perform_replacement(pairs)
    local list = {}
    for _, pr in ipairs(pairs) do
      list[#list + 1] = m.ReplacementTransform(eq_in[pr[1]]:copy(), lhs_derivative[pr[2]],
        { path_arc = PI / 2, run_time = 2 })
    end
    scene:play(unpack(list))
  end
  perform_replacement({ { 1, 2 }, { 2, 1 } })
  scene:play(m.Write(dx_dt))
  scene:wait()
  scene:play(m.Indicate(m.VGroup(lhs_derivative[1], lhs_derivative[2], lhs_derivative[3]), { run_time = 2 }))
  scene:play(m.Indicate(m.VGroup(lhs_derivative[4], lhs_derivative[5])))
  scene:wait(2)
  perform_replacement({ { 3, 6 }, { 4, 8 }, { 5, 7 } })
  scene:play(m.Write(dy_dt))
  scene:wait()
  scene:play(m.FocusOn(equals_zero))
  scene:play(m.ReplacementTransform(equals_zero:copy(), equals_zero_copy))
  scene:wait(2)
  lhs_derivative:add(equals_zero_copy)

  -- bring_back_velocity_arrows
  scene:section('Bring back the rates', { source = 395.7 })
  local arrow_group = m.VGroup(st.dy_arrow, st.dy_label, st.dx_arrow, st.dx_label)
  -- manim shifts 2 UP onto the faded derivative's line; the inline
  -- fractions here are shorter, so move by the actual gap instead.
  local rise = derivative:get_center()[2] - lhs_derivative:get_center()[2]
  L.reset_ladder(scene, st, { labels = true, added_anims = {
    m.FadeOut(m.VGroup(dx_group, dy_group)), m.FadeOut(derivative), m.FadeOut(equals_zero),
    lhs_derivative:animate():shift(m.UP * rise),
  } })
  scene:remove(shadow_ladder)
  scene:play(m.FadeIn(arrow_group))
  L.let_ladder_fall(scene, st, { labels = true })
  scene:wait()
  L.reset_ladder(scene, st, { labels = true })
  scene:wait()

  -- replace_terms_in_final_form
  scene:section('Plug in the start', { source = 405.9 })
  local num_x_label, num_y_label = st.numerical_x_and_y_labels[1], st.numerical_x_and_y_labels[2]
  local new_lhs_derivative = m.Tex('2', '(3)', '{dx', '\\over', 'dt}', '+', '2', '(4)', '(-1)', '= 0')
  new_lhs_derivative[2]:set_color(m.GREEN)
  new_lhs_derivative[3]:set_color(m.GREEN)
  new_lhs_derivative[8]:set_color(m.RED)
  new_lhs_derivative:next_to(lhs_derivative, m.DOWN, m.MED_LARGE_BUFF, m.RIGHT)
  -- Old part i of the derivative (2, x, dx/dt, +, 2, y, dy/dt, = 0) and
  -- its parts here and in the new line.
  local old_parts = {
    { 1 }, { 2 }, { 3, 4, 5 }, { 6 }, { 7 }, { 8 }, { 9, 10, 11 }, { 12 },
  }
  local new_parts = {
    { 1 }, { 2 }, { 3, 4, 5 }, { 6 }, { 7 }, { 8 }, { 9 }, { 10 },
  }
  local function pick(mob, idx)
    local g = m.VGroup()
    for _, k in ipairs(idx) do g:add(mob[k]) end
    return g
  end
  local function fill_in_equation_part(...)
    local list = {}
    for _, i in ipairs({ ... }) do
      list[#list + 1] = m.ReplacementTransform(pick(lhs_derivative, old_parts[i + 1]):copy(),
        pick(new_lhs_derivative, new_parts[i + 1]), { run_time = 2 })
    end
    scene:play(unpack(list))
  end
  scene:play(m.FadeOut(y_label), m.FadeIn(num_y_label))
  fill_in_equation_part(3, 4, 5)
  scene:play(m.FadeOut(x_label), m.FadeIn(num_x_label))
  fill_in_equation_part(0, 1)
  scene:wait()
  fill_in_equation_part(6)
  scene:wait()
  fill_in_equation_part(2, 7)
  scene:wait()
  scene:wait()

  -- write_final_solution
  scene:section('dx/dt = 4/3', { source = 424.5 })
  -- dx and the 3 green, the 4 red (as the source colours the glyphs).
  local solution = m.Tex('{dx', '\\over', 'dt}', '=', '{4', '\\over', '3}')
  solution[1]:set_color(m.GREEN)
  solution[5]:set_color(m.RED)
  solution[7]:set_color(m.GREEN)
  solution:next_to(new_lhs_derivative, m.DOWN, m.MED_LARGE_BUFF, m.RIGHT)
  local box = m.Rectangle({ color = m.YELLOW })
  box:replace(solution, nil, true)
  box:scale(1.5)
  scene:play(m.Write(solution))
  scene:wait()
  scene:play(m.ShowCreation(box))
  scene:wait()
end
