-- FiniteSample: a finite sample of heights of sin x every 0.1, added up
-- side by side over the number of samples.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.sine'

return function(scene)
  scene:section('A finite sample', { source = 140 })
  scene:clear()
  S.finite_sample(scene, { dx = 0.1 })
end
