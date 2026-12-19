-- ExampleTransformation: space smooshed around, grid lines parallel and
-- evenly spaced, the origin fixed.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'

return function(scene)
  scene:section('Linear transformations', { source = 25 })
  local lt = C.lt(scene)
  lt:apply_transposed_matrix({ { 3, 0 }, { 1, 2 } })
  scene:wait(2)
end
