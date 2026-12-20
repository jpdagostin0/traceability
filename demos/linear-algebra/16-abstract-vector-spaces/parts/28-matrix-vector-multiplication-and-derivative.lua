-- MatrixVectorMultiplicationAndDerivative: matrix-vector products and derivatives are both linear transformations.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('Members of the same family', { source = 659 })
  local staging = C.teacher_students(scene)
  local cast = C.cast(staging)
  local matrix = m.Matrix({ { 3, 1 }, { 0, 2 } })
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  local vector = m.Matrix({ 'x', 'y' })
  vector:set_column_colors(m.YELLOW)
  local mv_mult = m.VGroup(matrix, vector)
  mv_mult:arrange(m.RIGHT)
  mv_mult:scale(0.75)
  local arrow = m.Tex('\\Leftrightarrow')
  local deriv = m.Tex('\\dfrac{df}{dx}')
  local group = m.VGroup(mv_mult, arrow, deriv)
  group:arrange(m.RIGHT, m.MED_SMALL_BUFF)
  arrow:set_color(m.BLACK)
  local bubble = staging:teacher_says(group, { target_mode = 'speaking' })
  C.random_blink(scene, cast, 1)

  local target = group:copy()
  target:scale(0.8)
  target[2]:set_color(m.WHITE)
  local words = m.TexText('Linear transformations')
  local h_line = m.Line(m.ORIGIN, m.RIGHT):scale(words:get_width())
  h_line:next_to(words, m.DOWN)
  target:next_to(h_line, m.DOWN, m.MED_SMALL_BUFF)
  local new_group = m.VGroup(words, h_line, target)
  new_group:move_to(group)
  staging:get_teacher():change_mode('hooray')
  scene:play(m.Transform(group, target), m.Create(h_line), m.Write(words))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  C.random_blink(scene, cast, 3)
end
