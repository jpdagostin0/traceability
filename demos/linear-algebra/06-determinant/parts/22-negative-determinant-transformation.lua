-- NegativeDeterminantTransformation: a transformation that feels like flipping space.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Feels like flipping space', { source = 234 })
  scene:setup_linear_transformation()
  scene:add_title('Feels like flipping space', { scale_factor = 1, buff = 0.3 })
  scene:wait()
  scene:apply_transposed_matrix({ { 1, 1 }, { 2, -1 } })
  scene:wait()
end
