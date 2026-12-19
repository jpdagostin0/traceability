-- MovingOrigin: lines stay straight but the origin moves.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local N = require 'parts.nonlinear'

return function(scene)
  scene:section('Not linear: the origin moves', { source = 176 })
  scene:clear()
  local matrix_transform
  N.play(scene, function(p)
    local q = matrix_transform(p)
    return m.vec(q[1] - 3, q[2] + 2, 0)
  end, 'Not linear: Origin moves', function(lt)
    lt:add_transformable_mobject(m.Dot(m.ORIGIN, { color = m.RED }))
    matrix_transform = lt:get_matrix_transformation({ { 2, 0 }, { 1, 1 } })
  end)
end
