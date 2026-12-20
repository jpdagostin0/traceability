-- GraphOfFunction (built from the captions; the video has no manim source):
-- the graph of f(x, y) = x^2 y + sin(y) and its formula.
--
-- Adapted from 3Blue1Brown's "Partial derivatives and graphs" (Grant
-- Sanderson for Khan Academy's multivariable calculus). CC BY-NC-SA 4.0,
-- see demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph'

return function(scene)
  scene:section('The graph of a two-variable function', { source = 0 })
  scene:clear()
  scene:set_camera_orientation(G.camera())
  G.axes_mob, G.labels = G.axes()
  G.surf, G.mesh = G.surface()
  scene:play(m.Create(G.axes_mob), m.Write(G.labels), { run_time = 1.5 })
  scene:play(m.Create(G.surf, { run_time = 2.5 }))
  scene:play(m.Create(G.mesh, { lag_ratio = 0.03, run_time = 1.5 }))
  scene:move_camera(G.camera({ theta = -48 * G.DEG, run_time = 5 }))

  scene:section('f(x, y) = x squared y + sin y', { source = 11 })
  G.formula_mob = G.formula()
  scene:play(m.Write(G.formula_mob, { run_time = 2 }))
  scene:move_camera(G.camera({ run_time = 4 }))
end
