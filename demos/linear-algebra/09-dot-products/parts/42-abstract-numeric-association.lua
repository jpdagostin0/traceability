-- AbstractNumericAssociation: [u_x u_y] tipped up is the vector (u_x, u_y).
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local A = require 'parts.association'

return function(scene)
  scene:section('The matrix tipped up is a vector', { source = 691 })
  A.run(scene, { { { 'u_x', 'u_y' } } })
end
