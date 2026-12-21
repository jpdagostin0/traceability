-- AskAboutInfiniteSum: why stop? Adding infinitely many terms, a series;
-- the Taylor polynomial becomes the Taylor series, but be careful.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Why stop?', { source = 1033 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local students = staging:get_students()
  local randy = students[2]
  local big_rect = m.Rectangle({ width = m.FRAME_WIDTH, height = m.FRAME_HEIGHT, stroke_width = 0,
    fill_color = m.BLACK, fill_opacity = 0.7 })
  local series = m.Tex('\\cos(x)', '\\approx', '1 - \\frac{x^2}{2!} + \\frac{x^4}{4!}', ' - \\frac{x^6}{6!}', '+\\cdots')
  series:next_to(randy, m.UP, 2)
  local rhs = m.VGroup(series[3], series[4], series[5])
  local arrow = m.Arrow(rhs:get_left(), rhs:get_right())
  arrow:next_to(rhs, m.UP)
  local words = m.TexText('Add infinitely many')
  words:next_to(arrow, m.UP)
  staging:teacher_says('We could call \\\\ it an end here')
  staging:play_student_changes({ 'erm', 'erm', 'erm' })
  scene:wait(3)
  local teacher = staging:get_teacher()
  scene:play(m.RemovePiCreatureBubble(teacher), students[1]:animate():change_mode('plain'),
    students[3]:animate():change_mode('plain'), m.FadeIn(big_rect), randy:animate():change_mode('pondering'))
  staging.bubbles[teacher] = nil
  scene:add(randy)
  scene:play(m.Write(series))
  scene:play(m.Create(arrow), m.Write(words))
  scene:wait(3)
  scene:section('Infinite sums are series', { source = 1050 })
  local series_def = m.TexText('Infinite sum $\\Leftrightarrow$ series')
  local taylor_series = m.TexText('Taylor series')
  series_def:move_to(words)
  taylor_series:move_to(words)
  local brace = m.Brace(series[3], m.DOWN)
  local taylor_polynomial = brace:get_text('Taylor polynomial')
  scene:play(m.ReplacementTransform(words, series_def))
  scene:wait()
  scene:play(m.GrowFromCenter(brace), m.Write(taylor_polynomial))
  scene:wait(2)
  local def_target = series_def:copy():scale(0.7):to_corner(m.UR)
  scene:play(m.Transform(series_def, def_target), m.FadeIn(taylor_series))
  scene:play(randy:animate():change('thinking', taylor_series))
  scene:wait()
  scene:section('Be careful', { source = 1065 })
  local teacher = staging:get_teacher()
  scene:add(teacher)
  staging:teacher_says('Be careful')
  scene:play(randy:animate():change('hesitant', teacher))
  scene:wait(2)
  scene:play(randy:animate():change('confused', series))
  scene:wait(3)
end
