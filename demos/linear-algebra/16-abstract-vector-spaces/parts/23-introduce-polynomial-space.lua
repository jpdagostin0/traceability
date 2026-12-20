-- IntroducePolynomialSpace (first half): the space of all polynomials, already written as linear combinations of powers of x, and its basis functions.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

local P = require 'parts.polynomial-space'

return function(scene)
  scene:section('All polynomials', { source = 424 })
  scene:clear()
  P.add_title(scene)
  P.show_polynomial_cloud(scene)
  scene:section('Choosing a basis', { source = 442 })
  P.split_individual_polynomial(scene)
  scene:section('Basis functions', { source = 458 })
  P.list_basis_functions(scene)
end
