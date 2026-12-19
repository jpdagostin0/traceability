-- SolutionsCanStillExist: solutions can still exist when the determinant is zero.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Solutions can still exist', { source = 446 })
  local staging = C.teacher_students(scene)
  local words = m.TexText('Solutions can still exist when', '$\\det(A) = 0$', { arg_separator = ' ' })
  words[2]:set_color(m.TEAL)
  staging:teacher_says(words)
  staging:blink()
  staging:blink()
end
