-- SecondExpGraphConvergence: the same at x = 3, with more terms.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local S = require 'parts.series'

return function(scene)
  scene:section('e to the x at x = 3', { source = 1145 })
  scene:clear()
  S.exp_graph_convergence(scene, 3, 12)
end
