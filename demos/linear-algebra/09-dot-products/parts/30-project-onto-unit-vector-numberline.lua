-- ProjectOntoUnitVectorNumberline: a number line placed diagonally, the
-- unit vector u-hat on its 1, and 2D points projected onto it.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local U = require 'parts.unit-numberline'

return function(scene)
  scene:section('A diagonal copy of the number line', { source = 449 })
  local s = U.setup(scene)
  scene:section('Projecting onto the line', { source = 471 })
  U.construct(scene, s)
end
