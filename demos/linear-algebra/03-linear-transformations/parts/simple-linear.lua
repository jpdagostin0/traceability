-- SimpleLinearTransformationScene: a plane, a matrix played on it.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
return function(scene, transposed_matrix)
  local lt = scene:setup_linear_transformation({ clear = false, show_basis_vectors = false })
  scene:wait()
  lt:apply_transposed_matrix(transposed_matrix)
  scene:wait()
  return lt
end
