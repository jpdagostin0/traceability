-- Symbolic2To3DTransform: L takes a 2d input to a 3d output.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('2D inputs, 3D outputs', { source = 44 })
  scene:clear()
  C.flat(scene)
  local func = m.Tex('L(', '\\vec{\\textbf{v}}', ')')
  local input_array = m.Matrix({ 2, 7 })
  input_array:set_color(m.YELLOW)
  local in_arrow = m.Arrow(m.LEFT, m.RIGHT, { color = m.YELLOW })
  func[2]:set_color(m.YELLOW)
  local output_array = m.Matrix({ 1, 8, 2 })
  output_array:set_color(m.PINK)
  local out_arrow = m.Arrow(m.LEFT, m.RIGHT, { color = m.PINK })
  m.VGroup(input_array, in_arrow, func, out_arrow, output_array):arrange(m.RIGHT, m.SMALL_BUFF)

  local input_brace = m.Brace(input_array, m.DOWN)
  local input_words = input_brace:get_text('2d input', { color = m.YELLOW })
  local output_brace = m.Brace(output_array, m.UP)
  local output_words = output_brace:get_text('3d output', { color = m.PINK })

  scene:add(func, input_array)
  scene:play(m.GrowFromCenter(input_brace), m.Write(input_words))
  local mover = input_array:copy()
  scene:play(m.Transform(mover, m.Dot():move_to(func)), m.Create(in_arrow), { rate_func = m.rush_into })
  scene:play(m.Transform(mover, output_array), m.Create(out_arrow), { rate_func = m.rush_from })
  scene:play(m.GrowFromCenter(output_brace), m.Write(output_words))
  scene:wait()
end
