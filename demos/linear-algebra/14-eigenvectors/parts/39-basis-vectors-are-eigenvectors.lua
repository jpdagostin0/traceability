-- BasisVectorsAreEigenvectors: i-hat scaled by -1 and j-hat by 2 put the eigenvalues on the diagonal.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Basis vectors as eigenvectors', { source = 791 })
  local t = { { -1, 0 }, { 0, 2 } }
  scene:setup_linear_transformation({ t_matrix = t })
  local matrix = C.matrix_of(t)
  matrix:next_to(m.ORIGIN, m.LEFT)
  matrix:to_edge(m.UP)
  local words = m.VGroup(C.boxed(m.TexText('What if both basis vectors')), C.boxed(m.TexText('are eigenvectors?')))
  words:arrange(m.DOWN, 0.1)
  words:to_corner(m.UR)
  scene:play(m.Write(words))
  scene:add_foreground_mobject(words)
  scene:wait()
  scene:apply_transposed_matrix({ t[1], { 0, 1 } })
  scene:wait()
  scene:apply_transposed_matrix({ { 1, 0 }, t[2] })
  scene:wait()
  local i_coords = C.coords(t[1], m.X_COLOR)
  i_coords:next_to(scene.i_hat:get_end(), m.DL)
  local j_coords = C.coords(t[2], m.Y_COLOR)
  j_coords:next_to(scene.j_hat:get_end(), m.RIGHT)
  scene:play(m.Write(i_coords), m.Write(j_coords))
  scene:wait()
  local a1, f1 = C.coords_into_column(i_coords, matrix, 1)
  scene:remove(i_coords)
  scene:play(unpack(a1))
  local a2, f2 = C.coords_into_column(j_coords, matrix, 2, false)
  scene:remove(j_coords)
  scene:play(unpack(a2))
  scene:remove(unpack(f1))
  scene:remove(unpack(f2))
  scene:add_foreground_mobject(matrix)
  scene:wait()
  local mm = matrix:get_mob_matrix()
  for _, g in ipairs({ m.VGroup(mm[1][1], mm[2][2]), m.VGroup(mm[2][1], mm[1][2]) }) do
    scene:play(m.ApplyMethod(g, function(c) c:scale(1.3):set_color(m.YELLOW) end,
      { run_time = 2, rate_func = m.there_and_back }))
  end
  scene:wait()
end
