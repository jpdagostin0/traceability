-- TransformingAreasXCoord (transform_space, solve_for_coord): the same for
-- x, with the output as the first column.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local A = require 'parts.areas'

return function(scene, ctx)
  scene:section('The same for x', { source = 565 })
  local st = A.fast_forward(scene, 1, { scales = 576 })
  A.transform_space(st)
  scene:section('Solve for x', { source = 593 })
  A.solve_for_coord(st)
  ctx.areas = st
end
