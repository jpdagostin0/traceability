-- TwoDDotProductExample: (1, 2) dotted with (3, 4).
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local N = require 'parts.numerical'

return function(scene)
  scene:section('(1, 2) dot (3, 4)', { source = 66 })
  N.run(scene, { v1 = { 1, 2 }, v2 = { 3, 4 } })
end
