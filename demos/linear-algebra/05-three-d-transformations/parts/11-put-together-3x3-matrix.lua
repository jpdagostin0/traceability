-- PutTogether3x3Matrix: the coordinates where i-hat, j-hat and k-hat land
-- become the columns of a 3x3 matrix, nine numbers describing the whole
-- transformation. Written over the transformed basis of the previous part.
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local P = require 'parts.put-together'

return function(scene)
  scene:section('A 3x3 matrix', { source = 125 })
  -- Lift the 3D picture above the columns written at the bottom.
  scene:move_camera({ focus = { 0, 0, -1.2 }, run_time = 1 })
  P.construct(scene, P.CONFIG)
end
