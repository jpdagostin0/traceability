-- RecapTime: "Quick recap time!", and a student who looks confused.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Quick recap', { source = 10.9 })
  local staging = C.teacher_students(scene)
  staging:teacher_says('Quick recap time!')
  C.random_blink(staging)
  scene:wait()
  local student = staging:get_students()[1]
  local everyone = m.VGroup(staging:get_teacher(), staging:get_students()[2], staging:get_students()[3],
    staging.bubbles[staging:get_teacher()])
  scene:play(m.ApplyMethod(everyone, function(c) c:fade(0.7) end),
    m.ApplyMethod(student, function(c) c:change_mode('confused') end))
  scene:play(m.Blink(student))
  scene:wait()
  scene:play(m.ApplyMethod(student, function(c) c:change_mode('pondering'):look(m.LEFT) end))
  scene:play(m.Blink(student))
  scene:wait()
end
