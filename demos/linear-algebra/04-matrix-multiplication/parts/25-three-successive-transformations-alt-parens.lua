-- ThreeSuccessiveTransformationsAltParens: (AB)C.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local T = require 'parts.24-three-successive-transformations'

return function(scene)
  scene:section('(AB)C', { source = 544 })
  T.show(scene, '(AB)C')
end
