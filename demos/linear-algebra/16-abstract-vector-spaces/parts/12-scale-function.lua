-- ScaleFunction: 2f scales every output of f by 2.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('Scaling a function', { source = 191 })
  local fg = C.function_graph_scene(scene)
  local graph = C.get_function_graph(fg, function(x) return C.DEFAULT_FUNCTIONS[1](x) end, { animate = false })
  local scaled_graph = C.get_function_graph(fg, function(x) return graph.func(x) * 2 end,
    { animate = false, add = false })
  local graph_lines = C.get_output_lines(fg, graph)
  local scaled_lines = C.get_output_lines(fg, scaled_graph, { nudge = false })

  C.label_graph(fg, graph, 'f', false)
  local two_f_label = C.label_graph(fg, scaled_graph, '(2f)', false)
  scene:remove(two_f_label)

  local title = m.Tex('(2f)', '(x) = 2', 'f', '(x)')
  title[1]:set_color(scaled_graph:get_color())
  title[3]:set_color(graph:get_color())
  title:next_to(m.ORIGIN, m.LEFT, m.MED_SMALL_BUFF)
  title:to_edge(m.UP)
  title:add_background_rectangle()
  scene:add(title)

  C.add_lines(fg, graph_lines)
  scene:wait()
  scene:play(m.Transform(graph_lines, scaled_lines))
  scene:play(m.Create(scaled_graph))
  scene:play(m.Write(two_f_label))
  scene:play(m.FadeOut(graph_lines))
  scene:wait()
end
