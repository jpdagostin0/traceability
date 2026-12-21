-- ExampleIntegralProblems: a car's distance as a sum of v(t) dt, the
-- rectangles under its velocity graph, and thinner ones as dt shrinks.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos; the car is from chapter2.py). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'

local DT, T_MAX = 0.2, 7

return function(scene)
  scene:section('Other integral problems', { source = 510 })
  scene:clear()
  local pi_creature = m.Mortimer():to_corner(m.DR)
  scene:add(pi_creature)

  -- write_integral_condition
  local words = m.TexText('Hard problem $\\Rightarrow$ Sum of many small values')
  words:to_edge(m.UP)
  scene:play(m.Write(words), pi_creature:animate():change_mode('raise_right_hand'))
  scene:wait()

  -- show_car
  scene:section('A moving car', { source = 518 })
  local car = m.Car()
  local start, finish = m.LEFT * 3 + m.UP, m.RIGHT * 5 + m.UP
  car:move_to(start)
  local line = m.Line(start, finish)
  local ticks = m.VGroup()
  local n = math.floor(T_MAX / DT + 0.5)
  for k = 0, n - 1 do
    local p = line:point_from_proportion(m.smooth(k * DT / T_MAX))
    ticks:add(m.Line(p + m.UP * (m.MED_SMALL_BUFF / 2), p + m.DOWN * (m.MED_SMALL_BUFF / 2),
      { color = m.YELLOW, stroke_width = 2 }))
  end
  local index = math.floor(ticks:len() / 2) + 1
  local brace = m.Brace(m.VGroup(ticks[index], ticks[index + 1]), m.UP)
  local v_dt = m.Tex('v(t)', 'dt'):next_to(brace, m.UP, m.SMALL_BUFF):set_color(m.YELLOW)
  local v_dt_brace_group = m.VGroup(brace, v_dt)
  scene:play(m.FadeIn(car), pi_creature:animate():change_mode('plain'))
  scene:play(m.MoveCar(car, finish), m.FadeIn(ticks, { lag_ratio = 1, rate_func = m.linear }), m.Create(line),
    m.FadeIn(v_dt_brace_group, { rate_func = m.squish_rate_func(m.smooth, 0.6, 0.8) }), { run_time = T_MAX })
  scene:wait()
  for i = 1, v_dt:len() do
    scene:play(m.Indicate(v_dt[i]))
    scene:wait(2)
  end

  -- show_graph
  scene:section('Velocity times dt', { source = 539 })
  local axes = m.GraphAxes({ x_max = 8, y_axis_height = 5.5, x_axis_label = '$t$', y_axis_label = '',
    graph_origin = m.DOWN * 3 + m.LEFT * 4.5 })
  local y_max = 10
  -- 2017 manim's smooth was an unclamped sigmoid, so v(t) is a bell with tails.
  local function smooth(t)
    local function sigmoid(x) return 1 / (1 + math.exp(-x)) end
    local err = sigmoid(-5)
    return (sigmoid(10 * (t - 0.5)) - err) / (1 - 2 * err)
  end
  local s_graph = axes:get_graph(function(t) return 1.8 * y_max * smooth(t / T_MAX) end)
  local v_graph = axes:get_derivative_graph(s_graph)
  local rects = axes:get_riemann_rectangles(v_graph, { x_min = 0, x_max = T_MAX, dx = DT })
  rects:set_fill(nil, 0.5)
  local pre_rects = rects:copy()
  pre_rects:rotate(-math.pi / 2)
  for i = 1, pre_rects:len() do
    local t1 = math.min(math.floor(ticks:len() * (i - 1) / pre_rects:len()) + 1, ticks:len())
    local t2 = math.min(t1 + 1, ticks:len())
    local pair = m.VGroup(ticks[t1], ticks[t2])
    pre_rects[i]:stretch_to_fit_width(math.max(pair:get_width(), 1e-3))
    pre_rects[i]:move_to(pair)
  end
  local special_rect = rects[math.floor(0.6 * rects:len()) + 1]
  local left_brace = m.Brace(special_rect, m.LEFT)
  local copy = v_dt_brace_group:copy()
  local start_brace, copy_v_dt = copy[1], copy[2]
  local v_t, dt = copy_v_dt[1], copy_v_dt[2]
  scene:play(m.FadeIn(pre_rects, { run_time = 2, lag_ratio = 0.5 }))
  scene:play(m.ReplacementTransform(pre_rects, rects, { run_time = 3, lag_ratio = 0.5 }), m.Write(axes, { run_time = 1 }))
  scene:play(m.Create(v_graph))
  pi_creature:change_mode('pondering')
  scene:wait()
  scene:add(copy)
  scene:play(v_t:animate():next_to(left_brace, m.LEFT, m.SMALL_BUFF), dt:animate():next_to(special_rect, m.DOWN),
    special_rect:animate():set_fill(nil, 1), m.ReplacementTransform(start_brace, left_brace))
  scene:wait(3)

  -- let_dt_approach_zero
  scene:section('dt approaches zero', { source = 553 })
  scene:play(rects:animate():set_fill(nil, 1), m.FadeOut(m.VGroup(left_brace, v_t, dt)))
  pi_creature:change_mode('thinking')
  scene:wait()
  for k = 1, 3 do
    local thinner = axes:get_riemann_rectangles(v_graph, { x_min = 0, x_max = T_MAX, dx = DT / 2 ^ k,
      stroke_width = 1 / 2 ^ k })
    scene:play(m.Transform(rects, thinner, { run_time = 2, lag_ratio = 0.5 }))
    scene:wait()
  end

  -- show_confusion
  scene:section('Confusion', { source = 576 })
  local randy = m.Randolph({ color = m.BLUE_C }):to_corner(m.DL)
  randy:to_edge(m.LEFT, m.MED_SMALL_BUFF)
  scene:play(m.FadeIn(randy))
  scene:play(randy:animate():change('confused', rects))
  scene:play(pi_creature:animate():change('confused', randy.eyes))
  scene:play(m.Blink(randy))
  scene:wait()
end
