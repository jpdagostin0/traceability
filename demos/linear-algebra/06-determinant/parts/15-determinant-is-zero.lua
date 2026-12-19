-- DeterminantIsZero: space squished onto a line: determinant 0.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Determinant 0: onto a line', { source = 183 })
  C.name_determinant(scene, { t_matrix = { { 4, 2 }, { 2, 1 } } })
end
