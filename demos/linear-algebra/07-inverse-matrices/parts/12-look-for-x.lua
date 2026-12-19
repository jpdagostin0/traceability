-- LookForX: which vector x lands on v?
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Looking for x', { source = 171 })
  C.linear_system(scene, { show_basis_vectors = false })
  local t_matrix = { { 2, 1 }, { 2, 3 } }
  local inv = m.inverse_transpose(t_matrix)
  local v_coords = { -4, -1 }
  -- np.linalg.solve(t_matrix.T, v)
  local x_coords = { inv[1][1] * v_coords[1] + inv[2][1] * v_coords[2], inv[1][2] * v_coords[1] + inv[2][2] * v_coords[2] }
  local v = m.Vector(v_coords, { color = m.YELLOW })
  local x = m.Vector(x_coords, { color = m.PINK })
  local v_label = scene:get_vector_label(v, 'v', { color = m.YELLOW })
  local x_label = scene:get_vector_label(x, 'x', { color = m.PINK })
  scene:play(m.ShowCreation(v), m.Write(v_label))
  scene:add_foreground_mobject(v_label)
  scene:add_vector(x, { animate = false })
  scene:play(m.ShowCreation(x), m.Write(x_label))
  scene:wait()
  local ghost = m.VGroup(x, x_label):copy()
  ghost:fade(0.5)
  scene:add(ghost)
  scene:remove(x_label)
  scene:apply_transposed_matrix(t_matrix)
  scene:wait()
end
