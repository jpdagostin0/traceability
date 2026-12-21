-- FourierOfFourierZoomedIn (_2019/diffyq/part4/long_fourier_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The inset keeps playing, then grows to fill the screen: ten times closer,
-- the small fast vectors near the tip show.
local m = require 'manim'
local Z = require 'parts.zoom'

return function(scene)
  scene:section('Zoomed in ten times', { source = 50 })
  local display = Z.inset.display
  scene:wait(10.3)
  display:generate_target()
  Z.fill_screen(display.target)
  scene:play(m.MoveToTarget(display, { run_time = 2.7 }))
  scene:wait(3)
end
