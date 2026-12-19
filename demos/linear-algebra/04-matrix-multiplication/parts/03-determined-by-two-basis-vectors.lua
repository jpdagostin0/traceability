-- DeterminedByTwoBasisVectors: the transformation is fixed by where i-hat
-- and j-hat land (applied in two steps, one basis vector at a time).
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Determined by the basis vectors', { source = 41 })
  local lt = C.lt(scene, { show_basis_vectors = false })
  local i_hat = lt:add_vector({ 1, 0 }, { color = m.X_COLOR })
  lt:add_transformable_label(i_hat, '\\hat{\\imath}', { new_label = '\\hat{\\imath}', color = m.X_COLOR })
  local j_hat = lt:add_vector({ 0, 1 }, { color = m.Y_COLOR })
  lt:add_transformable_label(j_hat, '\\hat{\\jmath}', { new_label = '\\hat{\\jmath}', color = m.Y_COLOR })
  -- matrix = [[2, -2], [2, 1]]; matrix1 keeps j-hat ([[2, 0], [2, 1]]),
  -- matrix2 = matrix * matrix1^-1 then moves j-hat into place.
  scene:wait()
  lt:apply_matrix({ { 2, 0 }, { 2, 1 } })
  lt:apply_matrix({ { 3, -2 }, { 0, 1 } })
  scene:wait()
end
