-- UnderstandingProjection (a copy of ProjectOntoUnitVectorNumberline): to
-- sum up, the dot product is a tool for understanding projections.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local U = require 'parts.unit-numberline'

return function(scene)
  scene:section('To sum up: projections', { source = 767 })
  local s = U.setup(scene, { animate_setup = false })
  U.construct(scene, s)
end
