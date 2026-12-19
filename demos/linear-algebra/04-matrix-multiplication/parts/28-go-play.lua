-- GoPlay: "Go play!" and a student imagining transformations. The
-- original's bubble is a green screen for footage; here it stays empty.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Go play', { source = 571 })
  local staging = C.teacher_students(scene)
  staging:teacher_says('Go play!')
  staging:play_student_changes({ 'happy', 'happy', 'happy' })
  C.random_blink(staging)
  local student = staging:get_students()[3]
  local content = m.Rectangle({ width = 4, height = 2.6, stroke_width = 0 })
  local bubble = m.ThoughtBubble(content, { kind = 'thought' })
  bubble:next_to(student, m.UP, 0.1, m.LEFT)
  bubble:shift(m.LEFT * 1.5)
  scene:play(m.GrowFromCenter(bubble), m.ApplyMethod(student, function(c) c:look(m.UL) end))
  scene:play(m.ApplyMethod(student, function(c) c:change_mode('pondering') end))
  for _ = 1, 3 do
    C.random_blink(staging)
    scene:wait(2)
  end
end
