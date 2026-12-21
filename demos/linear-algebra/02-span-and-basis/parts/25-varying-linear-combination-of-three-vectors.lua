-- VaryingLinearCombinationOfThreeVectors (an empty class: 3D footage,
-- rebuilt): a, b and c change and the sum follows.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local span3d = require 'parts.span3d'

return function(scene)
  scene:section('Varying three scalars', { source = 432 })
  local st = span3d.setup(scene)
  span3d.grow(st, span3d.V, C.V_COLOR)
  span3d.grow(st, span3d.W, C.W_COLOR)
  span3d.grow(st, span3d.U_OFF, C.U_COLOR)
  span3d.start_combination(st)
  -- The video brings LinearCombinationOfThreeVectorsText back in the
  -- upper right quarter (see 24-...).
  for i, s in ipairs({ { 0.5, 1.2, -0.6 }, { -1, 0.4, 0.9 }, { 1.2, -0.7, 0.5 } }) do
    span3d.move(st, s, { trail = true, wait = 0.2,
      added_anims = i == 3 and { m.FadeIn(scene.three_vector_words) } or nil })
  end
end
