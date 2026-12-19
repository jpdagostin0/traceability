-- ShearExampleWithSquare: a shear slants the unit square into a parallelogram of area 1.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A shear keeps the area', { source = 78 })
  C.diagonal_example(scene, { show_square = true, show_coordinates = false, transposed_matrix = { { 1, 0 }, { 1, 1 } } })
end
