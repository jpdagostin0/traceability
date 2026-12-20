-- AssociationBetweenMatricesAndVectors: [2 7] and [1 -2] against the
-- vectors (2, 7) and (1, -2).
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local A = require 'parts.association'

return function(scene)
  scene:section('Matrices on their side', { source = 397 })
  A.run(scene, { { { 2, 7 } }, { { 1, -2 } } })
end
