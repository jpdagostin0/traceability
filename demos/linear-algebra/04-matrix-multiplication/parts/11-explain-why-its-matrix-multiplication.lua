-- ExplainWhyItsMatrixMultiplication: shear times (rotation times v) equals
-- the composition times v, so the composition is the product, read right
-- to left like f(g(x)).
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('The product of two matrices', { source = 189 })
  scene:clear()
  local vect = m.Matrix({ 'x', 'y' })
  vect:get_entries():set_color(m.YELLOW)
  local rot_matrix = m.Matrix({ { 0, -1 }, { 1, 0 } })
  rot_matrix:set_color(m.TEAL)
  local shear_matrix = m.Matrix({ { 1, 1 }, { 0, 1 } })
  shear_matrix:set_color(m.PINK)
  local l_paren, r_paren = m.Tex('\\Big('), m.Tex('\\Big)')
  for _, p in ipairs({ l_paren, r_paren }) do p:set_height(1.4 * vect:get_height()) end
  local long_way = m.VGroup(shear_matrix, l_paren, rot_matrix, vect, r_paren)
  long_way:arrange(m.RIGHT, 0.1)
  long_way:to_edge(m.LEFT):shift(m.UP)
  local equals = m.Tex('=')
  equals:next_to(long_way, m.RIGHT)

  local comp_matrix = m.Matrix({ { 1, -1 }, { 1, 0 } })
  comp_matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  local vect_copy = vect:copy()
  local short_way = m.VGroup(comp_matrix, vect_copy)
  short_way:arrange(m.RIGHT, 0.1)
  short_way:next_to(equals, m.RIGHT)

  local colors = { m.TEAL, m.PINK, m.X_COLOR }
  for k, pair in ipairs({ { rot_matrix, 'Rotation' }, { shear_matrix, 'Shear' }, { comp_matrix, 'Composition' } }) do
    local matrix, word = pair[1], pair[2]
    local brace = m.Brace(matrix)
    local text = m.TexText(word)
    text:next_to(brace, m.DOWN)
    brace:set_color(colors[k])
    text:set_color(colors[k])
    matrix:add(brace, text)
    if k == 3 then text:set_color_by_gradient(m.TEAL, m.PINK) end
  end

  scene:add(vect)
  scene:play(m.Write(rot_matrix))
  scene:wait()
  scene:section('Then the shear', { source = 200 })
  scene:play(m.Write(l_paren), m.Write(r_paren), m.Write(shear_matrix))
  scene:wait()
  scene:section('The same as one matrix', { source = 206 })
  scene:play(m.Write(equals), m.Write(comp_matrix), m.Write(vect_copy))
  scene:wait()
  scene:section('The product', { source = 222 })
  scene:play(m.FadeOut(l_paren), m.FadeOut(r_paren), m.FadeOut(vect), m.FadeOut(vect_copy))
  comp_matrix:add(equals)
  local matrices = m.VGroup(shear_matrix, rot_matrix, comp_matrix)
  scene:play(matrices:animate():arrange(m.RIGHT, 0.1, { aligned_edge = m.UP }))
  scene:wait()
  -- The video speaks the next sentence faster than the narration allows:
  -- this stretch of the scene runs 2 s longer than the video's.
  scene:section('The forest of numbers', { source = 230 })
  scene:wait(17)

  scene:section('Read right to left', { source = 245 })
  local arrow = m.Arrow(rot_matrix[1]:get_right(), shear_matrix[1]:get_left(), { color = m.YELLOW_C })  -- 2016 Arrow default
  local lift = matrices:get_top()[2] + 0.2
  arrow:shift(m.UP * (lift - arrow:get_center()[2] + 0.2))
  local words = m.TexText('Read right to left')
  words:next_to(arrow, m.UP)
  local functions = m.Tex('f(g(x))')
  functions:next_to(words, m.UP)
  scene:play(m.Create(arrow))
  scene:play(m.Write(words))
  scene:wait()
  scene:section('Function notation', { source = 257 })
  scene:play(m.Write(functions))
  scene:wait()
end
