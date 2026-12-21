-- WriteNegativeDeterminant: the matrix with columns (1, 1) and (2, -1) has determinant -3: flipped, areas scaled by 3.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local W = {}

--- WriteNegativeDeterminant.construct for `t_matrix` (transposed).
function W.show(scene, t_matrix)
  scene:setup_linear_transformation()
  scene:add_unit_square()
  local matrix = C.matrix_of(t_matrix)
  matrix:next_to(m.ORIGIN, m.LEFT)
  matrix:to_edge(m.UP)
  local det_text = m.get_det_text(matrix, C.num(C.det2(t_matrix), true)) -- np.linalg.det: -3.0
  -- The 3 of the -3: the factor areas scale by.
  local three = m.Tex(C.num(math.abs(C.det2(t_matrix)), true))
  three:move_to(det_text.result, m.RIGHT)
  for _, mob in ipairs({ det_text.det, det_text.eq, det_text.result }) do mob:add_background_rectangle() end
  local matrix_background = m.BackgroundRectangle(matrix)
  scene:play(m.Create(matrix_background), m.Write(matrix), m.Write(det_text))
  scene:add_foreground_mobject(matrix_background, matrix, det_text)
  scene:wait()
  scene:apply_transposed_matrix(t_matrix)
  scene:play(three:copy():animate():move_to(scene.square))
  scene:wait()
end

function W.run(scene)
  scene:section('Determinant -3', { source = 283 })
  W.show(scene, { { 1, 1 }, { 2, -1 } })
end

return W
