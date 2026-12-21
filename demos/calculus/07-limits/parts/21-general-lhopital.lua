-- GeneralLHoptial: any f and g that are both 0 at x = a; zoomed in, a
-- nudge dx changes them by about df/dx(a) dx and dg/dx(a) dx, so near a
-- their ratio is about the ratio of the derivatives, exactly in the
-- limit. Then sin(x) / x at 0, the rule's name, and Bernoulli, who found
-- it (the portraits are titled cards here).
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.limit-graph'
local L = require 'parts.lhopital'

local CONFIG = {
  f_color = m.BLUE, g_color = m.YELLOW, a_value = 2.5, zoomed_rect_center_coords = { 2.55, 0 },
  zoom_factor = 15, image_height = 3,
}

local function get_frac(s, input_tex, color)
  local result = m.Tex('{f', '(', input_tex, ')', '\\over \\,', 'g', '(', input_tex, ')}')
  result:set_color_by_tex('f', s.f_color)
  result:set_color_by_tex('g', s.g_color)
  result:set_color_by_tex(input_tex, color or m.WHITE)
  result.numerator = m.VGroup(result[1], result[2], result[3], result[4])
  result.denominator = m.VGroup(result[6], result[7], result[8], result[9])
  result.over = result[5]
  return result
end

--- The nudge arrows and their labels at a for `dx`.
local function nudges(s, dx, f_graph, g_graph)
  local zs = math.min(0.75 / s.zoom_factor, 1.5 * dx)
  local z_small_buff = m.SMALL_BUFF / s.zoom_factor
  local arrows = L.nudge_arrows(s, s.a_value, dx, { f_graph, g_graph })
  local dx_label = m.Tex('dx'):scale(zs)
  dx_label:next_to(arrows.dx_arrow, m.UP, z_small_buff)
  dx_label:shift(m.RIGHT * z_small_buff)
  local labels = {}
  for i, char in ipairs({ 'f', 'g' }) do
    local arrow = arrows.graph_arrows[i]
    local label = m.Tex('\\frac{d' .. char .. '}{dx}', '(', 'a', ')', '\\,dx')
    label:scale(zs)
    label:set_color_by_tex('a', s.x_color)
    label:set_color_by_tex('frac', arrow:get_color())
    label:next_to(arrow, m.RIGHT, z_small_buff)
    labels[i] = label
  end
  return arrows.dx_arrow, dx_label, arrows.graph_arrows[1], arrows.graph_arrows[2], labels[1], labels[2]
end

