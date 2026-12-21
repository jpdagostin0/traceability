-- The analogy with two-dimensional graphs: f(x) = x^2, its input-output
-- pairs (2, 4) and (-1, 1) plotted, every pair making a smooth curve, the
-- inputs on the x-axis and the outputs as heights. The video draws this by
-- hand; no scene code exists, so it is built from the captions in manim's
-- GraphScene style (axes, dashed coordinate lines, a sweeping v-line).
--
-- Adapted from 3Blue1Brown's "Introduction to 3d graphs" (Grant Sanderson for Khan Academy,
-- multivariable calculus). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

local hud = G.hud

local function square(x) return x * x end

return function(scene, ctx)
  scene:section('Two-dimensional graphs', { source = 23 })
  scene:play(m.FadeOut(ctx.graph), m.FadeOut(ctx.axes), m.FadeOut(ctx.labels),
    ctx.formula:animate():set_opacity(0.5), { run_time = 1.5 })
  local heading = hud(m.TexText('Two-dimensional graphs', { font_size = 40 }))
  heading:next_to(ctx.formula, m.DOWN, m.LARGE_BUFF)
  heading:to_edge(m.LEFT)
  scene:play(m.Write(heading))

  scene:section('f(x) = x squared', { source = 45 })
  local fx = hud(m.Tex('f(x)', '=', 'x^2', { font_size = 56 }))
  fx:next_to(heading, m.DOWN, m.MED_LARGE_BUFF)
  fx:align_to(heading, m.LEFT)
  fx:set_color_by_tex('f(x)', m.YELLOW)
  scene:play(m.Write(fx, { run_time = 1.5 }))

  scene:section('Inputs and outputs', { source = 57 })
  local pairs_tex = {
    hud(m.Tex('2', '\\rightarrow', '4', { font_size = 48 })),
    hud(m.Tex('-1', '\\rightarrow', '1', { font_size = 48 })),
  }
  pairs_tex[1]:next_to(fx, m.DOWN, m.LARGE_BUFF):align_to(fx, m.LEFT):shift(m.RIGHT * 0.5)
  pairs_tex[2]:next_to(pairs_tex[1], m.DOWN, m.MED_LARGE_BUFF):align_to(pairs_tex[1], m.RIGHT)
  for _, p in ipairs(pairs_tex) do
    p[1]:set_color(m.GREEN)
    p[3]:set_color(m.RED)
  end
  scene:play(m.FadeIn(m.VGroup(pairs_tex[1][1], pairs_tex[1][2])))
  scene:play(m.Write(pairs_tex[1][3]))
  scene:wait(1.5)
  scene:play(m.FadeIn(m.VGroup(pairs_tex[2][1], pairs_tex[2][2])))
  scene:play(m.Write(pairs_tex[2][3]))

  scene:section('Plotting the pairs', { source = 78 })
  local axes = hud(m.Axes({
    x_range = { -3, 3, 1 }, y_range = { -1, 9, 1 }, x_length = 6, y_length = 7,
  }))
  axes:shift(m.RIGHT * 3.2 + m.DOWN * 0.1)
  -- The video draws the input axis green and the output axis red, the
  -- colours of the inputs and outputs written beside it.
  axes.x_axis:set_color(m.GREEN)
  axes.y_axis:set_color(m.RED)
  local x_numbers = hud(axes.x_axis:add_numbers({ -2, -1, 1, 2 }, { font_size = 34 }))
  local y_numbers = m.VGroup()
  for k = 1, 4 do
    y_numbers:add(m.Tex(tostring(k), { font_size = 34 }):next_to(axes:c2p(0, k), m.LEFT, m.MED_SMALL_BUFF))
  end
  hud(y_numbers)
  local axis_labels = hud(axes:get_axis_labels('x', 'y'))
  scene:play(m.Create(axes, { run_time = 2 }), m.Write(axis_labels))
  scene:wait(4)
  -- "One, two, three, four."
  for k = 1, 4 do
    scene:play(m.FadeIn(y_numbers[k], { scale = 1.5, run_time = 0.6 }))
  end

  scene:section('The point (2, 4)', { source = 98 })
  local function plot_pair(x, pair)
    local point = axes:c2p(x, square(x))
    local dot = hud(m.Dot(point, { color = m.YELLOW }))
    local lines = hud(m.VGroup(axes:get_v_line(point, { color = m.GREEN }), axes:get_h_line(point, { color = m.RED })))
    local label = hud(m.Tex(string.format('(%d, %d)', x, square(x)), { font_size = 48, color = m.YELLOW }))
    label:next_to(dot, x > 0 and m.RIGHT or m.LEFT, m.SMALL_BUFF)
    scene:play(m.Create(lines), m.Indicate(pair))
    scene:play(m.GrowFromCenter(dot), m.TransformFromCopy(pair, label))
    return m.VGroup(dot, lines, label)
  end
  local p1 = plot_pair(2, pairs_tex[1])
  scene:wait(2)
  scene:section('The point (-1, 1)', { source = 105 })
  local p2 = plot_pair(-1, pairs_tex[2])

  scene:section('A smooth curve', { source = 111 })
  local dots = m.VGroup()
  for k = -12, 12 do
    local x = k / 4
    dots:add(m.Dot(axes:c2p(x, square(x)), { color = m.YELLOW, radius = 0.05 }))
  end
  hud(dots)
  scene:play(m.LaggedStartMap(m.GrowFromCenter, dots, { run_time = 2 }),
    m.FadeOut(m.VGroup(p1[2], p2[2])))
  local graph = hud(axes:plot(square, { x_range = { -3, 3 }, color = m.YELLOW, stroke_width = 4, samples = 160 }))
  scene:play(m.Create(graph, { run_time = 2 }))
  scene:play(m.FadeOut(dots), m.FadeOut(m.VGroup(p1[1], p1[3], p2[1], p2[3])))

  scene:section('Inputs on the x-axis', { source = 121 })
  local input_color = m.GREEN
  local x_axis_copy = hud(axes.x_axis:copy():set_color(input_color))
  scene:play(m.Create(x_axis_copy, { run_time = 1.5 }))
  scene:play(m.FadeOut(x_axis_copy))
  local input_dots, input_labels = m.VGroup(), m.VGroup()
  for _, x in ipairs({ 1, 2 }) do
    local dot = m.Dot(axes:c2p(x, 0), { color = input_color })
    input_dots:add(dot)
    local label = m.TexText('input ' .. x, { font_size = 38, color = input_color })
    label:next_to(dot, m.DOWN, m.LARGE_BUFF + 0.45 * (x - 1))
    input_labels:add(label)
  end
  hud(input_dots)
  hud(input_labels)
  for k = 1, 2 do
    scene:play(m.GrowFromCenter(input_dots[k]), m.FadeIn(input_labels[k], { shift = m.UP * 0.3 }))
    scene:wait(0.5)
  end
  -- Longer than the video's 12 s, so the fast caption here keeps its pace.
  scene:wait(7.5)

  scene:section('Outputs as heights', { source = 133 })
  local heights = m.VGroup()
  for _, x in ipairs({ 1, 2 }) do
    heights:add(m.Line(axes:c2p(x, 0), axes:c2p(x, square(x)), { color = m.RED, stroke_width = 5 }))
  end
  hud(heights)
  local height_label = hud(m.TexText('height', { font_size = 42, color = m.RED }))
  height_label:next_to(heights[2], m.RIGHT, m.SMALL_BUFF)
  scene:play(m.Create(heights, { lag_ratio = 0.5, run_time = 1.5 }))
  scene:play(m.Write(height_label))
  scene:wait(1)
  local x = m.ValueTracker(-2.8)
  local v_line = m.always_redraw(function()
    local xv = x:get_value()
    return hud(m.Line(axes:c2p(xv, 0), axes:c2p(xv, square(xv)), { color = m.RED, stroke_width = 4 }))
  end)
  scene:play(m.FadeOut(heights), m.FadeOut(height_label), m.FadeOut(input_dots), m.FadeOut(input_labels))
  scene:add(v_line)
  scene:play(m.ChangeValue(x, 2.8, { run_time = 4 }))
  scene:wait(1)
  scene:remove(v_line)

  ctx.two_d = m.VGroup(heading, fx, pairs_tex[1], pairs_tex[2], axes, x_numbers, y_numbers, axis_labels, graph)
end
