-- DerivativeIntuitionFromSineGraph: the sine wave, its slope drawn as a
-- second graph a quarter turn at a time ("Looks a lot like cos(theta)"),
-- and other curves with the same peaks and valleys. Includes
-- DerivativeOfSineIsSlope, shown over it. A GraphScene.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local X_MAX = 4 * math.pi
local RPS = 0.25

return function(scene)
  scene:section('The sine wave', { source = 809 })
  scene:clear()
  local ticks = {}
  local axes = m.GraphAxes({
    graph_origin = m.LEFT * 6, x_axis_width = 11, x_min = 0, x_max = X_MAX, x_tick_frequency = math.pi / 4,
    x_axis_label = '$\\theta$', y_axis_height = 6, y_min = -2, y_max = 2, y_tick_frequency = 0.5, y_axis_label = '',
  })
  axes.x_axis_label_mob:set_color(m.YELLOW)
  local labels = m.VGroup()
  for x = 1, 3 do
    labels:add(m.Tex(x == 1 and '\\pi' or (x .. '\\pi')):next_to(axes:c2p(x * math.pi, 0), m.DOWN, m.MED_LARGE_BUFF))
  end
  scene:add(axes, labels)
  local _ = ticks

  -- draw_sine_graph: the wave, and a dashed height following its end.
  local graph = axes:get_graph(math.sin, { x_range = { 0, X_MAX }, color = m.BLUE })
  local progress = m.ValueTracker(0)
  local v_line = m.always_redraw(function()
    local x = progress:get_value()
    return m.DashedLine(axes:c2p(x, 0), axes:c2p(x, math.sin(x)))
  end)
  scene:add(v_line)
  scene:play(m.Create(graph, { rate_func = m.linear }), m.ChangeValue(progress, X_MAX, { rate_func = m.linear }),
    { run_time = 2 / RPS })
  scene:remove(v_line)
  scene:wait()

  -- DerivativeOfSineIsSlope, laid over the graph.
  scene:section('The derivative is the slope', { source = 816 })
  -- The video lays the class's equation over the graph's top, smaller, with
  -- sin(theta) and "this graph" blue (tex[0][2:8], tex[1][-9:]).
  local blue = string.format('#%06X', m.BLUE)
  local tex = m.Tex('\\frac{d({\\textcolor{' .. blue .. '}{\\sin(\\theta)}})}{d\\theta} = ',
    '\\text{Slope of }{\\textcolor{' .. blue .. '}{\\text{this graph}}}')
  tex:set_width(7.8)
  tex:to_edge(m.UP, 0.3):to_edge(m.RIGHT, 0.45)
  scene:play(m.Write(tex, { run_time = 2 }))
  scene:wait()

  -- draw_derivative_from_slopes
  scene:section('Drawing the slopes', { source = 824 })
  local ss_group = axes:get_secant_slope_group(0, graph, { dx = 0.01, secant_line_color = m.RED })
  local deriv = m.ValueTracker(0)
  local deriv_graph = m.always_redraw(function()
    local x = deriv:get_value()
    if x < 1e-3 then return m.VGroup() end
    return axes:get_graph(math.cos, { x_range = { 0, x }, color = C.DERIVATIVE_COLOR })
  end)
  local deriv_v_line = m.always_redraw(function()
    local x = deriv:get_value()
    return m.DashedLine(axes:c2p(x, 0), axes:c2p(x, math.cos(x)), { color = m.RED })
  end)
  scene:play(m.Create(ss_group, { lag_ratio = 0 }))
  scene:play(m.Create(m.DashedLine(axes:c2p(0, 0), axes:c2p(0, 1), { color = m.RED })))
  scene:add(deriv_graph, deriv_v_line)
  scene:wait()
  local last_theta, next_theta = 0, math.pi / 2
  while last_theta < X_MAX - 1e-9 do
    local anims = { m.SecantSlopeGroupChange(ss_group, { target_x = next_theta }),
      m.ChangeValue(deriv, next_theta, { run_time = 3 }) }
    -- The equation stays up through the first slope, as in the video.
    if last_theta == 0 then anims[#anims + 1] = m.FadeOut(tex) end
    scene:play(unpack(anims))
    scene:wait()
    if math.abs(next_theta - 2 * math.pi) < 1e-9 then
      local words = m.TexText('Looks a lot like $\\cos(\\theta)$')
      words:next_to(axes:c2p(0, 0), m.RIGHT)
      words:to_edge(m.UP)
      local arrow = m.Arrow(words:get_bottom(), axes:c2p(0.45 * X_MAX, math.cos(0.45 * X_MAX)))
      m.VGroup(words, arrow):set_color(C.DERIVATIVE_COLOR)
      scene:play(m.Write(words), m.Create(arrow))
    end
    last_theta, next_theta = next_theta, next_theta + math.pi / 2
  end

  -- alter_derivative_graph: other curves with the same peaks and valleys.
  scene:section('Why exactly cosine?', { source = 860 })
  local shown = axes:get_graph(math.cos, { x_range = { 0, X_MAX }, color = C.DERIVATIVE_COLOR })
  scene:remove(deriv_graph)
  scene:add(shown)
  local sign = function(v) return v > 0 and 1 or v < 0 and -1 or 0 end
  for _, f in ipairs({
    function(x) return 0.5 * (math.cos(x) ^ 3 + math.cos(x)) end,
    function(x) return 0.75 * (sign(math.cos(x)) * math.cos(x) ^ 2 + math.cos(x)) end,
    function(x) return 2 * math.cos(x) end,
    math.cos,
  }) do
    scene:play(m.Transform(shown, axes:get_graph(f, { x_range = { 0, X_MAX }, color = C.DERIVATIVE_COLOR }),
      { run_time = 2 }))
    scene:wait()
  end
end
