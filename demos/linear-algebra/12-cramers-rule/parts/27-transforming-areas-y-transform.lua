-- TransformingAreasYCoord (transform_space, solve_for_coord): A scales the
-- parallelogram's area by det(A); its new area is det of A with the first
-- column kept and the output as second, so y is a ratio of determinants.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local A = require 'parts.areas'

return function(scene)
  scene:section('Areas scale by det(A)', { source = 472 })
  local st = A.fast_forward(scene, 2, { ask = 493, scales = 509, output = 533 })
  A.transform_space(st)
  scene:section('Solve for y', { source = 520 })
  A.solve_for_coord(st)
end
