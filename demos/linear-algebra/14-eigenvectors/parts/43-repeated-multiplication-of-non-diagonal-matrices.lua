-- RepeatedMultilpicationOfNonDiagonalMatrices: the 100th power of a non-diagonal matrix is a nightmare.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A non-diagonal matrix', { source = 863 })
  C.repeated_multiplication(scene, { { 3, 4 }, { 1, 1 } }, false)
end
