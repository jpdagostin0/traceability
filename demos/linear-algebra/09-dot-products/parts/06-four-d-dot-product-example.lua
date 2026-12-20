-- FourDDotProductExample: (6, 2, 8, 3) dotted with (1, 8, 5, 3).
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local N = require 'parts.numerical'

return function(scene)
  scene:section('A four-dimensional example', { source = 74 })
  N.run(scene, { v1 = { 6, 2, 8, 3 }, v2 = { 1, 8, 5, 3 }, write_dot_product_words = false })
end
