-- TwoDTo1DTransformWithDots: a line of evenly spaced dots stays evenly
-- spaced on the number line.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local unpack = unpack or table.unpack

local P = require 'parts.two-d-to-1d'

return function(scene)
  scene:section('Evenly spaced dots stay evenly spaced', { source = 217 })
  local lts = P.setup(scene)
  local line = P.number_line()
  local others = {}
  for i, mob in ipairs(scene.mobjects) do others[i] = mob end
  scene:clear()
  scene:add(line, unpack(others))
  local offset, vect = m.LEFT + m.DOWN, 2 * m.RIGHT + m.UP
  local dots = m.VGroup()
  for k = 0, 17 do
    local a = -2 + 5 * k / 17
    dots:add(m.Dot(offset + a * vect, { radius = 0.075 }))
  end
  dots:set_color_by_gradient(m.YELLOW_B, m.YELLOW_C)
  local func = lts:get_transposed_matrix_transformation(P.T_MATRIX)
  local new_dots = m.VGroup()
  for _, dot in ipairs(dots.submobjects) do
    new_dots:add(m.Dot(func(dot:get_center()), { color = dot:get_color(), radius = 0.075 }))
  end
  local words = m.TexText('Line of dots remains evenly spaced')
  words:next_to(line, m.UP, m.MED_SMALL_BUFF)

  scene:play(m.Write(dots))
  lts:apply_transposed_matrix(P.T_MATRIX, { added_anims = { m.Transform(dots, new_dots) } })
  scene:play(m.Write(words))
  scene:wait()
end
