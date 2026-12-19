-- ExpGraphConvergence: at x = 2 the Taylor polynomials of e^x close in on
-- e^2.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local S = require 'parts.series'

return function(scene)
  scene:section('e to the x at x = 2', { source = 1127 })
  scene:clear()
  S.exp_graph_convergence(scene, 2, 8)
end
