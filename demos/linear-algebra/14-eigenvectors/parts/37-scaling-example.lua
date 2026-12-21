-- ScalingExample: scaling by 2 makes every vector an eigenvector with eigenvalue 2.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Scale everything by 2', { source = 749 })
  local t = { { 2, 0 }, { 0, 2 } }
  scene:setup_linear_transformation({ t_matrix = t })
  local matrix = C.matrix_of(t)
  matrix:next_to(m.ORIGIN, m.LEFT)
  matrix:to_edge(m.UP)
  local words = C.boxed(m.TexText('Scale everything by 2'))
  words:next_to(matrix, m.RIGHT)
  scene:add_foreground_mobject(matrix, words)
  for k, coords in ipairs({ { 2, 1 }, { -2.5, -1 }, { 1, -1 } }) do
    scene:add_vector(coords, { color = ({ m.RED_C, m.MAROON_E, m.YELLOW_A })[k] }) -- random_color() in the source: the video's draws
  end
  scene:wait()
  scene:apply_transposed_matrix(t)
  scene:wait()
  -- The video pauses here ("pause and ponder") before the last topic.
  scene:section('Pause and ponder', { source = 762 })
  scene:wait(18)
end
