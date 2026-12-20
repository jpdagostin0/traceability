-- SneakierEigenVector: (-1, 1) is stretched by 2.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A sneakier eigenvector', { source = 158 })
  C.example_scene(scene)
  local vector = m.Vector({ -1, 1 }, { color = m.YELLOW })
  local array = C.coords({ -1, 1 }, vector:get_color(), 0.7)
  array:next_to(vector:get_end(), m.LEFT)
  local target = array:copy():next_to(vector:get_end() * 2, m.LEFT)
  local two_times = C.boxed(m.Tex('2 \\cdot'))
  two_times:next_to(target, m.LEFT)
  local span_line = C.span_line({ -1, 1 }, 4)
  scene.matrix:shift(m.RIGHT * (-2 * scene.matrix:get_center()[1]))
  scene:add_vector(vector)
  scene:play(m.Write(array))
  scene:play(m.Create(span_line))
  scene:add(vector, array)
  scene:wait()
  scene:apply_transposed_matrix(scene.t_matrix, { path_arc = 0,
    added_anims = { m.Transform(array, target), m.FadeIn(two_times) } })
  scene:wait()
end
