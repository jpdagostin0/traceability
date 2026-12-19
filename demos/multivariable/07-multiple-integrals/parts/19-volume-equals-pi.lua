-- VolumeEqualsPi: the volume under the bell surface is pi.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Volume equals pi', 539)
  local text = m.TexText('Volume = ', '$\\pi$')
  text[2]:scale(2, { about_edge = m.LEFT })
  scene:add(text)
  scene:wait(4)
end
