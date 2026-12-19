-- AreaUnderACurve: rectangles filling the area under sin(x) + 1, a common
-- language for many problems.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

--- AreaUnderACurve.construct with `config` (GraphScene CONFIG) and `func`.
local function play(scene, config, func)
  local c = { y_max = 4, y_min = 0 }
  for k, v in pairs(config) do c[k] = v end
  local axes = m.GraphAxes(c)
  scene:add(axes)
  local graph = axes:get_graph(func)
  local rect_list = axes:get_riemann_rectangles_list(graph, 7)
  for _, rects in ipairs(rect_list) do rects:set_fill(nil, 0.8) end
  local rects = rect_list[1]
  scene:play(m.Create(graph))
  scene:play(m.Write(rects))
  for k = 2, #rect_list do rects = V.refine(scene, rects, rect_list[k]) end
  scene:wait()
end

return function(scene)
  scene:section('Area under a curve', { source = 538 })
  scene:clear()
  play(scene, {}, function(x) return math.sin(x) + 1 end)
end
