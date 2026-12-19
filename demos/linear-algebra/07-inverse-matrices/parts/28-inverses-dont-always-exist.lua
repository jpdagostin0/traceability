-- InversesDontAlwaysExist: A inverse does not always exist.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('No inverse', { source = 403 })
  local staging = C.teacher_students(scene)
  staging:teacher_says('$A^{-1}$ doesn’t always exist')
  staging:blink()
  scene:wait()
  staging:blink()
end
