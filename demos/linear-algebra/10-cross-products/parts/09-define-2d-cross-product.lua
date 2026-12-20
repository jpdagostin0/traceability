-- Define2dCrossProduct: v cross w is the determinant of the matrix with
-- columns v and w; that matrix moves i-hat and j-hat to v and w, the unit
-- square to their parallelogram, and flips orientation when v is on the
-- left of w; v cross w = -w cross v.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local D = require 'parts.define'

return function(scene)
  scene:section('The determinant computes it', { source = 157 })
  scene:clear()
  local st = D.new(scene, { v_coords = { 3, 1 }, w_coords = { 2, -1 } })
  D.initial_definition(st)
  scene:section('The matrix moves i-hat and j-hat to v and w', { source = 171 })
  D.show_transformation(st)
  scene:section('The unit square becomes the parallelogram', { source = 186 })
  D.transform_square(st)
  scene:section('Orientation and the sign', { source = 212 })
  D.show_orientation_rule(st)
end
