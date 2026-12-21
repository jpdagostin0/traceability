-- NameImplicitDifferentation: "Implicit differentiation" over x^2 + y^2 =
-- 5^2 and its derivative; the students are confused, the teacher says not
-- to worry.
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (_2017/eoc/chapter6.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Implicit differentiation', { source = 185.1 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging.creatures)
  local teacher = staging:get_teacher()

  local title = m.TexText("``Implicit differentiation''")
  local equation = m.Tex('x^2', '+', 'y^2', '=', '5^2')
  local derivative = m.Tex('2x\\,', 'dx', '+', '2y\\,', 'dy', '=', '0')
  derivative[2]:set_color(m.GREEN)
  derivative[5]:set_color(m.RED)
  local arrow = m.Arrow(m.ORIGIN, m.DOWN, { buff = m.SMALL_BUFF, color = m.YELLOW_C })
  local group = m.VGroup(title, equation, arrow, derivative)
  group:arrange(m.DOWN)
  group:to_edge(m.UP)

  scene:add(title, equation)
  scene:play(teacher:animate():change_mode('raise_right_hand'), m.ShowCreation(arrow))
  scene:play(m.ReplacementTransform(equation:copy(), derivative))
  staging:play_student_changes({ 'confused', 'confused', 'confused' }, { look_at = derivative })
  scene:wait(2)
  scene:play(group:animate():scale(0.7):to_corner(m.UL))
  staging:teacher_says("Don't worry...")
  staging:play_student_changes({ 'happy', 'happy', 'happy' })
  scene:wait(3)
end
