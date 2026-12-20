-- ColumnsToBasisVectors (an external animation in the video): a titled
-- card for the clip of a matrix's columns becoming the moved basis vectors.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Columns are where basis vectors land', { source = 659 })
  scene:clear()
  local card = C.clip_card('Columns to basis vectors', 'each column is where a basis vector lands')
  scene:play(m.FadeIn(card))
  scene:wait(15)
  scene:play(m.FadeOut(card))
end
