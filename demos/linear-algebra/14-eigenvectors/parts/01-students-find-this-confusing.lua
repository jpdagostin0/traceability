-- StudentsFindThisConfusing: why are we doing this, and what does it mean? (stand-in pi creatures)
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Students find this confusing', { source = 19 })
  local staging = C.staging(scene)
  local title = m.TexText('Eigenvectors and Eigenvalues')
  title:to_edge(m.UP)
  scene:play(m.Write(title))
  staging:look_at(title)
  local students = staging:get_students()
  staging:play_student_changes({ 'confused', 'tired', 'sassy' })
  C.random_blink(scene, staging, 1)
  local b1 = staging:student_says(m.TexText('Why are we doing this?'):scale(0.85), { index = 1, run_time = 2 })
  local q1 = b1.content:copy()
  scene:add(q1)
  local q1_target = q1:copy():scale(0.8):move_to(m.vec(0, -0.2, 0)):to_edge(m.LEFT)
  local b2 = staging:student_says(m.TexText('What does this actually mean?'):scale(0.75), { index = 3,
    added_anims = { m.Transform(q1, q1_target) } })
  local q2 = b2.content:copy()
  scene:add(q2)
  local q2_target = q2:copy():scale(0.8)
  q2_target:next_to(q1_target, m.DOWN, m.MED_SMALL_BUFF, m.LEFT)
  local equation = m.Tex('\\det\\left(\\begin{bmatrix} a-\\lambda & b \\\\ c & d-\\lambda \\end{bmatrix}\\right)=0',
    { color = m.YELLOW })
  equation:scale(0.8)
  staging:teacher_says(equation, { added_anims = { m.Transform(q2, q2_target) } })
  staging:play_student_changes({ 'confused', 'confused', 'confused' })
  C.random_blink(scene, staging, 2)
  local _ = students
end
