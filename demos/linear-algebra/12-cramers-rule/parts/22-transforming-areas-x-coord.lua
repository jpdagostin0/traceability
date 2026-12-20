-- TransformingAreasXCoord (show_coord_parallelogram, up to where the video
-- cuts to 3D): the parallelogram on the input and j-hat has area x.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local A = require 'parts.areas'

return function(scene)
  scene:section('x as an area', { source = 395 })
  local st = A.new(scene, 1)
  A.setup(st)
  A.show_coord_parallelogram(st, { short = true })
end
