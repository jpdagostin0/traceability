-- ReflectionOnQuadraticSupplement: each constant of the quadratic moves
-- its graph in its own way: c0 lifts it, c1 tilts it, c2 bends it.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local Q = require 'parts.quadratic'
local G = require 'parts.graph'

return function(scene)
  scene:section('Three degrees of freedom', { source = 340 })
  scene:clear()
  local p = Q.new()
  Q.setup_axes(scene, p)
  scene:add(G.graph(p, math.cos, p.colors[1]))
  local quadratic_graph = Q.get_quadratic_graph(p)
  scene:add(quadratic_graph)
  scene:wait()
  for _, c0 in ipairs({ 0, 2, 1 }) do Q.change_quadratic_graph(scene, p, quadratic_graph, c0) end
  scene:wait(2)
  scene:section('c1 controls the slope', { source = 357 })
  for _, c1 in ipairs({ 1, -1, 0 }) do Q.change_quadratic_graph(scene, p, quadratic_graph, nil, c1) end
  scene:wait(2)
  scene:section('c2 controls the second derivative', { source = 364 })
  for _, c2 in ipairs({ -0.1, -1, -0.5 }) do Q.change_quadratic_graph(scene, p, quadratic_graph, nil, nil, c2) end
  scene:wait(2)
end
