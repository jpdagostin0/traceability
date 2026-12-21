-- FourierOfFourier (_2019/diffyq/part4/long_fourier_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- 300 vectors draw a long one-line drawing (the video's portrait of Fourier;
-- here a doodle, see parts/shapes.lua) while a small rectangle follows them.
-- As in the video's composite, the drawing sits on the right and the
-- FourierOfFourierZoomedIn render (the camera on that rectangle) plays in a
-- framed inset at the upper left (parts/zoom.lua `inset_setup`).
local Z = require 'parts.zoom'

return function(scene)
  scene:section('300 rotating arrows', { source = 37 })
  local fc, display = Z.inset_setup(scene)
  Z.inset = { fc = fc, display = display }
  scene:wait(12)
end
