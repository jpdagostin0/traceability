-- EigenvalueNegativeOneHalf: (1, 1) flipped and halved, still on its line.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Eigenvalue negative one half', { source = 226 })
  local t = { { 0.5, -1 }, { -1, 0.5 } }
  scene:setup_linear_transformation({ t_matrix = t, include_background_plane = false,
    foreground_plane_kwargs = { x_radius = m.FRAME_WIDTH, y_radius = m.FRAME_WIDTH, secondary_line_ratio = 0 } })
  local matrix = m.Matrix({ { '0.5', '-1' }, { '-1', '0.5' } }, { h_buff = 1.6 })
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  matrix:add_background_rectangle()
  matrix:next_to(m.ORIGIN, m.LEFT)
  matrix:to_edge(m.UP)
  scene:add_foreground_mobject(matrix)
  local vector = scene:add_vector({ 1, 1 })
  local words = C.boxed(m.TexText('Eigenvector with \\\\ eigenvalue $-\\frac{1}{2}$'))
  words:next_to(vector:get_end(), m.RIGHT)
  local span = C.span_line({ 1, 1 }, m.FRAME_Y_RADIUS)
  scene:play(m.Write(words))
  scene:play(m.Create(span))
  scene:add(vector, words)
  scene:wait()
  scene:apply_transposed_matrix(t, { added_anims = { m.FadeOut(words) } })
  scene:wait()
  scene:play(m.Rotate(span, math.pi / 12, { rate_func = m.wiggle }))
  scene:add(scene.moving_vectors[3])
  scene:wait()
end
