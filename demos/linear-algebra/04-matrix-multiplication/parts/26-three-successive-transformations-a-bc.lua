-- ThreeSuccessiveTransformations: A(BC), the same three in the same order.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local T = require 'parts.24-three-successive-transformations'

return function(scene)
  scene:section('A(BC)', { source = 552 })
  T.show(scene, 'A(BC)')
end
