-- GeneralTwoDOneDMatrixMultiplication: [u_x u_y] times (x, y) is the dot
-- product of u-hat with (x, y).
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local T = require 'parts.matrix-mult'

return function(scene)
  scene:section('Matrix-vector product is the dot product', { source = 601 })
  T.run_general(scene)
end
