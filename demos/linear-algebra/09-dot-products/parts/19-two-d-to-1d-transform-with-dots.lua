-- ThisTwoDTo1DTransformWithDots (footnote2's TwoDTo1DTransformWithDots): a
-- line of evenly spaced dots stays evenly spaced on the number line.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py and footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local P = require 'parts.two-d-to-1d'

-- footnote2's TwoDTo1DTransform matrix: i-hat lands on 1, j-hat on 2.
local T_MATRIX = { { 1, 0 }, { 2, 0 } }

return function(scene)
  scene:section('Evenly spaced dots stay evenly spaced', { source = 299 })
  local lts, line = P.setup(scene)
  local offset, vect = m.LEFT + m.DOWN, 2 * m.RIGHT + m.UP
  local dots = m.VGroup()
  for k = 0, 17 do
    dots:add(m.Dot(offset + vect * (-2 + 5 * k / 17), { radius = 0.075 }))
  end
  dots:set_color_by_gradient(m.YELLOW_B, m.YELLOW_C)
  local func = lts:get_transposed_matrix_transformation(T_MATRIX)
  local new_dots = m.VGroup()
  for _, dot in ipairs(dots.submobjects) do
    new_dots:add(m.Dot(func(dot:get_center()), { color = dot:get_color(), radius = 0.075 }))
  end
  local words = m.TexText('Line of dots remains evenly spaced')
  words:next_to(line, m.UP, m.MED_SMALL_BUFF)

  scene:play(m.Write(dots))
  lts:apply_transposed_matrix(T_MATRIX, { added_anims = { m.Transform(dots, new_dots) } })
  scene:play(m.Write(words))
  scene:wait()
end
