-- SetupSimpleSystemOfEquations: two equations in x and y, a bigger system,
-- the same system as a matrix times (x, y), and its geometry: the matrix
-- moves the plane, the output (-4, -2) is known and the input is not.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local S = require 'parts.system'

return function(scene)
  scene:section('Two equations, two unknowns', { source = 88 })
  local st = S.new(scene, { section = true })
  S.construct(st)
end
