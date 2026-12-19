-- SecondDeterminantIsZeroExamlpe: everything squished onto a point.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Determinant 0: onto a point', { source = 190 })
  C.name_determinant(scene, { t_matrix = { { 0, 0 }, { 0, 0 } }, show_basis_vectors = false })
end
