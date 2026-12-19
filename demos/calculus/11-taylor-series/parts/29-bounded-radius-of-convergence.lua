-- BoundedRadiusOfConvergence: Taylor polynomials of a function with a
-- singularity at -1 hug it only between -1 and 1.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'
local Q = require 'parts.quadratic'
local C = require 'parts.cubic'

return function(scene)
  scene:section('Only within a range', { source = 1168 })
  scene:clear()
  local p = C.new()
  Q.setup_axes(scene, p)
  local function func(x) return (math.sin(x * x + x) + 0.5) * (math.log(x + 1.01) + 1) * math.exp(-x) end
  local graph = G.graph(p, func, p.colors[1], { x_min = -0.99, samples = 320 })
  local v_line = p.axes:get_vertical_line_to_graph(0, graph, { line_class = 'DashedLine', color = m.YELLOW })
  local dot = m.Dot(v_line:get_end(), { color = m.YELLOW })
  local outer_v_lines = m.VGroup()
  for _, x in ipairs({ -1, 1 }) do
    outer_v_lines:add(m.DashedLine(p.axes:c2p(x, -2), p.axes:c2p(x, 2), { color = m.WHITE }))
  end
  local colors = { p.colors[1], p.colors[2], p.colors[3], p.colors[4], p.colors[5], m.GREEN, m.MAROON_B, m.PINK }
  local approx_graphs = {}
  for n = 0, #colors - 1 do
    approx_graphs[n + 1] = G.graph(p, G.taylor_approximation(func, n), colors[n + 1])
  end
  local approx_graph = approx_graphs[2]
  scene:add(graph, v_line, dot)
  scene:play(m.ReplacementTransform(m.VGroup(v_line:copy(), v_line:copy()), outer_v_lines))
  scene:play(m.Create(approx_graph))
  scene:add(dot)
  scene:wait()
  for i = 3, #approx_graphs do
    scene:play(m.Transform(approx_graph, approx_graphs[i]))
    scene:add(dot)
    scene:wait()
  end
  scene:wait()
end
