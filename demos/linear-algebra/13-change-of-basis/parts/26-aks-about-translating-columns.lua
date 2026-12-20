-- AksAboutTranslatingColumns: translating the columns of our rotation
-- matrix is tempting, but they describe our basis, not hers.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

return function(scene)
  scene:section('Translate the columns?', { source = 599 })
  local staging = J.teacher_students(scene)
  local matrix = m.Matrix({ { 0, -1 }, { 1, 0 } })
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  matrix:scale(0.7)
  local words = m.TexText('Translate columns of')
  matrix:next_to(words, m.DOWN)
  local content = m.VGroup(words, matrix)
  local student = staging:get_students()[1]
  local said = staging:student_says(content, { index = 1 })
  J.random_blink(staging, 2)

  local bubble = J.small_bubble(student, { fill_opacity = 0 })
  local target = matrix:copy()
  J.add_content(bubble, target)
  local mover = matrix:copy()
  scene:play(m.Transform(said.shape, bubble), m.FadeOut(said.content), m.Transform(mover, target),
    m.ApplyMethod(student, function(c) c:change_mode('pondering') end))
  scene:remove(said.shape, mover)
  staging.bubbles[student] = nil
  scene:add(bubble, target)

  J.random_blink(staging)
  scene:section('Those columns are our basis', { source = 606 })
  local words2 = m.TexText('Those columns still \\\\ represent ', 'our basis', ', not ', 'hers', { arg_separator = '' })
  words2:set_color_by_tex('our basis', m.BLUE)
  words2:set_color_by_tex('hers', m.MAROON_B)
  staging:teacher_says(words2)
  staging:play_student_changes({ 'erm', 'pondering', 'pondering' })
  J.random_blink(staging)
end