return function(scene)
  scene:section('Any two functions that are 0 at a', { source = 858 })
  scene:clear()
  local s = L.setup(scene, CONFIG)
  local a = s.a_value
  local function f(x) return -0.1 * (x - a) * x * (x + 4.5) end
  local function g(x) return math.log(x - a + 1) end

  -- add_graphs
  local f_graph = G.get_graph(s, f, { color = s.f_color })
  local f_label = s.axes:get_graph_label(f_graph, 'f(x)', { x_val = 3, direction = m.RIGHT })
  local g_graph = s.axes:plot_parametric_curve(function(y) return { math.exp(y) + a - 1, y, 0 } end,
    { t_range = { s.y_min, s.y_max }, color = s.g_color })
  g_graph.underlying_function = g
  local g_label = s.axes:get_graph_label(g_graph, 'g(x)', { x_val = 4, direction = m.UP })
  local a_dot = m.Dot(G.c2p(s, a, 0))
  local a_label = m.Tex('x = a')
  a_label:next_to(a_dot, m.UP, m.LARGE_BUFF)
  local a_arrow = m.Arrow(a_label:get_bottom(), a_dot:get_center(), { buff = m.SMALL_BUFF, color = m.YELLOW_C })
  m.VGroup(a_dot, a_label, a_arrow):set_color(s.x_color)

  scene:play(m.Create(f_graph), m.Write(f_label))
  scene:play(m.Create(g_graph), m.Write(g_label))
  scene:wait()
  scene:play(m.Write(a_label), m.Create(a_arrow), m.Create(a_dot))
  scene:wait()
  scene:play(m.FadeOut(a_label), m.FadeOut(a_arrow))

  -- zoom_in
  scene:section('Each looks like a line up close', { source = 873 })
  local lil_rect = L.zoom(scene, s)
  scene:wait()
  scene:play(lil_rect:animate():scale(1 / s.zoom_factor), a_dot:animate():scale(1 / s.zoom_factor), { run_time = 3 })
  scene:wait()

  -- show_limit_in_symbols
  scene:section('The limit as x approaches a', { source = 887 })
  local frac_a = get_frac(s, 'a', s.x_color)
  local frac_x = get_frac(s, 'x')
  local lim = m.Tex('\\lim', '_{x', '\\to', 'a}')
  lim:set_color_by_tex('a', s.x_color)
  local equals_zero_over_zero = m.Tex('=', '{\\, 0 \\,', '\\over \\,', '0 \\,}')
  local equals_q = m.Tex('=', '?', '?', '?')
  frac_x:next_to(lim, m.RIGHT, m.SMALL_BUFF)
  m.VGroup(lim, frac_x):to_corner(m.UL)
  frac_a:move_to(frac_x)
  equals_zero_over_zero:next_to(frac_a, m.RIGHT)
  equals_q:next_to(frac_a, m.RIGHT)

  scene:play(m.ReplacementTransform(f_label:copy(), frac_a.numerator),
    m.ReplacementTransform(g_label:copy(), frac_a.denominator), m.Write(frac_a.over), { run_time = 2 })
  scene:wait()
  scene:play(m.Write(equals_zero_over_zero))
  scene:wait(2)
  scene:play(m.ReplacementTransform(frac_a:get_parts_by_tex('a'), m.VGroup(lim:get_part_by_tex('a'))))
  scene:play(m.Write(m.VGroup(lim[1], lim[2], lim[3])))
  scene:play(m.ReplacementTransform(lim:get_parts_by_tex('x'):copy(), frac_x:get_parts_by_tex('x')))
  scene:play(m.ReplacementTransform(equals_zero_over_zero, equals_q))
  scene:wait()
  scene:remove(frac_a)
  scene:add(frac_x)

  -- show_tiny_nudge
  scene:section('A tiny nudge dx away from a', { source = 901 })
  local dx_arrow, dx_label, df_arrow, dg_arrow, df_label, dg_label = nudges(s, s.dx, f_graph, g_graph)
  scene:play(m.Create(dx_arrow))
  scene:play(m.Write(dx_label))
  scene:play(m.Indicate(dx_label))
  scene:wait(2)
  scene:play(m.Create(df_arrow))
  scene:play(m.Write(df_label))
  scene:wait()
  scene:play(m.Create(dg_arrow))
  scene:play(m.Write(dg_label))
  scene:wait()

  -- show_derivative_ratio
  scene:section('The ratio of the derivatives', { source = 923 })
  local q_marks = m.VGroup(equals_q[2], equals_q[3], equals_q[4])
  local deriv_ratio = m.Tex('{ \\frac{df}{dx}', '(', 'a', ')', '\\,dx', '\\over \\,',
    '\\frac{dg}{dx}', '(', 'a', ')', '\\,dx}')
  deriv_ratio:set_color_by_tex('a', s.x_color)
  deriv_ratio:set_color_by_tex('df', s.f_color)
  deriv_ratio:set_color_by_tex('dg', s.g_color)
  deriv_ratio:move_to(q_marks, m.LEFT)
  local dxs = deriv_ratio:get_parts_by_tex('\\,dx')
  local circles = m.VGroup()
  for _, dx in ipairs(dxs.submobjects) do circles:add(m.Circle({ color = m.GREEN }):replace(dx):scale(1.3)) end
  scene:play(m.FadeOut(q_marks))
  scene:play(m.Write(deriv_ratio))
  scene:wait(2)
  scene:play(m.FadeIn(circles))
  scene:wait()
  scene:play(m.FadeOut(circles), dxs:animate():fade(0.75))
  scene:wait(2)
  -- transition_to_alt_config(dx = dx / 10), which returns to the original
  -- configuration afterwards (as the video shows).
  local new = { nudges(s, s.dx / 10, f_graph, g_graph) }
  local mobs = { dx_arrow, dx_label, df_arrow, dg_arrow, df_label, dg_label }
  local anims, saved = {}, {}
  for i, mob in ipairs(mobs) do
    anims[#anims + 1] = m.Transform(mob, new[i])
    saved[i] = mob:copy()
  end
  anims[#anims + 1] = { run_time = 2 }
  scene:play(unpack(anims))
  scene:wait()
  local back = {}
  for i, mob in ipairs(mobs) do back[i] = m.Transform(mob, saved[i]) end
  back[#back + 1] = { run_time = 2 }
  scene:play(unpack(back))

  -- show_example
  scene:section('Example: sin(x) / x', { source = 955 })
  local lhs = m.Tex('\\lim', '_{x \\to', '0}', '{\\sin(', 'x', ')', '\\over \\,', 'x}')
  local rhs = m.Tex('=', '{\\cos(', '0', ')', '\\over \\,', '1}', '=', '1')
  rhs:next_to(lhs, m.RIGHT)
  local equation = m.VGroup(lhs, rhs)
  equation:to_corner(m.UR)
  for _, part in ipairs({ lhs, rhs }) do part:set_color_by_tex('0', s.x_color) end
  local brace = m.Brace(lhs, m.DOWN)
  local brace_text = brace:get_text('Looks like 0/0')
  brace_text:add_background_rectangle()
  local name = m.TexText('“', "L'H$\\hat{\\text{o}}$pital's", ' rule', '”', { arg_separator = '' })
  name:shift(m.RIGHT * (m.FRAME_X_RADIUS / 2))
  name:to_edge(m.UP)

  scene:play(m.Write(lhs))
  scene:wait()
  scene:play(m.GrowFromCenter(brace), m.Write(brace_text))
  scene:wait()
  scene:play(m.Write(rhs[1]), m.ReplacementTransform(m.VGroup(lhs[4], lhs[5], lhs[6]):copy(), m.VGroup(rhs[2], rhs[3], rhs[4])))
  scene:wait()
  scene:play(m.ReplacementTransform(m.VGroup(lhs[7], lhs[8]):copy(), m.VGroup(rhs[5], rhs[6])))
  scene:wait()
  scene:play(m.Write(m.VGroup(rhs[7], rhs[8])))
  scene:wait(2)

  -- Slide away
  local example = m.VGroup(lhs, rhs, brace, brace_text)
  scene:play(example:animate():scale(0.7):to_corner(m.DR, m.SMALL_BUFF), { path_arc = 7 * math.pi / 6 })
  scene:play(m.Write(name))
  scene:wait(2)

  -- show_bernoulli_and_lHopital
  scene:section('Discovered by Johann Bernoulli', { source = 975 })
  local lhopital_name = name:get_part_by_tex("L'H$\\hat{\\text{o}}$pital's")
  local strike = m.Line(lhopital_name:get_left(), lhopital_name:get_right(), { color = m.RED })
  local bernoulli_name = m.TexText("Bernoulli's")
  bernoulli_name:next_to(lhopital_name, m.DOWN)
  -- The portraits (ImageMobjects) are cards standing in for them.
  local bernoulli_image = m.ImageMobject('Johann_Bernoulli', { height = s.image_height, caption = 'portrait' })
  local lhopital_image = m.ImageMobject("Guillaume de L'H$\\hat{\\text{o}}$pital", { height = s.image_height, caption = 'portrait' })
  for _, image in ipairs({ bernoulli_image, lhopital_image }) do image:to_edge(m.UP) end
  local arrow = m.Arrow(m.ORIGIN, m.DOWN, { buff = 0, color = m.GREEN })
  arrow:next_to(lhopital_image, m.DOWN, m.SMALL_BUFF)
  local dollars = m.VGroup()
  for k = 0, 4 do
    local angle = k / 4 * math.pi
    dollars:add(m.Tex('\\$'):move_to(m.RIGHT * math.sin(angle) + m.UP * math.cos(angle)))
  end
  dollars:set_color(m.GREEN)
  dollars:next_to(arrow, m.RIGHT, m.MED_LARGE_BUFF)
  dollars[1]:set_fill(nil, 0)
  dollars:save_state()

  scene:play(m.Create(strike))
  scene:play(m.Write(bernoulli_name), m.FadeIn(bernoulli_image))
  scene:wait()
  scene:play(m.FadeIn(lhopital_image), bernoulli_image:animate():next_to(arrow, m.DOWN, m.SMALL_BUFF),
    m.Create(arrow), m.FadeIn(dollars))
  for _ = 1, 10 do
    dollars:restore()
    local moves = {}
    for i = 1, 4 do moves[#moves + 1] = m.Transform(dollars[i], dollars[i + 1]) end
    moves[#moves + 1] = m.FadeOut(dollars[5])
    scene:play(unpack(moves))
  end
end
