-- DeclareNewTransformation: playing a transformation in reverse gives a new one.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A new transformation', { source = 255 })
  local staging = C.teacher_students(scene)
  local words = m.TexText('Playing a transformation in\\\\', 'reverse gives a', 'new transformation', { arg_separator = ' ' })
  words[3]:set_color(m.GREEN)
  staging:teacher_says(words)
  staging:play_student_changes({ 'pondering', 'sassy' })
  staging:blink()
  scene:wait(3)
end
