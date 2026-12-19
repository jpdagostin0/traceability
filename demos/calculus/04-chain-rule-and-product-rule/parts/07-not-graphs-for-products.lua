-- NotGraphsForProducts (a GraphScene): sin(x), x squared and their product
-- as graphs, which is not the best way to see a product.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local SINE_COLOR, X_SQUARED_COLOR, PRODUCT_COLOR = m.BLUE, m.GREEN, m.YELLOW

return function(scene)
  scene:section('Not graphs for products', { source = 260 })
  scene:clear()
  local axes = m.GraphAxes({ y_max = 25, x_max = 7 })
  scene:add(axes)
  local sine_graph = axes:get_graph(math.sin, { color = SINE_COLOR, x_range = { -1, 7 } })
  sine_graph.label = axes:get_graph_label(sine_graph, '\\sin(x)', { x_val = 3 * math.pi / 2, direction = m.DOWN })
  local parabola = axes:get_graph(function(x) return x * x end, { color = X_SQUARED_COLOR, x_range = { -1, 7 }, clip = true })
  parabola.label = axes:get_graph_label(parabola, 'x^2', { x_val = 2.5, direction = m.UL })
  local product_graph = axes:get_graph(function(x) return math.sin(x) * x * x end,
    { color = PRODUCT_COLOR, x_range = { -1, 7 }, clip = true })
  product_graph.label = axes:get_graph_label(product_graph, '\\sin(x)x^2', { x_val = 2.8, direction = m.UR, buff = 0 })
  local everything = m.VGroup(axes)
  for _, graph in ipairs({ sine_graph, parabola, product_graph }) do
    scene:play(m.Create(graph), m.Write(graph.label, { run_time = 2 }))
    everything:add(graph, graph.label)
  end
  scene:wait()
  local words = m.TexText('Not the best visualization')
  words:scale(1.5)
  words:shift(m.UP * m.FRAME_Y_RADIUS / 2)
  words:set_color(m.RED)
  words:add_background_rectangle()
  scene:play(everything:animate():fade(), m.Write(words))
  scene:wait()
end
