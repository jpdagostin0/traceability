-- TwoDOneDMatrixMultiplication: [1 -2] times (4, 3) is 4 (1) + 3 (-2).
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local T = require 'parts.matrix-mult'

return function(scene)
  scene:section('Matrix-vector multiplication', { source = 378 })
  T.run(scene)
end
