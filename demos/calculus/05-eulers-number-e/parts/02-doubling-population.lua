-- DoublingPopulation: 2^t as a population of pi creatures doubling every
-- day, better thought of as its mass M(t); the growth over a full day
-- equals the population at its start, which is tempting but not the
-- derivative: that needs (2^(t + dt) - 2^t) / dt for a tiny dt.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = require 'parts.population'

local YELLOW, GREEN = m.YELLOW, m.GREEN

local function introduce_expression(scene, p)
  local f_t = m.Tex('f(', 't', ')', '=', '2^', 't')
  local P_t = m.Tex('P(', 't', ')', '=', '2^', 't')
  local M_t = m.Tex('M(', 't', ')', '=', '2^', 't')
  for _, f in ipairs({ f_t, P_t, M_t }) do
    f:scale(1.2)
    f:to_corner(m.UL)
    f[2]:set_color(P.time_color)
    f[6]:set_color(P.time_color)
  end
  local f_x = m.Tex('f(', 'x', ')', '=', '2^', 'x'):scale(1.2):to_corner(m.UL)

  local t_expression = m.Tex('t', '=', '\\text{Time (in days)}')
  t_expression:to_corner(m.UR)
  t_expression[1]:set_color(P.time_color)

  local pop_brace, mass_brace = m.Brace(m.VGroup(P_t[1], P_t[2], P_t[3]), m.DOWN),
    m.Brace(m.VGroup(M_t[1], M_t[2], M_t[3]), m.DOWN)
  for _, pair in ipairs({ { pop_brace, 'size' }, { mass_brace, 'mass' } }) do
    local text = pair[1]:get_text('Population ' .. pair[2])
    text:to_edge(m.LEFT)
    pair[1].label = text
  end

  scene:play(m.Write(f_x))
  scene:wait()
  scene:play(m.Transform(f_x, f_t), m.FadeIn(t_expression, { run_time = 2, lag_ratio = 0.5 }))
  scene:play(m.Transform(f_x, P_t))
  scene:play(m.GrowFromCenter(pop_brace), m.Write(pop_brace.label, { run_time = 2 }))
  scene:wait(2)

  p.func, p.pop_brace, p.t_expression = f_x, pop_brace, t_expression
  p.time_mob = t_expression[3]
  p.mass_function, p.mass_brace = M_t, mass_brace
end

-- The video cuts in small GraphOfTwoToT renders at the lower left (an edit
-- over this scene): the plain graph while the mass doubles, then the
-- one-day secant from t = 3 while asking about day 3 to 4.
local function small_graph(with_secant)
  local axes = m.GraphAxes({
    x_axis_label = with_secant and '$t$' or '', y_axis_label = '', x_labeled_nums = { 1, 2, 3, 4, 5, 6 },
    y_labeled_nums = with_secant and { 8, 16, 24 } or { 8, 16, 24, 32 }, x_max = 6, y_min = 0,
    y_max = with_secant and 24 or 32, y_tick_frequency = 2, graph_origin = m.DOWN * 2.5 + m.LEFT * 5,
  })
  local graph = axes:get_graph(function(t) return 2 ^ t end,
    { color = m.BLUE_C, x_range = { -1, with_secant and 4.6 or 5 } })
  local group = m.VGroup(axes, graph)
  local ss
  if with_secant then
    ss = axes:get_secant_slope_group(3, graph, { dx = 1, df_label = 'dM', dx_label = 'dt',
      dx_line_color = GREEN, df_line_color = m.BLUE_C, secant_line_color = m.RED, secant_line_length = 6 })
    group:add(ss)
  end
  group:set_width(with_secant and 4.4 or 3.6)
  group:to_corner(m.DL, m.MED_LARGE_BUFF)
  return group, axes, graph, ss
end

