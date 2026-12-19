-- DescribeShear: a shear keeps i-hat and tips j-hat over to (1, 1).
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local describe = require 'parts.describe'

return function(scene)
  scene:section('A shear', { source = 511 })
  scene:clear()
  describe(scene, { { 1, 0 }, { 1, 1 } }, '“Shear”', { 515, 519, 525 })
end
