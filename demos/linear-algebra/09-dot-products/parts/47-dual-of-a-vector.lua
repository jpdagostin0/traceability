-- DualOfAVector (a copy of ScaleUpUHat): the dual of a vector is the
-- transformation it encodes. The video shows its opening.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local S = require 'parts.scale-up'

return function(scene)
  scene:section('The dual of a vector', { source = 751 })
  local s = S.setup(scene)
  S.scale_u_hat(scene, s)
  S.show_matrix(scene, s)
end
