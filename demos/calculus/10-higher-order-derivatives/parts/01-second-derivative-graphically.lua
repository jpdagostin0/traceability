-- SecondDerivativeGraphically: a cubic f(x) whose tangent slides along
-- it; the second derivative as the change to that slope, seen as the
-- graph curving up or down, and big against small concavity at x = 4.
--
-- Adapted from 3Blue1Brown's "Higher order derivatives" (_2017/eoc/footnote.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local CONFIG = { x1 = 0, x2 = 4, x3 = 8, y = 4, deriv_color = m.YELLOW, second_deriv_color = m.GREEN }

--- The y coordinate at the top of the frame: graphs stop there, as the
--- video's frame cuts them.
local function frame_top(axes)
  local o, u = axes:c2p(0, 0)[2], axes:c2p(0, 1)[2] - axes:c2p(0, 0)[2]
  return (m.FRAME_HEIGHT / 2 - o) / u
end

local function get_graph(s, func, opts)
  opts = opts or {}
  local o = { x_range = { opts.x_min or -1, opts.x_max or 10 }, color = opts.color or m.BLUE,
    clip = { -1, frame_top(s.axes) } }
  return s.axes:get_graph(func, o)
end

local function draw_f(scene, s)
  local function func(x)
    return 0.1 * (x - CONFIG.x1) * (x - CONFIG.x2) * (x - CONFIG.x3) + CONFIG.y
  end
  local graph = get_graph(s, func)
  local graph_label = s.axes:get_graph_label(graph, 'f(x)')
  scene:play(m.Create(graph, { run_time = 2 }),
    m.Write(graph_label, { run_time = 2, rate_func = m.squish_rate_func(m.smooth, 0.5, 1) }))
  scene:wait()
  s.graph, s.graph_label = graph, graph_label
end

local function show_derivative(scene, s)
  local deriv = m.Tex('\\frac{df}{dx}')
  deriv:next_to(s.graph_label, m.DOWN, m.MED_LARGE_BUFF)
  deriv:set_color(CONFIG.deriv_color)
  local ss_group = s.axes:get_secant_slope_group(1, s.graph, { dx = 0.01, secant_line_color = CONFIG.deriv_color })
  scene:play(m.Write(deriv), m.Create(ss_group))
  scene:animate_secant_slope_group_change(ss_group, { target_x = CONFIG.x3, run_time = 5 })
  scene:wait()
  scene:animate_secant_slope_group_change(ss_group, { target_x = CONFIG.x2, run_time = 3 })
  scene:wait()
  s.ss_group, s.deriv = ss_group, deriv
end

local function write_second_derivative(scene, s)
  local second_deriv = m.Tex('\\frac{d^2 f}{dx^2}')
  second_deriv:next_to(s.deriv, m.DOWN, m.MED_LARGE_BUFF)
  second_deriv:set_color(CONFIG.second_deriv_color)
  local points = { s.axes:i2gp(CONFIG.x2, s.graph), s.axes:i2gp(CONFIG.x3, s.graph) }
  local words = m.TexText('Change to \\\\ slope')
  words:next_to((points[1] + points[2]) / 2, m.UP, 1.5 * m.LARGE_BUFF)
  local arrows = {}
  for i, p in ipairs(points) do arrows[i] = m.Arrow(words:get_bottom(), p, { color = m.WHITE }) end

  scene:play(m.Write(second_deriv))
  scene:wait()
  scene:play(m.Write(words, { run_time = 2 }),
    m.Create(arrows[1], { run_time = 2, rate_func = m.squish_rate_func(m.smooth, 0.5, 1) }))
  scene:animate_secant_slope_group_change(s.ss_group, { target_x = CONFIG.x3, run_time = 3,
    added_anims = { m.Transform(arrows[1], arrows[2], { run_time = 3, path_arc = 0.75 * math.pi }) } })
  scene:play(m.FadeOut(arrows[1]))
  scene:animate_secant_slope_group_change(s.ss_group, { target_x = CONFIG.x2, run_time = 3 })
  s.second_deriv_words, s.second_deriv = words, second_deriv
end

