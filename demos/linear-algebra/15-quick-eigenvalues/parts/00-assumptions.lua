-- Assumptions: the teacher assumes you know eigenvalues; not the usual
-- det(A - lambda I) computation.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'This video assumes you know eigenvalues', 0)
  local staging = m.TeacherStudents(scene)
  local teacher, students = staging.teacher, staging:get_students()
  scene:add(staging:get_pi_creatures())
  C.play(scene,
    m.PiCreatureSays(teacher, m.TexText("I'm assuming you know\\\\ what eigenvalues are.")),
    C.change_students(staging, { 'erm', 'happy', 'tease' }, m.ORIGIN),
    { run_time = 2 })
  scene:play(students[1]:animate():change('guilty'):look(m.LEFT))
  scene:wait()

  local eigen_expression = m.Tex('\\text{det}\\left(\\begin{bmatrix} 3 - ' .. C.tc(m.TEAL, '\\lambda')
    .. ' & 1 \\\\ 4 & 1 - ' .. C.tc(m.TEAL, '\\lambda') .. ' \\end{bmatrix}\\right)')
  eigen_expression:move_to(staging:get_hold_up_spot(), m.DOWN)
  eigen_expression:to_edge(m.RIGHT, 2)
  local cross = m.Cross(eigen_expression, { stroke_width = { 2, 5, 5, 2 } })
  local words = m.Text('Not this!', { color = m.RED })
  words:next_to(cross, m.UP, m.MED_LARGE_BUFF)

  scene:play(
    m.RemovePiCreatureBubble(teacher, { target_mode = 'raise_right_hand' }),
    m.FadeIn(eigen_expression, { shift = m.UP }),
    students[2]:animate():change('hesitant'),
    students[3]:animate():change('sassy'))
  scene:play(
    m.ShowCreation(cross),
    m.FadeIn(words, { shift = 0.25 * m.UP }),
    teacher:animate():change('tease', cross),
    students[2]:animate():change('pondering', cross),
    students[3]:animate():change('hesitant', cross))
  scene:wait()
  local fade_rect = m.FullScreenFadeRectangle()
  scene:add(fade_rect)
  scene:remove(students[1])
  scene:add(students[1])
  scene:play(m.FadeIn(fade_rect))
  scene:play(students[1]:animate():change('maybe', cross))
  scene:play(m.Blink(students[1]))
end
