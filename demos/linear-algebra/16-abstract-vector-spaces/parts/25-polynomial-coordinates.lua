-- IntroducePolynomialSpace (show_example_coordinates): x^2 + 3x + 5 has coordinates 5, 3, 1, 0, 0, ...; 4x^7 - 5x^2 has -5 and 4 in its third and eighth.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local P = require 'parts.polynomial-space'

return function(scene)
  scene:section('Coordinates of a polynomial', { source = 495 })
  P.restore(scene)
  P.show_example_coordinates(scene)
end
