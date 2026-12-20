-- AskAboutNonUnitVectors: what about non-unit vectors?
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'

return function(scene)
  scene:section('What about non-unit vectors?', { source = 634 })
  local staging = C.teacher_students(scene)
  staging:student_says('What about \\\\ non-unit vectors', { target_mode = 'raise_left_hand' })
  C.blinks(staging, 2)
end
