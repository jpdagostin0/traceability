-- VectorsInThePlane: vectors all over the plane become dots, then the plane.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local dots = require 'parts.dots'

return function(scene)
  scene:section('All vectors as points', { source = 319 })
  scene:clear()
  dots.in_the_plane(scene)
end
