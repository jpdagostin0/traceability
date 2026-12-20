-- ShowSomeOrthonormalTransformations: rotations (two with a flip) keep
-- the grid's squares square.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

-- A fixed draw of the random angles (random_seed 1 in manim).
local ANGLES = { 0.9, -2.1, 2.6, -0.7, 1.8, -2.9, 0.4 }

return function(scene)
  scene:section('Rotations', { source = 279 })
  scene:setup_linear_transformation()
  for x, angle in ipairs(ANGLES) do
    local c, s = math.cos(angle), math.sin(angle)
    local matrix = { { c, -s }, { s, c } }
    if x == 3 or x == 5 then
      matrix[1][2], matrix[2][2] = -matrix[1][2], -matrix[2][2]
    end
    scene:apply_matrix(matrix, { run_time = 1 })
    scene:wait()
  end
end
