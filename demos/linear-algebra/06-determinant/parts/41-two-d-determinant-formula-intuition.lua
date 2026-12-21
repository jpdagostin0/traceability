-- TwoDDeterminantFormulaIntuition: why ad - bc: a stretches i-hat, d stretches j-hat, a shear keeps the area, then b and c tilt the parallelogram.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Where ad - bc comes from', { source = 465 })
  scene:setup_linear_transformation()
  scene:add_unit_square()
  local a, b, c, d = 3, 2, 3.5, 2

  -- The video composites TwoDDeterminantFormula's states in the upper left:
  -- det([a 0; 0 d]) = ad - 0*0, then b, then c come back.
  local function formula(bs, cs, rhs_b, rhs_c)
    local matrix = m.Matrix({ { 'a', bs }, { cs, 'd' } })
    matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
    local det_text = m.get_det_text(matrix)
    local rhs = m.Tex('=', 'a', 'd', '-', rhs_b, rhs_c)
    rhs[2]:set_color(m.X_COLOR)
    rhs[3]:set_color(m.Y_COLOR)
    rhs[5]:set_color(m.Y_COLOR)
    rhs[6]:set_color(m.X_COLOR)
    local group = m.VGroup(m.VGroup(det_text, matrix), rhs)
    group:arrange(m.RIGHT, 0.15)
    group:to_corner(m.UL, 0.3)
    group = m.VGroup(m.BackgroundRectangle(group, { fill_opacity = 1 }), group)
    return group
  end
  local hud = formula('0', '0', '0', '\\cdot 0')
  scene:add_foreground_mobject(hud)

  scene:wait()
  scene:apply_transposed_matrix({ { a, 0 }, { 0, 1 } })
  local i_brace = m.Brace(scene.i_hat, m.DOWN)
  local width = m.Tex('a', { color = m.X_COLOR }):scale(1.5)
  width:next_to(i_brace, m.DOWN, m.SMALL_BUFF)
  width:add_background_rectangle()
  scene:play(m.GrowFromCenter(i_brace), m.Write(width))
  scene:wait()

  scene:apply_transposed_matrix({ { 1, 0 }, { 0, d } })
  local side_brace = m.Brace(scene.square, m.RIGHT)
  local height = m.Tex('d', { color = m.Y_COLOR }):scale(1.5)
  height:next_to(side_brace, m.RIGHT, m.SMALL_BUFF)
  height:add_background_rectangle()
  scene:play(m.GrowFromCenter(side_brace), m.Write(height))
  scene:wait()

  scene:section('A parallelogram with base a, height d', { source = 495 })
  scene:apply_transposed_matrix({ { 1, 0 }, { b / d, 1 } }, {
    added_anims = {
      m.Transform(hud, formula('b', '0', 'b', '\\cdot 0')),
      side_brace:animate():shift(m.RIGHT * b),
      height:animate():shift(m.RIGHT * b),
    },
  })
  scene:wait()
  scene:play(m.FadeOut(i_brace), m.FadeOut(side_brace), m.FadeOut(width), m.FadeOut(height))
  scene:section('b and c both nonzero', { source = 505 })
  -- manim's matrices are transposed; these are the same maps rows first.
  local matrix1 = C.mul2({ { a, b }, { c, d } }, C.inv2({ { a, b }, { 0, d } }))
  local matrix2 = C.mul2({ { a, b }, { -c, d } }, C.inv2({ { a, b }, { c, d } }))
  scene:apply_matrix(matrix1, { path_arc = 0, added_anims = { m.Transform(hud, formula('b', 'c', 'b', 'c')) } })
  scene:wait()
  scene:apply_matrix(matrix2, { path_arc = 0 })
  scene:wait()
end
