-- ShowVaryingLinearCombinations: two new vectors v and w, scaled by two
-- scalars and added, for several choices; the same scalars mean a different
-- vector than with i-hat and j-hat.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local lincomb = require 'parts.lincomb'

return function(scene)
  scene:section('Other basis vectors', { source = 121 })
  scene:clear()
  lincomb.construct(scene, { sources = { sum = 127, scale = 137, compare = 152 } })
end
