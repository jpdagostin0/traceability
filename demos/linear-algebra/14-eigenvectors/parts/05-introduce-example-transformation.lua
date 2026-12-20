-- IntroduceExampleTransformation: i-hat lands on (3, 0), j-hat on (1, 2); those are the matrix's columns.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('An example transformation', { source = 79 })
  C.example_scene(scene)
  C.remove_matrix(scene)
  local t = scene.t_matrix
  scene:apply_transposed_matrix(t)
  local coords = {}
  for k, vect in ipairs({ scene.i_hat, scene.j_hat }) do
    local c = C.coords(t[k], vect:get_color(), 0.8)
    c:next_to(vect:get_end(), m.RIGHT)
    scene:play(m.Write(c))
    scene:wait()
    coords[k] = c
  end
  local anims1, fly1 = C.coords_into_column(coords[1], scene.matrix, 1)
  scene:play(unpack(anims1))
  local entries = coords[2]:get_entries():copy()
  scene:play(m.Transform(entries, C.column(scene.matrix, 2):copy()))
  scene:wait()
  scene:remove(unpack(fly1))
  scene:remove(entries)
  scene:add(scene.matrix)
end
