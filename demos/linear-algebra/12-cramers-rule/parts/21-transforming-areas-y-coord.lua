-- TransformingAreasYCoord (show_coord_parallelogram): the parallelogram on
-- i-hat and the mystery input has area 1 times y, a signed area.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local A = require 'parts.areas'

return function(scene)
  scene:section('y as an area', { source = 347 })
  local st = A.new(scene, 2, { area = 353, run = 370, signed = 373 })
  A.setup(st)
  A.show_coord_parallelogram(st)
end
