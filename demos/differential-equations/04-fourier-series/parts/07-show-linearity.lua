-- The heat equation recap the video cuts in here (clips of parts 2 and 3:
-- a temperature graph evolving on a rod, other equations of the same form,
-- a cosine wave decaying), rebuilt with the chapter's helpers, then
-- ShowLinearity (_2019/diffyq/part4/three_d_graphs.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Two decaying cosine solutions of the heat equation and their sum: the
-- equation is linear, so scaled sums of solutions are solutions. The 3D
-- graphs are projected by hand (parts/temperature.lua).
local m = require 'manim'
local T = require 'parts.temperature'
local R = require 'parts.rods'
local cos, exp, PI = math.cos, math.exp, math.pi

--- A temperature graph on a rod evolving under the heat equation, with
--- the equation above it and a clock.
local function heat_recap(scene)
  scene:section('The heat equation', { source = 152 })
  scene:clear()
  local equation = T.d1_equation()
  equation:to_edge(m.UP)
  local axes = R.axes({ x_length = 9, y_length = 4.5, center = m.vec(-0.6, -1.2, 0) })
  local time = m.ValueTracker(0)
  local terms = { { 0, 0.2 }, { 2, 0.6 }, { 3, -0.35 }, { 7, 0.25 }, { 12, 0.15 } }
  local function temp(x)
    local t, s = time:get_value(), 0
    for _, c in ipairs(terms) do s = s + c[2] * cos(c[1] * PI * x) * exp(-0.004 * (c[1] * PI) ^ 2 * t) end
    return s
  end
  local clock, label = R.clock(time)
  scene:add(equation, axes, m.always_redraw(function() return R.temp_graph(axes, temp) end),
    m.always_redraw(function() return R.rod(axes, 0, 1, temp, 30) end), clock, label)
  scene:play(m.ClockPassesTime(clock, { run_time = 8, hours_passed = 8 }),
    m.ChangeValue(time, 8, { rate_func = m.linear }), { run_time = 8 })

  -- The same equation describes other things.
  scene:section('Not only heat', { source = 160 })
  scene:clear()
  local title = m.TexText('The Heat Equation'):scale(1.2):to_edge(m.UP)
  local short = m.Tex('{\\partial T \\over \\partial t} = \\alpha \\nabla^2 T'):next_to(title, m.DOWN)
  local box = m.Square({ side_length = 2.6, color = m.WHITE, stroke_width = 2 })
  box:move_to(m.vec(-4.4, -1.4, 0))
  local dots = m.VGroup()
  local seed = 7
  local function rand()
    seed = (seed * 16807) % 2147483647
    return seed / 2147483647
  end
  for _ = 1, 70 do
    dots:add(m.Dot(box:get_center() + m.vec((rand() - 0.5) * 2.4, (rand() - 0.5) * 2.4, 0),
      { radius = 0.025, color = m.GREY_A }))
  end
  local particle = m.Dot(box:get_center() + m.vec(0.2, -0.1, 0), { radius = 0.18, color = m.YELLOW })
  local brownian = m.TexText('Brownian motion'):next_to(box, m.UP)
  local bs_title = m.TexText('Black-Scholes equations'):move_to(m.vec(1.8, 0.4, 0))
  local bs = m.Tex('{\\partial V \\over \\partial t} + \\tfrac{1}{2}\\sigma^2 S^2 {\\partial^2 V \\over \\partial S^2}'
    .. ' + rS {\\partial V \\over \\partial S} - rV = 0'):scale(0.5):next_to(bs_title, m.DOWN)
  local bs_axes = m.Axes({ x_range = { 0, 10, 1 }, y_range = { 0, 3, 1 }, x_length = 4.5, y_length = 2,
    axis_config = { include_tip = true, stroke_width = 2 } })
  bs_axes:next_to(bs, m.DOWN, 0.3)
  local walk = bs_axes:plot(function(x) return 1.4 + 0.5 * math.sin(1.7 * x) + 0.25 * math.sin(5.3 * x) end,
    { x_range = { 0.3, 6 } }):set_stroke(m.BLUE, 2)
  scene:play(m.FadeIn(title), m.FadeIn(short))
  scene:play(m.FadeIn(m.VGroup(brownian, box, dots, particle)), m.FadeIn(m.VGroup(bs_title, bs, bs_axes)),
    m.Create(walk, { run_time = 2 }))
  scene:play(particle:animate():shift(m.vec(0.5, 0.4, 0)), { run_time = 2, rate_func = m.linear })
end

--- The simple solution: a cosine wave, flat at both ends, shrinking
--- exponentially; a higher frequency shrinks faster.
local function cosine_solution(scene)
  scene:section('A simple solution: decaying cosine waves', { source = 165 })
  scene:clear()
  local ax = T.axes({ width = 7, y_max = 10, z_min = -1.5, z_max = 1.5, z_unit = 1.3, depth = { 3, 2.2 } })
  ax:move_to(m.vec(-0.5, -0.4, 0))
  local trackers = { m.ValueTracker(1), m.ValueTracker(0) }
  local graph = T.graph(ax, T.graph_func(ax, { 2, 3 }, trackers), { resolution = { 20, 24 } })
  scene:play(m.FadeIn(ax.group))
  scene:play(m.FadeIn(graph))
  scene:wait(15)
  scene:play(m.ChangeValue(trackers[1], 0), m.ChangeValue(trackers[2], 1), { run_time = 2 })
end

return function(scene)
  heat_recap(scene)
  cosine_solution(scene)

  scene:section('The heat equation is linear', { source = 189 })
  scene:clear()
  local freqs = { 2, 5 }
  -- get_axes_group: three side-by-side axes along the bottom.
  local axes = {}
  for i = 1, 3 do
    axes[i] = T.axes({ width = 3.2, y_max = 10, z_min = -2, z_max = 2, z_unit = 0.55, temp_text = 'Temp',
      label_size = 20 })
    axes[i]:move_to(m.vec(-4.6 + (i - 1) * 4.6, -1.6, 0))
  end
  local trackers = { m.ValueTracker(1), m.ValueTracker(1) }
  local funcs = {
    T.graph_func(axes[1], { freqs[1] }, { trackers[1] }),
    T.graph_func(axes[2], { freqs[2] }, { trackers[2] }),
    T.graph_func(axes[3], freqs, trackers),
  }
  local graphs = m.VGroup()
  for i = 1, 3 do
    scene:add(axes[i].group)
    graphs:add(T.graph(axes[i], funcs[i]))
  end
  scene:add(graphs)
  local plus = m.Tex('+'):scale(2):move_to(m.vec(-2.3, -0.9, 0))
  local equals = m.Tex('='):scale(2):move_to(m.vec(2.3, -0.9, 0))
  scene:add(plus, equals)

  -- show_words
  local equation = T.d1_equation()
  local name = m.TexText('Heat equation')
  name:set_color_by_gradient(m.RED, m.YELLOW)
  name:next_to(equation, m.DOWN)
  local group = m.VGroup(equation, name)
  group:to_edge(m.UP)
  scene:add(group)
  local arrow = m.Vector(m.RIGHT * 1.5)
  arrow:move_to(group):shift(m.RIGHT * 0.5)
  local linear_word = m.TexText('“Linear”'):scale(2)
  linear_word:next_to(arrow, m.RIGHT)
  local group_target = group:copy():next_to(arrow, m.LEFT)
  scene:play(m.Create(arrow), m.Transform(group, group_target))
  scene:play(m.FadeIn(linear_word, { shift = m.RIGHT }))
  scene:wait()

  -- add_function_labels
  scene:section('Sums of solutions are solutions', { source = 193 })
  local BLUE = string.format('#%06X', m.BLUE)
  local GREEN = string.format('#%06X', m.GREEN)
  local function sol_label(ax)
    local label = m.TexText('Solution $\\textcolor{' .. GREEN .. '}{\\checkmark}$', { font_size = 30 })
    label:move_to(ax:c2p(ax.x_max / 2, 0, ax.z_min) + m.DOWN * 0.45)
    return label
  end
  local labels = { sol_label(axes[1]), sol_label(axes[2]), sol_label(axes[3]) }
  local t1 = '\\textcolor{' .. BLUE .. '}{T_1}'
  local t2 = '\\textcolor{' .. GREEN .. '}{T_2}'
  local top_y = axes[1]:c2p(0, 10, 2)[2] + 0.4
  local T1 = m.Tex(t1):move_to(m.vec(axes[1]:c2p(2, 5, 0)[1], top_y, 0))
  local T2 = m.Tex(t2):move_to(m.vec(axes[2]:c2p(2, 5, 0)[1], top_y, 0))
  local T_sum = m.Tex(t1, '+', t2):move_to(m.vec(axes[3]:c2p(2, 5, 0)[1], top_y, 0))
  scene:play(m.FadeIn(T1, { shift = m.DOWN }), m.FadeIn(labels[1], { shift = m.UP }))
  scene:play(m.FadeIn(T2, { shift = m.DOWN }), m.FadeIn(labels[2], { shift = m.UP }))
  scene:wait()
  scene:play(m.TransformFromCopy(T1, T_sum[1]), m.TransformFromCopy(T2, T_sum[3]), m.TransformFromCopy(plus, T_sum[2]))
  scene:add(T_sum)
  scene:wait()
  scene:play(m.FadeIn(labels[3], { shift = m.UP }))
  scene:wait()

  -- Show constants
  scene:section('Scaled by constants', { source = 200 })
  local aT1 = m.Tex('a', t1):move_to(T1)
  local bT2 = m.Tex('b', t2):move_to(T2)
  local T_sum2 = m.Tex('a', t1, '+', 'b', t2):move_to(T_sum)
  local function decimal_for(i, over)
    return m.always_redraw(function()
      return m.DecimalNumber(trackers[i]:get_value(), { color = i == 1 and m.BLUE or m.GREEN })
        :next_to(over, m.UP, 0.15)
    end)
  end
  local d1, d2 = decimal_for(1, aT1), decimal_for(2, bT2)
  scene:play(m.FadeOut(T1), m.FadeIn(aT1), m.FadeOut(T2), m.FadeIn(bT2), m.FadeOut(T_sum), m.FadeIn(T_sum2))
  scene:add(d1, d2)

  -- change_scalars
  for _, step in ipairs({ { 2, -0.5 }, { 1, -0.2 }, { 2, 1.5 }, { 1, 1.2 }, { 2, 0.3 } }) do
    scene:play(m.ChangeValue(trackers[step[1]], step[2]), { run_time = 2 })
  end
  scene:wait()
end
