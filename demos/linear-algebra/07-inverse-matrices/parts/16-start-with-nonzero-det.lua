-- StartWithNonzeroDetCase: start with the nonzero determinant case.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Start with det not zero', { source = 231 })
  local staging = C.teacher_students(scene)
  local words = m.TexText("Let's start with \\\\", 'the', '$\\det(A) \\ne 0$', 'case', { arg_separator = ' ' })
  words[3]:set_color(m.TEAL)
  staging:teacher_says(words)
  staging:blink()
  staging:play_student_changes({ 'pondering', 'happy', 'pondering' })
  scene:wait(2)
end
