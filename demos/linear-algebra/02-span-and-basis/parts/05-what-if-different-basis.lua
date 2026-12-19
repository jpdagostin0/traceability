-- WhatIfWeChoseADifferentBasis: a title card.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'

return function(scene)
  scene:section('A different basis?', { source = 114 })
  scene:clear()
  C.write_words(scene, 'What if we chose different basis vectors?')
end
