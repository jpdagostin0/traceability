-- TranslateToTheWorldOfTransformations: dotting with a vector is applying
-- the transform that vector tipped on its side describes.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local T = require 'parts.matrix-mult'

return function(scene)
  scene:section('Into the world of transformations', { source = 781 })
  scene:clear()
  local s = T.config({ order_left_to_right = true })
  local v1, v2 = m.Matrix({ 'x_1', 'y_1' }), m.Matrix({ 'x_2', 'y_2' })
  v1:set_column_colors(C.V_COLOR)
  v2:set_column_colors(C.W_COLOR)
  local dot = m.Tex('\\cdot')
  local matrix = m.Matrix({ { 'x_1', 'y_1' } })
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  local dot_product = m.VGroup(v1, dot, v2)
  dot_product:arrange(m.RIGHT)
  matrix:next_to(v2, m.LEFT)
  local brace = m.Brace(matrix, m.UP)
  local word = m.TexText('Transform')
  word:set_width(brace:get_width())
  word:next_to(brace, m.UP, m.SMALL_BUFF)
  word:set_color(m.BLUE)

  scene:play(m.Write(dot_product))
  scene:wait()
  scene:play(m.FadeOut(dot), m.ReplacementTransform(v1, matrix))
  scene:play(m.GrowFromCenter(brace), m.Write(word))
  scene:wait()
  T.show_product(scene, s, matrix, v2)
  scene:wait()
end
