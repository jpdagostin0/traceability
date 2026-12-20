-- IntroduceEigenbasis: finish with an eigenbasis; it builds on the last video. (stand-in pi creatures)
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Eigenbasis', { source = 782 })
  local staging = C.staging(scene)
  local words1 = m.TexText('Finish with “eigenbasis.”', { color = m.YELLOW })
  local bubble = staging:teacher_says(words1)
  staging:play_student_changes({ 'pondering', 'raise_right_hand', 'erm' })
  C.random_blink(scene, staging, 1)
  local words2 = C.text("Make sure you've \\\\ watched the last video")
  local new_words = m.VGroup(words1:copy(), words2):arrange(m.DOWN, m.MED_SMALL_BUFF)
  new_words:scale(0.8)
  new_words:move_to(bubble.content)
  staging:get_teacher():change_mode('sassy')
  scene:play(m.Write(words2), m.Transform(words1, new_words[1]))
  local student = staging:get_students()[1]
  student:change_mode('guilty')
  scene:play(m.ApplyMethod(student.pupils, function(p) p:shift(m.LEFT * 0.05) end))
  C.random_blink(scene, staging, 2)
end
