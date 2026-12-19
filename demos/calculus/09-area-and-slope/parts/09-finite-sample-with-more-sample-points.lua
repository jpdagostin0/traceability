-- FiniteSampleWithMoreSamplePoints: the same average with samples every
-- 0.05, twice as many heights.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local S = require 'parts.sine'

return function(scene)
  scene:section('More sample points', { source = 159 })
  scene:clear()
  S.finite_sample(scene, { dx = 0.05 })
end
