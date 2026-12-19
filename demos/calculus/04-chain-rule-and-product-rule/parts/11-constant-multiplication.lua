-- ConstantMultiplication: what about d/dx of 2 sin(x)? It is 2 cos(x). A
-- TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Multiplying by a constant', { source = 500 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local question = m.TexText('What about $\\dfrac{d}{dx}(2\\sin(x))$?')
  local answer = m.TexText('$2\\cos(x)$')
  local bubble = staging:teacher_says(question)
  scene:wait()
  -- The question goes up to the top edge as the student answers.
  local top = bubble.content:copy()
  scene:add(top)
  staging:remove_bubbles()
  scene:play(top:animate():to_edge(m.UP))
  staging:student_says(answer, { target_mode = 'hooray' })
  staging:get_teacher():change_mode('happy')
  scene:play(m.Blink(staging:get_teacher()))
  staging:play_student_changes({ 'pondering', 'hooray', 'pondering' })
  scene:wait(3)
end
