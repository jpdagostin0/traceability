-- CoordinatesAsScalars: the coordinates of (3, -2) scale i-hat and j-hat,
-- and the vector is the sum 3 i-hat + (-2) j-hat.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local scalars = require 'parts.scalars'

return function(scene)
  scene:section('Coordinates as scalars', { source = 32 })
  scene:clear()
  scalars.construct(scene, { 3, -2 }, { idea = 36, basis = 45, scale = 62, sum = 74 })
end
