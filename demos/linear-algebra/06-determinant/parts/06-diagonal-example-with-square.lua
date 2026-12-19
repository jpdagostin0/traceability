-- DiagonalExampleWithSquare: the matrix with columns (3, 0) and (0, 2) turns the unit square into a 3 by 2 rectangle: area 6.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Scaling i-hat by 3 and j-hat by 2', { source = 47 })
  C.diagonal_example(scene, { show_square = true, show_coordinates = true, transposed_matrix = { { 3, 0 }, { 0, 2 } } })
end
