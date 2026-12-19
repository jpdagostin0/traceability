-- PumpVectorThroughRotationThenShear: a vector through the rotation, then
-- the shear.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'

return function(scene)
  scene:section('A vector through both', { source = 183 })
  local lt = C.lt(scene, { foreground_plane_kwargs = C.TALL })
  lt:add_vector({ 2, 3 })
  lt:apply_transposed_matrix(C.ROTATION, { run_time = 2 })
  lt:apply_transposed_matrix(C.SHEAR, { run_time = 2 })
  scene:wait()
end
