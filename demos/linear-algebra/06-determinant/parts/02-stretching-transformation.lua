-- StretchingTransformation: a transformation that stretches space.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Generally stretches space', { source = 22 })
  scene:setup_linear_transformation()
  scene:add_title('Generally stretches space', { scale_factor = 1, buff = 0.3 })
  scene:apply_transposed_matrix({ { 3, 1 }, { -1, 2 } })
  scene:wait()
end
