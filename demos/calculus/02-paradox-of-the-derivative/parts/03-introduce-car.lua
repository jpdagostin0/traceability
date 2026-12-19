-- IntroduceCar: a car speeds up from A and slows to a stop at B, 100 m
-- away, over 10 seconds; the road then turns up into a distance axis.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.introduce-car'

return function(scene)
  scene:section('A car from A to B', { source = 67 })
  scene:clear()
  C.play(scene)
end
