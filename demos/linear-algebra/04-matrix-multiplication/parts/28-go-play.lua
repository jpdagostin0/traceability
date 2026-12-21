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
  -- ThoughtBubble(direction = RIGHT, width = 6, height = 5) pinned to the
  -- last student, up and to its left; its green screen showed a transformed
  -- grid in the video.
  local content = require('parts.stills').transformed_grid(4.4, 1.8, { 1, 0.4 }, { -0.5, 1 }, 0.8)
  local bubble = m.ThoughtBubble(content, { kind = 'thought', direction = m.RIGHT,
    at = student:get_corner(m.UL) + m.LEFT * 0.1 })
  bubble:shift_onto_screen()
  scene:play(m.GrowFromCenter(bubble), m.ApplyMethod(student, function(c) c:look(m.UL) end))
  scene:play(m.ApplyMethod(student, function(c) c:change_mode('pondering') end))
  for _ = 1, 3 do
    C.random_blink(staging)
    scene:wait(2)
  end
end
