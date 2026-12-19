-- MuchLeftToLearn: that is the high level overview; there is still much to learn.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The high level overview', { source = 656 })
  local staging = C.teacher_students(scene)
  staging:teacher_says('That’s the high \\\\ level overview')
  staging:blink()
  scene:wait()
  scene:section('Much to learn', { source = 684 })
  staging:teacher_says('There is still \\\\ much to learn')
  local modes = { 'raise_right_hand', 'raise_left_hand', 'raise_right_hand' }
  for i, pi in ipairs(staging:get_students()) do
    scene:play(m.ApplyMethod(pi, function(p) p:change_mode(modes[i]) end))
  end
  staging:blink()
  scene:wait()
end
