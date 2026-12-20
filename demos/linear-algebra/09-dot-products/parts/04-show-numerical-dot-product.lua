-- ShowNumericalDotProduct: pair up the coordinates, multiply, add.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local N = require 'parts.numerical'

return function(scene)
  scene:section('Numerically: pair up, multiply, add', { source = 51 })
  N.run(scene)
end
