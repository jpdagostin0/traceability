-- Example2: [[2, 7], [1, 8]]: 5 +- sqrt(16) = 9, 1.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local general = require 'parts.general_example'

return function(scene)
  C.start(scene, 'Example: [[2, 7], [1, 8]]', 348)
  general(scene, { { 2, 7 }, { 1, 8 } }, '5 \\pm 4 = 9,\\,1', { try_another = true })
end
