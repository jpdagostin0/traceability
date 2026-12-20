-- IntroducePolynomialSpace (derivative_as_matrix): the derivative as an infinite matrix, applied to x^3 + 5x^2 + 4x + 5.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local P = require 'parts.polynomial-space'

return function(scene)
  scene:section('The derivative matrix', { source = 546 })
  P.restore(scene)
  P.derivative_as_matrix(scene)
  scene:section('Pause and ponder', { source = 626 })
end
