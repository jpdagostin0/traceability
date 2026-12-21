-- RotationThenShear: the video shows the class that finally carries the name
-- in chapter4.py (FirstShearThenRotation's subclass, "First rotation then
-- shear" as the title), cut before the coordinates are written.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'
local F = require 'parts.20-first-shear-then-rotation'

return function(scene)
  scene:section('A rotation, then a shear', { source = 127 })
  F.show(scene, 'First rotation then shear', C.ROTATION, C.SHEAR, { no_coordinates = true })
  scene:wait(2)
end
