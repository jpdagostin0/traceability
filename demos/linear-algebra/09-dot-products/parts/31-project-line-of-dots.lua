-- ProjectLineOfDots: evenly spaced dots stay evenly spaced on the line, so
-- the projection is linear.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local U = require 'parts.unit-numberline'

return function(scene)
  scene:section('Projection passes the dots test', { source = 479 })
  local s = U.setup(scene, { randomize_dots = false, animate_setup = false })
  U.construct(scene, s)
end
