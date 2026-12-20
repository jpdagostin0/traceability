-- Introduce2Dto1DLinearTransformations: the plane lands on the number line.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = require 'parts.two-d-to-1d'

return function(scene)
  scene:section('From 2D down to the number line', { source = 261 })
  local lts, number_line = P.setup(scene)
  local words = m.TexText('Number line')
  words:next_to(number_line, m.UP, m.MED_SMALL_BUFF)
  local numbers = number_line:get_number_mobjects()
  scene:remove(number_line)
  lts:apply_transposed_matrix(P.T_MATRIX)
  number_line:remove(numbers)
  scene:play(m.ShowCreation(number_line))
  scene:play(m.Write(numbers), m.Write(words))
  scene:wait()
end
