-- NotToLearnItAllNow: the goal is not to learn it all now.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Not to learn it all now', { source = 694 })
  local staging = C.teacher_students(scene)
  staging:teacher_says('The goal is not to \\\\ learn it all now')
  staging:blink()
  scene:wait()
  staging:blink()
end
