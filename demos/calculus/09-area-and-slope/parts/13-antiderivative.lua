-- Antiderivative: the derivative of cos x is -sin x, so -cos x is an
-- antiderivative of sin x; its slopes follow the sine graph. The integral
-- is -cos(pi) - (-cos(0)) = 2, the area under the arch; divided by pi it is
-- 2/pi, the rise over run of -cos x from 0 to pi, the average of its
-- tangent slopes.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.sine'

local PI = math.pi

local function quad_smooth(t)
  return 0.25 * (math.floor(4 * t) + m.smooth((4 * t) % 1))
end

return function(scene)
  scene:section('The antiderivative of sine', { source = 331 })
  scene:clear()
  local s = S.new({ antideriv_color = m.GREEN, deriv_color = m.BLUE, riemann_rect_dx = 0.01, y_axis_label = '',
    graph_origin = m.LEFT * 4 + m.DOWN })
  local axes = s.axes
  S.setup_axes(scene, s)
  -- Antiderivative.add_x_axis_labels keeps pi and 2 pi.
  scene:remove(s.x_axis_labels[1], s.x_axis_labels[3])

  -- negate_derivative_of_cosine
  local funcs = { math.cos, function(x) return -math.cos(x) end, math.sin, function(x) return -math.sin(x) end }
  local labels = { '\\cos(x)', '-\\cos(x)', '\\sin(x)', '-\\sin(x)' }
  local x_vals = { 2 * PI, 2 * PI, 5 * PI / 2, 5 * PI / 2 }
  local vects = { m.UP, m.DOWN, m.UP, m.DOWN }
  local graphs = {}
  for i, f in ipairs(funcs) do
    local graph = axes:get_graph(f, { color = i <= 2 and s.antideriv_color or s.deriv_color })
    graph.label = axes:get_graph_label(graph, labels[i], { x_val = x_vals[i], direction = vects[i], buff = m.SMALL_BUFF })
    graphs[i] = graph
  end
  local cos, neg_cos, sin, neg_sin = graphs[1], graphs[2], graphs[3], graphs[4]
  local derivs = {}
  for _, pair in ipairs({ { '\\cos', '-\\sin' }, { '-\\cos', '\\sin' } }) do
    local deriv = m.Tex('{d(', pair[1], ')', '\\over\\,', 'dx}', '(x)', '=', pair[2], '(x)')
    deriv:set_color_by_tex(pair[1], s.antideriv_color, { substring = false })
    deriv:set_color_by_tex(pair[2], s.deriv_color, { substring = false })
    deriv:to_edge(m.UP)
    derivs[#derivs + 1] = deriv
  end
  local cos_deriv, neg_cos_deriv = derivs[1], derivs[2]
  scene:add(cos_deriv)
  for _, graph in ipairs({ cos, neg_sin }) do
    scene:play(m.Create(graph, { rate_func = m.smooth }),
      m.Write(graph.label, { rate_func = m.squish_rate_func(m.smooth, 0.3, 1) }), { run_time = 2 })
    scene:wait()
  end
  scene:wait()
  scene:play(m.ReplacementTransform(cos_deriv, neg_cos_deriv), m.ReplacementTransform(cos, neg_cos),
    m.ReplacementTransform(cos.label, neg_cos.label), m.ReplacementTransform(neg_sin, sin),
    m.ReplacementTransform(neg_sin.label, sin.label))
  scene:wait(2)
  local deriv = neg_cos_deriv

  -- walk_through_slopes
  scene:section('The slopes of minus cosine', { source = 355 })
  local sin_copy = axes:get_graph(math.sin, { x_range = { 0, 2 * PI }, color = m.BLUE })
  local v_line = S.v_line(s, 0, neg_cos, { line_class = m.DashedLine, color = m.WHITE })
  local ss_group = axes:get_secant_slope_group(0, neg_cos, { dx = 0.001, secant_line_color = m.YELLOW })
  scene:play(sin:animate():fade(0.6), sin.label:animate():fade(0.6))
  scene:wait()
  scene:play(m.Create(ss_group.dx_line), m.Create(ss_group.df_line), m.Create(ss_group.secant_line),
    { run_time = 2 })
  scene:play(m.SecantSlopeGroupChange(ss_group, { target_x = 2 * PI, run_time = 20, rate_func = quad_smooth }),
    m.Create(sin_copy, { run_time = 20, rate_func = quad_smooth }),
    S.v_line_change(s, v_line, 2 * PI, { graph = sin_copy, run_time = 20, rate_func = quad_smooth }))
  scene:play(m.FadeOut(ss_group), m.FadeOut(v_line), m.FadeOut(sin_copy))
  scene:wait()

  -- apply_ftoc
  scene:section('Evaluating the integral', { source = 377 })
  local integral = m.Tex('\\int', '^\\pi', '_0', '\\sin(x)', '\\,dx')
  local rhs = m.Tex('=', '\\big(', '-\\cos', '(', '\\pi', ')', '\\big)', '-', '\\big(', '-\\cos', '(', '0', ')', '\\big)')
  rhs:next_to(integral, m.RIGHT)
  local equation = m.VGroup(integral, rhs)
  equation:to_corner(m.UR, m.MED_SMALL_BUFF)
  local start_pi, end_pi = integral:get_part_by_tex('\\pi'), rhs:get_part_by_tex('\\pi')
  local start_zero, end_zero = integral:get_part_by_tex('0'), rhs:get_part_by_tex('0')
  for _, tex_mob in ipairs({ integral, rhs }) do
    tex_mob:set_color_by_tex('sin', s.deriv_color)
    tex_mob:set_color_by_tex('cos', s.antideriv_color)
    tex_mob:set_color_by_tex('0', m.YELLOW)
    tex_mob:set_color_by_tex('\\pi', m.YELLOW)
  end
  local deriv_target = deriv:copy():scale(0.5):center():to_edge(m.LEFT, m.MED_SMALL_BUFF):shift(m.UP)
  scene:play(m.Write(integral), m.Transform(deriv, deriv_target))
  scene:wait()
  local rest = m.VGroup()
  for _, part in ipairs(rhs.submobjects) do
    if part ~= end_pi and part ~= end_zero then rest:add(part) end
  end
  scene:play(m.FadeIn(rest, { lag_ratio = 0.5, run_time = 2 }))
  scene:wait()
  for _, pair in ipairs({ { start_pi, end_pi }, { start_zero, end_zero } }) do
    scene:play(m.ReplacementTransform(pair[1]:copy(), pair[2], { path_arc = PI / 6, run_time = 2 }))
    scene:wait()
  end

  -- show_difference_in_antiderivative
  scene:section('A change in height of 2', { source = 389 })
  local pi_point, zero_point = axes:i2gp(s.bounds[2], neg_cos), axes:i2gp(s.bounds[1], neg_cos)
  local interim_point = m.vec(pi_point[1], zero_point[2], 0)
  local pi_dot, zero_dot = m.Dot(pi_point, { color = m.YELLOW }), m.Dot(zero_point, { color = m.YELLOW })
  local diff_v_line = m.DashedLine(pi_point, interim_point)
  local h_line = m.DashedLine(interim_point, zero_point)
  local v_line_brace = m.Brace(diff_v_line, m.RIGHT)
  local two_height_label = v_line_brace:get_text('$2$')
  two_height_label:add_background_rectangle()
  local pi = s.x_axis_labels[2]
  local cos_tex = rhs:get_part_by_tex('cos')
  scene:play(m.ReplacementTransform(cos_tex:copy(), pi_dot))
  scene:wait()
  local moving_dot = pi_dot:copy()
  scene:play(m.Create(diff_v_line), pi:animate():shift((m.LEFT + m.UP) * (0.8 * pi:get_width())),
    moving_dot:animate():move_to(interim_point))
  scene:play(m.Create(h_line), m.ReplacementTransform(moving_dot, zero_dot))
  scene:play(m.GrowFromCenter(v_line_brace))
  scene:wait(2)
  scene:play(m.Write(two_height_label))
  scene:wait(2)

  -- comment_on_area
  scene:section('The area is 2', { source = 401 })
  local rects = axes:get_riemann_rectangles(sin, { dx = s.riemann_rect_dx, stroke_width = 0, fill_opacity = 0.7,
    x_min = s.bounds[1], x_max = s.bounds[2] })
  local area_two = m.Tex('2'):replace(two_height_label)
  scene:play(m.Write(rects))
  scene:wait()
  scene:play(area_two:animate():move_to(rects))
  scene:wait(2)

  -- divide_by_pi
  scene:section('Dividing by pi', { source = 408 })
  local equals = rhs[1]
  local rhs_without_eq = m.VGroup(unpack(rhs.submobjects, 2))
  local frac_lines = m.VGroup()
  for _, mob in ipairs({ integral, rhs_without_eq }) do
    local line = m.Line(m.LEFT, m.RIGHT, { color = m.WHITE, stroke_width = 3 })
    line:set_width(mob:get_width()):move_to(mob)
    frac_lines:add(line)
  end
  frac_lines:shift(m.DOWN * (integral:get_height() / 2 + m.SMALL_BUFF))
  local pi_minus_zeros = m.VGroup()
  for _, line in ipairs(frac_lines.submobjects) do
    local t = m.Tex('\\pi', '-', '0'):next_to(line, m.DOWN)
    t:set_color_by_tex('pi', m.YELLOW)
    t:set_color_by_tex('0', m.YELLOW)
    pi_minus_zeros:add(t)
  end
  local answer = m.Tex(' = \\frac{2}{\\pi}')
  answer:next_to(frac_lines, m.RIGHT)
  answer:shift_onto_screen()
  scene:play(equals:animate():next_to(frac_lines[1], m.RIGHT),
    rhs_without_eq:animate():next_to(frac_lines[2], m.UP), m.Write(frac_lines))
  local first = {}
  for _, tex in ipairs({ '\\pi', '0' }) do
    first[#first + 1] = m.ReplacementTransform(integral:get_part_by_tex(tex):copy(), pi_minus_zeros[1]:get_part_by_tex(tex))
  end
  first[#first + 1] = m.Write(pi_minus_zeros[1]:get_part_by_tex('-'))
  scene:play(unpack(first))
  local second = {}
  for _, tex in ipairs({ '\\pi', '-', '0' }) do
    second[#second + 1] = m.ReplacementTransform(rhs:get_part_by_tex(tex, { substring = false }):copy(),
      pi_minus_zeros[2]:get_part_by_tex(tex))
  end
  scene:play(unpack(second))
  scene:wait(2)
  local full_equation = m.VGroup(integral, frac_lines, rhs, pi_minus_zeros)
  local background_rect = m.BackgroundRectangle(full_equation, { fill_opacity = 1 })
  background_rect:stretch(1.2, 2)
  full_equation:add_to_back(background_rect)
  scene:add(full_equation)
  scene:play(full_equation:animate():shift(m.LEFT * (answer:get_width() + m.MED_LARGE_BUFF)))
  scene:play(m.Write(answer))
  scene:wait()
  local antiderivative_fraction = m.VGroup(rhs_without_eq, frac_lines[2], pi_minus_zeros[2])
  local integral_fraction = m.VGroup(integral, frac_lines[1], pi_minus_zeros[1], equals)

  -- set_color_antiderivative_fraction
  scene:section('A fraction of the antiderivative', { source = 421 })
  local big_rect = m.Rectangle({ stroke_width = 0, fill_color = m.BLACK, fill_opacity = 0.75,
    width = m.FRAME_WIDTH, height = m.FRAME_HEIGHT })
  local morty = m.Mortimer():to_corner(m.DR)
  local lifted = antiderivative_fraction:copy():set_z_index(2)
  big_rect:set_z_index(1)
  morty:set_z_index(2)
  scene:add(lifted)
  scene:play(m.FadeIn(big_rect), m.FadeIn(morty))
  scene:play(morty:animate():change('raise_right_hand', lifted))
  scene:play(m.Blink(morty))
  scene:wait(2)
  scene:play(m.FadeOut(big_rect), m.FadeOut(morty))
  scene:remove(lifted)

  -- show_slope
  scene:section('Rise over run', { source = 450 })
  local slope_line = m.Line(zero_dot:get_center(), pi_dot:get_center(), { color = m.RED })
  slope_line:scale(1.2)
  local new_v_line = diff_v_line:copy():set_color(m.RED)
  local new_h_line = h_line:copy():set_color(m.RED)
  local run_pi = m.Tex('\\pi'):next_to(h_line, m.DOWN)
  scene:play(m.FadeOut(rects), m.FadeOut(area_two))
  scene:play(m.Create(new_v_line))
  scene:play(m.Create(new_h_line), m.Write(run_pi))
  scene:wait()
  scene:play(m.Create(slope_line, { run_time = 2 }))
  scene:wait()

  -- bring_back_derivative
  scene:section('Sine is the slope of minus cosine', { source = 470 })
  local deriv_corner = deriv:copy():scale(1.7):to_corner(m.UL, m.MED_LARGE_BUFF):shift(m.DOWN * m.MED_SMALL_BUFF)
  -- manim's play brings deriv to the front, over the equation's background.
  scene:add(deriv)
  scene:play(m.FadeOut(integral_fraction), m.Transform(deriv, deriv_corner))
  scene:wait()

  -- show_tangent_slope
  scene:section('The average tangent slope', { source = 479 })
  local tangent = axes:get_secant_slope_group(0, neg_cos, { dx = 0.001, secant_line_color = m.YELLOW,
    secant_line_length = 4 })
  scene:play(m.Create(tangent.dx_line), m.Create(tangent.df_line), m.Create(tangent.secant_line), { run_time = 2 })
  for _ = 1, 2 do
    for _, x in ipairs({ s.bounds[2], s.bounds[1] }) do
      scene:play(m.SecantSlopeGroupChange(tangent, { target_x = x, run_time = 6 }))
    end
  end
end
