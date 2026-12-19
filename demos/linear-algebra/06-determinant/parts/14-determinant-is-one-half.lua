-- DeterminantIsOneHalf: a transformation of determinant one half.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Determinant one half', { source = 177 })
  C.name_determinant(scene, {
    t_matrix = { { 0.5, -0.5 }, { 0.5, 0.5 } },
    foreground_plane_kwargs = { x_range = { -15, 15, 1 }, y_range = { -15, 15, 1 }, faded_line_ratio = 0 },
  })
end
