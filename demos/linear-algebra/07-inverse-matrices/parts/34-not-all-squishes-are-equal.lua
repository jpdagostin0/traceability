-- NotAllSquishesAreCreatedEqual: some squishes feel squishier.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Some squishes feel squishier', { source = 463 })
  local staging = C.teacher_students(scene)
  staging:student_says('Some squishes feel \\\\ ...squishier')
  staging:blink()
  staging:blink()
end