local function introduce_pi_creatures(scene, p)
  local num_start_days = 4
  P.reset(scene, p)
  for _ = 1, num_start_days do P.let_one_day_pass(scene, p) end
  scene:wait()
  scene:play(m.Transform(p.func, p.mass_function), m.Transform(p.pop_brace, p.mass_brace),
    m.Transform(p.pop_brace.label, p.mass_brace.label))
  scene:wait()
  local inset, inset_axes, inset_graph = small_graph(false)
  scene:play(m.FadeIn(inset_axes), m.Create(inset_graph, { run_time = 2 }))
  for _ = 1, p.num_days - num_start_days do
    P.let_one_day_pass(scene, p)
    scene:wait()
  end
  local blinks = {}
  for i = 1, p.n_on do blinks[#blinks + 1] = m.Blink(p.creatures[i]) end
  scene:play(unpack(blinks))
  scene:wait()
  scene:play(m.FadeOut(inset))
end

local function count_through_days(scene, p)
  P.reset(scene, p)
  local brace = P.population_size_descriptor(p)
  scene:play(m.GrowFromCenter(brace))
  scene:wait()
  for _ = 1, 3 do
    P.let_one_day_pass(scene, p)
    scene:play(m.Transform(brace, P.population_size_descriptor(p)))
    scene:wait()
  end
  p.population_size_descriptor = brace
end

local function ask_about_dM_dt(scene, p)
  local q = m.Tex('{dM', '\\over dt}', '=', '???')
  q:next_to(p.func, m.DOWN, m.LARGE_BUFF)
  q:to_edge(m.LEFT)
  scene:play(m.FadeOut(p.pop_brace), m.FadeOut(p.pop_brace.label), m.Write(q))
  scene:wait(3)
  for _, mob in ipairs({ q[1], q[2] }) do
    scene:play(m.Indicate(mob))
    scene:wait()
  end
  p.dM_dt_question = q
end

local function from_day_to_day_label(p)
  local d = P.curr_day(p)
  local top = m.TexText('From day', tostring(d), 'to', tostring(d + 1), ':', { arg_separator = ' ' })
  top:set_width(4)
  top:next_to(p.func, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  top[2]:set_color(GREEN)
  local bottom = m.Tex('{' .. tostring(2 ^ d), '\\text{ creatures}', '\\over {1 \\text{ day}}}')
  bottom[1]:set_color(GREEN)
  bottom:next_to(top, m.DOWN, m.MED_LARGE_BUFF)
  return top, bottom
end

local function let_day_pass_and_highlight(scene, p, frac)
  local num_new = p.n_on
  P.let_one_day_pass(scene, p)
  local new = m.VGroup()
  for i = p.n_on - num_new + 1, p.n_on do new:add(p.creatures[i]) end
  local rect = m.Rectangle({ color = GREEN, fill_color = m.BLUE, fill_opacity = 0.3 })
  rect:replace(new, nil, true)
  rect:stretch_to_fit_height(rect:get_height() + m.MED_SMALL_BUFF)
  rect:stretch_to_fit_width(rect:get_width() + m.MED_SMALL_BUFF)
  scene:play(m.DrawBorderThenFill(rect))
  scene:play(m.Write(frac))
  scene:wait()
  return rect
end

local function growth_per_day(scene, p)
  local day_to_day, frac = from_day_to_day_label(p)
  scene:play(m.FadeOut(p.dM_dt_question), m.FadeOut(p.population_size_descriptor), m.FadeIn(day_to_day))
  local inset, inset_axes, inset_graph, ss = small_graph(true)
  scene:play(m.FadeIn(inset_axes), m.Create(inset_graph, { run_time = 2 }))
  scene:play(m.Create(ss))
  scene:wait(2)
  scene:play(m.FadeOut(inset))
  local rect = let_day_pass_and_highlight(scene, p, frac)
  for _ = 1, 2 do
    local new_day_to_day, new_frac = from_day_to_day_label(p)
    scene:play(m.FadeOut(rect), m.FadeOut(frac))
    frac = new_frac
    scene:play(m.Transform(day_to_day, new_day_to_day))
    rect = let_day_pass_and_highlight(scene, p, frac)
  end
  scene:play(m.FadeOut(rect), m.FadeOut(frac), m.FadeOut(day_to_day))
end

local function relate_growth_rate_to_pop_size(scene, p)
  local false_deriv = m.Tex('{d(2^', 't', ')', '\\over dt}', '= 2^', 't')
  local difference_eq = m.Tex('{ {2^{', 't', '+1}', '- 2^', 't', '} \\over', '1}', '= 2^', 't')
  local real_deriv = m.Tex('{ {2^{', 't', '+', 'dt', '}', '- 2^', 't', '} \\over', 'dt}', '= \\, ???')
  for _, e in ipairs({ false_deriv, difference_eq, real_deriv }) do
    e:set_color_by_tex('t', YELLOW, { substring = false })
  end
  difference_eq:set_color_by_tex('+1}', GREEN)
  difference_eq:set_color_by_tex('1}', GREEN, { substring = false })
  real_deriv:set_color_by_tex('dt', GREEN)
  real_deriv[3]:set_color(GREEN)
  local text_args = {
    { 'Tempting', '...' },
    { 'Rate of change', '\\\\ over one full day' },
    { 'Rate of change', '\\\\ in a small time' },
  }
  for k, e in ipairs({ false_deriv, difference_eq, real_deriv }) do
    e:next_to(p.func, m.DOWN, m.LARGE_BUFF, m.LEFT)
    e.brace = m.Brace(e, m.DOWN)
    e.brace_text = m.TexText(text_args[k][1], text_args[k][2])
    e.brace_text:next_to(e.brace, m.DOWN, m.SMALL_BUFF)
  end

  local new_time = m.Tex('3')
  new_time:move_to(p.time_mob, m.LEFT)
  local fading = m.VGroup()
  for i = 9, p.n_on do fading:add(p.creatures[i]) end

  scene:play(m.FadeIn(false_deriv), m.FadeIn(false_deriv.brace), m.FadeIn(false_deriv.brace_text))
  scene:wait()
  scene:play(m.Transform(p.time_mob, new_time), m.FadeOut(fading))
  p.n_on = 8
  scene:wait()
  for _ = 1, 3 do
    P.let_one_day_pass(scene, p, 2)
    scene:wait(2)
  end
  for _, e in ipairs({ difference_eq, real_deriv }) do
    e.brace_text[2]:set_color(GREEN)
    scene:play(m.Transform(false_deriv, e), m.Transform(false_deriv.brace, e.brace),
      m.Transform(false_deriv.brace_text, e.brace_text))
    scene:wait(3)
  end
  P.reset(scene, p)
  for _ = 1, p.num_days do P.let_one_day_pass(scene, p) end
  scene:wait()

  local rect = m.Rectangle({ color = YELLOW })
  rect:replace(real_deriv)
  rect:stretch_to_fit_width(rect:get_width() + m.MED_SMALL_BUFF)
  rect:stretch_to_fit_height(rect:get_height() + m.MED_SMALL_BUFF)
  scene:play(m.FadeOut(false_deriv.brace), m.FadeOut(false_deriv.brace_text))
  scene:play(m.Create(rect))
  local looks, seed = {}, 3
  for i = 1, p.n_on do
    seed = (seed * 1103515245 + 12345) % 2147483648
    local a = 0.5 * (seed % 1000) / 1000
    local pi = p.creatures[i]
    looks[#looks + 1] = pi:animate({ run_time = 2, rate_func = m.squish_rate_func(m.smooth, a, a + 0.5) })
      :change('pondering', real_deriv)
  end
  scene:play(unpack(looks))
  scene:wait(3)
end

return function(scene)
  scene:section('A doubling population', { source = 32 })
  scene:clear()
  local p = P.new()
  introduce_expression(scene, p)
  scene:section('Population mass', { source = 41 })
  introduce_pi_creatures(scene, p)
  scene:section('Counting days', { source = 66 })
  count_through_days(scene, p)
  scene:section('dM/dt?', { source = 88 })
  ask_about_dM_dt(scene, p)
  scene:section('Growth over one day', { source = 99 })
  growth_per_day(scene, p)
  scene:section('Tempting...', { source = 141 })
  relate_growth_rate_to_pop_size(scene, p)
end
