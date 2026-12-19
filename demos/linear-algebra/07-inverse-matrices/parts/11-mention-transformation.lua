-- MentionThatItsATransformation: the matrix A is a transformation.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A is a transformation', { source = 158 })
  local _, A = C.linear_system(scene)
  local t_matrix = { { 2, 1 }, { 2, 3 } }
  local brace = m.Brace(A)
  local words = brace:get_text('Transformation')
  words:add_background_rectangle()
  scene:play(m.GrowFromCenter(brace), m.Write(words, { run_time = 1 }))
  scene:add_foreground_mobject(words, brace)
  scene:apply_transposed_matrix(t_matrix)
  scene:wait()
end
