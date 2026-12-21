-- PlayWithThisIdea: hard questions are best played with; A(x) and x
-- squared. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local T = require 'parts.thumbs'

return function(scene)
  scene:section('Play with the idea', { source = 673 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says(m.TexText('Play with', 'the', 'thought!', { arg_separator = ' ' }), { target_mode = 'hooray' })
  staging:play_student_changes({ 'happy', 'happy', 'happy' })
  scene:wait()
  local equation = m.Tex('A(x)', '\\leftrightarrow', 'x^2')
  equation:set_color_by_tex('x^2', m.BLUE)
  scene:section('A(x) and x squared', { source = 690 })
  -- The video shows the area under x squared in the corner meanwhile.
  local thumb = T.parabola_area():set_height(2.8):to_corner(m.UL, m.MED_SMALL_BUFF)
  staging:teacher_says(equation, { target_mode = 'sassy', added_anims = { m.FadeIn(thumb) } })
  staging:play_student_changes({ 'thinking', 'thinking', 'thinking' })
  scene:wait(2)
end
