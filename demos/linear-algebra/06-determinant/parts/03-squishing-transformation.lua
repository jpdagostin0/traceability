-- SquishingTransformation: a transformation that squishes space.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Generally squishes space', { source = 28 })
  -- A plane three frames wide, without the faint lines, so it still fills
  -- the screen when squished.
  scene:setup_linear_transformation({
    foreground_plane_kwargs = { x_range = { -22, 22, 1 }, y_range = { -22, 22, 1 }, faded_line_ratio = 0 },
  })
  scene:add_title('Generally squishes space', { scale_factor = 1, buff = 0.3 })
  scene:apply_transposed_matrix({ { 1 / 2, -0.5 }, { 1, 1 / 3 } })
  scene:wait()
end
