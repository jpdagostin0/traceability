-- CompareTwoVerySimilarTimes: what a speedometer might do, compare the car
-- at 3 s and at 3.01 s, 20 m and 20.21 m.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local T = require 'parts.compare-times'

return function(scene)
  scene:section('Two very close moments', { source = 277 })
  scene:clear()
  T.play(scene, T.new({ start_distance = 20, start_time = 3, end_distance = 20.21, end_time = 3.01,
    fade_at_the_end = false }))
end
