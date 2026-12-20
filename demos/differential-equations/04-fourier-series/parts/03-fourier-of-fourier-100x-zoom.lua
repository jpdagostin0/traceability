-- FourierOfFourier100xZoom (_2019/diffyq/part4/long_fourier_scenes.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- A hundred times closer on the last tip, the clock slowed tenfold: the
-- littlest arrows spin frantically while the drawing barely moves.
local Z = require 'parts.zoom'

return function(scene)
  scene:section('Zoomed in a hundred times', { source = 72 })
  local fc = Z.setup(scene, {
    n_vectors = 300, max_circle_stroke_width = 0.3, slow_factor = 0.001, rect_scale_factor = 0.01,
    vector_config = { max_tip_length_to_length_ratio = 0.15 * 0.4, tip_length = 0.05 * 0.2, stroke_width = 3,
      min_length = 0.0001, max_stroke_width_to_length_ratio = 80 * 5 },
  })
  -- run_one_cycle
  fc.vector_clock:set_value(0.3)
  Z.follow_camera(fc, 30, true)
  scene:wait(30)
  Z.reset_camera(scene)
end
