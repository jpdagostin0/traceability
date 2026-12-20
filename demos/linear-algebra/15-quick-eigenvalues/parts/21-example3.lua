-- Example3: [[3, 11], [1, 11]]: 7 +- sqrt(27).
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local general = require 'parts.general_example'

return function(scene)
  C.start(scene, 'Example: [[3, 11], [1, 11]]', 379)
  general(scene, { { 3, 11 }, { 1, 11 } })
end
