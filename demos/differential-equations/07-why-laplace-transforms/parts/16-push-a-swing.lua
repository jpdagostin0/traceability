-- Pushing a kid on a swing at your own rhythm: footage in the video, a
-- titled card here.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful".
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Pushing a swing', 823)
  C.placeholder(scene, 'Pushing_a_swing', 'The swing ends up moving at your frequency, not its own', 16)
end
