-- RotationThenShear (the second class of that name, a
-- FirstShearThenRotation): i-hat ends at (1, 1), j-hat at (-1, 0).
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'
local F = require 'parts.20-first-shear-then-rotation'

return function(scene)
  scene:section('First rotation, then shear', { source = 473 })
  F.show(scene, 'First rotation then shear', C.ROTATION, C.SHEAR)
end
