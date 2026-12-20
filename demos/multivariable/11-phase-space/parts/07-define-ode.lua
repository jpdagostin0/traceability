-- SecondOrderEquationExample and DefineODE (staging.py): a swinging
-- pendulum graphed over time, its differential equation, height, slope and
-- curvature of theta(t), higher order examples, then DefineODE's closing
-- slide of the curvature group along the graph. The video plays the
-- example class, which skips DefineODE's "ordinary"/"second order" words.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local PI = math.pi

return function(scene)
  scene:section('A differential equation', { source = 298 })
  C.reset(scene)

  -- add_graph
  local pendulum = m.Pendulum({ length = 2, top_point = 5 * m.RIGHT + 2 * m.UP, initial_theta = 150 * PI / 180 })
  local axes = m.ThetaVsTAxes({ y_max = PI, y_min = -PI, y_unit = 0.75, x_max = 10, x_unit = 1, number_step = 2 })
  axes:center()
  axes:to_corner(m.DL)
  scene:add(axes, pendulum)
  pendulum:start_swinging(scene)
  local graph = axes:get_live_drawn_graph(pendulum, scene.time)
  scene:add(graph)

  -- write_differential_equation
  local de_word = m.TexText('Differential', 'Equation', { arg_separator = ' ' })
  de_word:to_edge(m.UP, m.MED_SMALL_BUFF)
  local equation = C.get_ode()
  equation:next_to(de_word, m.DOWN)
  scene:add(equation)
  scene:wait(5)
  local lines = m.VGroup()
  for i = 0, 24 do
    local a = 2 * PI * i / 25
    local v = m.vec(math.cos(a), math.sin(a), 0)
    lines:add(m.Line(v, v * 1.2, { color = m.YELLOW }))
  end
  lines:stretch_to_fit_width(equation:get_width() * 1.5)
  lines:stretch_to_fit_height(equation:get_height() * 1.5)
  lines:move_to(equation)
  scene:play(m.ShowCreationThenDestruction(lines, { lag_ratio = 0.002, run_time = 1.5 }))
  scene:play(m.FadeInFromDown(de_word))
  scene:wait(2)
  scene:play(equation:animate({ rate_func = m.there_and_back }):shift(0.25 * m.DOWN))
  scene:wait()

  -- show_value_slope_curvature
  scene:section('Height, slope, curvature', { source = 308 })
  local th0, w = 150 * PI / 180, math.sqrt(9.8 / 2)
  local function f(t) return th0 * math.cos(w * t) * math.exp(-0.3 * t / 2) end
  local function point(t) return axes:c2p(t, f(t)) end
  local t_tracker = m.ValueTracker(2.5)
  local function tangent(t, len)
    local p1, p2 = point(t - 1e-3), point(t + 1e-3)
    local d = p2 - p1
    d = d / math.sqrt(d[1] * d[1] + d[2] * d[2])
    local p0 = point(t)
    return m.Line(p0 - d * (len / 2), p0 + d * (len / 2), { color = m.RED, stroke_width = 1.5 })
  end
  local v_line = m.always_redraw(function()
    local t = t_tracker:get_value()
    return m.DashedLine(axes:c2p(t, 0), point(t), { dash_length = 0.025, color = m.BLUE, stroke_width = 2 })
  end)
  local dot = m.always_redraw(function() return m.Dot(point(t_tracker:get_value()), { radius = 0.04 }) end)
  local slope_line = m.always_redraw(function() return tangent(t_tracker:get_value(), 1.5) end)
  local function curve_at(t)
    local pts = {}
    for i = 0, 10 do pts[#pts + 1] = point(t - 0.5 + i / 10) end
    return m.VMobject(pts, { color = m.YELLOW, stroke_width = 1 })
  end
  local curve = m.always_redraw(function() return curve_at(t_tracker:get_value()) end)
  local labels = m.VGroup()
  local thetas, words = m.VGroup(), m.VGroup()
  local syms = { C.THETA, C.THETA_DOT, C.THETA_DDOT }
  local texts = { { '= Height', m.BLUE }, { '= Slope', m.RED }, { '= “Curvature”', m.YELLOW } }
  for i = 1, 3 do
    local sym = m.Tex(syms[i] .. '(t)'):set_height(0.5)
    thetas:add(sym)
    words:add(m.TexText(texts[i][1]):set_color(texts[i][2]):scale(0.75))
  end
  local t = 2.5
  thetas[1]:next_to(m.Line(axes:c2p(t, 0), point(t)), m.RIGHT, m.SMALL_BUFF)
  thetas[2]:next_to(tangent(t, 1.5):get_end(), m.UP, m.SMALL_BUFF)
  thetas[3]:next_to(curve_at(t):get_end(), m.RIGHT, m.SMALL_BUFF)
  for i = 1, 3 do words[i]:next_to(thetas[i], m.RIGHT, 2 * m.SMALL_BUFF) end
  scene:play(m.Create(v_line), m.FadeIn(dot), m.FadeIn(thetas[1], { shift = m.DOWN }),
    m.FadeIn(words[1], { shift = m.DOWN }))
  scene:play(m.Create(slope_line), m.FadeIn(thetas[2], { shift = m.LEFT }), m.FadeIn(words[2], { shift = m.LEFT }))
  scene:play(m.Create(curve), m.FadeIn(thetas[3], { shift = m.LEFT }), m.FadeIn(words[3], { shift = m.LEFT }))
  local a_tracker = m.ValueTracker(0)
  local changing = m.always_redraw(function()
    local a = a_tracker:get_value()
    return tangent(2 + a, 1.5):set_stroke({ opacity = m.there_and_back(a) })
  end)
  scene:add(changing)
  scene:play(m.ChangeValue(a_tracker, 1, { run_time = 3 }))
  scene:remove(changing)

  -- show_higher_order_examples
  scene:section('Higher order', { source = 319 })
  local main = m.VGroup(de_word, equation)
  local x = C.col(m.BLUE, 'x')
  local ex3 = m.VGroup(m.TexText('Third order ODE'):scale(1.2), m.Tex('\\dddot ' .. x .. '(t) + \\dot ' .. x .. '(t)^2 = 0'))
  local ex4 = m.VGroup(m.TexText('Fourth order ODE'):scale(1.2),
    m.Tex('\\ddddot ' .. x .. '(t) + a\\dddot ' .. x .. '(t) \\dot ' .. x .. '(t) + b \\ddot ' .. x .. '(t) ' .. x ..
    '(t) = 1'))
  for _, ex in ipairs({ ex3, ex4 }) do ex:arrange(m.DOWN, m.MED_LARGE_BUFF):to_edge(m.UP, m.MED_SMALL_BUFF) end
  scene:play(m.FadeOut(main), m.FadeIn(ex3))
  scene:wait(2)
  scene:play(m.FadeOut(ex3), m.FadeIn(ex4))
  scene:wait(2)
  scene:play(m.FadeOut(ex4), m.FadeIn(main))
  scene:wait(2)

  -- show_changing_curvature_group
  scene:section('An infinite jigsaw puzzle', { source = 328 })
  scene:play(m.FadeOut(m.VGroup(thetas, words)))
  local dashed_pts = {}
  for i = 0, 150 do local tt = 2.5 + 7.5 * i / 150 dashed_pts[#dashed_pts + 1] = point(tt) end
  local dashed = m.VMobject(dashed_pts, { color = m.GREEN, stroke_width = 1 })
  dashed.dash_length = 0.04
  scene:play(m.ChangeValue(t_tracker, 10), m.Create(dashed), { run_time = 15, rate_func = m.linear })
  scene:wait()
  pendulum:end_swinging(scene)
end
