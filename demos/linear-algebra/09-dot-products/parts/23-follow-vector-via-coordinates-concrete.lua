-- FollowVectorViaCoordinatesConcrete: (4, 3) = 4 i-hat + 3 j-hat lands on
-- 4 (1) + 3 (-2) = -2.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local F = require 'parts.follow-vector'

return function(scene)
  scene:section('Following the vector (4, 3)', { source = 341 })
  F.run(scene, { v_coords = { 4, 3 }, concrete = true,
    sections = { transform = { 'After the transformation', 361 } } })
end
