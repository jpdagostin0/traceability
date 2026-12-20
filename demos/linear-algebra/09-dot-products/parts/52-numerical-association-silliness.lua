-- NumericalAssociationSilliness (a copy of GeneralTwoDOneDMatrixMultiplication):
-- numerically, just two computations that look alike.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local T = require 'parts.matrix-mult'

return function(scene)
  scene:section('Two computations that look alike', { source = 788 })
  T.run_general(scene)
end
