-- ShowCrossProduct: the cross product measures how perpendicular two
-- vectors are (the area of their parallelogram).
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local P = require 'parts.products'

return function(scene)
  scene:section('The cross product', { source = 772 })
  P.play(scene, true, 3)
end
