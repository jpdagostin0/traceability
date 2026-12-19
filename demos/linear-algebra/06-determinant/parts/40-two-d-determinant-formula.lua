-- TwoDDeterminantFormula: det [[a, b], [c, d]] = ad - bc, with b and c zeroed and restored.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The 2D formula', { source = 457 })
  scene:clear()
  local eq = m.TexText('=')
  local matrix = m.Matrix({ { 'a', 'b' }, { 'c', 'd' } })
  matrix:set_column_colors(C.X_COLOR, C.Y_COLOR)
  local entries = matrix:get_entries()
  local ma, mb, mc = entries[1], entries[2], entries[3]
  ma:shift(m.DOWN * 0.1)
  mc:shift(m.DOWN * 0.7 * mc:get_height())
  local det_text = m.get_det_text(matrix)
  m.VGroup(matrix, det_text):next_to(eq, m.LEFT)
  local formula = m.Tex('a', 'd', '-', 'b', 'c', { arg_separator = '' })
  formula:next_to(eq, m.RIGHT)
  formula:shift(m.UP * 0.1)
  local a, d, b, c = formula[1], formula[2], formula[4], formula[5]
  a:set_color(C.X_COLOR)
  c:set_color(C.X_COLOR)
  b:set_color(C.Y_COLOR)
  d:set_color(C.Y_COLOR)

  local zero, original = {}, {}
  for _, mob in ipairs({ mb, mc, b, c }) do
    zero[mob] = m.Tex(mob == c and '\\cdot 0' or '0', { color = mob:get_color() })
    zero[mob]:move_to(mob, m.DL)
    original[mob] = mob:copy()
  end
  zero[c]:shift(m.RIGHT * 0.1)

  scene:add(matrix)
  scene:play(m.Write(det_text, { run_time = 1 }))
  scene:play(m.Write(eq), m.Write(formula))
  scene:wait()
  scene:play(m.Transform(mb, zero[mb]), m.Transform(mc, zero[mc]), m.Transform(b, zero[b]), m.Transform(c, zero[c]))
  scene:wait()
  for _, pair in ipairs({ { mb, b }, { mc, c } }) do
    scene:play(m.Transform(pair[1], original[pair[1]]), m.Transform(pair[2], original[pair[2]]))
    scene:wait()
  end
end
