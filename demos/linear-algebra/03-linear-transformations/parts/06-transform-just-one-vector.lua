-- TransformJustOneVector: an input vector moving over to its output.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('One vector moves', { source = 76 })
  scene:clear()
  local vs = scene:setup_vector_scene()
  vs:lock_in_faded_grid()
  local v1_coords = { -3, 1 }
  local t_matrix = { { 0, -1 }, { 2, -1 } }
  local v1 = m.Vector(v1_coords, { color = m.YELLOW })
  local v2 = m.Vector({ t_matrix[1][1] * v1_coords[1] + t_matrix[2][1] * v1_coords[2],
    t_matrix[1][2] * v1_coords[1] + t_matrix[2][2] * v1_coords[2] }, { color = m.PINK })
  for _, pair in ipairs({ { v1, 'Input' }, { v2, 'Output' } }) do
    local v, word = pair[1], pair[2]
    v.label = m.TexText(word .. ' vector', { color = v:get_color() })
    v.label:next_to(v:get_end(), m.UP)
    scene:play(m.Create(v))
    scene:play(m.Write(v.label))
  end
  scene:wait()
  scene:remove(v2)
  scene:play(m.Transform(v1:copy(), v2, { path_arc = -math.pi / 2, run_time = 3 }), v1:animate():fade())
  scene:wait()
end
