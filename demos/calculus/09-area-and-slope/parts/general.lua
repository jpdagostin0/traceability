-- GeneralAverage (chapter9.py) as steps on a state table, so
-- GeneralAntiderivative, which subclasses it, can skip through its first
-- steps: a cubic f(x) between the bounds a and b on GraphScene's default
-- axes.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

local G = {}

local DEFAULTS = {
  bounds = { 1, 6 }, bound_colors = { m.GREEN, m.RED }, graph_origin = m.LEFT * 5 + m.DOWN * 2,
  num_rect_iterations = 4, max_dx = 0.25,
}

function G.func(x) return 0.09 * (x + 1) * (x - 4) * (x - 8) end

--- An antiderivative of `func`, zero at x = 1.
function G.antiderivative(x)
  local function P(t) return 0.09 * (t ^ 4 / 4 - 11 * t ^ 3 / 3 + 10 * t ^ 2 + 32 * t) end
  return P(x) - P(1)
end

function G.new(config)
  local g = {}
  for k, v in pairs(DEFAULTS) do g[k] = v end
  for k, v in pairs(config or {}) do g[k] = v end
  g.axes = m.GraphAxes({ graph_origin = g.graph_origin })
  return g
end

function G.setup_axes(scene, g)
  scene:add(g.axes)
end

--- The graph of f, its label and the dashed bounds a and b.
function G.add_graph(scene, g)
  local axes = g.axes
  local graph = axes:get_graph(G.func, { color = m.BLUE })
  local graph_label = axes:get_graph_label(graph, 'f(x)', { direction = m.RIGHT })
  graph_label:shift_onto_screen()
  local v_lines = m.VGroup()
  local labels = {}
  for i, x in ipairs(g.bounds) do
    local line = axes:get_vertical_line_to_graph(x, graph, { line_class = m.DashedLine, color = g.bound_colors[i] })
    v_lines:add(line)
    local label = m.Tex(i == 1 and 'a' or 'b')
    local vect = line:get_start() - line:get_end()
    label:next_to(line, vect[2] > 0 and m.UP or m.DOWN)
    label:set_color(g.bound_colors[i])
    labels[i] = label
  end
  g.axes.y_axis_label_mob:shift(m.LEFT * 0.7)
  scene:play(m.Create(graph), m.Write(graph_label, { rate_func = m.squish_rate_func(m.smooth, 0.5, 1) }),
    { run_time = 2 })
  for i = 1, #labels do
    scene:play(m.Write(labels[i]), m.Create(v_lines[i]))
  end
  scene:wait()
  g.graph, g.graph_label, g.bounds_labels, g.bound_lines = graph, graph_label, labels, v_lines
end

--- The integral of f from a to b over b - a, its bounds coloured.
function G.fraction()
  local fraction = m.Tex('{\\displaystyle \\int', '^b', '_a', 'f(x)', '\\,dx', '\\over', 'b', '-', 'a}', { display = true })
  fraction:set_color_by_tex('a', DEFAULTS.bound_colors[1])
  fraction:set_color_by_tex('b', DEFAULTS.bound_colors[2])
  fraction:set_color_by_tex('displaystyle', m.WHITE)
  return fraction
end

return G
