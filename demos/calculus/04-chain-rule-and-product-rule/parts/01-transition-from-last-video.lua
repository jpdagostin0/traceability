-- TransitionFromLastVideo, first half: the simple rules of the last video
-- (x cubed, sine, one over x) filed under its icon in the series.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local T = require 'parts.transition'

return function(scene)
  scene:section('Derivatives of simple functions', { source = 14 })
  scene:clear()
  T.simple_rules(T.new(scene))
end
