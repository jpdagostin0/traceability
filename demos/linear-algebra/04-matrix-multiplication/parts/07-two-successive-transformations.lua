-- TwoSuccessiveTransformations: one transformation, then another.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'

return function(scene)
  scene:section('One transformation, then another', { source = 121 })
  local lt = C.lt(scene, { foreground_plane_kwargs = C.WIDE })
  lt:apply_transposed_matrix({ { 2, 1 }, { 1, 2 } })
  lt:apply_transposed_matrix({ { -1, -0.5 }, { 0, -0.5 } })
  scene:wait()
end
