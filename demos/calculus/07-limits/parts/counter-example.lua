-- LimitCounterExample's function and graph (chapter7.py), shared with
-- EpsilonDeltaCounterExample: a function that jumps at h = 0, from 1 on
-- the left to 2 on the right, drawn with holes at both ends.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.limit-graph'

local C = {}

--- add_func and setup_axes: the state, axes added to the scene.
function C.setup(scene)
  local s = G.new(G.GRAPH_LIMIT, G.COUNTER)
  s.func = function(h)
    local square = 0.25 * h ^ 2
    if h < 0 then return -square + 1 end
    return square + 2
  end
  scene:add(s.axes)
  return s
end

--- draw_graph: both branches and their holes, the left hole's copy moving
--- up to the right one.
function C.draw_graph(scene, s)
  local epsilon = 0.1
  local left_graph = G.get_graph(s, s.func, { color = s.graph_color, x_min = s.x_min, x_max = -epsilon, clip = { -4.5, 4.5 } })
  local right_graph = G.get_graph(s, s.func, { color = s.graph_color, x_min = epsilon, x_max = s.x_max, clip = { -4.5, 4.5 } })
  local left_hole = G.get_hole(s, 0, 1, { color = s.graph_color })
  local right_hole = G.get_hole(s, 0, 2, { color = s.graph_color })
  local graph = m.VGroup(left_graph, left_hole, right_hole, right_graph)
  scene:play(m.Create(graph, { run_time = 5 }))
  scene:wait()
  scene:play(m.ReplacementTransform(left_hole:copy():set_stroke(m.YELLOW), right_hole))
  scene:wait()
  s.graph = graph
  s.graph_holes = m.VGroup(left_hole, right_hole)
end

return C
