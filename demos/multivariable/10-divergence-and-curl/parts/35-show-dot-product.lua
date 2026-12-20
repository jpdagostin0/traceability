-- ShowDotProduct: the dot product measures how aligned two vectors are.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local P = require 'parts.products'

return function(scene)
  scene:section('The dot product', { source = 715 })
  P.play(scene, false, 2)
end
