-- NameNullSpace (first half): a whole line of vectors lands on the origin.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local null = require 'parts.null'

return function(scene)
  scene:section('Vectors that land on zero', { source = 592 })
  scene:setup_linear_transformation({ show_basis_vectors = false })
  null.collapse_and_line(scene)
  scene:wait(3)
end
