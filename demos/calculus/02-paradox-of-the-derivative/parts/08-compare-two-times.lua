-- CompareTwoTimes: the car at 4 s (30 m) and at 5 s (50 m); velocity is
-- the change in distance over the change in time, (50 - 30) m over
-- (5 - 4) s. Then all but one moment fades.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local T = require 'parts.compare-times'

return function(scene)
  scene:section('Two moments to compare', { source = 219 })
  scene:clear()
  T.play(scene, T.new())
end
