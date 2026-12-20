-- Rotate90Degrees: a quarter turn knocks every vector off its span.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A 90 degree rotation', { source = 649 })
  C.rotate_90_setup(scene)
  scene:wait()
  scene:apply_transposed_matrix(scene.t_matrix)
  scene:wait()
end