local function show_curvature(scene, s)
  local f = s.graph.underlying_function
  local positive_curve = get_graph(s, f, { x_min = CONFIG.x2, x_max = CONFIG.x3, color = m.PINK }):set_stroke(nil, 6)
  local negative_curve = get_graph(s, f, { x_min = CONFIG.x1, x_max = CONFIG.x2, color = m.RED }):set_stroke(nil, 6)
  local dot = m.Dot()
  -- The dot rides the end of the curve being drawn.
  local function dot_along(x_min, x_max)
    return m.UpdateFromAlphaFunc(dot, function(d, alpha)
      d:move_to(s.axes:i2gp(x_min + (x_max - x_min) * alpha, s.graph))
    end, { run_time = 3 })
  end

  scene:section('Curving up', { source = 66 })
  dot:move_to(s.axes:i2gp(CONFIG.x2, s.graph))
  scene:play(m.Create(positive_curve, { run_time = 3 }), dot_along(CONFIG.x2, CONFIG.x3))
  scene:play(m.FadeOut(dot))
  scene:wait()
  scene:animate_secant_slope_group_change(s.ss_group, { target_x = CONFIG.x3, run_time = 4 })

  scene:section('Curving down', { source = 76 })
  scene:play(m.FadeOut(s.ss_group), m.FadeOut(positive_curve))
  scene:animate_secant_slope_group_change(s.ss_group, { target_x = CONFIG.x1, run_time = 0 })
  scene:play(m.FadeIn(s.ss_group))
  dot:move_to(s.axes:i2gp(CONFIG.x1, s.graph))
  scene:play(m.Create(negative_curve, { run_time = 3 }), dot_along(CONFIG.x1, CONFIG.x2))
  scene:play(m.FadeOut(dot))
  scene:animate_secant_slope_group_change(s.ss_group, { target_x = CONFIG.x2, run_time = 4 })
  scene:wait(2)
  scene:play(m.FadeOut(s.graph), m.FadeOut(s.ss_group), m.FadeOut(negative_curve), m.FadeOut(s.second_deriv_words))
end

local function contrast_big_and_small_concavity(scene, s)
  local colors = m.color_gradient({ m.GREEN, m.WHITE }, 3)
  local x0, y0 = 4, 2
  local funcs = {
    function(x) return 5 * (x - x0) ^ 2 + y0 end,
    function(x) return 0.2 * (x - x0) ^ 2 + y0 end,
    function(x) return (x - x0) + y0 end,
  }
  local graphs = {}
  for i, func in ipairs(funcs) do graphs[i] = get_graph(s, func, { color = colors[i] }) end
  local rhs_list = { '10', '0.4', '0' }
  for i, graph in ipairs(graphs) do
    graph.ss_group = s.axes:get_secant_slope_group(x0 - 1, graph, { dx = 0.001, secant_line_color = m.YELLOW })
    local arg_rhs = m.Tex('(', tostring(x0), ')', '=', rhs_list[i])
    arg_rhs:move_to(s.second_deriv:get_center(), m.LEFT)
    graph.arg_rhs = arg_rhs
  end
  local graph = graphs[1]
  local v_line = m.DashedLine(s.axes:c2p(x0, 0), s.axes:c2p(x0, y0))
  local input_label = m.Tex(tostring(x0))
  input_label:next_to(v_line, m.DOWN)

  scene:section('A big second derivative at 4', { source = 86 })
  scene:play(m.Create(graph, { run_time = 2 }))
  scene:play(m.Write(input_label), m.Create(v_line))
  local x0_part = graph.arg_rhs[2]
  local rest = m.VGroup(graph.arg_rhs[1], graph.arg_rhs[3], graph.arg_rhs[4], graph.arg_rhs[5])
  scene:play(m.ReplacementTransform(input_label:copy(), x0_part),
    s.second_deriv:animate():next_to(graph.arg_rhs, m.LEFT, m.SMALL_BUFF), m.Write(rest))
  scene:add(graph.arg_rhs)
  scene:wait()
  scene:play(m.FadeIn(graph.ss_group))
  scene:animate_secant_slope_group_change(graph.ss_group, { target_x = x0 + 1, run_time = 3 })
  scene:play(m.FadeOut(graph.ss_group))
  scene:wait()
  local names = { 'A smaller second derivative', 'No curvature, zero' }
  local sources = { 96, 106 }
  for i = 2, 3 do
    local new_graph = graphs[i]
    scene:section(names[i - 1], { source = sources[i - 1] })
    scene:play(m.Transform(graph, new_graph))
    scene:play(m.Transform(graph.arg_rhs, new_graph.arg_rhs))
    scene:play(m.FadeIn(new_graph.ss_group))
    scene:animate_secant_slope_group_change(new_graph.ss_group, { target_x = x0 + 1, run_time = 3 })
    scene:play(m.FadeOut(new_graph.ss_group))
  end
end

return function(scene)
  scene:section('The derivative as a slope', { source = 40 })
  scene:clear()
  local s = { axes = m.GraphAxes() }
  scene:add(s.axes)
  draw_f(scene, s)
  show_derivative(scene, s)
  scene:section('The derivative of the derivative', { source = 53 })
  write_second_derivative(scene, s)
  show_curvature(scene, s)
  contrast_big_and_small_concavity(scene, s)
  scene:wait()
end
