-- RadiusOfConvergenceForLnX: the series of ln(x) at 1 converges at 1.5
-- but at 2.5 its partial sums swing ever wider: the radius of convergence
-- is 1.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'
local S = require 'parts.series'

return function(scene)
  scene:section('The natural log at x = 1', { source = 1181 })
  scene:clear()
  local p = G.new('ExampleApproximationWithExp', { x_min = -1, x_max = 5, y_min = -2, y_max = 3, x_tick_frequency = 1,
    graph_origin = m.DOWN + 2 * m.LEFT, colors = S.COLORS })
  local n_iterations, initial_n_iterations = 11, 7
  local convergent_example, divergent_example = 1.5, 2.5
  G.setup_axes(scene, p)
  local graph = G.graph(p, math.log, m.BLUE, { x_min = 0.01, samples = 240 })
  scene:add(graph)
  -- add_series
  local series = m.Tex('\\ln(x) \\rightarrow', '(x-1)', '-', '\\frac{(x-1)^2}{2}', '+', '\\frac{(x-1)^3}{3}', '-',
    '\\frac{(x-1)^4}{4}', '+', '\\cdots')
  local lhs = m.VGroup()
  for i = 2, 10 do lhs:add(series[i]) end
  for n = 1, 4 do lhs[2 * n - 1]:set_color(p.colors[n + 1]) end
  series:scale(0.8)
  series:to_corner(m.UL)
  local braces = S.get_partial_sum_braces(lhs, n_iterations)
  -- Opaque: the y axis label sits right behind the series (the video's
  -- 0.75 backing let none of it show at that size).
  series:add_background_rectangle({ fill_opacity = 1 })
  scene:play(m.FadeIn(series, { run_time = 3, lag_ratio = 0.5 }))
  scene:wait()
  -- show_bounds
  local dot = m.Dot(nil, { fill_opacity = 0 })
  dot:move_to(series)
  local v_lines = {}
  for i, x in ipairs({ 0, 1, 2 }) do v_lines[i] = m.DashedLine(p.axes:c2p(x, -2), p.axes:c2p(x, 2)) end
  local outer_v_lines = m.VGroup(v_lines[1], v_lines[3])
  local center_v_line = m.VGroup(v_lines[2], v_lines[2]:copy())
  scene:play(dot:animate():move_to(p.axes:c2p(1, 0)):set_fill(m.YELLOW, 1))
  scene:wait()
  -- ln's derivatives, shown beside the series in the video (an edit).
  local derivs = m.VGroup()
  for n, rhs in ipairs({ '\\frac{1}{x}', '\\frac{-1}{x^2}', '\\frac{1 \\cdot 2}{x^3}',
    '\\frac{-1 \\cdot 2 \\cdot 3}{x^4}' }) do
    local d = n == 1 and 'd' or ('d^' .. n)
    local dx = n == 1 and 'dx' or ('dx^' .. n)
    derivs:add(m.Tex(string.format('\\frac{%s(\\ln)}{%s}(x) = %s', d, dx, rhs))
      :set_color(({ m.YELLOW, m.GREEN, m.RED, m.PURPLE })[n]))
  end
  derivs:scale(0.8)
  derivs:arrange(m.DOWN, m.MED_SMALL_BUFF, { aligned_edge = m.LEFT })
  derivs:next_to(series, m.DOWN, m.MED_LARGE_BUFF, m.LEFT)
  for _, d in ipairs(derivs.submobjects) do d:add_background_rectangle() end
  scene:play(m.GrowFromCenter(center_v_line), m.FadeIn(derivs, { lag_ratio = 0.3 }))
  scene:play(m.Transform(center_v_line, outer_v_lines))
  scene:wait(4)
  scene:play(m.FadeOut(derivs))
  scene:section('Converging at 1.5', { source = 1196 })
  -- show_converging_point
  local colors = { p.colors[2], p.colors[3], p.colors[4], p.colors[5], p.colors[6], m.GREEN, m.MAROON_B }
  local function approx(n, x)
    local g = G.graph(p, G.taylor_approximation(math.log, n, 1, G.log_derivs), colors[n] or m.PINK, { samples = 200 })
    return m.VGroup(g, m.Dot(G.point(p, x, g), { color = m.WHITE }))
  end
  local approx_graph = approx(1, convergent_example)
  local brace = braces[1]:copy()
  scene:play(m.FadeIn(approx_graph), m.FadeIn(brace))
  scene:add(series, dot)
  scene:wait()
  for n = 2, initial_n_iterations do
    scene:play(m.Transform(approx_graph, approx(n, convergent_example)), m.Transform(brace, braces[n]))
    scene:add(series, dot)
    scene:wait()
  end
  local approx_dot = approx_graph[2]
  approx_graph:remove(approx_dot)
  scene:play(approx_dot:animate():move_to(p.axes:c2p(divergent_example, 0)), m.FadeOut(approx_graph), m.FadeOut(brace))
  scene:add(approx_dot)
  scene:wait()
  scene:section('Diverging at 2.5', { source = 1206 })
  -- show_diverging_point
  approx_graph = approx(1, divergent_example)
  brace = braces[1]:copy()
  scene:play(m.ReplacementTransform(approx_dot, approx_graph[2]), m.FadeIn(approx_graph[1]), m.FadeIn(brace))
  scene:add(series, dot)
  for n = 2, initial_n_iterations do
    scene:play(m.Transform(approx_graph, approx(n, divergent_example)), m.Transform(brace, braces[n]))
    scene:add(series, dot)
    scene:wait()
  end
  scene:section('Diverges', { source = 1236 })
  -- write_divergence
  local word = m.TexText("``Diverges''")
  word:next_to(approx_graph[2], m.RIGHT, m.LARGE_BUFF)
  word:shift(m.MED_SMALL_BUFF * m.DOWN)
  word:add_background_rectangle()
  local arrow = m.Arrow(word:get_left(), approx_graph[2]:get_center(), { buff = m.SMALL_BUFF, color = m.WHITE })
  scene:play(m.Write(word), m.Create(arrow))
  scene:wait()
  for n = initial_n_iterations + 1, n_iterations do
    scene:play(m.Transform(approx_graph, approx(n, divergent_example)))
    scene:add(series, dot)
    scene:wait()
  end
  scene:section('Radius of convergence', { source = 1244 })
  local line = m.Line(p.axes:c2p(1, 0), p.axes:c2p(2, 0), { color = m.YELLOW })
  local r_brace = m.Brace(line, m.DOWN)
  local words = r_brace:get_text("``Radius of convergence''")
  words:add_background_rectangle()
  scene:play(m.GrowFromCenter(r_brace), m.Create(line))
  scene:wait()
  scene:play(m.Write(words))
  scene:wait(3)
end
