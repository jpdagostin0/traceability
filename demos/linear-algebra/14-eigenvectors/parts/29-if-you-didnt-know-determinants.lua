-- IfYouDidntKnowDeterminants: without determinants this would come out of the blue. (stand-in pi creatures)
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Without determinants?', { source = 553 })
  local staging = C.staging(scene)
  local expression = C.row({ '\\det(A-', '\\lambda', 'I)=0' }, { colors = { nil, C.LAMBDA }, buff = 0.05 })
  expression:scale(1.3)
  staging:teacher_says(expression)
  C.random_blink(scene, staging, 1)
  local student = staging:get_students()[1]
  -- get_small_bubble(student): a small thought bubble right above the student.
  local bubble = m.ThoughtBubble(m.TexText('Wait...why?'):scale(0.8), { at = student:get_top() + m.UP * 0.15 })
  bubble:shift_onto_screen()
  student:change_mode('confused')
  scene:play(m.Create(bubble.shape), m.Write(bubble.content))
  C.random_blink(scene, staging, 4)
end
