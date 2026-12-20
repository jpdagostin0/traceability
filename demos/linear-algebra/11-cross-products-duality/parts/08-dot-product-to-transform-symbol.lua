-- DotProductToTransformSymbol: a 1x2 matrix acting on (x, y) is the dot
-- product with the vector (2, 1).
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Transform and dot product', { source = 142 })
  scene:clear()
  local coords = { 2, 1 }
  local function v_mob() return m.Tex(C.vect_tex('v'), { color = C.V_COLOR }) end
  local matrix = m.Matrix({ coords })
  local vector = m.Matrix(coords)
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  vector:set_column_colors(m.YELLOW)
  local function input()
    local i = m.Matrix({ 'x', 'y' })
    i:get_entries():set_color_by_gradient(m.X_COLOR, m.Y_COLOR)
    return i
  end
  local left_input, right_input = input(), input()
  local dot, equals = m.Tex('\\cdot'), m.Tex('=')
  local equation = m.VGroup(vector, dot, left_input, equals, matrix, right_input)
  equation:arrange(m.RIGHT, 0.25)
  local left_brace = m.Brace(m.VGroup(vector, left_input))
  local right_brace = m.Brace(matrix, m.UP)
  local left_words = left_brace:get_text('Dot product')
  local right_words = right_brace:get_text('Transform')
  right_words:set_width(right_brace:get_width())

  local right_v_brace = m.Brace(right_input, m.UP)
  local right_v = v_mob():next_to(right_v_brace, m.UP, m.SMALL_BUFF)
  right_input:add(right_v_brace, right_v)
  local left_v_brace = m.Brace(left_input, m.UP)
  local left_v = v_mob():next_to(left_v_brace, m.UP, m.SMALL_BUFF)
  local left_full = m.VGroup(left_input, left_v_brace, left_v)

  scene:add(matrix, right_input)
  scene:play(m.GrowFromCenter(right_brace), m.Write(right_words, { run_time = 1 }))
  scene:wait()
  scene:section('Turned on its side', { source = 155 })
  scene:play(
    m.Write(equals), m.Write(dot),
    m.Transform(matrix:copy(), vector),
    m.Transform(right_input:copy(), left_full)
  )
  scene:play(m.GrowFromCenter(left_brace), m.Write(left_words, { run_time = 1 }))
  scene:wait()
end
