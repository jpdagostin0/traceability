-- NameNullSpace (second half): the null space, or kernel.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local null = require 'parts.null'

return function(scene)
  scene:section('Null space or kernel', { source = 632 })
  scene:setup_linear_transformation({ show_basis_vectors = false })
  scene:force_skipping()
  local vectors, _, dot = null.collapse_and_line(scene)
  scene:revert_to_original_skipping_status()
  null.name_and_collapse(scene, vectors, dot)
end
