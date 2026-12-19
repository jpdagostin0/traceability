-- ConvergenceExample and its subclasses (chapter10.py): partial sums
-- marked by braces whose labels give the sum so far, the series of e^x, and
-- ExpGraphConvergence's polynomials closing in on e^x at one input.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

local S = {}

S.COLORS = { m.BLUE, m.YELLOW, m.GREEN, m.RED, m.MAROON_B, m.BLUE_C }

--- Braces under the first 1, 3, 5, ... parts of `series`, then wider
--- copies of the last for the sums beyond the shown terms; each labelled
--- with its partial sum (`%.7f`) unless `partial_sums` is nil.
function S.get_partial_sum_braces(series, count, partial_sums)
  local braces = {}
  local n_parts = series:len()
  for n = 1, n_parts - 2, 2 do
    local g = m.VGroup()
    for i = 1, n do g:add(series[i]) end
    braces[#braces + 1] = m.Brace(g, m.DOWN)
  end
  local last = braces[#braces]
  local shown = #braces
  for n = 0, count - shown - 1 do
    local b = last:copy()
    b:stretch(1 + 0.1 + 0.02 * (n + 1), 1, { about_point = last:get_left() })
    braces[#braces + 1] = b
  end
  local out = {}
  for i = 1, count do
    local brace = braces[i]
    if partial_sums then
      local number = brace:get_tex(string.format('%.7f', partial_sums[i]))
      number:set_color(m.YELLOW)
      brace = m.VGroup(brace, number)
    end
    out[i] = brace
  end
  return out
end

--- "e^arg ->" and the series 1 + arg^1/1! + ... + arg^n/n! + ...
function S.get_series(arg, n_terms)
  n_terms = n_terms or 5
  local parts = { '1', '+' }
  for n = 1, n_terms do
    parts[#parts + 1] = string.format('\\frac{%s^%d}{%d!}', arg, n, n)
    parts[#parts + 1] = '+'
  end
  parts[#parts + 1] = '\\cdots'
  local series = m.Tex(unpack(parts))
  for i = 1, #S.COLORS do series[2 * i - 1]:set_color(S.COLORS[i]) end
  local lhs = m.Tex('e^' .. arg, '\\rightarrow')
  local group = m.VGroup(lhs, series)
  group:arrange(m.RIGHT, m.SMALL_BUFF)
  return group
end

--- ExpGraphConvergence.construct with `example_input` and `n_iterations`.
function S.exp_graph_convergence(scene, example_input, n_iterations)
  local p = G.new('ExampleApproximationWithExp', { x_tick_frequency = 1, graph_origin = 3 * m.DOWN + m.LEFT,
    y_axis_label = '', y_max = 20 })
  G.setup_axes(scene, p)
  local series_group = S.get_series('x')
  series_group:scale(0.8)
  series_group:to_corner(m.UL)
  local series = series_group[2]
  local braces = S.get_partial_sum_braces(series, n_iterations)
  series:add_background_rectangle()
  scene:add(series_group)
  local arrow = series_group[1][2]
  local approx_graphs = {}
  for n = 0, n_iterations - 1 do
    local g = G.graph(p, G.taylor_approximation(math.exp, n, 0, G.exp_derivs), S.COLORS[n + 1] or m.WHITE)
    local group = m.VGroup(g, m.Dot(G.point(p, example_input, g), { color = m.WHITE }))
    approx_graphs[n + 1] = group
  end
  local graph = G.graph(p, math.exp, S.COLORS[1])
  local v_line = p.axes:get_vertical_line_to_graph(example_input, graph, { line_class = 'DashedLine', color = m.YELLOW })
  local dot = m.Dot(nil, { color = m.YELLOW })
  dot:to_corner(m.UL)
  local equals = m.Tex('=')
  equals:move_to(arrow)
  local brace = braces[2]
  local approx_graph = approx_graphs[2]
  scene:add(graph, series_group)
  scene:wait()
  scene:play(dot:animate():move_to(p.axes:c2p(example_input, 0)))
  scene:play(dot:animate():move_to(G.point(p, example_input, graph)), m.Create(v_line))
  scene:wait()
  scene:play(m.GrowFromCenter(brace), m.Create(approx_graph))
  scene:wait()
  for i = 3, n_iterations do
    scene:play(m.Transform(brace, braces[i]), m.Transform(approx_graph, approx_graphs[i]))
    scene:add(series_group)
    scene:wait()
  end
  scene:play(m.Indicate(equals))
  scene:play(m.Transform(arrow, equals))
  scene:wait(2)
end

return S
