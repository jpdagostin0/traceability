-- FourierOfFourierZoomedIn (_2019/diffyq/part4/long_fourier_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The camera rides on that rectangle: ten times closer, the small fast
-- vectors near the tip show.
local Z = require 'parts.zoom'

return function(scene)
  scene:section('Zoomed in ten times', { source = 50 })
  local fc = Z.setup(scene, {
    n_vectors = 300, max_circle_stroke_width = 0.3,
    vector_config = { max_tip_length_to_length_ratio = 0.15, tip_length = 0.05, stroke_width = 6,
      min_length = 0.001, max_stroke_width_to_length_ratio = 50 },
  })
  Z.follow_camera(fc, 22)
  scene:wait(22)
  Z.reset_camera(scene)
end
