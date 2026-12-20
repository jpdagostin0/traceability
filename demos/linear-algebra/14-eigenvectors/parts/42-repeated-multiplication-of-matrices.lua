-- RepeatedMultilpicationOfMatrices: a diagonal matrix applied 100 times raises its diagonal to the 100th power.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A hundred times', { source = 851 })
  C.repeated_multiplication(scene, { { 3, 0 }, { 0, 2 } }, true)
end
