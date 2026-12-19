-- PiecewiseConstantPlot, first stretch: the velocity is always changing;
-- were it constant on each second, a staircase, the problem would be easy.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local P = require 'parts.piecewise'

return function(scene)
  scene:section('Velocity is always changing', { source = 202 })
  scene:clear()
  P.setup_graph(scene)
  P.always_changing(scene)
  scene:section('Constant on each second', { source = 210 })
  P.show_piecewise_constant_graph(scene)
  P.pause(scene)
end
